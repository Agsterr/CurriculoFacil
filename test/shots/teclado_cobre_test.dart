import 'dart:ui' show Rect;

import 'package:curriculofacil/features/resume/presentation/pages/guided_flow_page.dart';
import 'package:curriculofacil/services/curriculo_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../support/sample.dart';
import '../support/screenshot.dart';

/// Em celular pequeno, com o teclado aberto, o campo que a pessoa está preenchendo
/// precisa ficar visível acima dos botões fixos de baixo (o anúncio se esconde com o teclado).
void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await loadRealFonts();
  });

  const etapas = [
    GuideStep.summary,
    GuideStep.experienceForm,
    GuideStep.education,
    GuideStep.city,
  ];

  for (final etapa in etapas) {
    testWidgets('teclado aberto não deixa os botões taparem o campo (${etapa.name})', (t) async {
      late Rect campo;
      late Rect rodape;
      await shot(
        t,
        'teclado_${etapa.name}',
        GuidedFlowPage(startAt: etapa),
        overrides: [
          currentCurriculoServiceProvider.overrideWith(() => FakeCurrent(sampleResume(full: false))),
        ],
        size: const Size(360, 640),
        after: (t) async {
          // Como no celular: rola até o campo, toca nele e só então o teclado sobe.
          await t.drag(find.byType(Scrollable).first, const Offset(0, -300));
          await t.pump(const Duration(milliseconds: 300));
          await t.tap(find.byType(EditableText).last);
          await t.pump(const Duration(milliseconds: 300));
          t.view.viewInsets = const FakeViewPadding(bottom: 260 * 2);
          addTearDown(t.view.resetViewInsets);
          await t.pump(const Duration(milliseconds: 30)); // primeiro quadro já com o teclado
          // O teclado sobe aos poucos: quadros curtos, como no aparelho.
          for (var i = 0; i < 12; i++) {
            await t.pump(const Duration(milliseconds: 100));
          }
          campo = t.getRect(find.byType(EditableText).last);
          rodape = t.getRect(find.byType(FilledButton).first);
        },
      );
      final alturaUtil = 640 - 260.0; // com o teclado aberto o anúncio é escondido
      expect(rodape.bottom, lessThanOrEqualTo(alturaUtil + 1),
          reason: 'botões fixos passam do teclado/anúncio');
      // Parte do campo que aparece entre a barra de cima (56) e os botões de baixo.
      final visivel = (campo.bottom < rodape.top ? campo.bottom : rodape.top) -
          (campo.top > 56 ? campo.top : 56);
      final precisa = campo.height < 120 ? campo.height : 120;
      expect(visivel, greaterThanOrEqualTo(precisa - 1),
          reason: 'só ${visivel.round()} px do campo aparecem; botões começam em ${rodape.top}');
    });
  }
}
