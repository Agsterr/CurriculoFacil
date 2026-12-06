import 'package:curriculofacil/core/l10n/tr.dart';
import 'package:flutter/material.dart';
import '../../../../core/services/pdf/template_catalog.dart';

/// Miniatura desenhada de cada estilo (folha A4 em escala), na cor escolhida.
class TemplateThumbnail extends StatelessWidget {
  final String templateId;
  final Color color;
  final double width;

  const TemplateThumbnail({
    super.key,
    required this.templateId,
    required this.color,
    this.width = 84,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: width * 1.414,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(painter: _ThumbPainter(templateId, color)),
    );
  }
}

class _ThumbPainter extends CustomPainter {
  _ThumbPainter(this.id, this.color);
  final String id;
  final Color color;

  static const _gray = Color(0xFFD5DAE0);
  static const _dark = Color(0xFF3B434C);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fill = Paint()..style = PaintingStyle.fill;

    void bar(double x, double y, double len, {Color? c, double t = 0.012}) {
      fill.color = c ?? _gray;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x * w, y * h, len * w, t * h),
          Radius.circular(h * 0.006),
        ),
        fill,
      );
    }

    void block(double x, double y, double len, int lines, {double gap = 0.03}) {
      for (var i = 0; i < lines; i++) {
        bar(x, y + i * gap, i == lines - 1 ? len * 0.7 : len);
      }
    }

    void circle(double cx, double cy, double r, Color c) {
      fill.color = c;
      canvas.drawCircle(Offset(cx * w, cy * h), r * w, fill);
    }

    switch (id) {
      case 'modern':
        fill.color = color;
        canvas.drawRect(Rect.fromLTWH(0, 0, w * 0.34, h), fill);
        circle(0.17, 0.12, 0.09, Colors.white.withValues(alpha: 0.9));
        for (var i = 0; i < 4; i++) {
          bar(0.05, 0.28 + i * 0.04, 0.24, c: Colors.white.withValues(alpha: 0.6));
        }
        bar(0.4, 0.07, 0.5, c: _dark, t: 0.03);
        bar(0.4, 0.13, 0.3, c: color);
        for (var s = 0; s < 3; s++) {
          bar(0.4, 0.24 + s * 0.2, 0.25, c: color, t: 0.014);
          block(0.4, 0.28 + s * 0.2, 0.52, 3);
        }
      case 'executive':
        fill.color = color;
        canvas.drawRect(Rect.fromLTWH(0, 0, w, h * 0.21), fill);
        bar(0.08, 0.06, 0.5, c: Colors.white, t: 0.03);
        bar(0.08, 0.12, 0.3, c: Colors.white.withValues(alpha: 0.6));
        circle(0.82, 0.105, 0.09, Colors.white.withValues(alpha: 0.85));
        for (var s = 0; s < 3; s++) {
          bar(0.08, 0.27 + s * 0.22, 0.3, c: color, t: 0.014);
          bar(0.08, 0.295 + s * 0.22, 0.84, c: color.withValues(alpha: 0.25), t: 0.004);
          block(0.08, 0.32 + s * 0.22, 0.84, 4);
        }
      case 'creative':
        fill.color = color.withValues(alpha: 0.14);
        canvas.drawRect(Rect.fromLTWH(0, 0, w * 0.33, h), fill);
        fill.color = color;
        canvas.drawRect(Rect.fromLTWH(w * 0.33, 0, w * 0.018, h), fill);
        circle(0.165, 0.13, 0.1, color);
        for (var i = 0; i < 3; i++) {
          bar(0.05, 0.31 + i * 0.05, 0.22, c: color.withValues(alpha: 0.45));
        }
        bar(0.42, 0.07, 0.5, c: _dark, t: 0.03);
        bar(0.42, 0.13, 0.28, c: color);
        for (var s = 0; s < 3; s++) {
          final y = 0.25 + s * 0.2;
          fill.color = color.withValues(alpha: 0.4);
          canvas.drawRect(Rect.fromLTWH(w * 0.43, y * h, w * 0.006, 0.17 * h), fill);
          circle(0.433, y + 0.01, 0.022, color);
          bar(0.48, y, 0.2, c: color);
          block(0.48, y + 0.035, 0.44, 3);
        }
      case 'classic':
        bar(0.22, 0.07, 0.56, c: _dark, t: 0.026);
        bar(0.34, 0.115, 0.32, c: color);
        bar(0.2, 0.145, 0.6, t: 0.008);
        for (var s = 0; s < 3; s++) {
          final y = 0.22 + s * 0.23;
          bar(0.08, y, 0.3, c: color, t: 0.014);
          bar(0.08, y + 0.022, 0.84, c: color, t: 0.004);
          block(0.08, y + 0.05, 0.84, 5);
        }
      case 'minimalist':
        bar(0.1, 0.07, 0.5, c: _dark, t: 0.034);
        bar(0.1, 0.13, 0.3, t: 0.01);
        for (var s = 0; s < 3; s++) {
          final y = 0.24 + s * 0.22;
          bar(0.1, y, 0.14, c: color, t: 0.01);
          bar(0.3, y + 0.004, 0.6, t: 0.003);
          for (var e = 0; e < 2; e++) {
            bar(0.1, y + 0.05 + e * 0.07, 0.14, t: 0.01);
            bar(0.3, y + 0.05 + e * 0.07, 0.3, c: _dark, t: 0.012);
            block(0.3, y + 0.075 + e * 0.07, 0.6, 1);
          }
        }
      default: // ats
        bar(0.08, 0.06, 0.55, c: _dark, t: 0.034);
        bar(0.08, 0.115, 0.35, c: color);
        bar(0.08, 0.15, 0.84, t: 0.008);
        for (var s = 0; s < 4; s++) {
          final y = 0.22 + s * 0.19;
          bar(0.08, y, 0.3, c: color, t: 0.012);
          bar(0.08, y + 0.02, 0.84, c: color, t: 0.003);
          block(0.08, y + 0.045, 0.84, 4, gap: 0.027);
        }
    }
  }

  @override
  bool shouldRepaint(_ThumbPainter old) => old.id != id || old.color != color;
}

/// Carrossel horizontal para escolher o estilo.
class TemplatePicker extends StatelessWidget {
  final String selectedId;
  final Color color;
  final ValueChanged<TemplateInfo> onSelected;
  final double thumbWidth;

  /// Cada miniatura na própria cor sugerida (ao criar um currículo novo).
  final bool ownColors;

  const TemplatePicker({
    super.key,
    required this.selectedId,
    required this.color,
    required this.onSelected,
    this.thumbWidth = 74,
    this.ownColors = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    return SizedBox(
      height: thumbWidth * 1.414 + 62,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: TemplateCatalog.all.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final t = TemplateCatalog.all[i];
          final selected = t.id == selectedId;
          return Semantics(
            button: true,
            selected: selected,
            label: context.tr('Estilo {name}', {'name': context.tr(t.name)}) +
                (t.atsFriendly ? context.tr(', compatível com ATS') : ''),
            child: GestureDetector(
              onTap: () => onSelected(t),
              child: SizedBox(
                width: thumbWidth + 12,
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected ? scheme.primary : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: Stack(
                        children: [
                          TemplateThumbnail(
                            templateId: t.id,
                            color: ownColors ? Color(t.suggestedColor) : color,
                            width: thumbWidth,
                          ),
                          if (t.atsFriendly)
                            Positioned(
                              right: 4,
                              top: 4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF16A34A),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'ATS',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr(t.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                        color: selected ? scheme.primary : scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
