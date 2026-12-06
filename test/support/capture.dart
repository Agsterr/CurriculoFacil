import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Renderiza [child] em [logical] × [pixelRatio] pixels e salva em [path].
/// Sem MaterialApp por fora: o fundo fica transparente se o widget não pintar.
Future<void> capture(
  WidgetTester tester,
  String path,
  Widget child, {
  required Size logical,
  required double pixelRatio,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = logical * pixelRatio;
  tester.view.devicePixelRatio = pixelRatio;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final key = GlobalKey();
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(size: logical, devicePixelRatio: pixelRatio),
          child: RepaintBoundary(
            key: key,
            child: SizedBox(width: logical.width, height: logical.height, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File(path);
    await file.create(recursive: true);
    await file.writeAsBytes(data!.buffer.asUint8List());
  });
}

/// Carrega e decodifica uma imagem do disco (use com `RawImage`).
Future<ui.Image> loadImage(WidgetTester tester, String path) async {
  final image = await tester.runAsync(() async {
    final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
    return (await codec.getNextFrame()).image;
  });
  return image!;
}
