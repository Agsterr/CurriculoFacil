import 'dart:io';
import 'package:curriculofacil/core/l10n/tr.dart';
import 'package:curriculofacil/core/l10n/translations_en.dart';
import 'package:curriculofacil/core/l10n/translations_es.dart';
import 'package:flutter_test/flutter_test.dart';

Set<String> _placeholders(String s) =>
    RegExp(r'\{(\w+)\}').allMatches(s).map((m) => m.group(1)!).toSet();

void main() {
  test('português devolve o próprio texto e troca {argumentos}', () {
    expect(trLang(AppLang.pt, 'Olá, {name}!', {'name': 'Ana'}), 'Olá, Ana!');
  });

  test('inglês e espanhol traduzem e trocam {argumentos}', () {
    expect(trLang(AppLang.en, 'Olá, {name}!', {'name': 'Ana'}), 'Hi, Ana!');
    expect(trLang(AppLang.es, 'Olá, {name}!', {'name': 'Ana'}), '¡Hola, Ana!');
  });

  test('sem tradução cai no português (nunca quebra a tela)', () {
    expect(trLang(AppLang.en, 'texto que não existe'), 'texto que não existe');
  });

  test('os dois idiomas têm as mesmas chaves e os mesmos {argumentos}', () {
    expect(translationsEn.keys.toSet(), translationsEs.keys.toSet());
    for (final k in translationsEn.keys) {
      expect(_placeholders(translationsEn[k]!), _placeholders(k), reason: 'EN: $k');
      expect(_placeholders(translationsEs[k]!), _placeholders(k), reason: 'ES: $k');
    }
  });

  test('toda chave usada em context.tr(...) / trLang tem tradução', () {
    final re = RegExp(r"""(?:context\.tr|\btr)\(\s*((?:'(?:[^'\\\n]|\\.)*'\s*)+)""");
    final lit = RegExp(r"'((?:[^'\\\n]|\\.)*)'");
    final faltando = <String>{};
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart') || f.path.contains('l10n/translations_')) continue;
      for (final m in re.allMatches(f.readAsStringSync())) {
        final key = lit
            .allMatches(m.group(1)!)
            .map((x) =>
                x.group(1)!.replaceAll(r"\'", "'").replaceAll(r'\n', '\n').replaceAll(r'\$', r'$'))
            .join();
        if (!translationsEn.containsKey(key)) faltando.add('${f.path}: $key');
      }
    }
    expect(faltando, isEmpty);
  });
}
