import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../providers/storage_provider.dart';

/// Id do produto "Remover anúncios" (compra única, não consumível).
/// Crie com este mesmo id em Play Console > Monetizar > Produtos no app,
/// e defina lá o preço (R$ 40,00).
const removeAdsProductId = 'remove_ads';

/// Preço mostrado enquanto a loja não respondeu.
const removeAdsFallbackPrice = 'R\$ 40,00';

const _prefsKey = 'premium_no_ads';

class PremiumState {
  /// Já comprou: sem anúncios para sempre.
  final bool isPremium;

  /// Preço vindo da loja (ex.: "R$ 40,00").
  final String price;

  /// Compra em andamento.
  final bool busy;

  /// Mensagem para mostrar à pessoa (erro ou confirmação).
  final String? message;

  const PremiumState({
    this.isPremium = false,
    this.price = removeAdsFallbackPrice,
    this.busy = false,
    this.message,
  });

  PremiumState copyWith({
    bool? isPremium,
    String? price,
    bool? busy,
    String? message,
    bool clearMessage = false,
  }) =>
      PremiumState(
        isPremium: isPremium ?? this.isPremium,
        price: price ?? this.price,
        busy: busy ?? this.busy,
        message: clearMessage ? null : (message ?? this.message),
      );
}

/// Compra única que remove os anúncios (Google Play / App Store).
class PremiumController extends StateNotifier<PremiumState> {
  PremiumController(bool alreadyPremium, {InAppPurchase? store})
      : _store = store,
        super(PremiumState(isPremium: alreadyPremium)) {
    _init();
  }

  final InAppPurchase? _store;
  StreamSubscription<List<PurchaseDetails>>? _sub;
  ProductDetails? _product;

  bool get _supported => _store != null || (!kIsWeb && (Platform.isAndroid || Platform.isIOS));

  InAppPurchase get _iap => _store ?? InAppPurchase.instance;

  Future<void> _init() async {
    if (!_supported) return;
    try {
      if (!await _iap.isAvailable()) return;
      _sub = _iap.purchaseStream.listen(_onPurchases, onError: (_) {});
      final response = await _iap.queryProductDetails({removeAdsProductId});
      if (response.productDetails.isNotEmpty) {
        _product = response.productDetails.first;
        state = state.copyWith(price: _product!.price);
      }
      // Quem reinstalou o app recupera a compra sozinho.
      await _iap.restorePurchases();
    } catch (e) {
      debugPrint('Loja indisponível: $e');
    }
  }

  Future<void> buy() async {
    final product = _product;
    if (product == null) {
      state = state.copyWith(
        message: 'A loja não está disponível agora. Tente de novo em instantes.',
      );
      return;
    }
    state = state.copyWith(busy: true, clearMessage: true);
    try {
      await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
    } catch (e) {
      state = state.copyWith(
        busy: false,
        message: 'Não foi possível iniciar a compra. Tente de novo.',
      );
    }
  }

  Future<void> restore() async {
    state = state.copyWith(busy: true, clearMessage: true);
    try {
      await _iap.restorePurchases();
    } catch (_) {
      state = state.copyWith(busy: false, message: 'Não foi possível restaurar.');
      return;
    }
    // Se nada voltar da loja, libera o botão depois de um tempo.
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted && state.busy) {
        state = state.copyWith(
          busy: false,
          message: 'Nenhuma compra encontrada nesta conta.',
        );
      }
    });
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.productID != removeAdsProductId) continue;
      switch (p.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          state = state.copyWith(
            isPremium: true,
            busy: false,
            message: 'Pronto! Os anúncios foram removidos. Obrigado!',
          );
          _remember();
        case PurchaseStatus.error:
          state = state.copyWith(
            busy: false,
            message: 'A compra não foi concluída.',
          );
        case PurchaseStatus.canceled:
          state = state.copyWith(busy: false);
        case PurchaseStatus.pending:
          state = state.copyWith(busy: true);
      }
      if (p.pendingCompletePurchase) {
        await _iap.completePurchase(p);
      }
    }
  }

  void _remember() => _onGranted?.call();
  VoidCallback? _onGranted;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  // Permite ao provider registrar como guardar a compra.
  void onGranted(VoidCallback callback) => _onGranted = callback;
}

final premiumProvider = StateNotifierProvider<PremiumController, PremiumState>((ref) {
  // Valor guardado no aparelho; a loja confirma depois.
  bool read() {
    try {
      return ref.read(sharedPreferencesProvider).getBool(_prefsKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  final controller = PremiumController(read());
  controller.onGranted(() {
    try {
      ref.read(sharedPreferencesProvider).setBool(_prefsKey, true);
    } catch (_) {}
  });
  return controller;
});
