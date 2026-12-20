import 'package:curriculofacil/core/l10n/tr.dart';
import 'package:flutter/material.dart';
import '../../../../shared/widgets/ad_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/pdf/template_catalog.dart';
import '../../../../models/curriculo_model.dart';
import '../../../../services/curriculo_service.dart';
import '../../../../shared/widgets/speech_text_field.dart';
import '../../domain/services/ats_analyzer.dart';
import '../../domain/services/guided_helpers.dart';
import '../../../../shared/widgets/language_button.dart';
import '../widgets/ats_widgets.dart';
import '../widgets/template_thumbnail.dart';

/// Etapas do modo passo a passo. Uma pergunta por tela.
enum GuideStep {
  welcome,
  goal,
  name,
  headline,
  contact,
  city,
  hasExperience,
  experienceForm,
  moreExperience,
  education,
  skills,
  hasLanguage,
  languageForm,
  moreLanguage,
  summary,
  style,
  done,
}

/// Número do passo mostrado na barra (as telas de um mesmo assunto contam uma vez).
const _totalSteps = 10;
int _stepNumber(GuideStep s) => switch (s) {
      GuideStep.welcome || GuideStep.goal => 0,
      GuideStep.name => 1,
      GuideStep.headline => 2,
      GuideStep.contact => 3,
      GuideStep.city => 4,
      GuideStep.hasExperience ||
      GuideStep.experienceForm ||
      GuideStep.moreExperience =>
        5,
      GuideStep.education => 6,
      GuideStep.skills => 7,
      GuideStep.hasLanguage ||
      GuideStep.languageForm ||
      GuideStep.moreLanguage =>
        8,
      GuideStep.summary => 9,
      GuideStep.style => 10,
      GuideStep.done => 10,
    };

class GuidedFlowPage extends ConsumerStatefulWidget {
  /// Só para testes/capturas: abre direto em uma etapa.
  @visibleForTesting
  final GuideStep? startAt;
  const GuidedFlowPage({super.key, this.startAt});

  @override
  ConsumerState<GuidedFlowPage> createState() => _GuidedFlowPageState();
}

class _GuidedFlowPageState extends ConsumerState<GuidedFlowPage> {
  late GuideStep _step;
  final _history = <GuideStep>[];
  String? _error;

  /// Campo com erro: a mensagem aparece dentro dele (o teclado não cobre) e ele recebe o foco.
  TextEditingController? _errorField;
  String _errorFieldText = '';
  final _nodes = <TextEditingController, FocusNode>{};
  bool _keyboardOpen = false;

  FocusNode _nodeOf(TextEditingController c) => _nodes.putIfAbsent(c, () {
        final node = FocusNode();
        node.addListener(() {
          if (!node.hasFocus) return;
          // O teclado sobe e o campo pode ficar atrás dos botões de baixo:
          // leva o campo para perto do topo da área visível.
          Future.delayed(const Duration(milliseconds: 350), () {
            final ctx = node.context;
            if (!mounted || ctx == null || !ctx.mounted || !node.hasFocus)
              return;
            Scrollable.ensureVisible(
              ctx,
              alignment: 0.1,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
            );
          });
        });
        return node;
      });

  void _clearFieldError() {
    final f = _errorField;
    if (f != null && f.text != _errorFieldText && mounted) {
      setState(() {
        _errorField = null;
        _error = null;
        _errorField = null;
      });
    }
  }

  // Campos de texto (preenchidos com o que já existe no currículo).
  final _name = TextEditingController();
  final _headline = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _summary = TextEditingController();
  final _company = TextEditingController();
  final _role = TextEditingController();
  final _desc = TextEditingController();
  final _school = TextEditingController();
  final _course = TextEditingController();
  final _skill = TextEditingController();
  final _otherLang = TextEditingController();

  // Experiência em edição
  int _expStartMonth = DateTime.now().month;
  int _expStartYear = DateTime.now().year - 1;
  int _expEndMonth = DateTime.now().month;
  int _expEndYear = DateTime.now().year;
  bool _expCurrent = false;

  // Formação em edição
  String? _eduLevel;
  int _eduStartYear = DateTime.now().year - 4;
  int _eduEndYear = DateTime.now().year;
  bool _eduCurrent = false;

  // Idioma em edição
  String? _langName;

  @override
  void initState() {
    super.initState();
    final r = ref.read(currentCurriculoServiceProvider);
    if (r != null) {
      final p = r.personalData;
      _name.text = p.fullName;
      _headline.text = p.headline ?? '';
      _email.text = p.email;
      _phone.text = p.phone;
      _city.text = p.city ?? '';
      _state.text = p.state ?? '';
      _summary.text = p.professionalObjective.isNotEmpty
          ? p.professionalObjective
          : r.professionalObjective;
      _school.text = '';
    }
    _step = widget.startAt ?? _initialStep(r);
    for (final c in [
      _name,
      _headline,
      _email,
      _phone,
      _city,
      _company,
      _role,
      _school
    ]) {
      c.addListener(_clearFieldError);
    }
  }

