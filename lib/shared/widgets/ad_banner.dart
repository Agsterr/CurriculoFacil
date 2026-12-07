import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/services/monetization_service.dart';
import '../../core/services/premium/premium_service.dart';

/// Banner pequeno (320x50) do AdMob, fixo no pé da tela. Some sozinho para usuários
/// premium, fora do Android ou se o anúncio falhar. Enquanto carrega, reserva a altura
/// para a tela não pular.
class AdBanner extends ConsumerStatefulWidget {
  const AdBanner({super.key});

  @override
  ConsumerState<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends ConsumerState<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _requested = false;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested || !AdsConfig.supported) return;
    _requested = true;
    _load();
  }

  Future<void> _load() async {
    final ad = BannerAd(
      adUnitId: AdsConfig.bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) {
            setState(() {
              _ad = null;
              _failed = true;
            });
          }
        },
      ),
    );
    setState(() => _ad = ad);
    await ad.load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final premium = ref.watch(premiumProvider).isPremium;
    final ad = _ad;
    if (premium || !AdsConfig.supported) return const SizedBox.shrink();
    if (ad == null) {
      // Ainda não pediu ou falhou: sem anúncio, sem espaço.
      return _requested && !_failed ? const SizedBox(height: 50) : const SizedBox.shrink();
    }
    return SafeArea(
      top: false,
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
