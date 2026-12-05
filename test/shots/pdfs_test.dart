import 'dart:io';
import 'package:curriculofacil/core/services/pdf/pdf_generator_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import '../support/sample.dart';
import '../support/screenshot.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final ids = Platform.environment['TEMPLATES']?.split(',') ??
      ['ats', 'modern', 'executive', 'creative', 'classic', 'minimalist'];
  for (final id in ids) {
    test('pdf $id', () async {
      final bytes = await PdfGeneratorService()
          .generate(sampleResume(templateId: id), format: PdfPageFormat.a4);
      final f = File('$shotsDir/pdf_$id.pdf');
      await f.create(recursive: true);
      await f.writeAsBytes(bytes);
    });
  }
}
