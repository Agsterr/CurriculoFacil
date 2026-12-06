import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../../models/curriculo_model.dart';
import '../resume_pdf_kit.dart';
import '../template_catalog.dart';
import 'resume_template.dart';

/// Coluna lateral clara, foto redonda e experiência em linha do tempo.
class CreativeTemplate implements ResumeTemplate {
  @override
  TemplateInfo get info => TemplateCatalog.creative;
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
    final side = tint(accent, 0.92);
    final line = tint(accent, 0.55);
    final sw = format.width * 0.33;
    const pad = 20.0;

    pw.Widget sideTitle(String t) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 20, bottom: 8),
          child: k.text(t, size: 10, bold: true, color: accent, letterSpacing: 1.6),
        );

    pw.Widget dot({bool filled = true}) => pw.Container(
          width: 7,
          height: 7,
          margin: const pw.EdgeInsets.only(right: 3),
          decoration: pw.BoxDecoration(
            shape: pw.BoxShape.circle,
            color: filled ? accent : null,
            border: filled ? null : pw.Border.all(color: line, width: 1),
          ),
        );

    pw.Widget sidebar() => pw.Container(
          width: sw,
          padding: const pw.EdgeInsets.fromLTRB(pad, 38, pad, 24),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(child: k.avatar(sw * 0.58, initials: true)),
              sideTitle(k.tr('CONTATO')),
              for (final item in k.contacts())
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 8),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      k.text(item.label, size: 8, bold: true, color: accent),
                      item.isLink
                          ? k.link(item.value, size: 9 * k.scale)
                          : k.text(item.value, size: 9),
                    ],
                  ),
                ),
              if (c.skills.isNotEmpty) ...[
                sideTitle(k.tr('HABILIDADES')),
                pw.Wrap(spacing: 4, runSpacing: 4, children: [
                  for (final s in c.skills)
                    k.draft(
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: pw.BoxDecoration(
                          color: PdfColors.white,
                          borderRadius: pw.BorderRadius.circular(9),
                          border: pw.Border.all(color: line, width: 0.8),
                        ),
                        child:
                            k.text(s.name.trim(), size: 8.5, bold: true, color: shade(accent, 0.2)),
                      ),
                      s.isConfirmed,
                    ),
                ]),
              ],
              if (c.languages.isNotEmpty) ...[
                sideTitle(k.tr('IDIOMAS')),
                for (final l in c.languages)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 7),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        k.text(l.name.trim(), size: 9.5, bold: true),
                        pw.SizedBox(height: 3),
                        pw.Row(children: [
                          for (var i = 1; i <= 5; i++)
                            dot(filled: i <= ResumeContent.levelDots(l.proficiency)),
                          pw.SizedBox(width: 3),
                          k.text(c.levelLabel(l.proficiency),
                              size: 8, color: PdfCtx.muted),
                        ]),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        );

    pw.Widget title(String t) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 18, bottom: 9),
          child: pw.Row(children: [
            pw.Container(
              width: 20,
              height: 20,
              alignment: pw.Alignment.center,
              decoration: pw.BoxDecoration(shape: pw.BoxShape.circle, color: accent),
              child: pw.Container(
                width: 6,
                height: 6,
                decoration:
                    const pw.BoxDecoration(shape: pw.BoxShape.circle, color: PdfColors.white),
              ),
            ),
            pw.SizedBox(width: 8),
            k.text(t, size: 12.5, bold: true, color: accent, letterSpacing: 1.3),
          ]),
        );

    // Item da linha do tempo: traço vertical + bolinha.
    pw.Widget timeline(List<pw.Widget> children, bool confirmed) => k.draft(
          pw.Container(
            margin: const pw.EdgeInsets.only(left: 9),
            padding: const pw.EdgeInsets.only(left: 17, bottom: 12),
            decoration: pw.BoxDecoration(
              border: pw.Border(left: pw.BorderSide(color: line, width: 1.4)),
            ),
            child: pw.Stack(
              overflow: pw.Overflow.visible,
              children: [
                pw.Positioned(
                  left: -21.5,
                  top: 2,
                  child: pw.Container(
                    width: 8,
                    height: 8,
                    decoration: pw.BoxDecoration(
                      shape: pw.BoxShape.circle,
                      color: PdfColors.white,
                      border: pw.Border.all(color: accent, width: 2),
                    ),
                  ),
                ),
                pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: children),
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
          margin: pw.EdgeInsets.fromLTRB(sw + 28, 38, 32, 36),
          buildBackground: (ctx) => pw.FullPage(
            ignoreMargins: true,
            child: pw.Stack(children: [
              pw.Positioned(
                left: 0,
                top: 0,
                child: pw.Container(width: sw, height: format.height, color: side),
              ),
              pw.Positioned(
                left: sw,
                top: 0,
                child: pw.Container(width: 4, height: format.height, color: accent),
              ),
              if (ctx.pageNumber == 1) pw.Positioned(left: 0, top: 0, child: sidebar()),
            ]),
          ),
        ),
        build: (ctx) => [
          k.text(c.name, size: 29, bold: true, color: PdfCtx.ink, lineSpacing: 1.05),
          if (c.headline.isNotEmpty) ...[
            pw.SizedBox(height: 5),
            k.text(c.headline, size: 13.5, color: accent, bold: true),
          ],
          pw.SizedBox(height: 9),
          pw.Container(width: 46, height: 4, color: accent),
          if (c.objective.isNotEmpty) ...[
            title(k.tr('PERFIL')),
            k.text(c.objective, size: 10, lineSpacing: 1.45),
          ],
          if (c.experiences.isNotEmpty) title(k.tr('EXPERIÊNCIA')),
          for (final e in c.experiences)
            timeline([
              k.text(c.experiencePeriod(e),
                  size: 8.5, bold: true, color: accent, letterSpacing: 0.4),
              pw.SizedBox(height: 1),
              k.text(e.role, size: 11.5, bold: true),
              k.text(e.company, size: 10, italic: true, color: PdfCtx.muted),
              pw.SizedBox(height: 3),
              k.description(e.description, size: 9.5),
            ], e.isConfirmed),
          if (c.education.isNotEmpty) title(k.tr('FORMAÇÃO')),
          for (final e in c.education)
            timeline([
              k.text(c.educationPeriod(e),
                  size: 8.5, bold: true, color: accent, letterSpacing: 0.4),
              pw.SizedBox(height: 1),
              k.text(c.educationTitle(e), size: 11, bold: true),
              k.text(e.institution, size: 10, italic: true, color: PdfCtx.muted),
            ], e.isConfirmed),
        ],
      ),
    );
    return doc.save();
  }
}
