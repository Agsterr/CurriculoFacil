import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:curriculofacil/core/l10n/tr.dart';
import 'package:curriculofacil/core/theme/app_theme.dart';
import 'package:curriculofacil/features/resume/presentation/pages/guided_flow_page.dart';
import 'package:curriculofacil/features/resume/presentation/pages/home_page.dart';
import 'package:curriculofacil/services/curriculo_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/capture.dart';
import '../support/sample.dart';
import '../support/screenshot.dart';

/// Gera as imagens da Play Store e o ícone:
///   PLAY_DIR=docs/play-store SHOTS_DIR=/tmp/curriculo_shots flutter test test/shots/play_store_test.dart
/// (os PDFs de exemplo vêm de pdfs_test.dart + pdftoppm; veja docs/play-store/README.md)
final _basePlayDir = Platform.environment['PLAY_DIR'] ?? '$shotsDir/play-store';

/// Idioma das imagens (PLAY_LANG=pt|en|es). pt grava em PLAY_DIR; en e es, em PLAY_DIR/en e PLAY_DIR/es.
final _lang = AppLang.fromCode(Platform.environment['PLAY_LANG']);
final playDir = _lang == AppLang.pt ? _basePlayDir : '$_basePlayDir/${_lang.code}';

/// Sufixo dos PNGs dos PDFs de exemplo (pdfs_test.dart grava pdf_<modelo>_<idioma>.pdf).
final _sfx = _lang == AppLang.pt ? '' : '_${_lang.code}';

/// Texto das imagens no idioma escolhido.
String _t(String pt, String en, String es) => switch (_lang) {
      AppLang.pt => pt,
      AppLang.en => en,
      AppLang.es => es,
    };

const _blue = Color(0xFF1E3FFF);
const _violet = Color(0xFF6D28D9);
const _grad = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [_blue, _violet],
);

/// Símbolo: folha de currículo com canto dobrado e selo de "ok".
class _Symbol extends StatelessWidget {
  final double size;
  const _Symbol(this.size);

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _SymbolPainter());
}

class _SymbolPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final u = s.width / 100;
    final paper = Path()
      ..moveTo(24 * u, 10 * u)
      ..lineTo(64 * u, 10 * u)
      ..lineTo(80 * u, 26 * u)
      ..lineTo(80 * u, 88 * u)
      ..lineTo(24 * u, 88 * u)
      ..close();
    canvas.drawShadow(paper, const Color(0x66000000), 3 * u, true);
    canvas.drawPath(paper, Paint()..color = Colors.white);
    final fold = Path()
      ..moveTo(64 * u, 10 * u)
      ..lineTo(64 * u, 26 * u)
      ..lineTo(80 * u, 26 * u)
      ..close();
    canvas.drawPath(fold, Paint()..color = const Color(0xFFC7D2FE));
    // foto e linhas
    canvas.drawCircle(Offset(40 * u, 36 * u), 7 * u, Paint()..color = _blue);
    final line = Paint()..color = const Color(0xFFCBD5E1);
    void bar(double x, double y, double w, [Paint? p]) => canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x * u, y * u, w * u, 4 * u), Radius.circular(2 * u)),
        p ?? line);
    bar(52, 32, 18, Paint()..color = const Color(0xFF334155));
    bar(52, 40, 12);
    bar(32, 52, 38);
    bar(32, 61, 38);
    bar(32, 70, 28);
    bar(32, 79, 34);
    // selo verde com check
    canvas.drawCircle(Offset(74 * u, 78 * u), 17 * u, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(74 * u, 78 * u), 14 * u, Paint()..color = const Color(0xFF16A34A));
    final check = Path()
      ..moveTo(66.5 * u, 78.5 * u)
      ..lineTo(72 * u, 84 * u)
      ..lineTo(82 * u, 72 * u);
    canvas.drawPath(
      check,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2 * u
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

/// Tela do app dentro de um celular (moldura escura), recortada na base.
Widget _phone({required Widget screen, required double width, double h = 740}) {
  const w = 360.0;
  final scale = width / w;
  return Container(
    width: width + 14,
    height: h * scale + 14,
    padding: const EdgeInsets.all(7),
    decoration: BoxDecoration(
      color: const Color(0xFF0B1020),
      borderRadius: BorderRadius.circular(34),
      boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 30, offset: Offset(0, 14))],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: FittedBox(
        fit: BoxFit.fill,
        child: SizedBox(
          width: w,
          height: h,
          child: MediaQuery(
            data: MediaQueryData(size: Size(w, h), devicePixelRatio: 3),
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: _lang.locale,
              supportedLocales: [for (final l in AppLang.values) l.locale],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              theme: AppTheme.lightTheme,
              home: screen,
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _storeShot({
  required String title,
  required String subtitle,
  required Widget screen,
  double screenH = 740,
}) {
  return Container(
    decoration: const BoxDecoration(gradient: _grad),
    child: Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned(
          left: 24,
          right: 24,
          top: 34,
          child: Column(
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontFamily: 'Roboto',
                    color: Colors.white,
                    fontSize: 31,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                    decoration: TextDecoration.none),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontFamily: 'Roboto',
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.none),
              ),
            ],
          ),
        ),
        Positioned(
          top: 150,
          left: 0,
          right: 0,
          child: Center(child: _phone(screen: screen, width: 300, h: screenH)),
        ),
      ],
    ),
  );
}

