import 'package:flutter/material.dart';
import '../../../../core/services/pdf/template_catalog.dart';
import 'template_thumbnail.dart';

class NewResumeChoice {
  final String title;
  final String templateId;
  const NewResumeChoice(this.title, this.templateId);
}

/// Pergunta o nome e o estilo do novo currículo (dá para trocar depois).
class NewResumeSheet extends StatefulWidget {
  const NewResumeSheet({super.key});

  @override
  State<NewResumeSheet> createState() => _NewResumeSheetState();
}

class _NewResumeSheetState extends State<NewResumeSheet> {
  final _controller = TextEditingController();
  TemplateInfo _selected = TemplateCatalog.ats;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    Navigator.pop(
      context,
      NewResumeChoice(name.isEmpty ? 'Meu currículo' : name, _selected.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('Novo currículo', style: theme.textTheme.titleLarge),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _controller,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'Nome do currículo',
                  hintText: 'Ex: Vaga de vendedor',
                  prefixIcon: Icon(Icons.edit_outlined),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text('Escolha um estilo', style: theme.textTheme.titleSmall),
            ),
            const SizedBox(height: 8),
            TemplatePicker(
              selectedId: _selected.id,
              color: Color(_selected.suggestedColor),
              ownColors: true,
              onSelected: (t) => setState(() => _selected = t),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _selected.atsFriendly ? Icons.verified_outlined : Icons.info_outline,
                    size: 18,
                    color: _selected.atsFriendly
                        ? const Color(0xFF16A34A)
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _selected.description,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: FilledButton.icon(
                onPressed: _submit,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Começar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
