import 'dart:ui' as ui;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/storage_provider.dart';
import 'tr.dart';

const _prefsKey = 'app_lang';

/// Idioma escolhido pela pessoa. `null` = seguir o idioma do celular.
class LangController extends StateNotifier<AppLang?> {
  LangController(this._save, AppLang? initial) : super(initial);
  final void Function(AppLang?) _save;

  void set(AppLang? lang) {
    state = lang;
    _save(lang);
  }
}

final langProvider = StateNotifierProvider<LangController, AppLang?>((ref) {
  AppLang? initial;
  try {
    final code = ref.read(sharedPreferencesProvider).getString(_prefsKey);
    if (code != null) initial = AppLang.fromCode(code);
  } catch (_) {}
  return LangController((lang) {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      lang == null ? prefs.remove(_prefsKey) : prefs.setString(_prefsKey, lang.code);
    } catch (_) {}
  }, initial);
});

/// Idioma efetivo: o escolhido ou, se nenhum, o do celular (pt se não suportado).
final effectiveLangProvider = Provider<AppLang>((ref) {
  return ref.watch(langProvider) ?? AppLang.fromLocale(ui.PlatformDispatcher.instance.locale);
});
