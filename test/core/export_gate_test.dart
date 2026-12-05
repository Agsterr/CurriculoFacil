import 'package:curriculofacil/core/services/ads/ad_service.dart';
import 'package:curriculofacil/core/services/ads/export_gate.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAds implements AdService {
  _FakeAds({this.fail = false});
  final bool fail;
  final log = <String>[];

  @override
  Future<void> preload() async => log.add('preload');

  @override
  Future<void> showBeforeExport() async {
    log.add('anuncio');
    if (fail) throw Exception('sem anúncio');
  }
}

void main() {
  test('o anúncio abre antes de exportar, sem perguntar', () async {
    final ads = _FakeAds();
    await runWithAd(ads, () async => ads.log.add('exportou'));
    expect(ads.log, ['anuncio', 'exportou']);
  });

  test('falha no anúncio nunca impede o download', () async {
    final ads = _FakeAds(fail: true);
    await runWithAd(ads, () async => ads.log.add('exportou'));
    expect(ads.log, ['anuncio', 'exportou']);
  });

  test('quem comprou "sem anúncios" baixa direto', () async {
    final ads = _FakeAds();
    await runWithAd(ads, () async => ads.log.add('exportou'), premium: true);
    expect(ads.log, ['exportou']);
  });
}
