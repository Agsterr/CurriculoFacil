import 'package:curriculofacil/core/l10n/tr.dart';
import 'package:flutter/material.dart';
import '../../../../shared/widgets/gradient_app_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../models/curriculo_model.dart';
import '../../../../services/curriculo_service.dart';
import '../../../../shared/widgets/ad_banner.dart';
import '../../../../shared/widgets/app_ui.dart';
import '../../../../shared/widgets/entry_card.dart';
import 'education_form_page.dart';

class EducationListPage extends ConsumerWidget {
  const EducationListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resume = ref.watch(currentCurriculoServiceProvider);
    final educations = resume?.education ?? [];

    return Scaffold(
      appBar: GradientAppBar(
        title: Text(context.tr('Formação Acadêmica')),
      ),
      body: educations.isEmpty
          ? EmptyState(
              icon: Icons.school_outlined,
              title: context.tr('Nenhuma formação ainda'),
              message:
                  context.tr('Inclua ensino médio, técnico, graduação, pós ou cursos relevantes.'),
              actionLabel: context.tr('Adicionar Formação'),
              onAction: () => _openForm(context),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
              itemCount: educations.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final education = educations[index];
                final field = education.fieldOfStudy;
                return EntryCard(
                  key: ValueKey(education.id),
                  icon: Icons.school_outlined,
                  color: const Color(0xFF2E7D32),
                  title: education.institution,
                  subtitle: field != null && field.isNotEmpty
                      ? '${education.degree} em $field'
                      : education.degree,
                  period: _period(context, education),
                  needsReview: !education.isConfirmed,
                  onEdit: () => _openForm(context, education: education),
                  onDelete: () => _confirmDelete(context, ref, education.id),
                );
              },
            ),
      bottomNavigationBar: const AdBanner(large: true),
      floatingActionButton: educations.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add),
              label: Text(context.tr('Adicionar')),
            ),
    );
  }

  String _period(BuildContext context, Education education) {
    String format(DateTime date) => DateFormat('yyyy', context.lang.locale.toString()).format(date);
    final end = education.isCurrent
        ? context.tr('Cursando')
        : education.endDate != null
            ? format(education.endDate!)
            : context.tr('Atual');
    return '${format(education.startDate)} – $end';
  }

  void _openForm(BuildContext context, {Education? education}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EducationFormPage(education: education),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, String id) async {
    if (await confirmDestructive(context,
        title: context.tr('Remover formação?'), confirmLabel: 'Remover')) {
      ref.read(currentCurriculoServiceProvider.notifier).removeEducation(id);
    }
  }
}
