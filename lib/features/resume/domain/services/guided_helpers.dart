import '../../../../models/curriculo_model.dart';

/// Textos de apoio do modo passo a passo.
class GuidedHelpers {
  static const skillSuggestions = [
    'Comunicação',
    'Trabalho em equipe',
    'Atendimento ao cliente',
    'Organização',
    'Pontualidade',
    'Informática básica',
    'Vendas',
    'Liderança',
    'Resolução de problemas',
    'Excel',
  ];

  /// Escreve um resumo simples com os dados que a pessoa já informou.
  static String draftSummary(Resume r, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final p = r.personalData;
    final headline = (p.headline ?? '').trim();
    final skills = r.skills.map((s) => s.name.trim()).where((s) => s.isNotEmpty).take(3).toList();

    final parts = <String>[];

    final years = _yearsOfExperience(r, today);
    final area = headline.isEmpty ? 'Profissional' : headline;
    if (years >= 1) {
      parts.add('$area com $years ${years == 1 ? 'ano' : 'anos'} de experiência.');
    } else if (r.experiences.isNotEmpty) {
      parts.add('$area com experiência em ${r.experiences.first.company.trim()}.');
    } else {
      parts.add('$area em busca da primeira oportunidade.');
    }

    if (skills.isNotEmpty) {
      parts.add('Habilidades em ${_join(skills)}.');
    }
    parts.add('Pessoa responsável, dedicada e com vontade de aprender, '
        'pronta para contribuir com os resultados da empresa.');
    return parts.join(' ');
  }

  static int _yearsOfExperience(Resume r, DateTime today) {
    if (r.experiences.isEmpty) return 0;
    var months = 0;
    for (final e in r.experiences) {
      final end = e.isCurrent ? today : (e.endDate ?? today);
      final m = (end.year - e.startDate.year) * 12 + end.month - e.startDate.month;
      if (m > 0) months += m;
    }
    return months ~/ 12;
  }

  static String _join(List<String> items) {
    if (items.length == 1) return items.first;
    return '${items.sublist(0, items.length - 1).join(', ')} e ${items.last}';
  }
}
