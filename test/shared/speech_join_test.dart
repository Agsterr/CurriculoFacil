import 'package:curriculofacil/shared/widgets/speech_text_field.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('junta o que foi falado ao texto com um espaço', () {
    expect(joinSpoken('Atendente', 'de loja'), 'Atendente de loja');
    expect(joinSpoken('', '  Maria Silva '), 'Maria Silva');
    expect(joinSpoken('Texto', '   '), 'Texto');
  });

  test('campo de números fica só com os dígitos falados', () {
    expect(joinSpoken('', '11 98765 4321', digitsOnly: true), '11987654321');
    expect(joinSpoken('119', 'sem números', digitsOnly: true), '119');
  });
}
