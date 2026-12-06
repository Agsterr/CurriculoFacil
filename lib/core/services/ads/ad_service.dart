import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'ad_consent.dart';

/// Anúncio de tela cheia exibido quando a pessoa baixa/compartilha/imprime o PDF.
abstract class AdService {
  /// Carrega o próximo anúncio em segundo plano (chamar na abertura do app).
  Future<void> preload();

  /// Abre o anúncio na hora, sem perguntar. Completa quando o usuário fecha o
  /// anúncio — ou quando não há anúncio disponível (nunca trava o download).
  Future<void> showBeforeExport();
}

/// Ids de teste oficiais do Google (sempre válidos, não rendem dinheiro).
const _testInterstitialAndroid = 'ca-app-pub-3940256099942544/1033173712';
const _testInterstitialIos = 'ca-app-pub-3940256099942544/4411468910';

class AdMobAdService implements AdService {
  AdMobAdService({this.waitForLoad = const Duration(seconds: 4), AdConsent? consent})
      : _consent = consent ?? UmpAdConsent();

  final AdConsent _consent;

  /// Tempo máximo esperando o anúncio carregar quando a pessoa já tocou em baixar.
  final Duration waitForLoad;

  InterstitialAd? _ad;
  Completer<void>? _loading;
  bool _initialized = false;

  bool get _supported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Id real vem do `.env` (ADMOB_INTERSTITIAL_ID). Em debug, ou enquanto o id
  /// for o de exemplo (zeros), usa o id de teste do Google.
  String get unitId {
    final test = Platform.isIOS ? _testInterstitialIos : _testInterstitialAndroid;
    if (kDebugMode) return test;
    final configured = dotenv.maybeGet('ADMOB_INTERSTITIAL_ID')?.trim() ?? '';
    if (configured.isEmpty || configured.contains('0000000000000000')) return test;
    return configured;
  }

  Future<void> _init() async {
    if (_initialized) return;
    await MobileAds.instance.initialize();
    _initialized = true;
  }

  @override
  Future<void> preload() async {
    if (!_supported || _ad != null) return;
    final running = _loading;
    if (running != null) return running.future;
    final done = _loading = Completer<void>();
    try {
      // Antes do primeiro anúncio: aviso de consentimento, quando exigido.
      if (!await _consent.gather()) return;
      await _init();
      final loaded = Completer<InterstitialAd?>();
      await InterstitialAd.load(
        adUnitId: unitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: loaded.complete,
          onAdFailedToLoad: (e) {
            debugPrint('Anúncio não carregou: ${e.code} ${e.message}');
            loaded.complete(null);
          },
        ),
      );
      _ad = await loaded.future;
    } catch (e) {
      debugPrint('Erro ao carregar anúncio: $e');
    } finally {
      _loading = null;
      done.complete();
    }
  }

  @override
  Future<void> showBeforeExport() async {
    if (!_supported) return;
    if (_ad == null) {
      // Ainda carregando (ou falhou antes): tenta uma vez, com limite de tempo.
      await preload().timeout(waitForLoad, onTimeout: () {});
    }
    final ad = _ad;
    _ad = null;
    if (ad == null) {
      unawaited(preload());
      return;
    }
    final closed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        closed.complete();
      },
      onAdFailedToShowFullScreenContent: (a, e) {
        a.dispose();
        closed.complete();
      },
    );
    await ad.show();
    await closed.future;
    unawaited(preload()); // já deixa o próximo pronto
  }
}

final adServiceProvider = Provider<AdService>((ref) => AdMobAdService());
