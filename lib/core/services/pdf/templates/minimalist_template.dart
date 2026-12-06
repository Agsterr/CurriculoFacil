import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../../models/curriculo_model.dart';
import '../resume_pdf_kit.dart';
import '../template_catalog.dart';
import 'resume_template.dart';

/// Muito ar: datas na lateral esquerda, títulos pequenos com espaçamento.
class MinimalistTemplate implements ResumeTemplate {
  @override
  TemplateInfo get info => TemplateCatalog.minimalist;
  @override
  String get id => info.id;
  @override
  String get name => info.name;

  @override
  Future<Uint8List> generate(Resume resume, PdfPageFormat format,
      {bool showDraftIndications = false}) async {
    final fonts = await PdfFonts.sans();
    final k = await PdfCtx.create(resume, format, showDraft: showDraftIndications, fonts: fonts);
    final c = k.c;
    final accent = k.primary;
    final muted = k.secondary;
    const dateW = 84.0;
    final framed = resume.style.frameType != 'none';

    pw.Widget title(String t) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 22, bottom: 10),
          child: pw.Row(children: [
            k.text(t, size: 9.5, bold: true, color: accent, letterSpacing: 2.6),
            pw.SizedBox(width: 10),
            pw.Expanded(child: pw.Container(height: 0.6, color: PdfColors.grey400)),
          ]),
        );

    pw.Widget row(String date, List<pw.Widget> body, bool confirmed) => k.draft(
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 12),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(
                  width: dateW,
                  child: k.text(date, size: 9, bold: true, color: muted),
                ),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: body,
                  ),
                ),
              ],
            ),
          ),
          confirmed,
        );

    final doc = pw.Document(title: '${c.lang.resumeWord} - ${c.name}', author: c.name);
    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          theme: fonts.theme,
          pageFormat: format,
          margin: pw.EdgeInsets.symmetric(horizontal: framed ? 52 : 48, vertical: framed ? 50 : 44),
          buildBackground: (ctx) =>
              pw.FullPage(ignoreMargins: true, child: k.frame(format, accent)),
        ),
        build: (ctx) => [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    k.text(c.name, size: 28, color: PdfCtx.ink, bold: true, lineSpacing: 1.05),
                    if (c.headline.isNotEmpty) ...[
                      pw.SizedBox(height: 4),
                      k.text(c.headline.toUpperCase(), size: 10, color: muted, letterSpacing: 2.2),
                    ],
                  ],
                ),
              ),
              if (k.photo != null) k.avatar(70),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Wrap(spacing: 16, runSpacing: 3, children: [
            for (final item in k.contacts(fullAddress: true))
              item.isLink
                  ? k.link(item.value, size: 9 * k.scale)
                  : k.text(item.value, size: 9, color: PdfCtx.muted),
          ]),
          if (c.objective.isNotEmpty) ...[
            title(k.tr('PERFIL')),
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: dateW),
              child: k.text(c.objective, size: 10, lineSpacing: 1.5),
            ),
          ],
          if (c.experiences.isNotEmpty) title(k.tr('EXPERIÊNCIA')),
          for (final e in c.experiences)
            row(
                c.experiencePeriod(e),
                [
                  k.text(e.company.toUpperCase(), size: 10.5, bold: true, letterSpacing: 0.5),
                  k.text(e.role, size: 10, italic: true, color: PdfCtx.muted),
                  pw.SizedBox(height: 4),
                  k.description(e.description, size: 9.5),
                ],
                e.isConfirmed),
          if (c.education.isNotEmpty) title(k.tr('FORMAÇÃO')),
          for (final e in c.education)
            row(
                c.educationPeriod(e),
                [
                  k.text(c.educationTitle(e).toUpperCase(),
                      size: 10.5, bold: true, letterSpacing: 0.5),
                  k.text(e.institution, size: 10, color: PdfCtx.muted),
                ],
                e.isConfirmed),
          if (c.skills.isNotEmpty) ...[
            title(k.tr('HABILIDADES')),
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: dateW),
              child: k.text(c.skills.map((s) => s.name.trim()).join('   /   '),
                  size: 10, lineSpacing: 1.6),
            ),
          ],
          if (c.languages.isNotEmpty) ...[
            title(k.tr('IDIOMAS')),
            pw.Padding(
              padding: const pw.EdgeInsets.only(left: dateW),
              child: k.text(
                c.languages
                    .map((l) =>
                        '${l.name.trim()} (${c.levelLabel(l.proficiency).toLowerCase()})')
                    .join('   /   '),
                size: 10,
              ),
            ),
          ],
        ],
      ),
    );
    return doc.save();
  }
}
