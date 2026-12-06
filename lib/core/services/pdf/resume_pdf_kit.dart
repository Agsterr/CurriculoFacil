import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../models/curriculo_model.dart';
import '../../l10n/tr.dart';

/// Fontes embutidas (Roboto e Liberation Serif): acentos e travessões saem
/// certos e o texto continua selecionável, que é o que os ATS precisam.
class PdfFonts {
  PdfFonts(this.base, this.bold, this.italic, this.boldItalic);

  final pw.Font base;
  final pw.Font bold;
  final pw.Font italic;
  final pw.Font boldItalic;

  static final _cache = <String, PdfFonts>{};

  static Future<PdfFonts> sans() => _load('Roboto');
  static Future<PdfFonts> serif() => _load('LiberationSerif');

  static Future<PdfFonts> _load(String family) async {
    final cached = _cache[family];
    if (cached != null) return cached;
    Future<pw.Font> font(String style) async =>
        pw.Font.ttf(await rootBundle.load('assets/fonts/$family-$style.ttf'));
    final fonts = PdfFonts(
      await font('Regular'),
      await font('Bold'),
      await font('Italic'),
      await font('BoldItalic'),
    );
    return _cache[family] = fonts;
  }

  pw.ThemeData get theme => pw.ThemeData.withFont(
        base: base,
        bold: bold,
        italic: italic,
        boldItalic: boldItalic,
      );
}

/// Dados do currículo já tratados para o PDF (ordem, datas, rótulos em português).
class ResumeContent {
  ResumeContent(this.resume) : lang = AppLang.fromCode(resume.style.language);

  final Resume resume;

  /// Idioma em que o PDF é escrito (rótulos, níveis, datas).
  final AppLang lang;

  PersonalData get person => resume.personalData;
  String get name => person.fullName.trim();

  /// Objetivo/resumo. Os dois campos existem por histórico: vale o preenchido.
  String get objective {
    final fromPerson = person.professionalObjective.trim();
    return fromPerson.isNotEmpty ? fromPerson : resume.professionalObjective.trim();
  }

  /// Cargo informado; se vazio, usa o cargo da experiência mais recente.
  String get headline {
    final h = person.headline?.trim() ?? '';
    if (h.isNotEmpty) return h;
    return experiences.isNotEmpty ? experiences.first.role.trim() : '';
  }

  List<Experience> get experiences => [...resume.experiences]
    ..sort((a, b) => _byRecent(a.isCurrent, a.startDate, b.isCurrent, b.startDate));

  List<Education> get education => [...resume.education]
    ..sort((a, b) => _byRecent(a.isCurrent, a.startDate, b.isCurrent, b.startDate));

  List<Skill> get skills => resume.skills.where((s) => s.name.trim().isNotEmpty).toList();
  List<Language> get languages => resume.languages.where((l) => l.name.trim().isNotEmpty).toList();

  static int _byRecent(bool curA, DateTime a, bool curB, DateTime b) {
    if (curA != curB) return curA ? -1 : 1;
    return b.compareTo(a);
  }

  /// "Cidade - UF"
  String get location {
    final city = person.city?.trim() ?? '';
    final state = person.state?.trim() ?? '';
    if (city.isNotEmpty && state.isNotEmpty) return '$city - $state';
    if (city.isNotEmpty) return city;
    if (state.isNotEmpty) return state;
    return '';
  }

  /// Endereço completo (rua, bairro, cidade). Cai no campo antigo se preciso.
  String get fullAddress {
    if (resume.style.international) return location;
    final street = [
      person.street?.trim() ?? '',
      person.number?.trim() ?? '',
    ].where((e) => e.isNotEmpty).join(', ');
    final neighborhood = person.neighborhood?.trim() ?? '';
    final parts = [
      if (street.isNotEmpty) neighborhood.isNotEmpty ? '$street - $neighborhood' : street,
      if (street.isEmpty && neighborhood.isNotEmpty) neighborhood,
      if (location.isNotEmpty) location,
    ];
    if (parts.isNotEmpty) return parts.join(', ');
    return person.address?.trim() ?? '';
  }

  String? get linkedin => _clean(person.linkedinUrl);
  String? get portfolio => _clean(person.portfolioUrl);

  static String? _clean(String? v) {
    final t = v?.trim() ?? '';
    return t.isEmpty ? null : t;
  }

  static String urlOf(String v) =>
      v.startsWith('http://') || v.startsWith('https://') ? v : 'https://$v';

  static String shortUrl(String v) =>
      v.replaceFirst(RegExp(r'^https?://(www\.)?'), '').replaceFirst(RegExp(r'/$'), '');

