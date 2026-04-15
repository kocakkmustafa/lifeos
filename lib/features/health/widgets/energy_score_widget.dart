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

  String get _scoreLabel {
    final s = totalScore;
    if (s >= 80) return 'Mukemmel';
    if (s >= 61) return 'Iyi';
    if (s >= 40) return 'Orta';
    return 'Dusuk';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: GlassTheme.cardDecoration(),
      child: Column(
        children: [
          // -- Title --
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: GlassTheme.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.bolt_rounded,
                    color: GlassTheme.warning, size: 16),
              ),
              const SizedBox(width: 10),
              const Text('Enerji Bankasi', style: GlassTheme.headingSmall),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _gaugeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _scoreLabel,
                  style: GlassTheme.bodySmall.copyWith(
                    color: _gaugeColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // -- Circular gauge --
          SizedBox(
            width: 170,
            height: 170,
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
                        fontSize: 42,
                        fontWeight: FontWeight.w700,
                        color: _gaugeColor,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text('/100',
                        style: GlassTheme.bodySmall
                            .copyWith(fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // -- Recommendation --
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: _gaugeColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
              border:
                  Border.all(color: _gaugeColor.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  totalScore >= 61
                      ? Icons.fitness_center_rounded
                      : Icons.hotel_rounded,
                  size: 16,
                  color: _gaugeColor,
                ),
                const SizedBox(width: 8),
                Text(
                  _recommendation,
                  style: GlassTheme.bodyMedium.copyWith(
                      color: _gaugeColor, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // -- Component bars --
          _componentBar('Uyku', sleepScore, _sleepW, GlassTheme.info),
          const SizedBox(height: 10),
          _componentBar(
              'Aktivite', activityScore, _activityW, GlassTheme.success),
          const SizedBox(height: 10),
          _componentBar('Stres', stressScore, _stressW, GlassTheme.error),
          const SizedBox(height: 10),
          _componentBar(
              'Toparlanma', recoveryScore, _recoveryW, GlassTheme.primary),
          const SizedBox(height: 10),
          _componentBar(
              'Beslenme', nutritionScore, _nutritionW, GlassTheme.warning),

          const SizedBox(height: 20),

          // -- Detayli Analiz button --
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.analytics_outlined, size: 18),
              label: Text(
                'Detayli Analiz',
                style: GlassTheme.bodyMedium.copyWith(
                  color: GlassTheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: GlassTheme.primary,
                side: BorderSide(
                    color: GlassTheme.primary.withValues(alpha: 0.3)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _componentBar(
      String label, int score, double weight, Color color) {
    final weightPct = (weight * 100).round();
    return Row(
      children: [
        SizedBox(
          width: 28,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 70,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GlassTheme.bodySmall.copyWith(
                  color: GlassTheme.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                'Agirlik: %$weightPct',
                style: GlassTheme.bodySmall.copyWith(fontSize: 9),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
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
          width: 30,
          child: Text(
            '$score',
            style: GlassTheme.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 13,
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
    final radius = size.width / 2 - 14;
    const strokeWidth = 12.0;
    const startAngle = 0.75 * math.pi; // Start from bottom-left
    const totalSweep = 1.5 * math.pi; // 270 degrees

    // Background arc
    final bgPaint = Paint()
      ..color = GlassTheme.bgElevated
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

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
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // Use a shader for gradient arc
    final rect = Rect.fromCircle(center: center, radius: radius);
    valuePaint.shader = SweepGradient(
      startAngle: startAngle,
      endAngle: startAngle + valueSweep,
      colors: [
        color.withValues(alpha: 0.6),
        color,
      ],
      stops: const [0.0, 1.0],
    ).createShader(rect);

    canvas.drawArc(
      rect,
      startAngle,
      valueSweep,
      false,
      valuePaint,
    );

    // Glow effect
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 8
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      valueSweep,
      false,
      glowPaint,
    );

    // Tick marks at 0, 25, 50, 75, 100
    final tickPaint = Paint()
      ..color = GlassTheme.textTertiary.withValues(alpha: 0.3)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    for (int i = 0; i <= 4; i++) {
      final angle = startAngle + totalSweep * (i / 4);
      final outerPoint = Offset(
        center.dx + (radius + 6) * math.cos(angle),
        center.dy + (radius + 6) * math.sin(angle),
      );
      final innerPoint = Offset(
        center.dx + (radius - 6) * math.cos(angle),
        center.dy + (radius - 6) * math.sin(angle),
      );
      canvas.drawLine(innerPoint, outerPoint, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) =>
      old.score != score || old.color != color;
}
