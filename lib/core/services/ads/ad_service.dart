import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../monetization_service.dart';

/// Anúncio de tela cheia exibido quando a pessoa baixa/compartilha/imprime o PDF.
abstract class AdService {
  /// Carrega o próximo anúncio em segundo plano (chamar na abertura do app).
  Future<void> preload();

  /// Abre o anúncio na hora, sem perguntar. Completa quando o usuário fecha o
  /// anúncio — ou quando não há anúncio disponível (nunca trava o download).
  Future<void> showBeforeExport();
}

/// Usa o [AdsService] (consentimento UMP, IDs reais via `--dart-define`, anúncios de teste por padrão).
class AdMobAdService implements AdService {
  AdMobAdService({this.waitForLoad = const Duration(seconds: 4)});

  /// Tempo máximo esperando o anúncio carregar quando a pessoa já tocou em baixar.
  final Duration waitForLoad;

  @override
  Future<void> preload() async {
    await AdsService.start();
    await AdsService.loadInterstitial();
  }

  @override
  Future<void> showBeforeExport() => AdsService.showAndWait(waitForLoad: waitForLoad);
}

final adServiceProvider = Provider<AdService>((ref) => AdMobAdService());
