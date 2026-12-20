import 'package:curriculofacil/features/resume/presentation/pages/guided_flow_page.dart';
import 'package:curriculofacil/features/resume/presentation/pages/resume_preview_page.dart';
import 'package:curriculofacil/services/curriculo_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/sample.dart';
import '../support/screenshot.dart';

/// Últimas telas em celular pequeno (360x640) e com fonte grande: botões de baixo não podem tapar o conteúdo.
void main() {
  setUpAll(loadRealFonts);
  final cur = [
    currentCurriculoServiceProvider.overrideWith(() => FakeCurrent(sampleResume())),
  ];
  for (final scale in [1.0, 1.3]) {
    testWidgets('final do passo a passo $scale', (t) async {
      await shot(t, 'peq_done_$scale', const GuidedFlowPage(startAt: GuideStep.done),
          overrides: cur, size: const Size(360, 640), textScale: scale);
    });
    testWidgets('prévia $scale', (t) async {
      await shot(t, 'peq_preview_$scale', const ResumePreviewPage(previewOverride: SizedBox()),
          overrides: cur, size: const Size(360, 640), textScale: scale);
    });
  }
}