  static final _month = DateFormat('MM/yyyy');

  String period(DateTime start, DateTime? end, bool current, {String ongoing = 'Atual'}) {
    final from = _month.format(start);
    if (current) return '$from - ${trLang(lang, ongoing)}';
    if (end == null) return from;
    return '$from - ${_month.format(end)}';
  }

  String experiencePeriod(Experience e) => period(e.startDate, e.endDate, e.isCurrent);

  String educationPeriod(Education e) =>
      period(e.startDate, e.endDate, e.isCurrent, ongoing: 'Em andamento');

  String educationTitle(Education e) {
    final field = e.fieldOfStudy?.trim() ?? '';
    return field.isNotEmpty ? '${e.degree} ${trLang(lang, 'em')} $field' : e.degree;
  }

  String levelLabel(LanguageProficiency p) => trLang(
      lang,
      switch (p) {
        LanguageProficiency.basic => 'Básico',
        LanguageProficiency.intermediate => 'Intermediário',
        LanguageProficiency.advanced => 'Avançado',
        LanguageProficiency.fluent => 'Fluente',
        LanguageProficiency.native => 'Nativo',
      });

  /// 1 a 5
  static int levelDots(LanguageProficiency p) => p.index + 1;

  /// Quebra um texto em linhas (cada linha vira um marcador).
  static List<String> lines(String text) => text
      .split(RegExp(r'\r?\n'))
      .map((l) => l.replaceFirst(RegExp(r'^\s*[-•*·–]\s*'), '').trim())
      .where((l) => l.isNotEmpty)
      .toList();
}

/// Tudo que um estilo precisa para desenhar: cores, fontes, foto e escala.
class PdfCtx {
  PdfCtx({
    required this.resume,
    required this.fonts,
    required this.format,
    required this.showDraft,
    this.photo,
  })  : content = ResumeContent(resume),
        primary = PdfColor.fromInt(resume.style.primaryColor | 0xFF000000),
        secondary = PdfColor.fromInt(resume.style.secondaryColor | 0xFF000000),
        scale = resume.style.textScale.clamp(0.8, 1.3).toDouble();

  final Resume resume;
  final ResumeContent content;
  final PdfFonts fonts;
  final PdfPageFormat format;
  final bool showDraft;
  final pw.MemoryImage? photo;
  final PdfColor primary;
  final PdfColor secondary;
  final double scale;

  /// Traduz um texto fixo do PDF para o idioma do currículo.
  String tr(String pt) => trLang(c.lang, pt);

  Resume get r => resume;
  ResumeContent get c => content;

  /// Tamanho de fonte com a escala escolhida pelo usuário.
  double s(double size) => size * scale;

  static const ink = PdfColor.fromInt(0xFF1F2933);
  static const muted = PdfColor.fromInt(0xFF5B6770);

  static Future<PdfCtx> create(
    Resume resume,
    PdfPageFormat format, {
    required bool showDraft,
    required PdfFonts fonts,
  }) async {
    pw.MemoryImage? photo;
    final path = resume.personalData.photoPath;
    if (resume.style.showPhoto && !resume.style.international && path != null && path.isNotEmpty) {
      try {
        final file = File(path);
        if (await file.exists()) photo = pw.MemoryImage(await file.readAsBytes());
      } catch (_) {
        // Foto ilegível: o currículo sai sem ela.
      }
    }
    return PdfCtx(
      resume: resume,
      fonts: fonts,
      format: format,
      showDraft: showDraft,
      photo: photo,
    );
  }

  // ---- widgets comuns -------------------------------------------------

