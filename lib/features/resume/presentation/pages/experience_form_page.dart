import 'package:curriculofacil/core/l10n/tr.dart';
import 'package:flutter/material.dart';
import '../../../../shared/widgets/ad_banner.dart';
import '../../../../shared/widgets/gradient_app_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../../models/curriculo_model.dart';
import '../../../../services/curriculo_service.dart';
import '../../../../shared/widgets/speech_text_field.dart';
import '../../../../shared/widgets/app_ui.dart';
import '../../../../shared/widgets/ocr_button.dart';

class ExperienceFormPage extends ConsumerStatefulWidget {
  final Experience? experience;

  const ExperienceFormPage({super.key, this.experience});

  @override
  ConsumerState<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends ConsumerState<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _companyController;
  late TextEditingController _roleController;
  late TextEditingController _descriptionController;

  DateTime? _startDate;
  DateTime? _endDate;
  bool _isCurrent = false;

  @override
  void initState() {
    super.initState();
    final e = widget.experience;
    _companyController = TextEditingController(text: e?.company);
    _roleController = TextEditingController(text: e?.role);
    _descriptionController = TextEditingController(text: e?.description);
    _startDate = e?.startDate;
    _endDate = e?.endDate;
    _isCurrent = e?.isCurrent ?? false;
  }

  @override
  void dispose() {
    _companyController.dispose();
    _roleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isStart) async {
    final now = DateTime.now();
    final firstDate = DateTime(1950);

    DateTime initialDate = isStart ? (_startDate ?? now) : (_endDate ?? now);

    // Proteção: initialDate deve estar entre firstDate e lastDate
    if (initialDate.isAfter(now)) initialDate = now;
    if (initialDate.isBefore(firstDate)) initialDate = firstDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: now,
      locale: context.lang.locale,
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      if (_startDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Selecione a data de início'))),
        );
        return;
      }

      if (!_isCurrent && _endDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  context.tr('Selecione a data de término ou marque "Trabalho aqui atualmente"'))),
        );
        return;
      }

      if (!_isCurrent && _endDate != null && _startDate!.isAfter(_endDate!)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(context.tr('A data de início não pode ser posterior à data de término'))),
        );
        return;
      }

      final experience = Experience(
        id: widget.experience?.id ?? const Uuid().v4(),
        company: _companyController.text,
        role: _roleController.text,
        startDate: _startDate!,
        endDate: _isCurrent ? null : _endDate,
        isCurrent: _isCurrent,
        description: _descriptionController.text,
      );

      final notifier = ref.read(currentCurriculoServiceProvider.notifier);
      if (widget.experience != null) {
        notifier.updateExperience(experience);
      } else {
        notifier.addExperience(experience);
      }

      Navigator.pop(context);
    }
  }

  String _formatDate(BuildContext context, DateTime? date) {
    if (date == null) return context.tr('Selecionar');
    return DateFormat('dd/MM/yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.experience != null;

    return Scaffold(
      appBar: GradientAppBar(
        title: Text(isEditing ? context.tr('Editar Experiência') : context.tr('Nova Experiência')),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            FormSectionCard(
              title: context.tr('Cargo e empresa'),
              icon: Icons.work_outline,
              children: [
                SpeechTextField(
                  controller: _roleController,
                  labelText: context.tr('Cargo *'),
                  hintText: context.tr('Ex: Assistente Administrativo'),
                  prefixIcon: Icons.badge_outlined,
                  validator: (v) => v?.isEmpty == true ? context.tr('Informe o cargo') : null,
                ),
                const SizedBox(height: 16),
                SpeechTextField(
                  controller: _companyController,
                  labelText: context.tr('Empresa *'),
                  prefixIcon: Icons.business_outlined,
                  validator: (v) => v?.isEmpty == true ? context.tr('Informe a empresa') : null,
                ),
              ],
            ),
            const SizedBox(height: 16),
            FormSectionCard(
              title: context.tr('Período'),
              icon: Icons.date_range_outlined,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DateField(
                        label: context.tr('Início *'),
                        value: _formatDate(context, _startDate),
                        onTap: () => _pickDate(true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DateField(
                        label: context.tr('Término'),
                        value: _isCurrent ? context.tr('Atual') : _formatDate(context, _endDate),
                        enabled: !_isCurrent,
                        onTap: () => _pickDate(false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('Trabalho aqui atualmente')),
                  value: _isCurrent,
                  onChanged: (val) {
                    setState(() {
                      _isCurrent = val;
                      if (_isCurrent) _endDate = null;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            FormSectionCard(
              title: context.tr('Atividades'),
              icon: Icons.notes_outlined,
              children: [
                SpeechTextField(
                  controller: _descriptionController,
                  labelText: context.tr('Descrição das atividades *'),
                  hintText: context.tr('Principais responsabilidades e resultados'),
                  prefixIcon: Icons.description_outlined,
                  validator: (v) =>
                      v?.isEmpty == true ? context.tr('Descreva suas atividades') : null,
                  suffixAction: OCRButton(
                    onTextRecognized: (text) {
                      if (text.isNotEmpty) {
                        final current = _descriptionController.text;
                        _descriptionController.text = current.isEmpty ? text : '$current\n$text';
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AdBanner(safeBottom: false),
          BottomActionBar(
            child: FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: Text(isEditing
                  ? context.tr('Salvar Alterações')
                  : context.tr('Adicionar Experiência')),
            ),
          ),
        ],
      ),
    );
  }
}
