import 'dart:io';
import 'package:curriculofacil/core/services/pdf/pdf_generator_service.dart';
import 'package:curriculofacil/models/curriculo_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import '../support/sample.dart';
import '../support/screenshot.dart';

/// Currículo longo (várias páginas), com foto, moldura e destaque de rascunho.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final ids = ['ats', 'modern', 'executive', 'creative', 'classic', 'minimalist'];
  for (final id in ids) {
    test('longo $id', () async {
      final photo = File('$shotsDir/foto.png');
      await photo.create(recursive: true);
      final im = img.Image(width: 200, height: 200);
      img.fill(im, color: img.ColorRgb8(240, 170, 90));
      img.fillCircle(im, x: 100, y: 80, radius: 45, color: img.ColorRgb8(120, 70, 40));
      img.fillCircle(im, x: 100, y: 200, radius: 80, color: img.ColorRgb8(60, 90, 140));
      await photo.writeAsBytes(img.encodePng(im));

      final base = sampleResume(templateId: id, primaryColor: 0xFF0E7C66);
      final exps = [
        for (var i = 0; i < 9; i++)
          Experience(
            id: 'x$i',
            company: 'Empresa Número $i de Tecnologia e Serviços S.A.',
            role: 'Analista de Sistemas Pleno ${i + 1}',
            startDate: DateTime(2010 + i, 1),
            endDate: DateTime(2011 + i, 6),
            isConfirmed: i != 2,
            description: '- Implantei rotinas de integração entre sistemas legados.\n'
                '- Reduzi em 30% o tempo de fechamento mensal.\n'
                '- Treinei equipes de atendimento em novos processos.\n'
                '- Documentei fluxos e criei painéis de acompanhamento.',
          ),
      ];
      final r = base.copyWith(
        experiences: exps,
        skills: [
          for (var i = 0; i < 24; i++) Skill(id: 's$i', name: 'Habilidade $i'),
        ],
        personalData: base.personalData.copyWith(photoPath: photo.path),
        style: base.style.copyWith(
          frameType: id == 'classic' ? 'box' : (id == 'minimalist' ? 'side' : 'none'),
        ),
      );
      final bytes = await PdfGeneratorService()
          .generate(r, format: PdfPageFormat.a4, showDraftIndications: true);
      await File('$shotsDir/long_$id.pdf').writeAsBytes(bytes);
    });
  }
}