  /// Destaca em amarelo itens ainda não confirmados (modo rascunho).
  pw.Widget draft(pw.Widget child, bool confirmed) {
    if (!showDraft || confirmed) return child;
    return pw.Container(
      decoration: pw.BoxDecoration(
        color: PdfColors.yellow100,
        border: pw.Border.all(color: PdfColors.orange, width: 0.8),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      padding: const pw.EdgeInsets.all(4),
      margin: const pw.EdgeInsets.only(bottom: 4),
      child: child,
    );
  }

  pw.Widget text(
    String value, {
    double size = 10,
    PdfColor color = ink,
    bool bold = false,
    bool italic = false,
    double? letterSpacing,
    double lineSpacing = 1.25,
    pw.TextAlign? align,
    double? scaleOverride,
  }) {
    return pw.Text(
      value,
      textAlign: align,
      style: pw.TextStyle(
        fontSize: size * (scaleOverride ?? scale),
        color: color,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        fontStyle: italic ? pw.FontStyle.italic : pw.FontStyle.normal,
        letterSpacing: letterSpacing,
        lineSpacing: lineSpacing,
      ),
    );
  }

  /// Descrição de experiência: várias linhas viram marcadores.
  pw.Widget description(String value, {double size = 10, PdfColor color = ink, double gap = 2.5}) {
    final items = ResumeContent.lines(value);
    if (items.isEmpty) return pw.SizedBox();
    if (items.length == 1) return text(items.first, size: size, color: color);
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        for (final item in items)
          pw.Padding(
            padding: pw.EdgeInsets.only(bottom: gap),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(
                  width: 11 * scale,
                  child: text('•', size: size, color: color),
                ),
                pw.Expanded(child: text(item, size: size, color: color)),
              ],
            ),
          ),
      ],
    );
  }

  /// Link clicável (LinkedIn, portfólio).
  pw.Widget link(String value, {double size = 9, PdfColor color = ink}) {
    return pw.UrlLink(
      destination: ResumeContent.urlOf(value),
      child: text(ResumeContent.shortUrl(value), size: size, color: color),
    );
  }

  /// Linhas de contato na ordem e-mail, telefone, local, links.
  List<({String label, String value, bool isLink})> contacts({
    bool fullAddress = false,
  }) {
    final place = fullAddress ? c.fullAddress : c.location;
    return [
      if (c.person.email.trim().isNotEmpty)
        (label: 'E-mail', value: c.person.email.trim(), isLink: false),
      if (c.person.phone.trim().isNotEmpty)
        (label: tr('Telefone'), value: c.person.phone.trim(), isLink: false),
      if (place.isNotEmpty) (label: tr('Local'), value: place, isLink: false),
      if (c.linkedin != null) (label: 'LinkedIn', value: c.linkedin!, isLink: true),
      if (c.portfolio != null) (label: tr('Portfólio'), value: c.portfolio!, isLink: true),
    ];
  }

  /// Foto redonda ou, sem foto, as iniciais.
  pw.Widget avatar(double size, {PdfColor? ring, bool initials = false, PdfColor? initialsBg}) {
    if (photo != null) {
      return pw.Container(
        width: size,
        height: size,
        decoration: pw.BoxDecoration(
          shape: pw.BoxShape.circle,
          image: pw.DecorationImage(image: photo!, fit: pw.BoxFit.cover),
          border: ring == null ? null : pw.Border.all(color: ring, width: 2.5),
        ),
      );
    }
    if (!initials) return pw.SizedBox();
    final parts = c.name.split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    final text = parts.isEmpty
        ? ''
        : (parts.first[0] + (parts.length > 1 ? parts.last[0] : '')).toUpperCase();
    return pw.Container(
      width: size,
      height: size,
      alignment: pw.Alignment.center,
      decoration: pw.BoxDecoration(
        shape: pw.BoxShape.circle,
        color: initialsBg ?? primary,
        border: ring == null ? null : pw.Border.all(color: ring, width: 2.5),
      ),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: size * 0.36,
          color: PdfColors.white,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  /// Moldura da página (para os estilos que permitem).
  pw.Widget frame(PdfPageFormat f, PdfColor color) {
    switch (r.style.frameType) {
      case 'box':
        return pw.Padding(
          padding: const pw.EdgeInsets.all(18),
          child: pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: color, width: 1.5),
            ),
          ),
        );
      case 'side':
        return pw.Align(
          alignment: pw.Alignment.centerLeft,
          child: pw.Container(width: 10, color: color),
        );
      case 'top_line':
      case 'line':
        return pw.Align(
          alignment: pw.Alignment.topCenter,
          child: pw.Container(height: 8, color: color),
        );
      default:
        return pw.SizedBox();
    }
  }
}

// ---- cores ---------------------------------------------------------------

/// Mistura [color] com branco. [amount] 0 = cor original, 1 = branco.
PdfColor tint(PdfColor color, double amount) => PdfColor(
      color.red + (1 - color.red) * amount,
      color.green + (1 - color.green) * amount,
      color.blue + (1 - color.blue) * amount,
    );

/// Escurece [color]. [amount] 0 = original, 1 = preto.
PdfColor shade(PdfColor color, double amount) => PdfColor(
      color.red * (1 - amount),
      color.green * (1 - amount),
      color.blue * (1 - amount),
    );

/// Branco ou quase preto, o que ler melhor sobre [background].
PdfColor onColor(PdfColor background) {
  final lum = 0.299 * background.red + 0.587 * background.green + 0.114 * background.blue;
  return lum > 0.62 ? PdfCtx.ink : PdfColors.white;
}
