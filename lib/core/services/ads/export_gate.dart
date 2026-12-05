import 'package:flutter/foundation.dart';
import 'ad_service.dart';

/// Regra de negócio do app: o currículo se cria de graça, mas para baixar,
/// compartilhar ou imprimir o PDF o anúncio abre antes (sem pergunta).
Future<void> runWithAd(
  AdService ads,
  Future<void> Function() export, {
  bool premium = false,
}) async {
  // Quem comprou "Remover anúncios" baixa direto.
  if (!premium) {
    await _showAd(ads);
  }
  await export();
}

Future<void> _showAd(AdService ads) async {
  try {
    await ads.showBeforeExport();
  } catch (e) {
    // Falha de anúncio nunca pode impedir a pessoa de ter o currículo.
    debugPrint('Anúncio falhou: $e');
  }
}
