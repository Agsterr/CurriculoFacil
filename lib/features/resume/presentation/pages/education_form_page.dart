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

class EducationFormPage extends ConsumerStatefulWidget {
  final Education? education;

  const EducationFormPage({super.key, this.education});

  @override
  ConsumerState<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends ConsumerState<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _institutionController;
  late TextEditingController _degreeController;
  late TextEditingController _fieldController;

  DateTime? _startDate;
  DateTime? _endDate;
  bool _isCurrent = false;

  @override
  void initState() {
    super.initState();
    final e = widget.education;
    _institutionController = TextEditingController(text: e?.institution);
    _degreeController = TextEditingController(text: e?.degree);
    _fieldController = TextEditingController(text: e?.fieldOfStudy);
    _startDate = e?.startDate;
    _endDate = e?.endDate;
    _isCurrent = e?.isCurrent ?? false;
  }

  @override
  void dispose() {
    _institutionController.dispose();
    _degreeController.dispose();
    _fieldController.dispose();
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

      final education = Education(
        id: widget.education?.id ?? const Uuid().v4(),
        institution: _institutionController.text,
        degree: _degreeController.text,
        fieldOfStudy: _fieldController.text.isEmpty ? null : _fieldController.text,
        startDate: _startDate!,
        endDate: _isCurrent ? null : _endDate,
        isCurrent: _isCurrent,
      );

      final notifier = ref.read(currentCurriculoServiceProvider.notifier);
      if (widget.education != null) {
        notifier.updateEducation(education);
      } else {
        notifier.addEducation(education);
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
    final isEditing = widget.education != null;

    return Scaffold(
      appBar: GradientAppBar(
        title: Text(isEditing ? context.tr('Editar Formação') : context.tr('Nova Formação')),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            FormSectionCard(
              title: context.tr('Curso'),
              icon: Icons.school_outlined,
              children: [
                SpeechTextField(
                  controller: _institutionController,
                  labelText: context.tr('Instituição de Ensino *'),
                  prefixIcon: Icons.account_balance_outlined,
                  validator: (v) => v?.isEmpty == true ? context.tr('Informe a instituição') : null,
                  suffixAction: OCRButton(
                    onTextRecognized: (text) => _institutionController.text = text,
                  ),
                ),
                const SizedBox(height: 16),
                SpeechTextField(
                  controller: _degreeController,
                  labelText: context.tr('Tipo de Formação (Grau) *'),
                  hintText: context.tr('Ex: Bacharelado, Técnico, Pós-graduação'),
                  prefixIcon: Icons.workspace_premium_outlined,
                  validator: (v) =>
                      v?.isEmpty == true ? context.tr('Informe o tipo de formação') : null,
                ),
                const SizedBox(height: 16),
                SpeechTextField(
                  controller: _fieldController,
                  labelText: context.tr('Curso'),
                  hintText: context.tr('Ex: Engenharia de Software, Administração'),
                  prefixIcon: Icons.menu_book_outlined,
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
                        value: _isCurrent ? context.tr('Cursando') : _formatDate(context, _endDate),
                        enabled: !_isCurrent,
                        onTap: () => _pickDate(false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('Estudo aqui atualmente')),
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
              label: Text(
                  isEditing ? context.tr('Salvar Alterações') : context.tr('Adicionar Formação')),
            ),
          ),
        ],
      ),
    );
  }
}
