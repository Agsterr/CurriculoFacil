import 'package:curriculofacil/core/l10n/locale_provider.dart';
import 'package:curriculofacil/core/l10n/tr.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Botão de idioma (globo + sigla). Abre uma lista: automático, português, inglês, espanhol.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key, this.color});

  /// Cor do ícone e do texto (use branco sobre fundo escuro).
  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(effectiveLangProvider);
    final lang = context.lang;
    final fg = color ?? Theme.of(context).colorScheme.onSurface;
    return Semantics(
      button: true,
      label: context.tr('Idioma'),
      child: TextButton.icon(
        onPressed: () => LanguageSheet.show(context),
        style: TextButton.styleFrom(
          foregroundColor: fg,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 10),
        ),
        icon: const Icon(Icons.language_rounded, size: 22),
        label: Text(lang.code.toUpperCase(),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
      ),
    );
  }
}

class LanguageSheet extends ConsumerWidget {
  const LanguageSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (_) => const LanguageSheet(),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chosen = ref.watch(langProvider);
    final notifier = ref.read(langProvider.notifier);

    Widget option(String label, AppLang? value, {String? subtitle}) {
      final selected = chosen == value;
      return ListTile(
        minVerticalPadding: 12,
        leading: Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: selected ? Theme.of(context).colorScheme.primary : null),
        title: Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        subtitle: subtitle == null ? null : Text(subtitle),
        onTap: () {
          notifier.set(value);
          Navigator.pop(context);
        },
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(context.tr('Idioma'), style: Theme.of(context).textTheme.titleLarge),
            ),
            option(context.tr('Automático (idioma do celular)'), null),
            for (final l in AppLang.values) option(l.label, l),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
