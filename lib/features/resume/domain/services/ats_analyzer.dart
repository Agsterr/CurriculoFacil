import '../../../../core/l10n/tr.dart';
import '../../../../core/services/pdf/template_catalog.dart';
import '../../../../models/curriculo_model.dart';

enum AtsStatus { ok, warning, problem }

class AtsCheck {
  final AtsStatus status;
  final String title;
  final String tip;
  const AtsCheck(this.status, this.title, this.tip);
}

class AtsReport {
  final int score;
  final List<AtsCheck> checks;
  final AppLang lang;
  const AtsReport(this.score, this.checks, [this.lang = AppLang.pt]);

  String get label => trLang(
      lang,
      score >= 85
          ? 'Excelente'
          : score >= 65
              ? 'Bom'
              : score >= 40
                  ? 'Pode melhorar'
                  : 'Precisa de ajustes');

  List<AtsCheck> get pending => checks.where((c) => c.status != AtsStatus.ok).toList();
}

/// Avalia o currículo como um robô de seleção (ATS) faria: contato legível,
/// resumo, experiências com resultados, palavras-chave e layout simples.
class AtsAnalyzer {
  static AtsReport analyze(Resume r, {AppLang lang = AppLang.pt}) {
    final p = r.personalData;
    final objective = p.professionalObjective.trim().isNotEmpty
        ? p.professionalObjective.trim()
        : r.professionalObjective.trim();
    final checks = <AtsCheck>[];
    var points = 0.0;

    void add(AtsStatus s, double weight, String title, String tip, [Map<String, Object?>? args]) {
      checks.add(AtsCheck(s, trLang(lang, title), trLang(lang, tip, args)));
      points += switch (s) {
        AtsStatus.ok => weight,
        AtsStatus.warning => weight * 0.5,
        AtsStatus.problem => 0,
      };
    }

    // Contato (15)
    final hasContact =
        p.fullName.trim().isNotEmpty && p.email.trim().isNotEmpty && p.phone.trim().isNotEmpty;
    add(
      hasContact ? AtsStatus.ok : AtsStatus.problem,
      15,
      'Nome, e-mail e telefone',
      hasContact
          ? 'Contato completo.'
          : 'Preencha nome, e-mail e telefone: sem eles o robô não consegue te achar.',
    );

    // Cargo (10)
    final hasHeadline = (p.headline?.trim().isNotEmpty ?? false);
    add(
      hasHeadline ? AtsStatus.ok : AtsStatus.warning,
      10,
      'Cargo abaixo do nome',
      hasHeadline
          ? 'Cargo informado.'
          : 'Informe o cargo que você busca (ex.: "Auxiliar Administrativo"). Os robôs comparam com o título da vaga.',
    );

    // Resumo (15)
    final len = objective.length;
    add(
      len >= 120 && len <= 600
          ? AtsStatus.ok
          : len == 0
              ? AtsStatus.problem
              : AtsStatus.warning,
      15,
      'Resumo profissional',
      len == 0
          ? 'Escreva 2 ou 3 frases sobre você, com suas principais áreas e anos de experiência.'
          : len < 120
              ? 'Resumo curto: acrescente áreas de atuação e conquistas (mínimo ~120 letras).'
              : len > 600
                  ? 'Resumo longo: deixe em até 4 frases.'
                  : 'Resumo com bom tamanho.',
    );

    // Experiência (20)
    if (r.experiences.isEmpty) {
      add(AtsStatus.problem, 20, 'Experiência profissional',
          'Adicione empregos, estágios ou trabalhos voluntários.');
    } else {
      final detailed = r.experiences.where((e) => e.description.trim().length >= 60).length;
      add(
        detailed == r.experiences.length ? AtsStatus.ok : AtsStatus.warning,
        20,
        'Experiências detalhadas',
        detailed == r.experiences.length
            ? 'Todas as experiências têm descrição.'
            : 'Descreva o que você fazia em cada cargo, com verbos de ação (liderei, criei, reduzi).',
      );
    }

    // Resultados com números (10)
    final numbers = RegExp(r'\d');
    final withNumbers = r.experiences.where((e) => numbers.hasMatch(e.description)).length;
    add(
      withNumbers > 0 ? AtsStatus.ok : AtsStatus.warning,
      10,
      'Resultados com números',
      withNumbers > 0
          ? 'Há resultados mensuráveis.'
          : 'Use números: "aumentei as vendas em 20%", "atendi 50 clientes por dia".',
    );

    // Habilidades (15)
    final skills = r.skills.length;
    add(
      skills >= 5
          ? AtsStatus.ok
          : skills == 0
              ? AtsStatus.problem
              : AtsStatus.warning,
      15,
      'Palavras-chave (habilidades)',
      skills >= 5
          ? '{n} habilidades listadas.'
          : 'Liste pelo menos 5 habilidades usando as palavras que aparecem na vaga.',
      {'n': skills},
    );

    // Formação (5)
    add(
      r.education.isNotEmpty ? AtsStatus.ok : AtsStatus.warning,
      5,
      'Formação',
      r.education.isNotEmpty
          ? 'Formação informada.'
          : 'Informe sua escolaridade, mesmo que seja o ensino médio.',
    );

    // Layout (10)
    final info = TemplateCatalog.byId(r.style.templateId);
    final photo = r.style.showPhoto && !r.style.international && info.usesPhoto && (p.photoPath?.isNotEmpty ?? false);
    final layoutStatus = !info.atsFriendly
        ? AtsStatus.warning
        : photo
            ? AtsStatus.warning
            : AtsStatus.ok;
    add(
      layoutStatus,
      10,
      'Layout lido por robôs',
      !info.atsFriendly
          ? 'O estilo "{name}" usa colunas e enfeites que alguns ATS leem fora de ordem. Para vagas online, prefira "ATS", "Clássico" ou "Minimalista".'
          : photo
              ? 'Robôs ignoram foto e alguns recrutadores preferem sem. Desligue a foto em Personalizar para vagas online.'
              : 'Layout simples, em ordem de leitura.',
      {'name': trLang(lang, info.name)},
    );

    // Mercado (5): vagas no exterior pedem currículo sem foto, idade ou endereço completo.
    if (r.style.international) {
      add(AtsStatus.ok, 5, 'Formato internacional',
          'Sem foto e só com a cidade, como pedem EUA, Canadá e Reino Unido. Use números nos resultados (ex.: "aumentei as vendas em 30%").');
    } else if (lang != AppLang.pt || r.style.language != 'pt') {
      add(AtsStatus.warning, 5, 'Formato internacional',
          'Para vagas no exterior (EUA, Canadá, Reino Unido), ative "Formato internacional" em Personalizar: tira a foto e o endereço completo.');
    }

    return AtsReport(points.round().clamp(0, 100), checks, lang);
  }
}
