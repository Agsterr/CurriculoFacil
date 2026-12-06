import 'package:curriculofacil/core/providers/storage_provider.dart';
import 'package:curriculofacil/core/services/monetization_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  return ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
}

void main() {
  test('começa sem premium', () async {
    final c = await _container({});
    addTearDown(c.dispose);
    expect(c.read(premiumProvider), isFalse);
  });

  test('lembra o premium guardado no aparelho', () async {
    final c = await _container({'premium_remove_ads': true});
    addTearDown(c.dispose);
    expect(c.read(premiumProvider), isTrue);
  });

  test('conceder premium atualiza o estado e grava', () async {
    final c = await _container({});
    addTearDown(c.dispose);
    await c.read(premiumProvider.notifier).grantForTest();
    expect(c.read(premiumProvider), isTrue);
    expect(c.read(sharedPreferencesProvider).getBool('premium_remove_ads'), isTrue);
  });

  test('fora do Android a compra informa que não está disponível', () async {
    final c = await _container({});
    addTearDown(c.dispose);
    final msg = await c.read(premiumProvider.notifier).buy();
    expect(msg, isNotNull);
  });
}
