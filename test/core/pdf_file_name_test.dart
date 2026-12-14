import 'package:curriculofacil/core/utils/pdf_file_name.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tira acentos e separa por hífen', () {
    expect(pdfFileName('  João da Conceição '), 'curriculo-joao-da-conceicao.pdf');
    expect(pdfFileName('MARÍA Núñez'), 'curriculo-maria-nunez.pdf');
  });

  test('sem nome aproveitável vira curriculo.pdf', () {
    expect(pdfFileName(''), 'curriculo.pdf');
    expect(pdfFileName(' - '), 'curriculo.pdf');
  });
}
