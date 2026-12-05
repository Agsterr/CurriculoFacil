import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import '../../../../models/curriculo_model.dart';
import '../template_catalog.dart';

abstract class ResumeTemplate {
  TemplateInfo get info;
  String get id => info.id;
  String get name => info.name;

  /// [showDraftIndications] destaca em amarelo os itens não confirmados.
  Future<Uint8List> generate(
    Resume resume,
    PdfPageFormat format, {
    bool showDraftIndications = false,
  });
}
