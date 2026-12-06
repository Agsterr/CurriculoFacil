import 'package:curriculofacil/core/l10n/tr.dart';
import 'package:flutter/material.dart';
import '../../domain/services/ats_analyzer.dart';

Color atsColor(int score) => score >= 85
    ? const Color(0xFF16A34A)
    : score >= 65
        ? const Color(0xFF65A30D)
        : score >= 40
            ? const Color(0xFFF59E0B)
            : const Color(0xFFDC2626);

/// Anel com a nota (0–100).
class ScoreRing extends StatelessWidget {
  final int score;
  final double size;
  const ScoreRing({super.key, required this.score, this.size = 64});

  @override
  Widget build(BuildContext context) {
    final color = atsColor(score);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: score / 100,
              strokeWidth: size * 0.12,
              strokeCap: StrokeCap.round,
              color: color,
              backgroundColor: color.withValues(alpha: 0.18),
            ),
          ),
          Text(
            '$score',
            style: TextStyle(
              fontSize: size * 0.34,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Cartão resumo da análise ATS (abre a lista completa ao tocar).
class AtsScoreCard extends StatelessWidget {
  final AtsReport report;
  final VoidCallback onTap;
  const AtsScoreCard({super.key, required this.report, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pending = report.pending.length;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ScoreRing(score: report.score),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('Nota ATS: {label}', {'label': report.label}), style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      pending == 0
                          ? context.tr('Seu currículo está pronto para os robôs de seleção.')
                          : pending == 1
                              ? context.tr('1 dica para melhorar. Toque para ver.')
                              : context.tr('{n} dicas para melhorar. Toque para ver.', {'n': pending}),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

/// Folha com a nota e todas as verificações.
class AtsSheet extends StatelessWidget {
  final AtsReport report;
  const AtsSheet({super.key, required this.report});

  static Future<void> show(BuildContext context, AtsReport report) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        expand: false,
        builder: (context, controller) => AtsSheet(report: report)._scrollable(controller),
      ),
    );
  }

  Widget _scrollable(ScrollController controller) =>
      _AtsBody(report: report, controller: controller);

  @override
  Widget build(BuildContext context) => _AtsBody(report: report);
}

class _AtsBody extends StatelessWidget {
  final AtsReport report;
  final ScrollController? controller;
  const _AtsBody({required this.report, this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ordered = [
      ...report.checks.where((c) => c.status != AtsStatus.ok),
      ...report.checks.where((c) => c.status == AtsStatus.ok),
    ];
    return ListView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        Row(
          children: [
            ScoreRing(score: report.score, size: 76),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('Análise ATS'), style: theme.textTheme.titleLarge),
                  Text(report.label,
                      style: theme.textTheme.titleMedium?.copyWith(color: atsColor(report.score))),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          context.tr('ATS são os sistemas e IAs que as empresas usam para ler e ranquear '
              'currículos antes de uma pessoa ver. Estas dicas ajudam o seu a passar.'),
          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        for (final c in ordered)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  switch (c.status) {
                    AtsStatus.ok => Icons.check_circle,
                    AtsStatus.warning => Icons.error_outline,
                    AtsStatus.problem => Icons.cancel,
                  },
                  size: 22,
                  color: switch (c.status) {
                    AtsStatus.ok => const Color(0xFF16A34A),
                    AtsStatus.warning => const Color(0xFFF59E0B),
                    AtsStatus.problem => const Color(0xFFDC2626),
                  },
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.title, style: theme.textTheme.titleSmall),
                      Text(c.tip,
                          style:
                              theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
