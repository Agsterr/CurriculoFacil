import 'package:curriculofacil/features/resume/domain/services/ats_analyzer.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../support/sample.dart';

void main() {
  test('currículo completo em estilo ATS tem nota alta e sem pendências graves', () {
    final r = sampleResume(templateId: 'ats');
    final withHeadline = r.copyWith(
      personalData: r.personalData.copyWith(headline: 'Desenvolvedora Mobile'),
    );
    final report = AtsAnalyzer.analyze(withHeadline);
    expect(report.score, greaterThanOrEqualTo(90));
    expect(report.checks.where((c) => c.status == AtsStatus.problem), isEmpty);
  });

  test('currículo vazio tem nota baixa e dicas', () {
    final report = AtsAnalyzer.analyze(sampleResume(full: false));
    expect(report.score, lessThan(50));
    expect(report.pending, isNotEmpty);
  });

  test('estilo com colunas gera aviso de layout', () {
    final report = AtsAnalyzer.analyze(sampleResume(templateId: 'creative'));
    final layout = report.checks.firstWhere((c) => c.title.startsWith('Layout'));
    expect(layout.status, AtsStatus.warning);
  });
}