  GuideStep _initialStep(Resume? r) {
    if (r == null) return GuideStep.welcome;
    final p = r.personalData;
    if (p.fullName.trim().isEmpty) return GuideStep.welcome;
    if ((p.headline ?? '').trim().isEmpty) return GuideStep.headline;
    if (p.email.trim().isEmpty || p.phone.trim().isEmpty)
      return GuideStep.contact;
    if ((p.city ?? '').trim().isEmpty) return GuideStep.city;
    if (r.experiences.isEmpty) return GuideStep.hasExperience;
    if (r.education.isEmpty) return GuideStep.education;
    if (r.skills.isEmpty) return GuideStep.skills;
    return GuideStep.summary;
  }

  @override
  void dispose() {
    for (final n in _nodes.values) {
      n.dispose();
    }
    for (final c in [
      _name, _headline, _email, _phone, _city, _state, _summary, //
      _company, _role, _desc, _school, _course, _skill, _otherLang,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ---- navegação -------------------------------------------------------

  void _go(GuideStep next) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _history.add(_step);
      _step = next;
      _error = null;
      _errorField = null;
    });
  }

  void _back() {
    if (_history.isEmpty) {
      context.go('/');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _step = _history.removeLast();
      _error = null;
      _errorField = null;
    });
  }

  bool _fail(String message, [TextEditingController? field]) {
    setState(() {
      _error = context.tr(message);
      _errorField = field;
      _errorFieldText = field?.text ?? '';
    });
    if (field != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final node = _nodeOf(field);
        node.requestFocus();
        final ctx = node.context;
        if (ctx != null) {
          Scrollable.ensureVisible(ctx,
              alignment: 0.3, duration: const Duration(milliseconds: 250));
        }
      });
    }
    return false;
  }

  CurrentCurriculoService get _n =>
      ref.read(currentCurriculoServiceProvider.notifier);

  PersonalData get _p =>
      ref.read(currentCurriculoServiceProvider)!.personalData;

  // ---- ações de cada etapa ---------------------------------------------

  void _saveName() {
    final v = _name.text.trim();
    if (v.split(RegExp(r'\s+')).length < 2) {
      _fail('Escreva seu nome e sobrenome para continuar.', _name);
      return;
    }
    _n.updatePersonalData(_p.copyWith(fullName: v));
    _go(GuideStep.headline);
  }

  void _saveHeadline() {
    final v = _headline.text.trim();
    if (v.isEmpty) {
      _fail('Escreva o tipo de trabalho que você procura.', _headline);
      return;
    }
    _n.updatePersonalData(_p.copyWith(headline: v));
    _go(GuideStep.contact);
  }

  void _saveContact() {
    final mail = _email.text.trim();
    final phone = _phone.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(mail)) {
      _fail('Confira o e-mail. Exemplo: maria@gmail.com', _email);
      return;
    }
    if (phone.replaceAll(RegExp(r'\D'), '').length < 10) {
      _fail('Confira o telefone. Escreva com o DDD.', _phone);
      return;
    }
    _n.updatePersonalData(_p.copyWith(email: mail, phone: phone));
    _go(GuideStep.city);
  }

  void _saveCity() {
    final c = _city.text.trim();
    if (c.isEmpty) {
      _fail('Escreva o nome da sua cidade.', _city);
      return;
    }
    final uf = _state.text.trim().toUpperCase();
    _n.updatePersonalData(_p.copyWith(city: c, state: uf.isEmpty ? null : uf));
    _go(GuideStep.hasExperience);
  }

  void _startExperience() {
    _company.clear();
    _role.clear();
    _desc.clear();
    _expCurrent = false;
    _go(GuideStep.experienceForm);
  }

  void _saveExperience() {
    if (_company.text.trim().isEmpty) {
      _fail('Escreva o nome da empresa.', _company);
      return;
    }
    if (_role.text.trim().isEmpty) {
      _fail('Escreva qual era o seu cargo ou função.', _role);
      return;
    }
    final start = DateTime(_expStartYear, _expStartMonth);
    final end = DateTime(_expEndYear, _expEndMonth);
    if (!_expCurrent && end.isBefore(start)) {
      _fail('A data de saída não pode ser antes da data de entrada.');
      return;
    }
    _n.addExperience(Experience(
      id: const Uuid().v4(),
      company: _company.text.trim(),
      role: _role.text.trim(),
      startDate: start,
      endDate: _expCurrent ? null : end,
      isCurrent: _expCurrent,
      description: _desc.text.trim(),
    ));
    _go(GuideStep.moreExperience);
  }

  void _saveEducation() {
    if (_eduLevel == null) {
      _fail('Toque na sua escolaridade.');
      return;
    }
    if (_school.text.trim().isEmpty) {
      _fail('Escreva o nome da escola ou faculdade.', _school);
      return;
    }
    if (!_eduCurrent && _eduEndYear < _eduStartYear) {
      _fail('O ano de término não pode ser antes do início.');
      return;
    }
    final course = _course.text.trim();
    _n.addEducation(Education(
      id: const Uuid().v4(),
      institution: _school.text.trim(),
      degree: context.tr(_eduLevel!),
      fieldOfStudy: course.isEmpty ? null : course,
      startDate: DateTime(_eduStartYear),
      endDate: _eduCurrent ? null : DateTime(_eduEndYear, 12),
      isCurrent: _eduCurrent,
    ));
    _go(GuideStep.skills);
  }

  bool _hasSkill(String name) => ref
      .read(currentCurriculoServiceProvider)!
      .skills
      .any((s) => s.name.toLowerCase() == name.toLowerCase());

  void _toggleSkill(String name) {
    final r = ref.read(currentCurriculoServiceProvider)!;
    final existing = r.skills
        .where((s) => s.name.toLowerCase() == name.toLowerCase())
        .toList();
    if (existing.isNotEmpty) {
      _n.removeSkill(existing.first.id);
    } else {
      _n.addSkill(Skill(id: const Uuid().v4(), name: name, proficiency: 1.0));
    }
  }

  void _addTypedSkill() {
    final v = _skill.text.trim();
    if (v.isEmpty) return;
    if (!_hasSkill(v)) {
      _n.addSkill(Skill(id: const Uuid().v4(), name: v, proficiency: 1.0));
    }
    _skill.clear();
    setState(() {});
  }

  void _saveLanguage(LanguageProficiency level) {
    final name = _langName == 'Outro'
        ? _otherLang.text.trim()
        : context.tr(_langName ?? '');
    if (name.isEmpty) {
      _fail('Toque no idioma ou escreva qual é.');
      return;
    }
    _n.addLanguage(Language(
      id: const Uuid().v4(),
      name: name,
      proficiency: level,
    ));
    _langName = null;
    _otherLang.clear();
    _go(GuideStep.moreLanguage);
  }

  void _saveSummary() {
    final v = _summary.text.trim();
    _n.updatePersonalData(_p.copyWith(professionalObjective: v));
    _go(GuideStep.style);
  }

  void _writeSummaryForMe() {
    final r = ref.read(currentCurriculoServiceProvider)!;
    setState(() {
      _summary.text = GuidedHelpers.draftSummary(r, lang: context.lang);
      _error = null;
      _errorField = null;
    });
  }

  bool _stylePickedEarly = false;

  /// Escolha do tipo de vaga logo no começo: já deixa o modelo e o formato certos.
  void _pickGoal(String goal) {
    final r = ref.read(currentCurriculoServiceProvider)!;
    if (goal == 'br') {
      _n.updateStyle(r.style.copyWith(international: false));
    } else {
      final ats = TemplateCatalog.byId('ats');
      _n.updateStyle(r.style.copyWith(
        templateId: ats.id,
        primaryColor: ats.suggestedColor,
        international: goal == 'intl',
        language: goal == 'intl' ? 'en' : r.style.language,
      ));
    }
    _go(GuideStep.name);
  }

  void _pickStyle(TemplateInfo t) {
    final r = ref.read(currentCurriculoServiceProvider)!;
    final wasSuggested = r.style.primaryColor ==
        TemplateCatalog.byId(r.style.templateId).suggestedColor;
    _n.updateStyle(r.style.copyWith(
      templateId: t.id,
      primaryColor: wasSuggested ? t.suggestedColor : r.style.primaryColor,
    ));
  }

  // ---- construção da tela ---------------------------------------------

  @override
  Widget build(BuildContext context) {
    final resume = ref.watch(currentCurriculoServiceProvider);
    final theme = Theme.of(context);
    if (resume == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: FilledButton(
            onPressed: () => context.go('/'),
            child: Text(context.tr('Voltar ao início')),
          ),
        ),
      );
    }

    // O Scaffold "consome" o teclado para o corpo, então é aqui que dá para saber se ele está aberto.
    _keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final n = _stepNumber(_step);
    final content = _content(resume);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: context.tr('Voltar'),
            iconSize: 30,
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _back,
          ),
          title: Text(
            _step == GuideStep.welcome ||
                    _step == GuideStep.goal ||
                    _step == GuideStep.done
                ? 'Currículo Fácil'
                : context
                    .tr('Passo {n} de {total}', {'n': n, 'total': _totalSteps}),
            style: theme.textTheme.titleMedium,
          ),
          actions: [
            const LanguageButton(),
            TextButton.icon(
              onPressed: () => context.go('/'),
              icon: const Icon(Icons.close_rounded),
              label: Text(context.tr('Sair')),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(10),
            child: LinearProgressIndicator(
              value: n / _totalSteps,
              minHeight: 10,
            ),
          ),
        ),
        // Com o teclado aberto o anúncio some (continua carregado) para sobrar espaço ao campo.
        bottomNavigationBar: Visibility(
          visible: !_keyboardOpen,
          maintainState: true,
          child: AdBanner(key: ValueKey('ad-${_step.name}')),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0.06, 0),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(key: ValueKey(_step), child: content),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(Resume r) {
    return switch (_step) {
      GuideStep.welcome => _welcome(),
      GuideStep.goal => _choiceStep(
          tip: context
              .tr('Assim eu já deixo o modelo certo. Você pode trocar no fim.'),
          title: context.tr('Para que tipo de vaga é o currículo?'),
          choices: [
            _Choice(
                'Vaga no Brasil', Icons.flag_outlined, () => _pickGoal('br')),
            _Choice('Vaga por site ou robô (ATS)', Icons.smart_toy_outlined,
                () => _pickGoal('ats')),
            _Choice('Vaga no exterior (EUA, Europa)', Icons.public,
                () => _pickGoal('intl')),
            _Choice('Quero escolher o modelo agora', Icons.palette_outlined,
                () {
              _stylePickedEarly = true;
              _go(GuideStep.style);
            }),
          ],
        ),
      GuideStep.name => _textStep(
          tip: context
              .tr('Escreva do jeito que você quer que apareça no currículo.'),
          title: context.tr('Qual é o seu nome completo?'),
          fields: [
            _field(_name, 'Nome e sobrenome',
                icon: Icons.person_outline,
                caps: TextCapitalization.words,
                action: TextInputAction.done,
                onDone: _saveName),
          ],
          onNext: _saveName,
        ),
      GuideStep.headline => _textStep(
          tip: context
              .tr('Os robôs das empresas comparam isso com o nome da vaga.'),
          title: context.tr('Que tipo de trabalho você procura?'),
          fields: [
            _field(_headline, 'Ex.: Auxiliar administrativo',
                icon: Icons.work_outline,
                caps: TextCapitalization.sentences,
                action: TextInputAction.done,
                onDone: _saveHeadline),
          ],
          chips: [
            'Auxiliar administrativo',
            'Vendedor(a)',
            'Atendente',
            'Motorista',
            'Auxiliar de serviços gerais',
          ],
          onChip: (v) => setState(() => _headline.text = v),
          onNext: _saveHeadline,
        ),
      GuideStep.contact => _textStep(
          tip: context.tr('É por aqui que as empresas vão te chamar.'),
          title: context.tr('Como as empresas falam com você?'),
          fields: [
            _field(_phone, 'Telefone com DDD',
                icon: Icons.phone_outlined, keyboard: TextInputType.phone),
            _field(_email, 'E-mail',
                icon: Icons.email_outlined,
                keyboard: TextInputType.emailAddress,
                action: TextInputAction.done,
                onDone: _saveContact,
                mic: false),
          ],
          onNext: _saveContact,
        ),
      GuideStep.city => _textStep(
          tip: context
              .tr('Só a cidade. Não precisa escrever o endereço da sua casa.'),
          title: context.tr('Em qual cidade você mora?'),
          fields: [
            _field(_city, 'Cidade',
                icon: Icons.location_city_outlined,
                caps: TextCapitalization.words),
            _field(_state, 'Estado (sigla). Ex.: SP',
                icon: Icons.map_outlined,
                caps: TextCapitalization.characters,
                action: TextInputAction.done,
                onDone: _saveCity,
                mic: false),
          ],
          onNext: _saveCity,
        ),
      GuideStep.hasExperience => _choiceStep(
          tip: context.tr(
              'Pode ser carteira assinada, bico, estágio ou trabalho voluntário.'),
          title: context.tr('Você já trabalhou antes?'),
          choices: [
            _Choice('Sim, já trabalhei', Icons.thumb_up_alt_outlined,
                _startExperience),
            _Choice('Ainda não', Icons.sentiment_satisfied_outlined,
                () => _go(GuideStep.education)),
          ],
        ),
      GuideStep.experienceForm => _experienceForm(),
      GuideStep.moreExperience => _choiceStep(
          tip: context.tr(
              r.experiences.length == 1
                  ? 'Você já adicionou {n} trabalho.'
                  : 'Você já adicionou {n} trabalhos.',
              {'n': r.experiences.length}),
          title: context.tr('Quer adicionar outro trabalho?'),
          choices: [
            _Choice('Sim, adicionar outro', Icons.add_circle_outline,
                _startExperience),
            _Choice('Não, já está bom', Icons.check_circle_outline,
                () => _go(GuideStep.education)),
          ],
        ),
      GuideStep.education => _educationForm(),
      GuideStep.skills => _skillsStep(r),
      GuideStep.hasLanguage => _choiceStep(
          tip: context
              .tr('Inglês, espanhol... Isso é um ponto a mais no currículo.'),
          title: context.tr('Você fala outro idioma?'),
          choices: [
            _Choice('Sim, falo', Icons.translate,
                () => _go(GuideStep.languageForm)),
            _Choice(
                'Não', Icons.skip_next_outlined, () => _go(GuideStep.summary)),
          ],
        ),
      GuideStep.languageForm => _languageForm(),
      GuideStep.moreLanguage => _choiceStep(
          tip: context.tr('Idioma adicionado.'),
          title: context.tr('Quer adicionar mais um idioma?'),
          choices: [
            _Choice('Sim', Icons.add_circle_outline,
                () => _go(GuideStep.languageForm)),
            _Choice('Não, continuar', Icons.arrow_forward_rounded,
                () => _go(GuideStep.summary)),
          ],
        ),
      GuideStep.summary => _summaryStep(),
      GuideStep.style => _styleStep(r),
      GuideStep.done => _doneStep(r),
    };
  }

  // ---- peças comuns ----------------------------------------------------

  Widget _frame({
    required String tip,
    required String title,
    required List<Widget> children,
    String? nextLabel,
    VoidCallback? onNext,
    String? skipLabel,
    VoidCallback? onSkip,
  }) {
    final theme = Theme.of(context);
    // Teclado aberto (celular pequeno): rodapé compacto, para os botões não taparem o campo.
    final typing = _keyboardOpen;
    return Column(
      children: [
        Expanded(
          child: ListView(
            // Digitando, sobra espaço no fim da lista para o campo poder subir acima dos botões.
            padding: EdgeInsets.fromLTRB(20, 20, 20, typing ? 220 : 24),
            children: [
              _TutorBubble(tip),
              const SizedBox(height: 22),
              Text(
                title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 20),
              ...children,
              if (_error != null && _errorField == null) ...[
                const SizedBox(height: 14),
                _ErrorBox(_error!),
              ],
            ],
          ),
        ),
        if (onNext != null)
          Container(
            padding: typing
                ? const EdgeInsets.fromLTRB(20, 8, 20, 8)
                : const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              border: Border(
                top: BorderSide(
                    color: theme.colorScheme.outlineVariant
                        .withValues(alpha: 0.5)),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: Size.fromHeight(typing ? 56 : 64),
                      textStyle: _bt(context, 22, FontWeight.w800),
                    ),
                    onPressed: onNext,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            nextLabel ?? context.tr('Continuar'),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, size: 28),
                      ],
                    ),
                  ),
                ),
                if (onSkip != null && !typing)
                  TextButton(
                    onPressed: onSkip,
                    style: TextButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        textStyle: _bt(context, 18)),
                    child: Text(skipLabel ?? context.tr('Pular esta pergunta')),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _field(
    TextEditingController c,
    String label, {
    IconData? icon,
    TextCapitalization caps = TextCapitalization.none,
    TextInputType? keyboard,
    TextInputAction action = TextInputAction.next,
    VoidCallback? onDone,
    bool mic = true,
    int maxLines = 1,
  }) {
    final field = mic
        ? SpeechTextField(
            controller: c,
            labelText: context.tr(label),
            prefixIcon: icon,
            focusNode: _nodeOf(c),
            keyboardType: keyboard,
            textCapitalization: caps,
            textInputAction: maxLines > 1 ? TextInputAction.newline : action,
            maxLines: maxLines,
            minLines: maxLines > 1 ? maxLines : 1,
            style: const TextStyle(fontSize: 22),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            iconSize: 30,
            micSize: 56,
            digitsOnly: keyboard == TextInputType.phone,
            errorText: _errorField == c ? _error : null,
            onSubmitted: onDone == null ? null : (_) => onDone(),
          )
        : TextField(
            controller: c,
            focusNode: _nodeOf(c),
            keyboardType: keyboard ??
                (maxLines > 1 ? TextInputType.multiline : TextInputType.text),
            textCapitalization: caps,
            textInputAction: maxLines > 1 ? TextInputAction.newline : action,
            maxLines: maxLines,
            minLines: maxLines > 1 ? maxLines : 1,
            style: const TextStyle(fontSize: 22),
            onSubmitted: onDone == null ? null : (_) => onDone(),
            decoration: InputDecoration(
              labelText: context.tr(label),
              errorText: _errorField == c ? _error : null,
              errorMaxLines: 3,
              prefixIcon: icon == null ? null : Icon(icon, size: 28),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              alignLabelWithHint: maxLines > 1,
            ),
          );
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Theme(
        // Aviso de erro maior, para ler com facilidade.
        data: theme.copyWith(
          inputDecorationTheme: theme.inputDecorationTheme.copyWith(
            errorStyle: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.error),
          ),
        ),
        child: field,
      ),
    );
  }

  Widget _textStep({
    required String tip,
    required String title,
    required List<Widget> fields,
    required VoidCallback onNext,
    List<String>? chips,
    ValueChanged<String>? onChip,
  }) {
    return _frame(
      tip: tip,
      title: title,
      onNext: onNext,
      children: [
        ...fields,
        if (chips != null) ...[
          Text(context.tr('Ou toque em uma sugestão:'),
              style: TextStyle(fontSize: 18)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final c in chips)
                ActionChip(
                  label:
                      Text(context.tr(c), style: const TextStyle(fontSize: 18)),
                  padding: const EdgeInsets.all(10),
                  onPressed: () => onChip?.call(context.tr(c)),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _choiceStep({
    required String tip,
    required String title,
    required List<_Choice> choices,
  }) {
    return _frame(
      tip: tip,
      title: title,
      children: [
        for (var i = 0; i < choices.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _BigChoice(choice: choices[i], primary: i == 0),
          ),
      ],
    );
  }

  Widget _welcome() {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            children: [
              Center(
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFF1E3FFF), Color(0xFF6D28D9)]),
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: const Icon(Icons.waving_hand_rounded,
                      color: Colors.white, size: 58),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                context.tr('Vamos montar seu currículo juntos!'),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 30, fontWeight: FontWeight.w800, height: 1.2),
              ),
              const SizedBox(height: 18),
              _Bullet(Icons.looks_one_outlined,
                  'Eu faço uma pergunta de cada vez.'),
              _Bullet(Icons.touch_app_outlined,
                  'Você responde e toca no botão grande para continuar.'),
              _Bullet(Icons.mic_none,
                  'Não gosta de digitar? Toque no microfone e fale.'),
              _Bullet(Icons.save_outlined,
                  'Tudo é salvo sozinho. Pode parar e voltar depois.'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(68),
              textStyle: _bt(context, 24, FontWeight.w800),
            ),
            onPressed: () => _go(GuideStep.goal),
            child: Text(context.tr('Vamos começar')),
          ),
        ),
      ],
    );
  }

  // ---- etapas com formulário -------------------------------------------

  Widget _experienceForm() {
    return _frame(
      tip: context.tr(
          'Comece pelo trabalho mais recente. Pode adicionar outros depois.'),
      title: context.tr('Conte sobre esse trabalho'),
      nextLabel: context.tr('Salvar trabalho'),
      onNext: _saveExperience,
      children: [
        _field(_company, 'Nome da empresa',
            icon: Icons.business_outlined, caps: TextCapitalization.words),
        _field(_role, 'Seu cargo ou função',
            icon: Icons.badge_outlined, caps: TextCapitalization.sentences),
        _Label('Quando você começou?'),
        _MonthYear(
          month: _expStartMonth,
          year: _expStartYear,
          onChanged: (m, y) => setState(() {
            _expStartMonth = m;
            _expStartYear = y;
          }),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.tr('Trabalho aqui até hoje'),
              style: TextStyle(fontSize: 20)),
          value: _expCurrent,
          onChanged: (v) => setState(() => _expCurrent = v),
        ),
        if (!_expCurrent) ...[
          _Label('Quando você saiu?'),
          _MonthYear(
            month: _expEndMonth,
            year: _expEndYear,
            onChanged: (m, y) => setState(() {
              _expEndMonth = m;
              _expEndYear = y;
            }),
          ),
        ],
        const SizedBox(height: 18),
        _field(_desc, 'O que você fazia? (uma coisa por linha)',
            icon: Icons.notes, caps: TextCapitalization.sentences, maxLines: 5),
        Text(
          context.tr('Ex.: Atendia clientes no balcão\nOrganizava o estoque'),
          style: TextStyle(
              fontSize: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _educationForm() {
    const levels = [
      'Ensino Fundamental',
      'Ensino Médio',
      'Curso Técnico',
      'Graduação',
      'Pós-graduação',
    ];
    final needsCourse = _eduLevel == 'Curso Técnico' ||
        _eduLevel == 'Graduação' ||
        _eduLevel == 'Pós-graduação';
    return _frame(
      tip: context
          .tr('Mesmo que seja o ensino médio, coloque. As empresas pedem.'),
      title: context.tr('Até onde você estudou?'),
      onNext: _saveEducation,
      onSkip: () => _go(GuideStep.skills),
      skipLabel: context.tr('Pular esta pergunta'),
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final l in levels)
              ChoiceChip(
                label:
                    Text(context.tr(l), style: const TextStyle(fontSize: 19)),
                padding: const EdgeInsets.all(12),
                selected: _eduLevel == l,
                onSelected: (_) => setState(() {
                  _eduLevel = l;
                  _error = null;
                  _errorField = null;
                }),
              ),
          ],
        ),
        const SizedBox(height: 20),
        _field(_school, 'Nome da escola ou faculdade',
            icon: Icons.school_outlined, caps: TextCapitalization.words),
        if (needsCourse)
          _field(_course, 'Qual curso?',
              icon: Icons.menu_book_outlined, caps: TextCapitalization.words),
        _Label('Ano que começou'),
        _YearDropdown(
          year: _eduStartYear,
          onChanged: (y) => setState(() => _eduStartYear = y),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.tr('Ainda estou estudando'),
              style: TextStyle(fontSize: 20)),
          value: _eduCurrent,
          onChanged: (v) => setState(() => _eduCurrent = v),
        ),
        if (!_eduCurrent) ...[
          _Label('Ano que terminou'),
          _YearDropdown(
            year: _eduEndYear,
            onChanged: (y) => setState(() => _eduEndYear = y),
          ),
        ],
      ],
    );
  }

  Widget _skillsStep(Resume r) {
    return _frame(
      tip: context
          .tr('Toque nas que combinam com você. Toque de novo para tirar.'),
      title: context.tr('O que você sabe fazer bem?'),
      onNext: () => _go(GuideStep.hasLanguage),
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final s in {
              ...GuidedHelpers.skillSuggestions.map(context.tr),
              ...r.skills.map((e) => e.name)
            })
              FilterChip(
                label: Text(s, style: const TextStyle(fontSize: 19)),
                padding: const EdgeInsets.all(12),
                selected: _hasSkill(s),
                showCheckmark: true,
                onSelected: (_) {
                  _toggleSkill(s);
                  setState(() {});
                },
              ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SpeechTextField(
                controller: _skill,
                labelText: context.tr('Outra habilidade'),
                style: const TextStyle(fontSize: 22),
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                maxLines: 1,
                onSubmitted: (_) => _addTypedSkill(),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                iconSize: 30,
                micSize: 56,
              ),
            ),
            const SizedBox(width: 10),
            IconButton.filled(
              tooltip: context.tr('Adicionar'),
              iconSize: 32,
              style: IconButton.styleFrom(minimumSize: const Size(64, 64)),
              onPressed: _addTypedSkill,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    );
  }

  Widget _languageForm() {
    const names = [
      'Inglês',
      'Espanhol',
      'Francês',
      'Italiano',
      'Alemão',
      'Outro'
    ];
    final levels = {
      'Básico': LanguageProficiency.basic,
      'Intermediário': LanguageProficiency.intermediate,
      'Avançado': LanguageProficiency.advanced,
      'Fluente': LanguageProficiency.fluent,
    };
    return _frame(
      tip: context.tr('Primeiro escolha o idioma. Depois toque no seu nível.'),
      title: context.tr('Qual idioma você fala?'),
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final n in names)
              ChoiceChip(
                label:
                    Text(context.tr(n), style: const TextStyle(fontSize: 20)),
                padding: const EdgeInsets.all(12),
                selected: _langName == n,
                onSelected: (_) => setState(() {
                  _langName = n;
                  _error = null;
                  _errorField = null;
                }),
              ),
          ],
        ),
        if (_langName == 'Outro') ...[
          const SizedBox(height: 16),
          _field(_otherLang, 'Qual idioma?',
              icon: Icons.translate, caps: TextCapitalization.words),
        ],
        const SizedBox(height: 22),
        _Label('Qual é o seu nível? (toque para salvar)'),
        for (final e in levels.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(60),
                textStyle: _bt(context, 21, FontWeight.w700),
              ),
              onPressed: () => _saveLanguage(e.value),
              child: Text(context.tr(e.key)),
            ),
          ),
        TextButton(
          onPressed: () => _go(GuideStep.summary),
          style: TextButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              textStyle: _bt(context, 18)),
          child: Text(context.tr('Cancelar e continuar')),
        ),
      ],
    );
  }

  Widget _summaryStep() {
    return _frame(
      tip: context.tr(
          'É um parágrafo curto sobre você. O botão abaixo escreve um para você.'),
      title: context.tr('Quer um resumo sobre você?'),
      nextLabel: context.tr('Continuar'),
      onNext: _saveSummary,
      onSkip: () {
        _go(GuideStep.style);
      },
      skipLabel: context.tr('Pular esta pergunta'),
      children: [
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(64),
            textStyle: _bt(context, 21, FontWeight.w700),
          ),
          onPressed: _writeSummaryForMe,
          icon: const Icon(Icons.auto_awesome, size: 28),
          label: Text(context.tr('Escrever para mim')),
        ),
        const SizedBox(height: 18),
        _field(_summary, 'Seu resumo',
            icon: Icons.flag_outlined,
            caps: TextCapitalization.sentences,
            maxLines: 6),
        Text(context.tr('Você pode mudar o texto como quiser.'),
            style: TextStyle(fontSize: 17)),
      ],
    );
  }

  Widget _styleStep(Resume r) {
    final info = TemplateCatalog.byId(r.style.templateId);
    return _frame(
      tip: context
          .tr('Deslize para o lado e toque no modelo que você mais gostou.'),
      title: context.tr('Escolha o modelo do currículo'),
      nextLabel:
          context.tr(_stylePickedEarly ? 'Continuar' : 'Ver meu currículo'),
      onNext: () {
        if (_stylePickedEarly) {
          _stylePickedEarly = false;
          _go(GuideStep.name);
        } else {
          _go(GuideStep.done);
        }
      },
      children: [
        TemplatePicker(
          selectedId: r.style.templateId,
          color: Color(r.style.primaryColor),
          thumbWidth: 92,
          ownColors: false,
          onSelected: _pickStyle,
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              info.atsFriendly ? Icons.verified_outlined : Icons.info_outline,
              size: 26,
              color: info.atsFriendly ? const Color(0xFF16A34A) : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${context.tr(info.name)}: ${context.tr(info.description)}',
                style: const TextStyle(fontSize: 18, height: 1.3),
              ),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.tr('Formato internacional'),
              style: const TextStyle(fontSize: 20)),
          subtitle: Text(
              context.tr(
                  'Para vagas nos EUA, Canadá e Europa: sem foto e só com a cidade.'),
              style: const TextStyle(fontSize: 16)),
          value: r.style.international,
          onChanged: (v) => _n.updateStyle(r.style.copyWith(international: v)),
        ),
        if (info.atsFriendly) ...[
          const SizedBox(height: 8),
          Text(
            context.tr(
                'Marcado com ATS = fácil de ser lido pelos sistemas das empresas.'),
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ],
    );
  }

  Widget _doneStep(Resume r) {
    final theme = Theme.of(context);
    final report = AtsAnalyzer.analyze(r, lang: context.lang);
    // Conteúdo e botões rolam juntos: em celular pequeno ou com fonte grande os botões
    // não ficam fixos tapando o cartão da nota. Em tela grande os botões ficam no pé.
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
            child: Column(
              children: [
                Center(
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: const BoxDecoration(
                      color: Color(0xFF16A34A),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_rounded,
                        color: Colors.white, size: 72),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  context.tr('Parabéns! Seu currículo está pronto.'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 30, fontWeight: FontWeight.w800, height: 1.2),
                ),
                const SizedBox(height: 18),
                AtsScoreCard(
                  report: report,
                  onTap: () => AtsSheet.show(context, report),
                ),
                const SizedBox(height: 14),
                Text(
                  context.tr(
                      'Toque em "Ver e baixar" para conferir e salvar o PDF. '
                      'Um anúncio rápido abre antes do download.'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, height: 1.3),
                ),
                const SizedBox(height: 24),
                const Spacer(),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(68),
                    textStyle: _bt(context, 23, FontWeight.w800),
                  ),
                  onPressed: () => context.go('/preview'),
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 30),
                  label: Text(context.tr('Ver e baixar')),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    textStyle: _bt(context, 19),
                  ),
                  onPressed: () => context.go('/edit'),
                  child: Text(context.tr('Revisar ou mudar')),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---- widgets de apoio ----------------------------------------------------

