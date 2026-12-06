import 'package:curriculofacil/models/curriculo_model.dart';
import 'package:curriculofacil/services/curriculo_service.dart';

/// Currículo de exemplo (completo) para testes e capturas de tela.
Resume sampleResume({
  String templateId = 'modern',
  int primaryColor = 0xFF1E5EFF,
  bool full = true,
  String language = 'pt',
  bool international = false,
}) {
  return Resume(
    id: 'r1',
    title: 'Currículo Desenvolvedor',
    professionalObjective: '',
    personalData: PersonalData(
      fullName: 'Mariana Souza Almeida',
      email: 'mariana.almeida@email.com',
      phone: '(11) 98765-4321',
      street: 'Rua das Acácias',
      number: '120',
      neighborhood: 'Jardim Paulista',
      city: 'São Paulo',
      state: 'SP',
      linkedinUrl: 'linkedin.com/in/marianaalmeida',
      portfolioUrl: 'marianaalmeida.dev',
      professionalObjective: full
          ? 'Desenvolvedora de software com 6 anos de experiência em aplicativos '
              'móveis e sistemas web. Foco em entregar produtos simples de usar, '
              'com código limpo e resultados mensuráveis.'
          : '',
    ),
    experiences: full
        ? [
            Experience(
              id: 'e1',
              company: 'Banco Horizonte',
              role: 'Desenvolvedora Mobile Sênior',
              startDate: DateTime(2022, 3),
              isCurrent: true,
              description: 'Liderei a reescrita do aplicativo em Flutter, reduzindo o tempo '
                  'de abertura em 40%. Mentoria de 4 desenvolvedores juniores e '
                  'integração com APIs de pagamento.',
            ),
            Experience(
              id: 'e2',
              company: 'Loja Digital Ltda.',
              role: 'Desenvolvedora Full Stack',
              startDate: DateTime(2019, 2),
              endDate: DateTime(2022, 2),
              description: 'Criação do catálogo online e do painel administrativo. '
                  'Aumento de 25% nas vendas pelo celular.',
            ),
            Experience(
              id: 'e3',
              company: 'Estúdio Pixel',
              role: 'Estagiária de Desenvolvimento',
              startDate: DateTime(2018, 1),
              endDate: DateTime(2019, 1),
              description: 'Manutenção de sites e suporte ao time de design.',
            ),
          ]
        : const [],
    education: full
        ? [
            Education(
              id: 'd1',
              institution: 'Universidade de São Paulo',
              degree: 'Bacharelado',
              fieldOfStudy: 'Ciência da Computação',
              startDate: DateTime(2014, 2),
              endDate: DateTime(2018, 12),
            ),
          ]
        : const [],
    skills: full
        ? const [
            Skill(id: 's1', name: 'Flutter'),
            Skill(id: 's2', name: 'Dart'),
            Skill(id: 's3', name: 'Java'),
            Skill(id: 's4', name: 'PostgreSQL'),
            Skill(id: 's5', name: 'Git'),
            Skill(id: 's6', name: 'Liderança'),
          ]
        : const [],
    languages: full
        ? const [
            Language(id: 'l1', name: 'Português', proficiency: LanguageProficiency.native),
            Language(id: 'l2', name: 'Inglês', proficiency: LanguageProficiency.advanced),
          ]
        : const [],
    style: ResumeStyle(templateId: templateId, primaryColor: primaryColor, language: language, international: international),
    createdAt: DateTime(2026, 11, 1),
    updatedAt: DateTime(2026, 12, 3),
  );
}

class FakeCurrent extends CurrentCurriculoService {
  FakeCurrent(this.initial);
  final Resume? initial;
  @override
  Resume? build() => initial;
}

class FakeList extends CurriculoListService {
  FakeList(this.items);
  final List<Resume> items;
  @override
  Future<List<Resume>> build() async => items;
}
