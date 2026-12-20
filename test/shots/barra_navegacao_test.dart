import 'package:curriculofacil/features/resume/presentation/pages/education_form_page.dart';
import 'package:curriculofacil/features/resume/presentation/pages/guided_flow_page.dart';
import 'package:curriculofacil/services/curriculo_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/sample.dart';
import '../support/screenshot.dart';

/// Celulares com a barra de navegação de 3 botões: o botão do rodapé não pode ficar
/// por baixo dela (aconteceu quando o anúncio não carregava).
void main() {
  setUpAll(loadRealFonts);
  const size = Size(360, 740);
  const navBar = 48.0;
  final cur = [
    currentCurriculoServiceProvider.overrideWith(() => FakeCurrent(sampleResume(full: false))),
  ];

  Future<void> check(WidgetTester t, String name, Widget page) async {
    t.view.padding = const FakeViewPadding(bottom: navBar * 2);
    t.view.viewPadding = const FakeViewPadding(bottom: navBar * 2);
    addTearDown(t.view.resetPadding);
    addTearDown(t.view.resetViewPadding);
    await shot(t, name, page, overrides: cur, size: size, brightness: Brightness.dark);
    final button = find.byWidgetPredicate((w) => w is FilledButton).last;
    expect(t.getRect(button).bottom, lessThanOrEqualTo(size.height - navBar));
  }

  for (final step in [GuideStep.headline, GuideStep.contact, GuideStep.experienceForm]) {
    testWidgets('passo ${step.name} acima da barra', (t) async {
      await check(t, 'nav_${step.name}', GuidedFlowPage(startAt: step));
    });
  }
  testWidgets('formulário de formação acima da barra', (t) async {
    await check(t, 'nav_formacao', const EducationFormPage());
  });
}
