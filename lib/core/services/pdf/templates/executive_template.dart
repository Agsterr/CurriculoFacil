import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../../models/curriculo_model.dart';
import '../resume_pdf_kit.dart';
import '../template_catalog.dart';
import 'resume_template.dart';

/// Faixa colorida no topo da primeira página e seções limpas em uma coluna.
class ExecutiveTemplate implements ResumeTemplate {
  @override
  TemplateInfo get info => TemplateCatalog.executive;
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
    final soft = fg == PdfColors.white ? tint(bg, 0.8) : shade(bg, 0.35);
    final light = tint(bg, 0.9);
    const bandH = 132.0;
    const marginX = 40.0;
    const marginTop = 34.0;

    pw.Widget band() => pw.Container(
          width: format.width,
          height: bandH,
          color: bg,
          padding: const pw.EdgeInsets.fromLTRB(marginX, 30, marginX, 18),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Expanded(
                child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    k.text(c.name, size: 26, bold: true, color: fg, lineSpacing: 1.1),
                    if (c.headline.isNotEmpty) ...[
                      pw.SizedBox(height: 3),
                      k.text(c.headline, size: 13, color: soft),
                    ],
                    pw.SizedBox(height: 9),
                    pw.Wrap(spacing: 14, runSpacing: 3, children: [
                      for (final item in k.contacts())
                        item.isLink
                            ? k.link(item.value, size: 9 * k.scale, color: fg)
                            : k.text(item.value, size: 9, color: fg),
                    ]),
                  ],
                ),
              ),
              if (k.photo != null) ...[
                pw.SizedBox(width: 16),
                k.avatar(84, ring: fg),
              ],
            ],
          ),
        );

    pw.Widget title(String t) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 15, bottom: 8),
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            k.text(t, size: 12, bold: true, color: bg, letterSpacing: 1.6),
            pw.SizedBox(height: 4),
            pw.Container(height: 1, color: tint(bg, 0.6)),
          ]),
        );

    pw.Widget dateChip(String t) => pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
          decoration: pw.BoxDecoration(
            color: light,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: k.text(t, size: 8.5, bold: true, color: shade(bg, 0.1)),
        );

    final doc = pw.Document(title: '${c.lang.resumeWord} - ${c.name}', author: c.name);
    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          theme: fonts.theme,
          pageFormat: format,
          margin: const pw.EdgeInsets.fromLTRB(marginX, marginTop, marginX, 34),
          buildBackground: (ctx) => pw.FullPage(
            ignoreMargins: true,
            child: pw.Stack(children: [
              if (ctx.pageNumber == 1)
                pw.Positioned(left: 0, top: 0, child: band())
              else
                pw.Positioned(
                  left: 0,
                  top: 0,
                  child: pw.Container(width: format.width, height: 8, color: bg),
                ),
            ]),
          ),
        ),
        build: (ctx) => [
          // Espaço da faixa (desenhada no fundo) na primeira página.
          pw.SizedBox(height: bandH - marginTop + 6),
          if (c.objective.isNotEmpty) ...[
            title(k.tr('PERFIL PROFISSIONAL')),
            k.text(c.objective, size: 10.5, lineSpacing: 1.45),
          ],
          if (c.experiences.isNotEmpty) title(k.tr('EXPERIÊNCIA PROFISSIONAL')),
          for (final e in c.experiences)
            k.draft(
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 11),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              k.text(e.role, size: 11.5, bold: true),
                              k.text(e.company, size: 10.5, color: bg, bold: true),
                            ],
                          ),
                        ),
                        dateChip(c.experiencePeriod(e)),
                      ],
                    ),
                    pw.SizedBox(height: 3),
                    k.description(e.description, size: 10),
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
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          k.text(c.educationTitle(e), size: 11, bold: true),
                          k.text(e.institution, size: 10.5, color: bg, bold: true),
                        ],
                      ),
                    ),
                    dateChip(c.educationPeriod(e)),
                  ],
                ),
              ),
              e.isConfirmed,
            ),
          if (c.skills.isNotEmpty) ...[
            title(k.tr('HABILIDADES')),
            pw.Wrap(spacing: 5, runSpacing: 5, children: [
              for (final s in c.skills)
                k.draft(
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: pw.BoxDecoration(
                      color: light,
                      borderRadius: pw.BorderRadius.circular(12),
                    ),
                    child: k.text(s.name.trim(), size: 9.5, bold: true, color: shade(bg, 0.15)),
                  ),
                  s.isConfirmed,
                ),
            ]),
          ],
          if (c.languages.isNotEmpty) ...[
            title(k.tr('IDIOMAS')),
            pw.Wrap(spacing: 22, runSpacing: 5, children: [
              for (final l in c.languages)
                pw.Row(mainAxisSize: pw.MainAxisSize.min, children: [
                  k.text(l.name.trim(), size: 10.5, bold: true),
                  k.text('  ${c.levelLabel(l.proficiency)}',
                      size: 10, color: PdfCtx.muted),
                ]),
            ]),
          ],
        ],
      ),
    );
    return doc.save();
  }
}
