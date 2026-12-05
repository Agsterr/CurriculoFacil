import 'package:flutter/material.dart';

/// Metadados de cada estilo de currículo (usados pela galeria e pelo gerador).
class TemplateInfo {
  final String id;
  final String name;
  final String description;

  /// Layout simples, em uma coluna, que os robôs de seleção (ATS) leem sem erro.
  final bool atsFriendly;
  final bool usesPhoto;
  final bool supportsFrame;
  final IconData icon;

  /// Cor sugerida ao escolher o estilo.
  final int suggestedColor;

  const TemplateInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.suggestedColor,
    this.atsFriendly = false,
    this.usesPhoto = false,
    this.supportsFrame = false,
  });
}

class TemplateCatalog {
  TemplateCatalog._();

  static const ats = TemplateInfo(
    id: 'ats',
    name: 'ATS',
    description: 'Uma coluna, sem fotos nem enfeites. Feito para ser lido por '
        'robôs de seleção e por IA.',
    icon: Icons.smart_toy_outlined,
    suggestedColor: 0xFF1F2937,
    atsFriendly: true,
  );
  static const modern = TemplateInfo(
    id: 'modern',
    name: 'Moderno',
    description: 'Barra lateral colorida com foto, contato e habilidades.',
    icon: Icons.view_sidebar_outlined,
    suggestedColor: 0xFF1E5EFF,
    usesPhoto: true,
  );
  static const executive = TemplateInfo(
    id: 'executive',
    name: 'Executivo',
    description: 'Cabeçalho em destaque e seções limpas. Passa seriedade.',
    icon: Icons.business_center_outlined,
    suggestedColor: 0xFF0F3D63,
    atsFriendly: true,
    usesPhoto: true,
  );
  static const creative = TemplateInfo(
    id: 'creative',
    name: 'Criativo',
    description: 'Linha do tempo, cores vivas e foto redonda. Para se destacar.',
    icon: Icons.palette_outlined,
    suggestedColor: 0xFF7C3AED,
    usesPhoto: true,
  );
  static const classic = TemplateInfo(
    id: 'classic',
    name: 'Clássico',
    description: 'Letra com serifa e layout tradicional em uma coluna.',
    icon: Icons.menu_book_outlined,
    suggestedColor: 0xFF1E3A8A,
    atsFriendly: true,
    usesPhoto: true,
    supportsFrame: true,
  );
  static const minimalist = TemplateInfo(
    id: 'minimalist',
    name: 'Minimalista',
    description: 'Muito espaço em branco e datas na lateral. Elegante e leve.',
    icon: Icons.crop_portrait_outlined,
    suggestedColor: 0xFF111827,
    atsFriendly: true,
    supportsFrame: true,
  );

  static const all = [ats, modern, executive, creative, classic, minimalist];

  static TemplateInfo byId(String id) => all.firstWhere((t) => t.id == id, orElse: () => ats);
}
