import 'package:curriculofacil/core/l10n/tr.dart';
import 'package:flutter/material.dart';
import '../../../../shared/widgets/gradient_app_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../models/curriculo_model.dart';
import '../../../../services/curriculo_service.dart';
import '../../../../core/services/premium/premium_service.dart';
import '../../../../shared/widgets/ad_banner.dart';
import '../../../../shared/widgets/app_ui.dart';
import '../../domain/services/ats_analyzer.dart';
import '../widgets/ats_widgets.dart';
import '../widgets/remove_ads_sheet.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resume = ref.watch(currentCurriculoServiceProvider);

    if (resume == null) {
      return Scaffold(
        appBar: GradientAppBar(title: Text(context.tr('Editor'))),
        body: EmptyState(
          icon: Icons.description_outlined,
          title: context.tr('Nenhum currículo selecionado'),
          message: context.tr('Volte para a lista e escolha ou crie um currículo.'),
          actionLabel: context.tr('Meus Currículos'),
          onAction: () => context.go('/'),
        ),
      );
    }

    final sections = _buildSections(context, resume);
    final completed = sections.where((s) => s.done).length;
    final progress = completed / sections.length;
    final nextSection = sections.where((s) => !s.done).firstOrNull;

    return Scaffold(
      appBar: GradientAppBar(
        title: Text(
          resume.title.isNotEmpty ? resume.title : context.tr('Novo Currículo'),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (!ref.watch(premiumProvider).isPremium)
            IconButton(
              tooltip: context.tr('Remover anúncios'),
              icon: const Icon(Icons.workspace_premium_outlined),
              onPressed: () => RemoveAdsSheet.show(context),
            ),
          IconButton(
            tooltip: context.tr('Renomear'),
            icon: const Icon(Icons.drive_file_rename_outline),
            onPressed: () => _editTitle(context, ref, resume.title),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _ProgressHeader(
                name: resume.personalData.fullName,
                progress: progress,
                completed: completed,
                total: sections.length,
                nextStep: nextSection?.title,
              ),
              if (!sections.every((s) => s.done)) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => context.push('/guide'),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(60)),
                  icon: const Icon(Icons.support_agent_rounded),
                  label: Text(context.tr('Continuar passo a passo')),
                ),
              ],
              const SizedBox(height: 12),
              AtsScoreCard(
                report: AtsAnalyzer.analyze(resume, lang: context.lang),
                onTap: () =>
                    AtsSheet.show(context, AtsAnalyzer.analyze(resume, lang: context.lang)),
              ),
              const SizedBox(height: 12),
              _ImportBanner(onTap: () => context.push('/import')),
              SectionTitle(
                context.tr('Seções do currículo'),
                padding: EdgeInsets.only(top: 24, bottom: 12, left: 4),
              ),
              for (final section in sections) ...[
                _SectionTile(section: section, onTap: () => context.push(section.route)),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AdBanner(large: true),
          BottomActionBar(
            child: FilledButton.icon(
              onPressed: () => context.push('/preview'),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text(context.tr('Escolher estilo e baixar PDF')),
            ),
          ),
        ],
      ),
    );
  }

  List<_Section> _buildSections(BuildContext context, Resume resume) {
    final data = resume.personalData;
    final personalDone =
        data.fullName.trim().isNotEmpty &&
        data.email.trim().isNotEmpty &&
        data.phone.trim().isNotEmpty;

    String countLabel(int n, String one, String many, String empty) {
      if (n == 0) return context.tr(empty);
      return n == 1 ? context.tr(one) : context.tr(many, {'n': n});
    }

    return [
      _Section(
        title: context.tr('Dados Pessoais'),
        subtitle: personalDone ? data.fullName : context.tr('Nome, contato, endereço e objetivo'),
        icon: Icons.person_outline,
        color: const Color(0xFF1E5EFF),
        route: '/personal-data',
        done: personalDone,
      ),
      _Section(
        title: context.tr('Experiência'),
        subtitle: countLabel(
          resume.experiences.length,
          '1 experiência',
          '{n} experiências',
          'Empregos, estágios e trabalhos',
        ),
        icon: Icons.work_outline,
        color: const Color(0xFFF57C00),
        route: '/experience',
        done: resume.experiences.isNotEmpty,
      ),
      _Section(
        title: context.tr('Formação'),
        subtitle: countLabel(
          resume.education.length,
          '1 formação',
          '{n} formações',
          'Cursos, graduação e certificados',
        ),
        icon: Icons.school_outlined,
        color: const Color(0xFF2E7D32),
        route: '/education',
        done: resume.education.isNotEmpty,
      ),
      _Section(
        title: context.tr('Habilidades'),
        subtitle: countLabel(
          resume.skills.length,
          '1 habilidade',
          '{n} habilidades',
          'Competências técnicas e pessoais',
        ),
        icon: Icons.auto_awesome_outlined,
        color: const Color(0xFF7B1FA2),
        route: '/skills',
        done: resume.skills.isNotEmpty,
      ),
      _Section(
        title: context.tr('Idiomas'),
        subtitle: countLabel(
          resume.languages.length,
          '1 idioma',
          '{n} idiomas',
          'Línguas e nível de proficiência',
        ),
        icon: Icons.translate,
        color: const Color(0xFF00838F),
        route: '/languages',
        done: resume.languages.isNotEmpty,
      ),
    ];
  }

  Future<void> _editTitle(BuildContext context, WidgetRef ref, String? currentTitle) async {
    final controller = TextEditingController(text: currentTitle);
    final newTitle = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.drive_file_rename_outline),
        title: Text(context.tr('Renomear Currículo')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: context.tr('Título'),
            hintText: context.tr('Ex: Currículo 2025'),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.tr('Cancelar'))),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 40)),
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(context, controller.text.trim());
              }
            },
            child: Text(context.tr('Salvar')),
          ),
        ],
      ),
    );

    if (newTitle != null && newTitle.isNotEmpty) {
      final currentResume = ref.read(currentCurriculoServiceProvider);
      if (currentResume != null) {
        final updatedResume = currentResume.copyWith(title: newTitle);
        ref.read(currentCurriculoServiceProvider.notifier).updateResume(updatedResume);
      }
    }
  }
}

