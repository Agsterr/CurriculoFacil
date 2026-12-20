import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/services/monetization_service.dart';
import '../../core/services/premium/premium_service.dart';

/// Banner do AdMob fixo no pé da tela (pequeno 320x50 ou grande adaptativo). Some sozinho para usuários
/// premium ou fora do Android. Enquanto carrega, reserva a altura para a tela não pular;
/// se falhar, some e tenta de novo (a tela inicial fica montada o tempo todo, então sem
/// nova tentativa ela passaria a sessão inteira sem anúncio).
class AdBanner extends ConsumerStatefulWidget {
  /// [large]: banner adaptativo grande (rende mais); para telas de leitura/lista.
  /// Sem ele, banner pequeno 320x50 (formulários e passo a passo).
  const AdBanner({super.key, this.large = false, this.safeBottom = true});

  final bool large;

  /// Afasta da barra de navegação do Android. Desligue quando houver outro rodapé
  /// (botão) embaixo do anúncio, que já cuida disso.
  final bool safeBottom;

  @override
  ConsumerState<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends ConsumerState<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _requested = false;
  bool _failed = false;
  int _attempts = 0;
  int _width = 0;
  Timer? _retry;

  static const _retryDelays = [5, 15, 30, 60];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested || !AdsConfig.supported) return;
    _requested = true;
    _width = MediaQuery.of(context).size.width.truncate();
    _load();
  }

  Future<void> _load() async {
    // A tela inicial é montada antes de o consentimento e o SDK ficarem prontos.
    await AdsService.start();
    if (!mounted) return;
    if (!AdsService.canRequestAds) {
      AdsService.log('banner não pedido: consentimento não permite');
      setState(() => _failed = true);
      _scheduleRetry();
      return;
    }
    AdSize? size = AdSize.banner;
    if (widget.large) {
      size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(_width);
    }
    if (!mounted || size == null) return;
    final ad = BannerAd(
      adUnitId: AdsConfig.bannerId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          AdsService.log('banner carregou (${size?.width}x${size?.height})');
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          AdsService.log('banner falhou: código ${error.code} ${error.message}');
          ad.dispose();
          if (!mounted) return;
          setState(() {
            _ad = null;
            _failed = true;
          });
          _scheduleRetry();
        },
      ),
    );
    setState(() {
      _failed = false;
      _ad = ad;
    });
    await ad.load();
  }

  void _scheduleRetry() {
    if (_attempts >= _retryDelays.length) return;
    _retry?.cancel();
    _retry = Timer(Duration(seconds: _retryDelays[_attempts++]), _load);
  }

  @override
  void dispose() {
    _retry?.cancel();
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final premium = ref.watch(premiumProvider).isPremium;
    final ad = _ad;
    // Sempre dentro de SafeArea: no `bottomNavigationBar` do Scaffold é este widget que
    // afasta a tela da barra de navegação do Android. Sem anúncio, sem ela, os botões do
    // rodapé ficavam por baixo da barra.
    if (premium || !AdsConfig.supported) {
      return SafeArea(top: false, bottom: widget.safeBottom, child: SizedBox.shrink());
    }
    if (ad == null) {
      // Ainda não pediu ou falhou: sem anúncio, sem espaço.
      return SafeArea(
        top: false,
        bottom: widget.safeBottom,
        child: _requested && !_failed
            ? SizedBox(height: widget.large ? 100 : 50)
            : const SizedBox.shrink(),
      );
    }
    return SafeArea(
      top: false,
      bottom: widget.safeBottom,
      child: Center(
        heightFactor: 1,
        child: SizedBox(
          width: ad.size.width.toDouble(),
          height: ad.size.height.toDouble(),
          // Carregando: espaço reservado e sem desenhar o anúncio.
          child: _loaded ? AdWidget(ad: ad) : null,
        ),
      ),
    );
  }
}
