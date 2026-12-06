import 'package:curriculofacil/core/l10n/tr.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/premium/premium_service.dart';

/// Oferta da compra única "Sem anúncios".
class RemoveAdsSheet extends ConsumerWidget {
  const RemoveAdsSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => const RemoveAdsSheet(),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(premiumProvider);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF1E3FFF), Color(0xFF6D28D9)]),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 42),
            ),
            const SizedBox(height: 16),
            Text(
              s.isPremium ? context.tr('Você está sem anúncios') : context.tr('Currículo sem anúncios'),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 14),
            _Benefit('Baixe e imprima seus currículos direto, sem anúncio'),
            _Benefit('Pague uma vez só. Sem mensalidade'),
            _Benefit('Vale para sempre, mesmo se trocar de celular'),
            const SizedBox(height: 18),
            if (s.isPremium)
              FilledButton(
                onPressed: () => Navigator.pop(context),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(60)),
                child: Text(context.tr('Fechar')),
              )
            else ...[
              FilledButton(
                onPressed: s.busy ? null : () => ref.read(premiumProvider.notifier).buy(),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(64),
                  textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                child: s.busy
                    ? const SizedBox(
                        width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3))
                    : Text(context.tr('Remover anúncios por {price}', {'price': s.price})),
              ),
              TextButton(
                onPressed: s.busy ? null : () => ref.read(premiumProvider.notifier).restore(),
                style: TextButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    textStyle: const TextStyle(fontSize: 16)),
                child: Text(context.tr('Já comprei. Restaurar compra')),
              ),
            ],
            if (s.message != null) ...[
              const SizedBox(height: 6),
              Text(
                context.tr(s.message!),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  final String text;
  _Benefit(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF16A34A), size: 24),
            const SizedBox(width: 10),
            Expanded(child: Text(context.tr(text), style: const TextStyle(fontSize: 17, height: 1.3))),
          ],
        ),
      );
}