class _Choice {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _Choice(this.label, this.icon, this.onTap);
}

class _BigChoice extends StatelessWidget {
  final _Choice choice;
  final bool primary;
  const _BigChoice({required this.choice, required this.primary});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = primary ? scheme.primary : scheme.surface;
    final fg = primary ? scheme.onPrimary : scheme.primary;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: choice.onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          constraints: const BoxConstraints(minHeight: 84),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border:
                primary ? null : Border.all(color: scheme.primary, width: 2.5),
          ),
          child: Row(
            children: [
              Icon(choice.icon, size: 36, color: fg),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  context.tr(choice.label),
                  style: TextStyle(
                      fontSize: 23, fontWeight: FontWeight.w800, color: fg),
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 34, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}

/// Balão do "tutor": explica em uma frase o que fazer.
class _TutorBubble extends StatelessWidget {
  final String text;
  const _TutorBubble(this.text);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: scheme.primary,
            child: Icon(Icons.support_agent_rounded,
                color: scheme.onPrimary, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                context.tr(text),
                style: TextStyle(
                  fontSize: 19,
                  height: 1.3,
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String text;
  const _ErrorBox(this.text);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: scheme.onErrorContainer, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text,
                  style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w600,
                      color: scheme.onErrorContainer)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final IconData icon;
  final String text;
  _Bullet(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Text(context.tr(text),
                style: const TextStyle(fontSize: 20, height: 1.3)),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  _Label(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(context.tr(text),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
      );
}

const _months = [
  'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho', 'Julho', //
  'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
];

class _MonthYear extends StatelessWidget {
  final int month;
  final int year;
  final void Function(int month, int year) onChanged;
  const _MonthYear(
      {required this.month, required this.year, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: DropdownButtonFormField<int>(
            value: month,
            isExpanded: true,
            style:
                _bt(context, 20, null, Theme.of(context).colorScheme.onSurface),
            items: [
              for (var i = 1; i <= 12; i++)
                DropdownMenuItem(
                    value: i, child: Text(context.tr(_months[i - 1]))),
            ],
            onChanged: (v) => onChanged(v ?? month, year),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child:
              _YearDropdown(year: year, onChanged: (y) => onChanged(month, y)),
        ),
      ],
    );
  }
}

class _YearDropdown extends StatelessWidget {
  final int year;
  final ValueChanged<int> onChanged;
  const _YearDropdown({required this.year, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().year;
    return DropdownButtonFormField<int>(
      value: year,
      isExpanded: true,
      style: _bt(context, 20, null, Theme.of(context).colorScheme.onSurface),
      items: [
        for (var y = now + 5; y >= now - 70; y--)
          DropdownMenuItem(value: y, child: Text('$y')),
      ],
      onChanged: (v) => onChanged(v ?? year),
    );
  }
}

/// Estilo grande que herda a fonte do tema (estilos de botão não herdam sozinhos).
TextStyle _bt(BuildContext context, double size,
        [FontWeight? weight, Color? color]) =>
    Theme.of(context)
        .textTheme
        .bodyLarge!
        .copyWith(fontSize: size, fontWeight: weight, color: color);
