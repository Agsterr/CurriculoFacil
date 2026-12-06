import 'package:flutter/widgets.dart';
import 'translations_en.dart';
import 'translations_es.dart';

/// Idiomas do app. O texto-fonte do código está em português (pt-BR);
/// inglês e espanhol vêm dos mapas em `translations_en.dart` / `translations_es.dart`.
enum AppLang {
  pt('pt', 'Português', 'Currículo'),
  en('en', 'English', 'Resume'),
  es('es', 'Español', 'Currículum');

  const AppLang(this.code, this.label, this.resumeWord);
  final String code;
  final String label;
  final String resumeWord;

  Locale get locale => switch (this) {
        AppLang.pt => const Locale('pt', 'BR'),
        AppLang.en => const Locale('en'),
        AppLang.es => const Locale('es'),
      };

  String get speechId => switch (this) {
        AppLang.pt => 'pt_BR',
        AppLang.en => 'en_US',
        AppLang.es => 'es_ES',
      };

  static AppLang fromCode(String? code) =>
      AppLang.values.firstWhere((l) => l.code == code, orElse: () => AppLang.pt);

  /// Idioma do aparelho, se for um dos suportados.
  static AppLang fromLocale(Locale locale) => fromCode(locale.languageCode);
}

/// Traduz [pt] (texto em português) para [lang]. `{nome}` é trocado por [args].
/// Se não houver tradução, devolve o próprio português (nunca quebra a tela).
String trLang(AppLang lang, String pt, [Map<String, Object?>? args]) {
  var text = switch (lang) {
    AppLang.pt => pt,
    AppLang.en => translationsEn[pt] ?? pt,
    AppLang.es => translationsEs[pt] ?? pt,
  };
  if (args != null) {
    args.forEach((k, v) => text = text.replaceAll('{$k}', '$v'));
  }
  return text;
}

extension TrContext on BuildContext {
  /// Idioma atual do app (acompanha mudanças de idioma).
  AppLang get lang => AppLang.fromLocale(Localizations.localeOf(this));

  String tr(String pt, [Map<String, Object?>? args]) => trLang(lang, pt, args);
}
