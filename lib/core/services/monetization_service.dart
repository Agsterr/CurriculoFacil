import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// IDs dos blocos de anúncio. Sem `--dart-define`, usa os anúncios de teste do Google
/// (o pipeline de publicação repassa os IDs reais quando os secrets existem).
class AdsConfig {
  AdsConfig._();

  static const bannerId = String.fromEnvironment(
    'ADMOB_BANNER',
    defaultValue: 'ca-app-pub-3940256099942544/6300978111',
  );
  static const interstitialId = String.fromEnvironment(
    'ADMOB_INTERSTITIAL',
    defaultValue: 'ca-app-pub-3940256099942544/1033173712',
  );

  /// Anúncios e compras só existem no Android (desktop/web/testes ficam sem).
  static bool get supported => !kIsWeb && Platform.isAndroid;
}

/// Consentimento (UMP), inicialização do SDK e anúncio intersticial.
class AdsService {
  AdsService._();

  static Future<void>? _starting;
  static bool _canRequest = false;
  static InterstitialAd? _interstitial;
  static Completer<void>? _loading;

  /// Últimos acontecimentos dos anúncios (consentimento, carregou, falhou e o código do
  /// erro). Aparecem ao segurar o nome do app na tela inicial, para descobrir no próprio
  /// celular por que um anúncio não aparece.
  static final diagnostics = <String>[];

  static void log(String msg) {
    final t = DateTime.now();
    final hh = '${t.hour}'.padLeft(2, '0'), mm = '${t.minute}'.padLeft(2, '0');
    final ss = '${t.second}'.padLeft(2, '0');
    diagnostics.add('$hh:$mm:$ss $msg');
    if (diagnostics.length > 30) diagnostics.removeAt(0);
    debugPrint('Anúncios: $msg');
  }

  /// Verdadeiro depois de [start] quando o consentimento permite pedir anúncios.
  static bool get canRequestAds => _canRequest;

  /// Chamado uma vez na abertura do app. Nunca lança: anúncio não pode derrubar o app.
  /// Chamadas seguintes devolvem o mesmo Future (dá para esperar o SDK ficar pronto).
  /// Se não liberou (sem rede, erro do formulário), a próxima chamada tenta de novo.
  static Future<void> start() => _starting ??= _start().whenComplete(() {
        if (!_canRequest) _starting = null;
      });

  static Future<void> _start() async {
    if (!AdsConfig.supported) return;
    var consentFailed = false;
    try {
      final done = Completer<void>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
          } catch (e) {
            debugPrint('Consentimento: $e');
          }
          if (!done.isCompleted) done.complete();
        },
        (error) {
          log('consentimento falhou: ${error.errorCode} ${error.message}');
          consentFailed = true;
          if (!done.isCompleted) done.complete();
        },
      );
      await done.future.timeout(const Duration(seconds: 20), onTimeout: () => consentFailed = true);
      _canRequest = await ConsentInformation.instance.canRequestAds();
      if (!_canRequest && consentFailed) {
        // A consulta de consentimento falhou (configuração do AdMob, rede): o status fica
        // "desconhecido" e o SDK diria "não" para sempre, sumindo com todos os anúncios.
        // Só barra quando a pessoa precisa responder ao formulário (EEE/Reino Unido) e
        // não respondeu; nos demais casos o próprio Google aplica as regras de cada região.
        final status = await ConsentInformation.instance.getConsentStatus();
        _canRequest = status != ConsentStatus.required;
        debugPrint('Consentimento falhou; status=$status, pedir anúncios=$_canRequest');
      }
      log('consentimento: ${await ConsentInformation.instance.getConsentStatus()}, pode pedir=$_canRequest');
      if (_canRequest) {
        await MobileAds.instance.initialize();
        unawaited(loadInterstitial());
      }
    } catch (e) {
      log('falha ao iniciar: $e');
    }
  }

  /// Carrega o próximo intersticial (sem efeito se já houver um pronto ou carregando).
  static Future<void> loadInterstitial() async {
    if (!AdsConfig.supported || !_canRequest || _interstitial != null) return;
    final running = _loading;
    if (running != null) return running.future;
    final done = _loading = Completer<void>();
    try {
      final loaded = Completer<InterstitialAd?>();
      await InterstitialAd.load(
        adUnitId: AdsConfig.interstitialId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: loaded.complete,
          onAdFailedToLoad: (error) {
            log('intersticial falhou: código ${error.code} ${error.message}');
            loaded.complete(null);
          },
        ),
      );
      _interstitial = await loaded.future;
    } catch (e) {
      debugPrint('Intersticial: $e');
    } finally {
      _loading = null;
      done.complete();
    }
  }

  /// Abre o intersticial e só completa quando a pessoa o fecha. Se não houver anúncio
  /// (consentimento negado, sem rede, demora para carregar), completa na hora: nunca trava.
  static Future<void> showAndWait({Duration waitForLoad = const Duration(seconds: 4)}) async {
    if (!AdsConfig.supported) return;
    await start();
    if (_interstitial == null) {
      await loadInterstitial().timeout(waitForLoad, onTimeout: () {});
    }
    final ad = _interstitial;
    _interstitial = null;
    if (ad == null) {
      unawaited(loadInterstitial());
      return;
    }
    final closed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (!closed.isCompleted) closed.complete();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        if (!closed.isCompleted) closed.complete();
      },
    );
    await ad.show();
    await closed.future;
    unawaited(loadInterstitial());
  }
}
