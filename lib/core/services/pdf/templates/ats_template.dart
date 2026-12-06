import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../../../models/curriculo_model.dart';
import '../resume_pdf_kit.dart';
import '../template_catalog.dart';
import 'resume_template.dart';

/// Uma coluna, sem tabelas, imagens nem ícones: o texto sai na ordem certa
/// quando um robô de seleção (ATS) ou uma IA lê o PDF.
class AtsTemplate implements ResumeTemplate {
  @override
  TemplateInfo get info => TemplateCatalog.ats;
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

    pw.Widget title(String t) => pw.Container(
          width: double.infinity,
          margin: pw.EdgeInsets.only(top: 14 * k.scale, bottom: 7 * k.scale),
          padding: const pw.EdgeInsets.only(bottom: 3),
          decoration: pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: accent, width: 1)),
          ),
          child: k.text(t, size: 11, bold: true, color: accent, letterSpacing: 0.8),
        );

    final contact = <pw.Widget>[];
    for (final item in k.contacts()) {
      if (contact.isNotEmpty) {
        contact.add(k.text('  |  ', size: 9.5, color: PdfCtx.muted));
      }
      contact.add(
          item.isLink ? k.link(item.value, size: 9.5 * k.scale) : k.text(item.value, size: 9.5));
    }

    final doc = pw.Document(title: '${c.lang.resumeWord} - ${c.name}', author: c.name);
    doc.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          theme: fonts.theme,
          pageFormat: format,
          margin: const pw.EdgeInsets.fromLTRB(44, 40, 44, 40),
        ),
        build: (ctx) => [
          k.text(c.name, size: 24, bold: true, color: PdfCtx.ink),
          if (c.headline.isNotEmpty) ...[
            pw.SizedBox(height: 2),
            k.text(c.headline, size: 13, color: accent, bold: true),
          ],
          pw.SizedBox(height: 6),
          pw.Wrap(runSpacing: 3, children: contact),
          if (c.objective.isNotEmpty) ...[
            title(k.tr('RESUMO PROFISSIONAL')),
            k.text(c.objective, size: 10.5, lineSpacing: 1.4),
          ],
          if (c.experiences.isNotEmpty) title(k.tr('EXPERIÊNCIA PROFISSIONAL')),
          for (final e in c.experiences)
            k.draft(
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 10),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(child: k.text(e.role, size: 11.5, bold: true)),
                        pw.SizedBox(width: 8),
                        k.text(c.experiencePeriod(e), size: 10, color: PdfCtx.muted),
                      ],
                    ),
                    k.text(e.company, size: 10.5, italic: true, color: accent),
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
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(
                            child: k.text(c.educationTitle(e), size: 11.5, bold: true)),
                        pw.SizedBox(width: 8),
                        k.text(c.educationPeriod(e), size: 10, color: PdfCtx.muted),
                      ],
                    ),
                    k.text(e.institution, size: 10.5, italic: true, color: accent),
                  ],
                ),
              ),
              e.isConfirmed,
            ),
          if (c.skills.isNotEmpty) ...[
            title(k.tr('HABILIDADES')),
            k.text(c.skills.map((s) => s.name.trim()).join(', '), size: 10.5, lineSpacing: 1.45),
          ],
          if (c.languages.isNotEmpty) ...[
            title(k.tr('IDIOMAS')),
            k.text(
              c.languages
                  .map((l) => '${l.name.trim()} (${c.levelLabel(l.proficiency)})')
                  .join(', '),
              size: 10.5,
            ),
          ],
        ],
      ),
    );
    return doc.save();
  }
}
