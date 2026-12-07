import 'package:curriculofacil/core/l10n/tr.dart';

import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../../../../shared/widgets/gradient_app_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../../core/services/ads/ad_service.dart';
import '../../../../core/services/ads/export_gate.dart';
import '../../../../core/services/pdf/pdf_generator_service.dart';
import '../../../../core/services/premium/premium_service.dart';
import '../widgets/remove_ads_sheet.dart';
import '../../../../core/services/pdf/template_catalog.dart';
import '../../../../services/curriculo_service.dart';
import '../../../../shared/widgets/ad_banner.dart';
import '../../../../shared/widgets/app_ui.dart';
import '../../domain/services/ats_analyzer.dart';
import '../widgets/ats_widgets.dart';
import '../widgets/resume_customization_sheet.dart';
import '../widgets/template_thumbnail.dart';

final draftModeProvider = StateProvider<bool>((ref) => false);

class ResumePreviewPage extends ConsumerStatefulWidget {
  /// Só para testes: no lugar do PdfPreview (que precisa do plugin nativo).
  @visibleForTesting
  final Widget? previewOverride;

  const ResumePreviewPage({super.key, this.previewOverride});

  @override
  ConsumerState<ResumePreviewPage> createState() => _ResumePreviewPageState();
}

class _ResumePreviewPageState extends ConsumerState<ResumePreviewPage> {
  final _pdf = PdfGeneratorService();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // Deixa o anúncio carregado antes de a pessoa tocar em "Baixar".
    if (!ref.read(premiumProvider).isPremium) {
      ref.read(adServiceProvider).preload();
    }
  }

  Future<void> _export(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await runWithAd(
        ref.read(adServiceProvider),
        action,
        premium: ref.read(premiumProvider).isPremium,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Não foi possível gerar o PDF. Tente de novo.'))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final resume = ref.watch(currentCurriculoServiceProvider);
    final draft = ref.watch(draftModeProvider);
    final premium = ref.watch(premiumProvider);
    final theme = Theme.of(context);

    if (resume == null) {
      return Scaffold(
        appBar: GradientAppBar(title: Text(context.tr('Pré-visualização'))),
        body: EmptyState(
          icon: Icons.visibility_off_outlined,
          title: context.tr('Nada para visualizar'),
          message: context.tr('Nenhum currículo selecionado para visualização.'),
        ),
      );
    }

    final report = AtsAnalyzer.analyze(resume, lang: context.lang);
    final notifier = ref.read(currentCurriculoServiceProvider.notifier);
    final fileName =
        'curriculo-${resume.personalData.fullName.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-')}.pdf';

    Future<List<int>> bytes() => _pdf.generate(resume, showDraftIndications: draft);

    return Scaffold(
      appBar: GradientAppBar(
        title: Text(context.tr('Seu currículo')),
        actions: [
          IconButton(
            tooltip: context.tr('Personalizar'),
            icon: const Icon(Icons.tune),
            onPressed: () => _showCustomizationSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          TemplatePicker(
            selectedId: resume.style.templateId,
            color: Color(resume.style.primaryColor),
            thumbWidth: 50,
            onSelected: (t) => notifier.updateStyle(
              resume.style.copyWith(
                templateId: t.id,
                // Estilo novo sugere a própria cor se ainda estava na do anterior.
                primaryColor:
                    resume.style.primaryColor ==
                        TemplateCatalog.byId(resume.style.templateId).suggestedColor
                    ? t.suggestedColor
                    : resume.style.primaryColor,
              ),
            ),
          ),
          Expanded(
            child:
                widget.previewOverride ??
                PdfPreview(
                  build: (format) =>
                      _pdf.generate(resume, format: format, showDraftIndications: draft),
                  useActions: false,
                  canChangeOrientation: false,
                  canChangePageFormat: false,
                  canDebug: false,
                  scrollViewDecoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHigh,
                  ),
                  loadingWidget: const Center(child: CircularProgressIndicator()),
                  pdfFileName: fileName,
                ),
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AdBanner(large: true),
          BottomActionBar(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    _AtsChip(report: report, onTap: () => AtsSheet.show(context, report)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _export(() async {
                                await Printing.sharePdf(
                                  bytes: Uint8List.fromList(await bytes()),
                                  filename: fileName,
                                );
                              }),
                        icon: _busy
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2.5),
                              )
                            : const Icon(Icons.download_rounded),
                        label: Text(_busy ? context.tr('Preparando...') : context.tr('Baixar PDF')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filledTonal(
                      tooltip: context.tr('Imprimir'),
                      onPressed: _busy
                          ? null
                          : () => _export(() async {
                              await Printing.layoutPdf(
                                name: fileName,
                                onLayout: (format) => _pdf.generate(
                                  resume,
                                  format: format,
                                  showDraftIndications: draft,
                                ),
                              );
                            }),
                      icon: const Icon(Icons.print_outlined),
                      style: IconButton.styleFrom(minimumSize: const Size(52, 52)),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                if (premium.isPremium)
                  Text(
                    context.tr('Sem anúncios. Obrigado por apoiar o app!'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  TextButton(
                    onPressed: () => RemoveAdsSheet.show(context),
                    style: TextButton.styleFrom(
                      minimumSize: const Size.fromHeight(40),
                      textStyle: const TextStyle(fontSize: 14),
                    ),
                    child: Text(
                      context.tr(
                        'Um anúncio abre antes do download. Remover por {price} (uma vez só)',
                        {'price': premium.price},
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCustomizationSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const ResumeCustomizationSheet(),
    );
  }
}

class _AtsChip extends StatelessWidget {
  final AtsReport report;
  final VoidCallback onTap;
  const _AtsChip({required this.report, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = atsColor(report.score);
    return Semantics(
      button: true,
      label: context.tr('Nota ATS {n}. Ver dicas', {'n': report.score}),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScoreRing(score: report.score, size: 34),
              const SizedBox(width: 6),
              Text(
                context.tr('ATS'),
                style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
