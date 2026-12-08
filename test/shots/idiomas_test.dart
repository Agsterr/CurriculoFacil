import 'package:curriculofacil/core/l10n/tr.dart';
import 'package:curriculofacil/features/resume/domain/services/ats_analyzer.dart';
import 'package:curriculofacil/features/resume/presentation/pages/guided_flow_page.dart';
import 'package:curriculofacil/features/resume/presentation/pages/home_page.dart';
import 'package:curriculofacil/features/resume/presentation/pages/resume_list_page.dart';
import 'package:curriculofacil/features/resume/presentation/widgets/ats_widgets.dart';
import 'package:curriculofacil/features/resume/presentation/widgets/resume_customization_sheet.dart';
import 'package:curriculofacil/services/curriculo_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/sample.dart';
import '../support/screenshot.dart';

/// Capturas das telas em inglês e espanhol (360 dp, fonte grande):
/// SHOTS_DIR=<pasta> flutter test test/shots/idiomas_test.dart
void main() {
  setUpAll(loadRealFonts);
  for (final lang in [AppLang.en, AppLang.es]) {
    final cur = [
      currentCurriculoServiceProvider.overrideWith(
          () => FakeCurrent(sampleResume(templateId: 'executive', language: lang.code))),
    ];
    const size = Size(360, 740);

    testWidgets('lista ${lang.code}', (t) async {
      await shot(t, 'lista_${lang.code}', const ResumeListPage(),
          lang: lang,
          size: size,
          textScale: 1.3,
          overrides: [curriculoListServiceProvider.overrideWith(() => FakeList([]))]);
    });
    for (final step in [
      GuideStep.welcome,
      GuideStep.goal,
      GuideStep.headline,
      GuideStep.hasExperience,
      GuideStep.experienceForm,
      GuideStep.education,
      GuideStep.skills,
      GuideStep.languageForm,
      GuideStep.style,
      GuideStep.done,
    ]) {
      testWidgets('guia ${step.name} ${lang.code}', (t) async {
        await shot(t, 'guia_${step.name}_${lang.code}', GuidedFlowPage(startAt: step),
            lang: lang, overrides: cur, size: size);
      });
    }
    testWidgets('editor ${lang.code}', (t) async {
      await shot(t, 'editor_${lang.code}', const HomePage(),
          lang: lang, overrides: cur, size: size);
    });
    testWidgets('personalizar ${lang.code}', (t) async {
      await shot(t, 'personalizar_${lang.code}', const Scaffold(body: ResumeCustomizationSheet()),
          lang: lang, overrides: cur, size: size);
    });
    testWidgets('ats ${lang.code}', (t) async {
      final bad = sampleResume(templateId: 'modern', full: false);
      await shot(t, 'ats_${lang.code}',
          Scaffold(body: AtsSheet(report: AtsAnalyzer.analyze(bad, lang: lang))),
          lang: lang, size: size);
    });
  }
}
