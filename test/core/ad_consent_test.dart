import 'package:curriculofacil/core/services/ads/ad_consent.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class _FakeInfo implements ConsentInformation {
  _FakeInfo(this.status, {this.formAvailable = true, this.offline = false});

  ConsentStatus status;
  final bool formAvailable;
  final bool offline;

  @override
  void requestConsentInfoUpdate(ConsentRequestParameters params,
      OnConsentInfoUpdateSuccessListener success, OnConsentInfoUpdateFailureListener failure) {
    offline ? failure(FormError(errorCode: 2, message: 'sem internet')) : success();
  }

  @override
  Future<ConsentStatus> getConsentStatus() async => status;

  @override
  Future<bool> isConsentFormAvailable() async => formAvailable;

  @override
  Future<void> reset() async {}
}

class _FakeForm implements ConsentForm {
  _FakeForm(this.onShow);
  final void Function() onShow;

  @override
  void show(OnConsentFormDismissedListener dismissed) {
    onShow();
    dismissed(null);
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  test('sem exigência, libera o anúncio sem mostrar aviso', () async {
    var loads = 0;
    final consent = UmpAdConsent(
        information: _FakeInfo(ConsentStatus.notRequired), loadForm: (_, __) => loads++);
    expect(await consent.gather(), isTrue);
    expect(loads, 0);
  });

  test('quando exigido, mostra o aviso e libera depois da resposta', () async {
    final info = _FakeInfo(ConsentStatus.required);
    var shown = 0;
    final consent = UmpAdConsent(
      information: info,
      loadForm: (success, _) => success(_FakeForm(() {
        shown++;
        info.status = ConsentStatus.obtained;
      })),
    );
    expect(await consent.gather(), isTrue);
    expect(shown, 1);
  });

  test('exigido e o aviso não carrega: não pede anúncio', () async {
    final consent = UmpAdConsent(
      information: _FakeInfo(ConsentStatus.required),
      loadForm: (_, failure) => failure(FormError(errorCode: 1, message: 'falhou')),
    );
    expect(await consent.gather(), isFalse);
  });

  test('sem internet e situação desconhecida não trava', () async {
    final consent = UmpAdConsent(
        information: _FakeInfo(ConsentStatus.unknown, offline: true), loadForm: (_, __) {});
    expect(await consent.gather(), isTrue);
  });
}
