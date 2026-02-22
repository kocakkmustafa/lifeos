import 'dart:math';
import 'package:flutter/material.dart';

/// Safe progress in [0.0, 1.0]. Fallback 0 if null/invalid.
double safeRingValue(double? value) {
  if (value == null || value.isNaN || !value.isFinite) return 0.0;
  return value.clamp(0.0, 1.0);
}

/// Stateless activity ring. Fixed size (160x160) only; no animation, no hover, no state.
/// CustomPaint is never unconstrained. Do not wrap in MouseRegion or add onHover.
class ActivityRingWidget extends StatelessWidget {
  /// Progress per ring in [0.0, 1.0]. Length must match [colors].
  final List<double> ringValues;
  /// One color per ring.
  final List<Color> colors;
  static const double _fixedSize = 160;
  final double strokeWidth;
  final double gap;

  const ActivityRingWidget({
    super.key,
    required this.ringValues,
    required this.colors,
    this.strokeWidth = 8.0,
    this.gap = 2.5,
  })  : assert(ringValues.length == colors.length,
            'ringValues and colors must have same length');

  @override
  Widget build(BuildContext context) {
    final safeValues = ringValues.map(safeRingValue).toList();
    return SizedBox(
      width: _fixedSize,
      height: _fixedSize,
      child: CustomPaint(
        painter: _ActivityRingPainter(
            values: safeValues,
            colors: colors,
            strokeWidth: strokeWidth,
            gap: gap,
          ),
        ),
    );
  }
}

class _ActivityRingPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  final double strokeWidth;
  final double gap;

  _ActivityRingPainter({
    required this.values,
    required this.colors,
    this.strokeWidth = 8.0,
    this.gap = 2.5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = min(size.width, size.height) / 2;

    for (int i = 0; i < values.length && i < colors.length; i++) {
      final radius = maxRadius - (i * (strokeWidth + gap));
      if (radius <= strokeWidth / 2) break;

      final progress = safeRingValue(values[i]);
      final color = colors[i];

      final bgPaint = Paint()
        ..color = color.withValues(alpha: 0.1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawCircle(center, radius, bgPaint);

      final fgPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final sweepAngle = 2 * pi * progress;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        sweepAngle,
        false,
        fgPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ActivityRingPainter oldDelegate) {
    if (oldDelegate.values.length != values.length ||
        oldDelegate.colors.length != colors.length) {
      return true;
    }
    for (int i = 0; i < values.length; i++) {
      if (oldDelegate.values[i] != values[i]) {
        return true;
      }
    }
    for (int i = 0; i < colors.length; i++) {
      if (oldDelegate.colors[i] != colors[i]) {
        return true;
      }
    }
    return false;
  }
}
