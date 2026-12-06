import 'package:curriculofacil/core/l10n/tr.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/services/monetization_service.dart';
import '../../core/services/premium/premium_service.dart';

/// Banner adaptativo do AdMob (largura da tela, altura padrão ~50-60 dp). Some sozinho para
/// usuários premium, fora do Android ou se o anúncio falhar. A pessoa pode minimizar: o anúncio é
/// descartado (não fica carregado escondido, o que a política do AdMob proíbe) e uma faixa fina
/// "Mostrar anúncio" o carrega de novo.
class AdBanner extends ConsumerStatefulWidget {
  const AdBanner({super.key});

  @override
  ConsumerState<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends ConsumerState<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _requested = false;
  bool _minimized = false;
  int _width = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested || !AdsConfig.supported) return;
    _requested = true;
    _width = MediaQuery.of(context).size.width.truncate();
    _load(_width);
  }

  Future<void> _load(int width) async {
    final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || size == null) return;
    final ad = BannerAd(
      adUnitId: AdsConfig.bannerId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) setState(() => _ad = null);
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
    if (_minimized) {
      return SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _expand,
            icon: const Icon(Icons.expand_less, size: 18),
            label: Text(context.tr('Mostrar anúncio')),
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              minimumSize: const Size(48, 32),
            ),
          ),
        ),
      );
    }
    if (ad == null || !_loaded) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _minimize,
              icon: const Icon(Icons.expand_more, size: 18),
              label: Text(context.tr('Minimizar anúncio')),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                minimumSize: const Size(48, 28),
              ),
            ),
          ),
          SizedBox(
            width: ad.size.width.toDouble(),
            height: ad.size.height.toDouble(),
            child: AdWidget(ad: ad),
          ),
        ],
      ),
    );
  }

  void _minimize() {
    _ad?.dispose();
    setState(() {
      _ad = null;
      _loaded = false;
      _minimized = true;
    });
  }

  void _expand() {
    setState(() => _minimized = false);
    _load(_width);
  }
}
