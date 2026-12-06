import 'package:curriculofacil/core/l10n/tr.dart';
import 'package:flutter/material.dart';
import '../../../../shared/widgets/gradient_app_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../services/curriculo_service.dart';
import '../../../../shared/widgets/app_ui.dart';
import '../widgets/profile_image_picker.dart';

class PersonalDataPage extends ConsumerStatefulWidget {
  const PersonalDataPage({super.key});

  @override
  ConsumerState<PersonalDataPage> createState() => _PersonalDataPageState();
}

class _PersonalDataPageState extends ConsumerState<PersonalDataPage> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final resume = ref.watch(currentCurriculoServiceProvider);
    final notifier = ref.read(currentCurriculoServiceProvider.notifier);

    if (resume == null) {
      return Scaffold(
        appBar: GradientAppBar(title: Text(context.tr('Dados Pessoais'))),
        body: EmptyState(
          icon: Icons.description_outlined,
          title: context.tr('Nenhum currículo selecionado'),
          message: context.tr('Selecione ou crie um currículo para editar.'),
          actionLabel: context.tr('Ir para Meus Currículos'),
          onAction: () => context.go('/'),
        ),
      );
    }

    final personalData = resume.personalData;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: GradientAppBar(
        title: Text(context.tr('Dados Pessoais')),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const SizedBox(height: 8),
            const ProfileImagePicker(),
            const SizedBox(height: 24),
            FormSectionCard(
              title: context.tr('Identificação'),
              icon: Icons.badge_outlined,
              children: [
                // Resume Title
                TextFormField(
                  initialValue: resume.title,
                  decoration: InputDecoration(
                    labelText: context.tr('Título do Currículo'),
                    prefixIcon: Icon(Icons.title),
                    hintText: context.tr('Ex: Currículo 2025'),
                  ),
                  onChanged: (value) => notifier.updateResume(
                    resume.copyWith(title: value),
                  ),
                ),
                const SizedBox(height: 16),

                // Full Name
                TextFormField(
                  initialValue: personalData.fullName,
                  decoration: InputDecoration(
                    labelText: context.tr('Nome Completo *'),
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return context.tr('Informe seu nome completo');
                    }
                    if (value.trim().split(' ').length < 2) {
                      return context.tr('Informe nome e sobrenome');
                    }
                    return null;
                  },
                  onChanged: (value) => notifier.updatePersonalData(
                    personalData.copyWith(fullName: value),
                  ),
                ),
                const SizedBox(height: 16),

                // Headline (cargo)
                TextFormField(
                  initialValue: personalData.headline,
                  decoration: InputDecoration(
                    labelText: context.tr('Cargo ou área de atuação'),
                    prefixIcon: Icon(Icons.work_outline),
                    hintText: context.tr('Ex: Desenvolvedora Mobile'),
                    helperText: context.tr('Aparece abaixo do seu nome e ajuda os robôs de seleção (ATS).'),
                    helperMaxLines: 2,
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (value) => notifier.updatePersonalData(
                    personalData.copyWith(headline: value.trim().isEmpty ? null : value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FormSectionCard(
              title: context.tr('Contato'),
              icon: Icons.contact_phone_outlined,
              children: [
                // Email
                TextFormField(
                  initialValue: personalData.email,
                  decoration: InputDecoration(
                    labelText: context.tr('E-mail *'),
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return context.tr('Informe seu e-mail');
                    }
                    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                    if (!emailRegex.hasMatch(value)) {
                      return context.tr('E-mail inválido');
                    }
                    return null;
                  },
                  onChanged: (value) => notifier.updatePersonalData(
                    personalData.copyWith(email: value),
                  ),
                ),
                const SizedBox(height: 16),

                // Phone
                TextFormField(
                  initialValue: personalData.phone,
                  decoration: InputDecoration(
                    labelText: context.tr('Telefone / WhatsApp *'),
                    prefixIcon: Icon(Icons.phone_outlined),
                    hintText: '(00) 00000-0000',
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return context.tr('Informe seu telefone');
                    }
                    // Basic length check for BR numbers
                    if (value.replaceAll(RegExp(r'\D'), '').length < 10) {
                      return context.tr('Telefone inválido');
                    }
                    return null;
                  },
                  onChanged: (value) => notifier.updatePersonalData(
                    personalData.copyWith(phone: value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FormSectionCard(
              title: context.tr('Endereço'),
              icon: Icons.location_on_outlined,
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: personalData.zipCode,
                        decoration: InputDecoration(
                          labelText: context.tr('CEP'),
                          prefixIcon: Icon(Icons.markunread_mailbox_outlined),
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (value) => notifier.updatePersonalData(
                          personalData.copyWith(zipCode: value),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        initialValue: personalData.city,
                        decoration: InputDecoration(
                          labelText: context.tr('Cidade'),
                          prefixIcon: Icon(Icons.location_city_outlined),
                        ),
                        onChanged: (value) => notifier.updatePersonalData(
                          personalData.copyWith(city: value),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        initialValue: personalData.street,
                        decoration: InputDecoration(
                          labelText: context.tr('Logradouro / Rua'),
                          prefixIcon: Icon(Icons.home_outlined),
                        ),
                        onChanged: (value) => notifier.updatePersonalData(
                          personalData.copyWith(street: value),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: TextFormField(
                        initialValue: personalData.number,
                        decoration: InputDecoration(
                          labelText: context.tr('Número'),
                        ),
                        onChanged: (value) => notifier.updatePersonalData(
                          personalData.copyWith(number: value),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: personalData.neighborhood,
                        decoration: InputDecoration(
                          labelText: context.tr('Bairro'),
                          prefixIcon: Icon(Icons.holiday_village_outlined),
                        ),
                        onChanged: (value) => notifier.updatePersonalData(
                          personalData.copyWith(neighborhood: value),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: TextFormField(
                        initialValue: personalData.state,
                        decoration: InputDecoration(
                          labelText: context.tr('UF'),
                          counterText: '',
                        ),
                        maxLength: 2,
                        onChanged: (value) => notifier.updatePersonalData(
                          personalData.copyWith(state: value),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            FormSectionCard(
              title: context.tr('Links e objetivo'),
              icon: Icons.link,
              children: [
                // LinkedIn
                TextFormField(
                  initialValue: personalData.linkedinUrl,
                  decoration: InputDecoration(
                    labelText: context.tr('LinkedIn (Opcional)'),
                    prefixIcon: Icon(Icons.link),
                  ),
                  keyboardType: TextInputType.url,
                  onChanged: (value) => notifier.updatePersonalData(
                    personalData.copyWith(linkedinUrl: value),
                  ),
                ),
                const SizedBox(height: 16),

                // Portfolio
                TextFormField(
                  initialValue: personalData.portfolioUrl,
                  decoration: InputDecoration(
                    labelText: context.tr('Portfólio / Site (Opcional)'),
                    prefixIcon: Icon(Icons.language),
                  ),
                  keyboardType: TextInputType.url,
                  onChanged: (value) => notifier.updatePersonalData(
                    personalData.copyWith(portfolioUrl: value),
                  ),
                ),
                const SizedBox(height: 16),

                // Professional Objective
                TextFormField(
                  initialValue: personalData.professionalObjective,
                  decoration: InputDecoration(
                    labelText: context.tr('Objetivo Profissional'),
                    prefixIcon: Icon(Icons.flag_outlined),
                    hintText: context.tr('Resuma seu objetivo de carreira...'),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (value) => notifier.updatePersonalData(
                    personalData.copyWith(professionalObjective: value),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActionBar(
        child: FilledButton.icon(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.tr('Dados salvos com sucesso!'))),
              );
              // Navegar para a tela inicial limpando a pilha de navegação
              context.go('/');
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.tr('Revise os campos destacados.'))),
              );
            }
          },
          icon: const Icon(Icons.check),
          label: Text(context.tr('Salvar e Concluir')),
        ),
      ),
    );
  }
}
