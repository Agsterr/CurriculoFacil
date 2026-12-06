import 'dart:convert';
import 'package:curriculofacil/core/services/pdf/pdf_generator_service.dart';
import 'package:curriculofacil/core/services/pdf/resume_pdf_kit.dart';
import 'package:curriculofacil/core/services/pdf/template_catalog.dart';
import 'package:curriculofacil/models/curriculo_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import '../support/sample.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final t in TemplateCatalog.all) {
    test('estilo ${t.id} gera um PDF válido (completo e vazio)', () async {
      final service = PdfGeneratorService();
      for (final full in [true, false]) {
        final bytes = await service.generate(sampleResume(templateId: t.id, full: full));
        expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
        expect(bytes.length, greaterThan(2000));
      }
    });
  }

  test('o gerador cobre todos os estilos do catálogo', () {
    final ids = PdfGeneratorService().getAvailableTemplates().map((t) => t.id);
    expect(ids, TemplateCatalog.all.map((t) => t.id));
  });

  test('objetivo vem do campo preenchido (dados pessoais ou antigo)', () {
    final r = sampleResume();
    expect(ResumeContent(r).objective, startsWith('Desenvolvedora'));
    final old = r.copyWith(
      personalData: r.personalData.copyWith(professionalObjective: ''),
      professionalObjective: 'Objetivo antigo',
    );
    expect(ResumeContent(old).objective, 'Objetivo antigo');
  });

  test('cargo cai na experiência mais recente quando não informado', () {
    expect(ResumeContent(sampleResume()).headline, 'Desenvolvedora Mobile Sênior');
  });

  test('níveis de idioma e períodos em português', () {
    expect(ResumeContent(sampleResume()).levelLabel(LanguageProficiency.native), 'Nativo');
    expect(ResumeContent(sampleResume()).period(DateTime(2020, 3), null, true), '03/2020 - Atual');
    expect(
      ResumeContent.lines('- um\n• dois\n\n tres'),
      ['um', 'dois', 'tres'],
    );
  });

  test('rótulos do PDF mudam com o idioma do currículo', () {
    final en = ResumeContent(sampleResume(language: 'en'));
    final es = ResumeContent(sampleResume(language: 'es'));
    expect(en.levelLabel(LanguageProficiency.native), 'Native');
    expect(es.levelLabel(LanguageProficiency.intermediate), 'Intermedio');
    expect(en.period(DateTime(2020, 3), null, true), '03/2020 - Present');
    expect(es.period(DateTime(2020, 3), null, true), '03/2020 - Actual');
  });

  for (final lang in ['en', 'es']) {
    test('PDF em $lang é gerado para todos os estilos', () async {
      for (final t in TemplateCatalog.all) {
        final bytes = await PdfGeneratorService()
            .generate(sampleResume(templateId: t.id, language: lang), format: PdfPageFormat.a4);
        expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      }
    });
  }
}
