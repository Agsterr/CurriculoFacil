import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../providers/storage_provider.dart';

/// ID do produto único criado no Play Console ("Remover anúncios").
const removeAdsProductId = 'remove_ads';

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

  static bool _started = false;
  static InterstitialAd? _interstitial;

  /// Chamado uma vez na abertura do app. Nunca lança: anúncio não pode derrubar o app.
  static Future<void> start() async {
    if (!AdsConfig.supported || _started) return;
    _started = true;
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
          debugPrint('Consentimento: ${error.message}');
          if (!done.isCompleted) done.complete();
        },
      );
      await done.future.timeout(const Duration(seconds: 20), onTimeout: () {});
      if (await ConsentInformation.instance.canRequestAds()) {
        await MobileAds.instance.initialize();
        loadInterstitial();
      }
    } catch (e) {
      debugPrint('Falha ao iniciar anúncios: $e');
    }
  }

  static void loadInterstitial() {
    if (!AdsConfig.supported || _interstitial != null) return;
    InterstitialAd.load(
      adUnitId: AdsConfig.interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (error) => debugPrint('Intersticial: ${error.message}'),
      ),
    );
  }

  /// Mostra o intersticial se houver um carregado e o usuário não for premium.
  static void showInterstitial({required bool premium}) {
    if (premium) return;
    final ad = _interstitial;
    if (ad == null) {
      loadInterstitial();
      return;
    }
    _interstitial = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        loadInterstitial();
      },
    );
    ad.show();
  }
}

/// Estado "premium" (anúncios removidos): guardado no aparelho e restaurado pela Play.
final premiumProvider =
    NotifierProvider<PremiumController, bool>(PremiumController.new);

class PremiumController extends Notifier<bool> {
  static const _prefKey = 'premium_remove_ads';
  StreamSubscription<List<PurchaseDetails>>? _sub;

  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    if (AdsConfig.supported) {
      _sub = InAppPurchase.instance.purchaseStream.listen(
        _onPurchases,
        onError: (Object e) => debugPrint('Compras: $e'),
      );
      ref.onDispose(() => _sub?.cancel());
    }
    return prefs.getBool(_prefKey) ?? false;
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.productID != removeAdsProductId) continue;
      if (p.status == PurchaseStatus.purchased ||
          p.status == PurchaseStatus.restored) {
        await _grant();
      }
      if (p.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(p);
      }
    }
  }

  Future<void> _grant() async {
    await ref.read(sharedPreferencesProvider).setBool(_prefKey, true);
    state = true;
  }

  /// Inicia a compra. Retorna uma mensagem de erro, ou null se o fluxo da Play abriu.
  Future<String?> buy() async {
    if (!AdsConfig.supported) return 'A compra está disponível apenas no Android.';
    final iap = InAppPurchase.instance;
    if (!await iap.isAvailable()) return 'Google Play indisponível no momento.';
    final result = await iap.queryProductDetails({removeAdsProductId});
    if (result.productDetails.isEmpty) {
      return 'Produto não encontrado na loja. Tente novamente mais tarde.';
    }
    final started = await iap.buyNonConsumable(
      purchaseParam:
          PurchaseParam(productDetails: result.productDetails.first),
    );
    return started ? null : 'Não foi possível iniciar a compra.';
  }

  /// Reaplica uma compra feita antes (reinstalação, outro aparelho).
  Future<void> restore() async {
    if (!AdsConfig.supported) return;
    await InAppPurchase.instance.restorePurchases();
  }

  /// Só para testes: simula a concessão do premium.
  @visibleForTesting
  Future<void> grantForTest() => _grant();
}
