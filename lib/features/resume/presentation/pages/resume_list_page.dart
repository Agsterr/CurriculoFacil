import '../../../../shared/widgets/language_button.dart';
import 'package:curriculofacil/core/l10n/tr.dart';
import 'package:flutter/material.dart';
import '../../../../core/services/monetization_service.dart';
import 'package:flutter/services.dart';
import '../../../../shared/widgets/ad_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../models/curriculo_model.dart';
import '../../../../services/curriculo_service.dart';
import '../../../../core/services/pdf/template_catalog.dart';
import '../../../../shared/widgets/app_ui.dart';
import '../widgets/template_thumbnail.dart';

class ResumeListPage extends ConsumerWidget {
  const ResumeListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumeListAsync = ref.watch(curriculoListServiceProvider);
    final theme = Theme.of(context);

    return Scaffold(
      bottomNavigationBar: const AdBanner(),
      body: resumeListAsync.when(
        data: (resumes) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _Hero(
                  hasResumes: resumes.isNotEmpty,
                  onCreate: () => _createNewResume(context, ref),
                ),
              ),
              if (resumes.isEmpty)
                SliverToBoxAdapter(
                    child: _StylesShowcase(onTap: () => _createNewResume(context, ref)))
              else ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      resumes.length == 1 ? context.tr('Seu currículo') : context.tr('Seus {n} currículos', {'n': resumes.length}),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 104),
                  sliver: SliverList.separated(
                    itemCount: resumes.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final resume = resumes[index];
                      return Dismissible(
                        key: Key(resume.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.error,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(Icons.delete_outline, color: theme.colorScheme.onError),
                        ),
                        confirmDismiss: (_) => _confirmDelete(context),
                        onDismissed: (_) {
                          ref.read(curriculoListServiceProvider.notifier).deleteResume(resume.id);
                        },
                        child: _ResumeCard(
                          resume: resume,
                          onOpen: () => _openResume(context, ref, resume),
                          onDelete: () async {
                            if (await _confirmDelete(context)) {
                              await ref
                                  .read(curriculoListServiceProvider.notifier)
                                  .deleteResume(resume.id);
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => EmptyState(
          icon: Icons.error_outline,
          title: context.tr('Não foi possível carregar'),
          message: '$err',
        ),
      ),
      floatingActionButton: resumeListAsync.valueOrNull?.isNotEmpty == true
          ? FloatingActionButton.extended(
              onPressed: () => _createNewResume(context, ref),
              icon: const Icon(Icons.add),
              label: Text(context.tr('Novo currículo')),
            )
          : null,
    );
  }

  void _openResume(BuildContext context, WidgetRef ref, Resume resume) {
    ref.read(currentCurriculoServiceProvider.notifier).setResume(resume);
    context.push('/edit');
  }

  Future<bool> _confirmDelete(BuildContext context) {
    return confirmDestructive(
      context,
      title: context.tr('Excluir currículo?'),
      message: context.tr('O currículo e todos os seus dados serão removidos.'),
    );
  }

  /// Cria o currículo e já abre o passo a passo (o modelo se escolhe no fim).
  Future<void> _createNewResume(BuildContext context, WidgetRef ref) async {
    await ref
        .read(currentCurriculoServiceProvider.notifier)
        .createNew(
            title: context.tr('Meu currículo'),
            templateId: TemplateCatalog.ats.id,
            language: context.lang.code);
    if (context.mounted) context.push('/guide');
  }
}

/// Cabeçalho colorido da tela inicial.
class _Hero extends StatelessWidget {
  final bool hasResumes;
  final VoidCallback onCreate;
  const _Hero({required this.hasResumes, required this.onCreate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E3FFF), Color(0xFF6D28D9)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      padding: EdgeInsets.fromLTRB(24, MediaQuery.paddingOf(context).top + 28, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.description_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                // Segurar o nome mostra o diagnóstico dos anúncios.
                child: GestureDetector(
                  onLongPress: () => _showAdsDiagnostics(context),
                  child: Text('Currículo Fácil',
                      style: theme.textTheme.titleMedium?.copyWith(color: Colors.white)),
                ),
              ),
              const LanguageButton(color: Colors.white),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            hasResumes ? context.tr('Seu próximo emprego começa aqui') : context.tr('Um currículo que\nabre portas'),
            style: theme.textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            context.tr('Monte em minutos, escolha entre 6 estilos e baixe em PDF pronto para as vagas.'),
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
          ),
          const SizedBox(height: 18),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HeroChip(Icons.smart_toy_outlined, 'Modelo ATS'),
              _HeroChip(Icons.mic_none, 'Preencha falando'),
              _HeroChip(Icons.document_scanner_outlined, 'Importe por foto'),
            ],
          ),
          if (!hasResumes) ...[
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: onCreate,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF1E3FFF),
                minimumSize: const Size.fromHeight(54),
              ),
              icon: const Icon(Icons.add_rounded),
              label: Text(context.tr('Criar meu currículo')),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _HeroChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: 5),
          Text(context.tr(label),
              style:
                  const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Vitrine dos estilos quando ainda não há currículos.
class _StylesShowcase extends StatelessWidget {
  final VoidCallback onTap;
  const _StylesShowcase({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(context.tr('Estilos para todo tipo de vaga'), style: theme.textTheme.titleMedium),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 150 * 1.414 * 0.62 + 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: TemplateCatalog.all.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (context, i) {
                final t = TemplateCatalog.all[i];
                return GestureDetector(
                  onTap: onTap,
                  child: Column(
                    children: [
                      TemplateThumbnail(
                        templateId: t.id,
                        color: Color(t.suggestedColor),
                        width: 93,
                      ),
                      const SizedBox(height: 8),
                      Text(context.tr(t.name), style: theme.textTheme.labelLarge),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ResumeCard extends StatelessWidget {
  final Resume resume;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  const _ResumeCard({
    required this.resume,
    required this.onOpen,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = resume.personalData.fullName.trim();
    final objective = resume.personalData.professionalObjective.isNotEmpty
        ? resume.personalData.professionalObjective
        : resume.professionalObjective;
    final sections = resume.experiences.length +
        resume.education.length +
        resume.skills.length +
        resume.languages.length;

    return Card(
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TemplateThumbnail(
                templateId: resume.style.templateId,
                color: Color(resume.style.primaryColor),
                width: 50,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resume.title.isNotEmpty ? resume.title : context.tr('Sem título'),
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (name.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        name,
                        style: theme.textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      objective.isNotEmpty ? objective : context.tr('Sem objetivo definido'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        _Meta(
                          icon: Icons.schedule,
                          text: DateFormat('dd/MM/yyyy').format(resume.updatedAt),
                        ),
                        _Meta(
                          icon: Icons.layers_outlined,
                          text: sections == 1 ? context.tr('1 item') : context.tr('{n} itens', {'n': sections}),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              EditDeleteMenu(onEdit: onOpen, onDelete: onDelete),
            ],
          ),
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Meta({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(text, style: theme.textTheme.labelSmall?.copyWith(color: color)),
      ],
    );
  }
}

/// Diagnóstico dos anúncios (segurar o nome do app): mostra por que um anúncio não apareceu.
void _showAdsDiagnostics(BuildContext context) {
  final lines = [
    'Banner: ${AdsConfig.bannerId}',
    'Intersticial: ${AdsConfig.interstitialId}',
    'Pode pedir anúncios: ${AdsService.canRequestAds}',
    '',
    ...AdsService.diagnostics.reversed,
  ];
  final text = lines.join('\n');
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Diagnóstico dos anúncios'),
      content: SingleChildScrollView(child: SelectableText(text)),
      actions: [
        TextButton(
          onPressed: () => Clipboard.setData(ClipboardData(text: text)),
          child: const Text('Copiar'),
        ),
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar')),
      ],
    ),
  );
}
