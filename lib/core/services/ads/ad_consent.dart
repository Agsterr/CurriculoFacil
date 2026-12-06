import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Consentimento de anúncios (UMP, o formulário do Google), pedido antes do primeiro anúncio.
/// O texto do aviso é criado no AdMob em "Privacidade e mensagens".
abstract class AdConsent {
  /// Mostra o aviso se for exigido. Devolve `false` quando ainda não se pode pedir anúncio.
  Future<bool> gather();
}

typedef ConsentFormLoader = void Function(
  OnConsentFormLoadSuccessListener onSuccess,
  OnConsentFormLoadFailureListener onFailure,
);

class UmpAdConsent implements AdConsent {
  UmpAdConsent({ConsentInformation? information, ConsentFormLoader? loadForm})
      : _information = information,
        _loadForm = loadForm ?? ConsentForm.loadConsentForm;

  final ConsentInformation? _information;
  final ConsentFormLoader _loadForm;

  ConsentInformation get _info => _information ?? ConsentInformation.instance;

  @override
  Future<bool> gather() async {
    try {
      await _update();
      if (await _info.getConsentStatus() == ConsentStatus.required &&
          await _info.isConsentFormAvailable()) {
        await _showForm();
      }
      // A escolha da pessoa (aceitar ou recusar) é lida pelo próprio SDK de anúncios.
      // Só não pedimos anúncio enquanto o aviso exigido não foi respondido.
      return await _info.getConsentStatus() != ConsentStatus.required;
    } catch (e) {
      debugPrint('Erro no consentimento de anúncios: $e');
      return false;
    }
  }

  /// Atualiza a situação. Falha (sem internet, aviso não criado no AdMob) mantém a anterior.
  Future<void> _update() {
    final done = Completer<void>();
    _info.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      done.complete,
      (error) {
        debugPrint('Consentimento não atualizado: ${error.errorCode} ${error.message}');
        done.complete();
      },
    );
    return done.future;
  }

  Future<void> _showForm() {
    final done = Completer<void>();
    _loadForm(
      (form) => form.show((error) {
        form.dispose();
        done.complete();
      }),
      (error) {
        debugPrint('Aviso de consentimento não carregou: ${error.errorCode} ${error.message}');
        done.complete();
      },
    );
    return done.future;
  }
}
