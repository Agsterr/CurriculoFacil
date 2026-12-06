import 'package:curriculofacil/features/resume/presentation/pages/education_form_page.dart';
import 'package:curriculofacil/features/resume/presentation/pages/education_list_page.dart';
import 'package:curriculofacil/features/resume/presentation/pages/experience_form_page.dart';
import 'package:curriculofacil/features/resume/presentation/pages/experience_list_page.dart';
import 'package:curriculofacil/features/resume/presentation/pages/language_list_page.dart';
import 'package:curriculofacil/features/resume/presentation/pages/personal_data_page.dart';
import 'package:curriculofacil/features/resume/presentation/pages/skill_list_page.dart';
import 'package:curriculofacil/features/resume/presentation/pages/home_page.dart';
import 'package:curriculofacil/features/resume/presentation/pages/attachments_page.dart';
import 'package:curriculofacil/features/resume/presentation/pages/resume_import_page.dart';
import 'package:curriculofacil/services/curriculo_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import '../support/sample.dart';
import '../support/screenshot.dart';

/// Capturas das telas de edição (360 dp): SHOTS_DIR=<pasta> flutter test test/shots/formularios_test.dart
void main() {
  setUpAll(loadRealFonts);
  final cur = [
    currentCurriculoServiceProvider.overrideWith(() => FakeCurrent(sampleResume(templateId: 'executive'))),
  ];
  final vazio = [
    currentCurriculoServiceProvider.overrideWith(() => FakeCurrent(sampleResume(full: false))),
  ];
  const size = Size(360, 760);
  final telas = <String, (Widget, List<Override>)>{
    'f_editor': (const HomePage(), cur),
    'f_editor_vazio': (const HomePage(), vazio),
    'f_dados': (const PersonalDataPage(), cur),
    'f_exp_lista': (const ExperienceListPage(), cur),
    'f_exp_vazia': (const ExperienceListPage(), vazio),
    'f_exp_form': (const ExperienceFormPage(), cur),
    'f_edu_lista': (const EducationListPage(), cur),
    'f_edu_form': (const EducationFormPage(), cur),
    'f_hab': (const SkillListPage(), cur),
    'f_idiomas': (const LanguageListPage(), cur),
    'f_anexos': (const AttachmentsPage(), cur),
    'f_importar': (const ResumeImportPage(), cur),
  };
  telas.forEach((nome, t) {
    testWidgets(nome, (tester) async {
      await shot(tester, nome, t.$1, overrides: t.$2, size: size);
    });
  });
}
