import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../../models/curriculo_model.dart';
import '../resume_pdf_kit.dart';
import '../template_catalog.dart';
import 'resume_template.dart';

/// Tradicional: letra com serifa, nome centralizado e seções com filete.
class ClassicTemplate implements ResumeTemplate {
  @override
  TemplateInfo get info => TemplateCatalog.classic;
  @override
  String get id => info.id;
  @override
  String get name => info.name;

  @override
  Future<Uint8List> generate(Resume resume, PdfPageFormat format,
      {bool showDraftIndications = false}) async {
    final fonts = await PdfFonts.serif();
    final k = await PdfCtx.create(resume, format, showDraft: showDraftIndications, fonts: fonts);
    final c = k.c;
    final accent = k.primary;
    final framed = resume.style.frameType != 'none';
    final hPad = framed ? 52.0 : 46.0;

    pw.Widget title(String t) => pw.Container(
          width: double.infinity,
          margin: pw.EdgeInsets.only(top: 15 * k.scale, bottom: 8 * k.scale),
          padding: const pw.EdgeInsets.only(bottom: 3),
          decoration: pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: accent, width: 1.1)),
          ),
          child: k.text(t, size: 12, bold: true, color: accent, letterSpacing: 1.8),
        );

    final contactParts = k.contacts(fullAddress: true);

    final doc = pw.Document(title: '${c.lang.resumeWord} - ${c.name}', author: c.name);
    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          theme: fonts.theme,
          pageFormat: format,
          margin: pw.EdgeInsets.symmetric(horizontal: hPad, vertical: framed ? 48 : 42),
          buildBackground: (ctx) =>
              pw.FullPage(ignoreMargins: true, child: k.frame(format, accent)),
        ),
        build: (ctx) => [
          pw.Center(
            child: pw.Column(children: [
              if (k.photo != null) ...[
                k.avatar(76, ring: accent),
                pw.SizedBox(height: 8),
              ],
              k.text(c.name.toUpperCase(),
                  size: 23, bold: true, letterSpacing: 2.2, align: pw.TextAlign.center),
              if (c.headline.isNotEmpty) ...[
                pw.SizedBox(height: 3),
                k.text(c.headline, size: 13, italic: true, color: accent),
              ],
              pw.SizedBox(height: 7),
              pw.Wrap(
                alignment: pw.WrapAlignment.center,
                spacing: 12,
                runSpacing: 2,
                children: [
                  for (final item in contactParts)
                    item.isLink
                        ? k.link(item.value, size: 10 * k.scale)
                        : k.text(item.value, size: 10),
                ],
              ),
            ]),
          ),
          if (c.objective.isNotEmpty) ...[
            title(k.tr('OBJETIVO PROFISSIONAL')),
            k.text(c.objective, size: 11, lineSpacing: 1.4, align: pw.TextAlign.justify),
          ],
          if (c.experiences.isNotEmpty) title(k.tr('EXPERIÊNCIA PROFISSIONAL')),
          for (final e in c.experiences)
            k.draft(
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 10),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(children: [
                      pw.Expanded(child: k.text(e.company, size: 12, bold: true)),
                      k.text(c.experiencePeriod(e), size: 10.5, color: PdfCtx.muted),
                    ]),
                    k.text(e.role, size: 11, italic: true),
                    pw.SizedBox(height: 3),
                    k.description(e.description, size: 10.5),
                  ],
                ),
              ),
              e.isConfirmed,
            ),
          if (c.education.isNotEmpty) title(k.tr('FORMAÇÃO ACADÊMICA')),
          for (final e in c.education)
            k.draft(
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 8),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(children: [
                      pw.Expanded(
                          child: k.text(c.educationTitle(e), size: 11.5, bold: true)),
                      k.text(c.educationPeriod(e), size: 10.5, color: PdfCtx.muted),
                    ]),
                    k.text(e.institution, size: 11, italic: true),
                  ],
                ),
              ),
              e.isConfirmed,
            ),
          if (c.skills.isNotEmpty) ...[
            title(k.tr('HABILIDADES')),
            k.text(c.skills.map((s) => s.name.trim()).join('  •  '), size: 11, lineSpacing: 1.5),
          ],
          if (c.languages.isNotEmpty) ...[
            title(k.tr('IDIOMAS')),
            k.text(
              c.languages
                  .map((l) =>
                      '${l.name.trim()} — ${c.levelLabel(l.proficiency).toLowerCase()}')
                  .join('  •  '),
              size: 11,
            ),
          ],
        ],
      ),
    );
    return doc.save();
  }
}