class _Section {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String route;
  final bool done;

  const _Section({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.route,
    required this.done,
  });
}

class _ProgressHeader extends StatelessWidget {
  final String name;
  final double progress;
  final int completed;
  final int total;
  final String? nextStep;

  const _ProgressHeader({
    required this.name,
    required this.progress,
    required this.completed,
    required this.total,
    required this.nextStep,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final firstName = name.trim().split(' ').first;
    final onColor = scheme.onPrimary;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, Color.lerp(scheme.primary, const Color(0xFF00B4D8), 0.45)!],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            firstName.isNotEmpty
                ? context.tr('Olá, {name}!', {'name': firstName})
                : context.tr('Vamos montar seu currículo'),
            style: theme.textTheme.titleLarge?.copyWith(color: onColor),
          ),
          const SizedBox(height: 4),
          Text(
            nextStep == null
                ? context.tr('Tudo preenchido! Seu currículo está pronto para exportar.')
                : context.tr('Próximo passo: {step}', {'step': nextStep}),
            style: theme.textTheme.bodyMedium?.copyWith(color: onColor.withValues(alpha: 0.9)),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: onColor.withValues(alpha: 0.25),
                    valueColor: AlwaysStoppedAnimation(onColor),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${(progress * 100).round()}%',
                style: theme.textTheme.titleMedium?.copyWith(color: onColor),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            context.tr('{done} de {total} seções concluídas', {'done': completed, 'total': total}),
            style: theme.textTheme.labelMedium?.copyWith(color: onColor.withValues(alpha: 0.85)),
          ),
        ],
      ),
    );
  }
}

class _ImportBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _ImportBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: scheme.secondaryContainer.withValues(alpha: 0.6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              IconBadge(icon: Icons.document_scanner_outlined, color: scheme.secondary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('Já tem um currículo?'), style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      context.tr('Importe uma foto ou PDF e preencha automaticamente.'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: scheme.onSecondaryContainer),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  final _Section section;
  final VoidCallback onTap;

  const _SectionTile({required this.section, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              IconBadge(icon: section.icon, color: section.color),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(section.title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      section.subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (section.done)
                Icon(Icons.check_circle, color: Colors.green.shade600, size: 22)
              else
                Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
