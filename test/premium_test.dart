import 'package:curriculofacil/core/services/premium/premium_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('começa sem premium e mostra o preço de R\$ 9,90', () {
    final c = PremiumController(false);
    addTearDown(c.dispose);
    expect(c.state.isPremium, isFalse);
    expect(c.state.price, 'R\$ 9,90');
  });

  test('lembra a compra guardada no aparelho', () {
    final c = PremiumController(true);
    addTearDown(c.dispose);
    expect(c.state.isPremium, isTrue);
  });
}
