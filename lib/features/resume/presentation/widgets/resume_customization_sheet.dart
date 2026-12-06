import 'package:curriculofacil/core/l10n/tr.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/pdf/template_catalog.dart';
import '../../../../models/curriculo_model.dart';
import '../../../../services/curriculo_service.dart';
import '../pages/resume_preview_page.dart'; // For draftModeProvider

class ResumeCustomizationSheet extends ConsumerWidget {
  const ResumeCustomizationSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resume = ref.watch(currentCurriculoServiceProvider);
    final notifier = ref.read(currentCurriculoServiceProvider.notifier);

    if (resume == null) return const SizedBox();
    final style = resume.style;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        final theme = Theme.of(context);
        final mutedStyle = theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        );
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          children: [
            Text(
              context.tr('Personalizar Currículo'),
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            _buildSectionTitle(context, context.tr('Cores')),
            const SizedBox(height: 10),
            Text(context.tr('Cor Principal'), style: mutedStyle),
            const SizedBox(height: 5),
            _ColorPickerRow(
              selectedColor: style.primaryColor,
              onColorSelected: (color) => notifier.updateStyle(style.copyWith(primaryColor: color)),
            ),
            if (style.templateId == 'minimalist') ...[
              const SizedBox(height: 10),
              Text(context.tr('Cor Secundária'), style: mutedStyle),
              const SizedBox(height: 5),
              _ColorPickerRow(
                selectedColor: style.secondaryColor,
                onColorSelected: (color) =>
                    notifier.updateStyle(style.copyWith(secondaryColor: color)),
              ),
            ],
            const SizedBox(height: 20),
            if (TemplateCatalog.byId(style.templateId).supportsFrame) ...[
              _buildSectionTitle(context, context.tr('Estilo & Moldura')),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _ChipOption(
                    label: context.tr('Sem Moldura'),
                    selected: style.frameType == 'none',
                    onSelected: (_) => notifier.updateStyle(style.copyWith(frameType: 'none')),
                  ),
                  _ChipOption(
                    label: context.tr('Linha Lateral'),
                    selected: style.frameType == 'side',
                    onSelected: (_) => notifier.updateStyle(style.copyWith(frameType: 'side')),
                  ),
                  _ChipOption(
                    label: context.tr('Linha Superior'),
                    selected: style.frameType == 'top_line',
                    onSelected: (_) => notifier.updateStyle(style.copyWith(frameType: 'top_line')),
                  ),
                  _ChipOption(
                    label: context.tr('Caixa'),
                    selected: style.frameType == 'box',
                    onSelected: (_) => notifier.updateStyle(style.copyWith(frameType: 'box')),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
            _buildSectionTitle(context, context.tr('Idioma do currículo (PDF)')),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final l in AppLang.values)
                  _ChipOption(
                    label: l.label,
                    selected: style.language == l.code,
                    onSelected: (_) => notifier.updateStyle(style.copyWith(language: l.code)),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _buildSectionTitle(context, context.tr('Tamanho do texto')),
            Row(
              children: [
                const Icon(Icons.text_decrease, size: 18),
                Expanded(
                  child: Slider(
                    value: style.textScale.clamp(0.85, 1.2).toDouble(),
                    min: 0.85,
                    max: 1.2,
                    divisions: 7,
                    label: '${(style.textScale * 100).round()}%',
                    onChanged: (v) => notifier.updateStyle(style.copyWith(textScale: v)),
                  ),
                ),
                const Icon(Icons.text_increase, size: 18),
              ],
            ),
            Text(
              context.tr('Diminua para caber em uma página; aumente para facilitar a leitura.'),
              style: mutedStyle,
            ),
            const SizedBox(height: 20),
            _buildSectionTitle(context, context.tr('Opções de Visualização')),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('Formato internacional')),
              subtitle: Text(context.tr(
                  'Para vagas nos EUA, Canadá e Europa: sem foto e só com a cidade.')),
              value: style.international,
              onChanged: (val) => notifier.updateStyle(style.copyWith(international: val)),
            ),
            if (TemplateCatalog.byId(style.templateId).usesPhoto && !style.international)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.tr('Exibir Foto')),
                value: style.showPhoto,
                onChanged: (val) => notifier.updateStyle(style.copyWith(showPhoto: val)),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.tr('Destacar Itens Não Confirmados')),
              subtitle: Text(context.tr('Marca em amarelo campos que precisam de revisão')),
              value: ref.watch(draftModeProvider),
              onChanged: (val) => ref.read(draftModeProvider.notifier).state = val,
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                // Reset to default
                notifier.updateStyle(
                    ResumeStyle(
                        templateId: style.templateId,
                        language: style.language,
                        international: style.international));
              },
              icon: const Icon(Icons.refresh),
              label: Text(context.tr('Restaurar Padrão')),
            ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class _ColorPickerRow extends StatelessWidget {
  final int selectedColor;
  final ValueChanged<int> onColorSelected;

  const _ColorPickerRow({required this.selectedColor, required this.onColorSelected});

  static const List<int> _colors = [
    0xFF2196F3, // Blue
    0xFF1976D2, // Dark Blue
    0xFFF44336, // Red
    0xFFE91E63, // Pink
    0xFF4CAF50, // Green
    0xFF009688, // Teal
    0xFFFF9800, // Orange
    0xFF795548, // Brown
    0xFF9E9E9E, // Grey
    0xFF607D8B, // Blue Grey
    0xFF000000, // Black
    0xFF673AB7, // Deep Purple
    0xFF1F2937, // Grafite
    0xFF0F3D63, // Azul marinho
    0xFF0E7C66, // Verde petróleo
    0xFF7C3AED, // Violeta
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _colors.map((colorValue) {
          final isSelected = selectedColor == colorValue;
          return GestureDetector(
            onTap: () => onColorSelected(colorValue),
            child: Container(
              width: 36,
              height: 36,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: Color(colorValue),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? scheme.onSurface : scheme.outlineVariant,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : null,
              ),
              child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ChipOption extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  const _ChipOption({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      selectedColor: Theme.of(context).colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: selected
            ? Theme.of(context).colorScheme.onPrimaryContainer
            : Theme.of(context).colorScheme.onSurface,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
      checkmarkColor: Theme.of(context).colorScheme.onPrimaryContainer,
    );
  }
}
