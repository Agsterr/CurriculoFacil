import 'package:curriculofacil/features/resume/domain/services/guided_helpers.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../../support/sample.dart';

void main() {
  test('resumo automático usa cargo, anos de experiência e habilidades', () {
    final r = sampleResume();
    final withHeadline = r.copyWith(
      personalData: r.personalData.copyWith(headline: 'Desenvolvedora Mobile'),
    );
    final text = GuidedHelpers.draftSummary(withHeadline, now: DateTime(2026, 12, 1));
    expect(text, startsWith('Desenvolvedora Mobile com 8 anos de experiência.'));
    expect(text, contains('Habilidades em Flutter, Dart e Java.'));
  });

  test('sem experiência o resumo fala em primeira oportunidade', () {
    final r = sampleResume(full: false);
    final text = GuidedHelpers.draftSummary(r);
    expect(text, contains('primeira oportunidade'));
  });
}
