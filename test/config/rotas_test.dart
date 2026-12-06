import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

/// Toda rota usada em context.push/go precisa existir no roteador (já faltou a /guide).
void main() {
  test('todas as rotas navegadas existem em app_router.dart', () {
    final router = File('lib/config/routes/app_router.dart').readAsStringSync();
    final declared = RegExp(r"path: '([^']+)'").allMatches(router).map((m) => m.group(1)!).toSet();
    final used = <String, String>{};
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      for (final m in RegExp(r"context\.(?:push|go|pushReplacement)\('(/[^'?$]*)").allMatches(f.readAsStringSync())) {
        used[m.group(1)!] = f.path;
      }
    }
    final missing = used.entries.where((e) => !declared.contains(e.key)).map((e) => '${e.key} (${e.value})');
    expect(missing, isEmpty);
  });
}
