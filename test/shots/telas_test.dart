import 'dart:io';
import 'package:curriculofacil/features/resume/presentation/pages/home_page.dart';
import 'package:curriculofacil/features/resume/presentation/pages/resume_list_page.dart';
import 'package:curriculofacil/features/resume/presentation/pages/resume_preview_page.dart';
import 'package:curriculofacil/features/resume/presentation/widgets/ats_widgets.dart';
import 'package:curriculofacil/features/resume/presentation/pages/guided_flow_page.dart';
import 'package:curriculofacil/features/resume/presentation/widgets/resume_customization_sheet.dart';
import 'package:curriculofacil/features/resume/domain/services/ats_analyzer.dart';
import 'package:curriculofacil/services/curriculo_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/sample.dart';
import '../support/screenshot.dart';

/// Capturas das telas: SHOTS_DIR=<pasta> flutter test test/shots
void main() {
  setUpAll(loadRealFonts);
  final cur = [
    currentCurriculoServiceProvider
        .overrideWith(() => FakeCurrent(sampleResume(templateId: 'executive'))),
  ];

  testWidgets('lista', (t) async {
    await shot(t, 'lista', const ResumeListPage(), overrides: [
      curriculoListServiceProvider.overrideWith(() => FakeList([
            sampleResume(templateId: 'executive', primaryColor: 0xFF0F3D63),
            sampleResume(templateId: 'creative', primaryColor: 0xFF7C3AED, full: false),
          ])),
    ]);
  });
  testWidgets('lista vazia', (t) async {
    await shot(t, 'lista_vazia', const ResumeListPage(),
        overrides: [curriculoListServiceProvider.overrideWith(() => FakeList([]))]);
  });
  testWidgets('lista escura fonte grande', (t) async {
    await shot(t, 'lista_vazia_escuro', const ResumeListPage(),
        brightness: Brightness.dark,
        textScale: 1.4,
        size: const Size(360, 740),
        overrides: [curriculoListServiceProvider.overrideWith(() => FakeList([]))]);
  });
  for (final step in GuideStep.values) {
    testWidgets('guia ${step.name}', (t) async {
      await shot(t, 'guia_${step.name}', GuidedFlowPage(startAt: step),
          overrides: cur, size: const Size(360, 740));
    });
  }
  testWidgets('editor', (t) async {
    await shot(t, 'editor', const HomePage(), overrides: cur);
  });
  testWidgets('ats sheet', (t) async {
    final bad = sampleResume(templateId: 'modern', full: false);
    await shot(t, 'ats', Scaffold(body: AtsSheet(report: AtsAnalyzer.analyze(bad))));
  });
  testWidgets('personalizar', (t) async {
    await shot(t, 'personalizar', const Scaffold(body: ResumeCustomizationSheet()), overrides: cur);
  });
  testWidgets('preview', (t) async {
    // Usa a imagem real do PDF (gerada por pdfs_test + pdftoppm), se existir.
    final img = File('$shotsDir/p_executive-1.png');
    await shot(
      t,
      'preview',
      ResumePreviewPage(
        previewOverride: img.existsSync()
            ? Container(
                color: const Color(0xFFE5E7EB),
                padding: const EdgeInsets.all(12),
                child: Image.file(img, fit: BoxFit.contain),
              )
            : const SizedBox(),
      ),
      overrides: cur,
    );
  });
}
