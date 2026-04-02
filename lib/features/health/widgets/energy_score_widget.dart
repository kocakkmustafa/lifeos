import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// "Energy Bank" gauge widget that shows daily energy score (0-100)
/// based on Sleep, Activity, Stress, Recovery, and Nutrition components.
class EnergyScoreWidget extends StatelessWidget {
  const EnergyScoreWidget({
    super.key,
    this.sleepScore = 72,
    this.activityScore = 65,
    this.stressScore = 58,
    this.recoveryScore = 80,
    this.nutritionScore = 70,
  });

  /// Individual component scores (0-100)
  final int sleepScore;
  final int activityScore;
  final int stressScore;
  final int recoveryScore;
  final int nutritionScore;

  // Weights
  static const _sleepW = 0.30;
  static const _activityW = 0.25;
  static const _stressW = 0.20;
  static const _recoveryW = 0.15;
  static const _nutritionW = 0.10;

  int get totalScore {
    return (sleepScore * _sleepW +
            activityScore * _activityW +
            stressScore * _stressW +
            recoveryScore * _recoveryW +
            nutritionScore * _nutritionW)
        .round()
        .clamp(0, 100);
  }

  Color get _gaugeColor {
    final s = totalScore;
    if (s <= 30) return GlassTheme.error;
    if (s <= 60) return GlassTheme.warning;
    return GlassTheme.success;
  }

  String get _recommendation {
    if (totalScore >= 61) return 'Bugun antrenman yapabilirsiniz';
    return 'Dinlenme gunu onerilir';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: GlassTheme.cardDecoration(),
      child: Column(
        children: [
          // ── Title ──
          Row(
            children: [
              Icon(Icons.bolt_rounded, color: GlassTheme.warning, size: 20),
              const SizedBox(width: 8),
              Text('Enerji Bankasi', style: GlassTheme.headingSmall),
            ],
          ),
          const SizedBox(height: 20),

          // ── Circular gauge ──
          SizedBox(
            width: 160,
            height: 160,
            child: CustomPaint(
              painter: _GaugePainter(
                score: totalScore,
                color: _gaugeColor,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$totalScore',
                      style: GlassTheme.headingLarge.copyWith(
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        color: _gaugeColor,
                      ),
                    ),
                    Text('/100', style: GlassTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Recommendation ──
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: _gaugeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _gaugeColor.withValues(alpha: 0.25)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  totalScore >= 61 ? Icons.fitness_center_rounded : Icons.hotel_rounded,
                  size: 16,
                  color: _gaugeColor,
                ),
                const SizedBox(width: 8),
                Text(
                  _recommendation,
                  style: GlassTheme.bodyMedium.copyWith(color: _gaugeColor, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Component bars ──
          _componentBar('Uyku', sleepScore, _sleepW, GlassTheme.info),
          const SizedBox(height: 8),
          _componentBar('Aktivite', activityScore, _activityW, GlassTheme.success),
          const SizedBox(height: 8),
          _componentBar('Stres', stressScore, _stressW, GlassTheme.error),
          const SizedBox(height: 8),
          _componentBar('Toparlanma', recoveryScore, _recoveryW, GlassTheme.primary),
          const SizedBox(height: 8),
          _componentBar('Beslenme', nutritionScore, _nutritionW, GlassTheme.warning),
        ],
      ),
    );
  }

  Widget _componentBar(String label, int score, double weight, Color color) {
    final weightPct = (weight * 100).round();
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(
            '$label (%$weightPct)',
            style: GlassTheme.bodySmall.copyWith(fontSize: 11),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: score / 100,
              minHeight: 6,
              backgroundColor: GlassTheme.bgElevated,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 28,
          child: Text(
            '$score',
            style: GlassTheme.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}

/// Custom painter for the circular energy gauge.
class _GaugePainter extends CustomPainter {
  final int score;
  final Color color;

  _GaugePainter({required this.score, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    const strokeWidth = 10.0;
    const startAngle = 0.75 * math.pi; // Start from bottom-left
    const totalSweep = 1.5 * math.pi; // 270 degrees

    // Background arc
    final bgPaint = Paint()
      ..color = GlassTheme.bgElevated
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      totalSweep,
      false,
      bgPaint,
    );

    // Value arc
    final valueSweep = totalSweep * (score / 100);
    final valuePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      valueSweep,
      false,
      valuePaint,
    );

    // Glow effect
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 6
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      valueSweep,
      false,
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) =>
      old.score != score || old.color != color;
}
