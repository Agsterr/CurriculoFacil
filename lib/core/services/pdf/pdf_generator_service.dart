import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import '../../../models/curriculo_model.dart';
import 'template_catalog.dart';
import 'templates/ats_template.dart';
import 'templates/classic_template.dart';
import 'templates/creative_template.dart';
import 'templates/executive_template.dart';
import 'templates/minimalist_template.dart';
import 'templates/modern_template.dart';
import 'templates/resume_template.dart';

class PdfGeneratorService {
  final Map<String, ResumeTemplate> _templates = {
    for (final t in <ResumeTemplate>[
      AtsTemplate(),
      ModernTemplate(),
      ExecutiveTemplate(),
      CreativeTemplate(),
      ClassicTemplate(),
      MinimalistTemplate(),
    ])
      t.id: t,
  };

  List<ResumeTemplate> getAvailableTemplates() => _templates.values.toList();

  Future<Uint8List> generate(
    Resume resume, {
    PdfPageFormat format = PdfPageFormat.a4,
    bool showDraftIndications = false,
  }) {
    final template = _templates[resume.style.templateId] ?? _templates[TemplateCatalog.ats.id]!;
    return template.generate(resume, format, showDraftIndications: showDraftIndications);
  }
}
