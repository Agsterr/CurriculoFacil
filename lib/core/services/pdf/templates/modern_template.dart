import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../../models/curriculo_model.dart';
import '../resume_pdf_kit.dart';
import '../template_catalog.dart';
import 'resume_template.dart';

/// Barra lateral colorida (em todas as páginas) com foto, contato, habilidades
/// e idiomas; experiência e formação correm na coluna principal.
class ModernTemplate implements ResumeTemplate {
  @override
  TemplateInfo get info => TemplateCatalog.modern;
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
    final bg = k.primary;
    final fg = onColor(bg);
    final soft = fg == PdfColors.white ? tint(bg, 0.78) : shade(bg, 0.35);
    final sw = format.width * 0.34;
    const pad = 22.0;

    pw.Widget sideTitle(String t) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 18, bottom: 7),
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            k.text(t, size: 10.5, bold: true, color: fg, letterSpacing: 1.4),
            pw.SizedBox(height: 4),
            pw.Container(width: 26, height: 2, color: soft),
          ]),
        );

    pw.Widget sidebar() => pw.Container(
          width: sw,
          padding: const pw.EdgeInsets.fromLTRB(pad, 34, pad, 24),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: k.avatar(sw * 0.56, ring: fg, initials: true, initialsBg: shade(bg, 0.22)),
              ),
              sideTitle(k.tr('CONTATO')),
              for (final item in k.contacts())
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 7),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      k.text(item.label.toUpperCase(),
                          size: 7.5, bold: true, color: soft, letterSpacing: 0.8),
                      item.isLink
                          ? k.link(item.value, size: 9 * k.scale, color: fg)
                          : k.text(item.value, size: 9, color: fg),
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
                          color: fg,
                          borderRadius: pw.BorderRadius.circular(10),
                        ),
                        child: k.text(s.name.trim(), size: 8.5, bold: true, color: bg),
                      ),
                      s.isConfirmed,
                    ),
                ]),
              ],
              if (c.languages.isNotEmpty) ...[
                sideTitle(k.tr('IDIOMAS')),
                for (final l in c.languages)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 6),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        k.text(l.name.trim(), size: 9.5, bold: true, color: fg),
                        pw.SizedBox(height: 2),
                        pw.Row(children: [
                          for (var i = 1; i <= 5; i++)
                            pw.Container(
                              width: 9,
                              height: 4,
                              margin: const pw.EdgeInsets.only(right: 2),
                              decoration: pw.BoxDecoration(
                                color: i <= ResumeContent.levelDots(l.proficiency)
                                    ? fg
                                    : shade(bg, 0.2),
                                borderRadius: pw.BorderRadius.circular(2),
                              ),
                            ),
                          pw.SizedBox(width: 5),
                          k.text(c.levelLabel(l.proficiency), size: 8, color: soft),
                        ]),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        );

    pw.Widget title(String t) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 16, bottom: 8),
          child: pw.Row(children: [
            pw.Container(width: 4, height: 15 * k.scale, color: bg),
            pw.SizedBox(width: 7),
            k.text(t, size: 12.5, bold: true, color: bg, letterSpacing: 1.2),
          ]),
        );

    final doc = pw.Document(title: '${c.lang.resumeWord} - ${c.name}', author: c.name);
    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          theme: fonts.theme,
          pageFormat: format,
          margin: pw.EdgeInsets.fromLTRB(sw + 26, 36, 32, 36),
          buildBackground: (ctx) => pw.FullPage(
            ignoreMargins: true,
            child: pw.Stack(children: [
              pw.Positioned(
                left: 0,
                top: 0,
                child: pw.Container(width: sw, height: format.height, color: bg),
              ),
              if (ctx.pageNumber == 1) pw.Positioned(left: 0, top: 0, child: sidebar()),
            ]),
          ),
        ),
        build: (ctx) => [
          k.text(c.name, size: 26, bold: true, color: PdfCtx.ink, lineSpacing: 1.1),
          if (c.headline.isNotEmpty) ...[
            pw.SizedBox(height: 3),
            k.text(c.headline, size: 13, color: bg, bold: true),
          ],
          if (c.objective.isNotEmpty) ...[
            title(k.tr('SOBRE MIM')),
            k.text(c.objective, size: 10, lineSpacing: 1.45),
          ],
          if (c.experiences.isNotEmpty) title(k.tr('EXPERIÊNCIA')),
          for (final e in c.experiences)
            k.draft(
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 11),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    k.text(e.role, size: 11.5, bold: true),
                    pw.SizedBox(height: 1),
                    pw.Row(children: [
                      pw.Expanded(child: k.text(e.company, size: 10, italic: true, color: bg)),
                      k.text(c.experiencePeriod(e), size: 9, color: PdfCtx.muted, bold: true),
                    ]),
                    pw.SizedBox(height: 3),
                    k.description(e.description, size: 9.5),
                  ],
                ),
              ),
              e.isConfirmed,
            ),
          if (c.education.isNotEmpty) title(k.tr('FORMAÇÃO')),
          for (final e in c.education)
            k.draft(
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 9),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    k.text(c.educationTitle(e), size: 11, bold: true),
                    pw.Row(children: [
                      pw.Expanded(child: k.text(e.institution, size: 10, italic: true, color: bg)),
                      k.text(c.educationPeriod(e), size: 9, color: PdfCtx.muted, bold: true),
                    ]),
                  ],
                ),
              ),
              e.isConfirmed,
            ),
        ],
      ),
    );
    return doc.save();
  }
}
