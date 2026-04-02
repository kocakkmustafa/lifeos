import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// A 6-axis radar (hexagon) chart built with CustomPainter.
/// Each axis value should be 0–10.
class RadarHexagonWidget extends StatelessWidget {
  final Map<String, double> axes;
  final Color lineColor;
  final Color fillColor;
  final Color gridColor;
  final double size;

  const RadarHexagonWidget({
    super.key,
    required this.axes,
    this.lineColor = GlassTheme.lifeColor,
    this.fillColor = const Color(0x33DA77F2),
    this.gridColor = GlassTheme.bgElevated,
    this.size = 200,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RadarPainter(
          axes: axes,
          lineColor: lineColor,
          fillColor: fillColor,
          gridColor: gridColor,
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final Map<String, double> axes;
  final Color lineColor;
  final Color fillColor;
  final Color gridColor;

  _RadarPainter({
    required this.axes,
    required this.lineColor,
    required this.fillColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 24;
    final labels = axes.keys.toList();
    final values = axes.values.toList();
    final n = labels.length;
    if (n == 0) return;
    final angleStep = 2 * pi / n;

    // Draw grid rings
    final gridPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    for (var ring = 1; ring <= 5; ring++) {
      final r = radius * ring / 5;
      final path = Path();
      for (var i = 0; i < n; i++) {
        final angle = -pi / 2 + i * angleStep;
        final p =
            Offset(center.dx + r * cos(angle), center.dy + r * sin(angle));
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    // Draw axis lines
    for (var i = 0; i < n; i++) {
      final angle = -pi / 2 + i * angleStep;
      final end = Offset(
          center.dx + radius * cos(angle), center.dy + radius * sin(angle));
      canvas.drawLine(center, end, gridPaint);
    }

    // Draw data polygon
    final dataPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final dataFillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    final dataPath = Path();
    for (var i = 0; i < n; i++) {
      final val = (values[i] / 10).clamp(0.0, 1.0);
      final angle = -pi / 2 + i * angleStep;
      final r = radius * val;
      final p = Offset(center.dx + r * cos(angle), center.dy + r * sin(angle));
      if (i == 0) {
        dataPath.moveTo(p.dx, p.dy);
      } else {
        dataPath.lineTo(p.dx, p.dy);
      }
    }
    dataPath.close();
    canvas.drawPath(dataPath, dataFillPaint);
    canvas.drawPath(dataPath, dataPaint);

    // Draw data points
    final dotPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    for (var i = 0; i < n; i++) {
      final val = (values[i] / 10).clamp(0.0, 1.0);
      final angle = -pi / 2 + i * angleStep;
      final r = radius * val;
      final p = Offset(center.dx + r * cos(angle), center.dy + r * sin(angle));
      canvas.drawCircle(p, 4, dotPaint);
    }

    // Draw labels
    final textPainterCache = <int, TextPainter>{};
    for (var i = 0; i < n; i++) {
      final angle = -pi / 2 + i * angleStep;
      final labelRadius = radius + 18;
      final p = Offset(center.dx + labelRadius * cos(angle),
          center.dy + labelRadius * sin(angle));

      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: const TextStyle(
              color: GlassTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.w500),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainterCache[i] = tp;
      tp.paint(canvas, Offset(p.dx - tp.width / 2, p.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) {
    return oldDelegate.axes != axes;
  }
}
