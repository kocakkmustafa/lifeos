import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';

/// 160-px circular readiness gauge — single ring, single sweep, no gradient.
/// Center: large mono integer; below: lowercase label.
class ReadinessRing extends StatefulWidget {
  final int value; // 0..100
  final String label;
  final double size;
  const ReadinessRing({
    super.key,
    required this.value,
    this.label = 'readiness',
    this.size = 160,
  });

  @override
  State<ReadinessRing> createState() => _ReadinessRingState();
}

class _ReadinessRingState extends State<ReadinessRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: AppMotion.long);
    _animation = Tween<double>(begin: 0, end: widget.value / 100)
        .animate(CurvedAnimation(parent: _controller, curve: AppMotion.easeOut));
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant ReadinessRing old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _animation = Tween<double>(
              begin: old.value / 100, end: widget.value / 100)
          .animate(CurvedAnimation(parent: _controller, curve: AppMotion.easeOut));
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (_, __) => CustomPaint(
          painter: _RingPainter(
            value: _animation.value,
            track: t.bgInset,
            sweep: t.accent,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.value.toString(),
                  style: AppTypography.mono(
                      size: widget.size * 0.32,
                      weight: FontWeight.w500,
                      color: t.inkPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.label,
                  style: AppTypography.label(color: t.inkTertiary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value; // 0..1
  final Color track;
  final Color sweep;
  _RingPainter({required this.value, required this.track, required this.sweep});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = (math.min(size.width, size.height) - stroke) / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * value,
      false,
      Paint()
        ..color = sweep
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.value != value || old.track != track || old.sweep != sweep;
}
