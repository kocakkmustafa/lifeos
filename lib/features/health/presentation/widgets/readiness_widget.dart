import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/domain/services/readiness_score_service.dart';
import 'package:lifeos/features/health/providers/readiness_provider.dart';

/// Circular gauge widget that displays the daily Readiness Score.
///
/// Color coding:
///   - Green  (70+)   : High readiness
///   - Yellow (40-69)  : Moderate readiness
///   - Red    (<40)    : Low readiness
///
/// Uses the glass-card aesthetic consistent with the health dashboard.
class ReadinessWidget extends ConsumerWidget {
  const ReadinessWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final readinessAsync = ref.watch(readinessScoreProvider);

    return readinessAsync.when(
      data: (score) => _ReadinessCard(score: score),
      loading: () => const _ReadinessCardShimmer(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

// ─── Main Card ──────────────────────────────────────────────────────────────

class _ReadinessCard extends StatelessWidget {
  final ReadinessScore score;
  const _ReadinessCard({required this.score});

  @override
  Widget build(BuildContext context) {
    final gaugeColor = _gaugeColor(score.level);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: gaugeColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child:
                          Icon(Icons.bolt_rounded, color: gaugeColor, size: 18),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Hazirlik Skoru',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: gaugeColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        score.label,
                        style: TextStyle(
                          color: gaugeColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Circular gauge
                SizedBox(
                  height: 140,
                  width: 140,
                  child: _CircularGauge(
                    score: score.score,
                    color: gaugeColor,
                  ),
                ),
                const SizedBox(height: 12),

                // Recommendation
                Text(
                  score.recommendation,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),

                // Breakdown pills
                _BreakdownRow(breakdown: score.breakdown),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Color _gaugeColor(ReadinessLevel level) {
    switch (level) {
      case ReadinessLevel.high:
        return const Color(0xFF4ADE80); // green
      case ReadinessLevel.moderate:
        return const Color(0xFFFBBF24); // yellow
      case ReadinessLevel.low:
        return const Color(0xFFF87171); // red
    }
  }
}

// ─── Circular Gauge ─────────────────────────────────────────────────────────

class _CircularGauge extends StatelessWidget {
  final int score;
  final Color color;

  const _CircularGauge({required this.score, required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GaugePainter(
        progress: score / 100,
        color: color,
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$score',
              style: TextStyle(
                color: color,
                fontSize: 36,
                fontWeight: FontWeight.bold,
                letterSpacing: -1,
              ),
            ),
            Text(
              '/100',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double progress;
  final Color color;

  _GaugePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 8;

    // Background arc
    final bgPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    const startAngle = math.pi * 0.75;
    const sweepFull = math.pi * 1.5;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepFull,
      false,
      bgPaint,
    );

    // Progress arc
    final progressPaint = Paint()
      ..shader = SweepGradient(
        startAngle: startAngle,
        endAngle: startAngle + sweepFull,
        colors: [
          color.withValues(alpha: 0.4),
          color,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepFull * progress.clamp(0, 1),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

// ─── Breakdown Row ──────────────────────────────────────────────────────────

class _BreakdownRow extends StatelessWidget {
  final Map<String, double> breakdown;
  const _BreakdownRow({required this.breakdown});

  static const _labels = {
    'sleep': 'Uyku',
    'hrv': 'HRV',
    'rhr': 'Nabiz',
    'strain': 'Yuk',
    'stress': 'Stres',
  };

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: breakdown.entries.map((e) {
        final label = _labels[e.key] ?? e.key;
        final value = e.value.round();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$label $value',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── Shimmer Loading State ──────────────────────────────────────────────────

class _ReadinessCardShimmer extends StatelessWidget {
  const _ReadinessCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            height: 260,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
                width: 1,
              ),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
