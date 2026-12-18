import 'package:curriculofacil/features/resume/presentation/pages/guided_flow_page.dart';
import 'package:curriculofacil/services/curriculo_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/sample.dart';
import '../support/screenshot.dart';

/// A mensagem de campo vazio aparece dentro do campo, e ele recebe o foco
/// (assim o teclado não cobre o aviso).
void main() {
  setUpAll(loadRealFonts);
  testWidgets('erro no cargo fica dentro do campo e com foco', (t) async {
    await shot(
      t,
      'erro_cargo',
      const GuidedFlowPage(startAt: GuideStep.headline),
      overrides: [
        currentCurriculoServiceProvider.overrideWith(() => FakeCurrent(sampleResume(full: false))),
      ],
      size: const Size(360, 740),
      after: (t) async {
        await t.tap(find.byType(FilledButton).first);
        await t.pump(const Duration(milliseconds: 400));
        await t.pump(const Duration(milliseconds: 400));
      },
    );
    final deco = t.widget<InputDecorator>(find.byType(InputDecorator).first).decoration;
    expect(deco.errorText, contains('tipo de trabalho'));
    final field = t.widget<EditableText>(find.byType(EditableText).first);
    expect(field.focusNode.hasFocus, isTrue);
  });
}