void main() {
  setUpAll(loadRealFonts);
  final cur = [
    currentCurriculoServiceProvider
        .overrideWith(() => FakeCurrent(sampleResume(templateId: 'executive', primaryColor: 0xFF0F3D63, language: _lang.code))),
  ];
  const phoneSize = Size(360, 640);

  // ---- ícone ----------------------------------------------------------
  if (_lang == AppLang.pt) testWidgets('icone', (t) async {
    // Loja (512×512, quadrado; a Play arredonda sozinha).
    await capture(t, '$playDir/icone-512.png',
        Container(decoration: const BoxDecoration(gradient: _grad), child: const Center(child: _Symbol(380))),
        logical: const Size(512, 512), pixelRatio: 1);
    // Mestre 1024 (legado: cantos arredondados e transparentes).
    await capture(
        t,
        '$shotsDir/icon_legacy_1024.png',
        Container(
          decoration: BoxDecoration(gradient: _grad, borderRadius: BorderRadius.circular(224)),
          child: const Center(child: _Symbol(760)),
        ),
        logical: const Size(1024, 1024),
        pixelRatio: 1);
    await capture(t, '$shotsDir/icon_full_1024.png',
        Container(decoration: const BoxDecoration(gradient: _grad), child: const Center(child: _Symbol(760))),
        logical: const Size(1024, 1024), pixelRatio: 1);
    // Adaptativo: só o símbolo, dentro da zona segura (~61% do quadro).
    await capture(t, '$shotsDir/icon_fg_1024.png', const Center(child: _Symbol(560)),
        logical: const Size(1024, 1024), pixelRatio: 1);
  });

  // ---- gráfico de recursos (1024×500) --------------------------------
  testWidgets('grafico de recursos', (t) async {
    final a = await loadImage(t, '$shotsDir/p_ats$_sfx-1.png');
    final b = await loadImage(t, '$shotsDir/p_executive$_sfx-1.png');
    final c = await loadImage(t, '$shotsDir/p_creative$_sfx-1.png');
    Widget page(ui.Image img, double angle, double dx, double dy) => Positioned(
          right: dx,
          top: dy,
          child: Transform.rotate(
            angle: angle,
            child: Container(
              width: 190,
              height: 269,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 10))],
              ),
              clipBehavior: Clip.antiAlias,
              child: RawImage(image: img, fit: BoxFit.cover, alignment: Alignment.topCenter),
            ),
          ),
        );
    await capture(
      t,
      '$playDir/grafico-recursos-1024x500.png',
      Container(
        decoration: const BoxDecoration(gradient: _grad),
        child: Stack(clipBehavior: Clip.hardEdge, children: [
          page(c, 0.20, 24, 70),
          page(b, 0.06, 150, 120),
          page(a, -0.10, 275, 180),
          Positioned(
            left: 56,
            top: 82,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                        gradient: _grad,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white, width: 2)),
                    child: const Center(child: _Symbol(48)),
                  ),
                  const SizedBox(width: 14),
                  const Text('Currículo Fácil',
                      style: TextStyle(
                          fontFamily: 'Roboto',
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          decoration: TextDecoration.none)),
                ]),
                const SizedBox(height: 22),
                Text(_t('Seu currículo pronto\nem poucos minutos', 'Your resume ready\nin minutes', 'Tu currículum listo\nen pocos minutos'),
                    style: TextStyle(
                        fontFamily: 'Roboto',
                        color: Colors.white,
                        fontSize: 40,
                        height: 1.1,
                        fontWeight: FontWeight.w900,
                        decoration: TextDecoration.none)),
                const SizedBox(height: 16),
                Text(_t('Passo a passo, 6 modelos e PDF\npronto para as vagas', 'Step by step, 6 styles and a PDF\nready for job applications', 'Paso a paso, 6 modelos y PDF\nlisto para las vacantes'),
                    style: TextStyle(
                        fontFamily: 'Roboto',
                        color: Colors.white.withValues(alpha: 0.92),
                        fontSize: 21,
                        height: 1.25,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.none)),
              ],
            ),
          ),
        ]),
      ),
      logical: const Size(1024, 500),
      pixelRatio: 1,
    );
  });

  // ---- capturas de tela (1080×1920) ---------------------------------
  final shots = <(String, String, String, Widget)>[
    (
      '1-passo-a-passo',
      _t('Monte seu currículo\npasso a passo', 'Build your resume\nstep by step', 'Crea tu currículum\npaso a paso'),
      _t('Uma pergunta de cada vez', 'One question at a time', 'Una pregunta a la vez'),
      const GuidedFlowPage(startAt: GuideStep.name)
    ),
    (
      '2-facil-de-usar',
      _t('Toque, responda\ne pronto', 'Tap, answer\nand done', 'Toca, responde\ny listo'),
      _t('Botões grandes, letras fáceis', 'Big buttons, easy-to-read text', 'Botones grandes, letras fáciles'),
      const GuidedFlowPage(startAt: GuideStep.hasExperience)
    ),
    (
      '3-escolha-modelo',
      _t('6 modelos para\nescolher', '6 styles to\nchoose from', '6 modelos para\nelegir'),
      _t('Do mais sério ao mais criativo', 'From classic to creative', 'Del más serio al más creativo'),
      const GuidedFlowPage(startAt: GuideStep.style)
    ),
    (
      '4-ats',
      _t('Passe pelos robôs\nde seleção (ATS)', 'Pass the hiring\nrobots (ATS)', 'Supera los robots\nde selección (ATS)'),
      _t('Nota e dicas para seu currículo', 'A score and tips for your resume', 'Nota y consejos para tu currículum'),
      const HomePage()
    ),
    (
      '5-pronto',
      _t('Currículo pronto!\nBaixe em PDF', 'Resume ready!\nDownload the PDF', '¡Currículum listo!\nDescarga el PDF'),
      _t('Salve, envie ou imprima', 'Save, send or print', 'Guarda, envía o imprime'),
      const GuidedFlowPage(startAt: GuideStep.done)
    ),
  ];
  for (final s in shots) {
    testWidgets('captura ${s.$1}', (t) async {
      await capture(t, '$playDir/telefone-${s.$1}.png',
          _storeShot(title: s.$2, subtitle: s.$3, screen: s.$4, screenH: s.$1 == '5-pronto' ? 575 : 740),
          logical: phoneSize, pixelRatio: 3, overrides: cur);
    });
  }

  testWidgets('captura 6-modelos (currículos)', (t) async {
    final imgs = [
      await loadImage(t, '$shotsDir/p_modern$_sfx-1.png'),
      await loadImage(t, '$shotsDir/p_executive$_sfx-1.png'),
      await loadImage(t, '$shotsDir/p_creative$_sfx-1.png'),
    ];
    Widget card(ui.Image i, double angle, double l, double top) => Positioned(
          left: l,
          top: top,
          child: Transform.rotate(
            angle: angle,
            child: Container(
              width: 178,
              height: 252,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 24, offset: Offset(0, 10))],
              ),
              clipBehavior: Clip.antiAlias,
              child: RawImage(image: i, fit: BoxFit.cover, alignment: Alignment.topCenter),
            ),
          ),
        );
    await capture(
      t,
      '$playDir/telefone-6-modelos.png',
      Container(
        decoration: const BoxDecoration(gradient: _grad),
        child: Stack(clipBehavior: Clip.hardEdge, children: [
          Positioned(
            left: 24,
            right: 24,
            top: 34,
            child: Column(children: [
              Text(_t('Currículos bonitos\ne profissionais', 'Beautiful, professional\nresumes', 'Currículums bonitos\ny profesionales'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: 'Roboto',
                      color: Colors.white,
                      fontSize: 31,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                      decoration: TextDecoration.none)),
              SizedBox(height: 8),
              Text(_t('ATS, Moderno, Executivo, Criativo e mais', 'ATS, Modern, Executive, Creative and more', 'ATS, Moderno, Ejecutivo, Creativo y más'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: 'Roboto',
                      color: Color(0xE6FFFFFF),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      decoration: TextDecoration.none)),
            ]),
          ),
          card(imgs[0], -0.12 * math.pi / 2, 14, 200),
          card(imgs[2], 0.10 * math.pi / 2, 168, 250),
          card(imgs[1], -0.02, 80, 370),
        ]),
      ),
      logical: phoneSize,
      pixelRatio: 3,
    );
  });
}
