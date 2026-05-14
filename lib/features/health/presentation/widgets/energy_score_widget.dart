import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/domain/services/energy_score_service.dart';
import 'package:lifeos/features/health/providers/energy_sleep_score_provider.dart';

/// Circular gauge widget that displays the daily Energy Score.
///
/// Features:
///   - Gradient arc (red -> yellow -> green) based on score
///   - Score number centered in the gauge
///   - Breakdown pills for each component
///   - Turkish tips list below
///   - Glass card aesthetic consistent with the health dashboard
class EnergyScoreWidget extends ConsumerWidget {
  const EnergyScoreWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final energyAsync = ref.watch(energyScoreProvider);

    return energyAsync.when(
      data: (score) => _EnergyCard(score: score),
      loading: () => const _EnergyCardShimmer(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

// ─── Main Card ──────────────────────────────────────────────────────────────

class _EnergyCard extends StatelessWidget {
  final EnergyScore score;
  const _EnergyCard({required this.score});

  @override
  Widget build(BuildContext context) {
    final gaugeColor = _gaugeColor(score.level);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 0, sigmaY: 0),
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
                      child: Icon(Icons.local_fire_department_rounded,
                          color: gaugeColor, size: 18),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Enerji Skoru',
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

                // Circular gauge with gradient
                SizedBox(
                  height: 140,
                  width: 140,
                  child: _GradientGauge(
                    score: score.score,
                    accentColor: gaugeColor,
                  ),
                ),
                const SizedBox(height: 12),

                // Breakdown pills
                _BreakdownRow(breakdown: score.breakdown),
                const SizedBox(height: 12),

                // Tips
                ...score.tips.map((tip) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.lightbulb_outline_rounded,
                              color: const Color(0xFFB88A3E).withValues(alpha: 0.6),
                              size: 14,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tip,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.65),
                                fontSize: 12,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Color _gaugeColor(EnergyLevel level) {
    switch (level) {
      case EnergyLevel.high:
        return const Color(0xFF4ADE80); // green
      case EnergyLevel.moderate:
        return const Color(0xFFFBBF24); // yellow
      case EnergyLevel.low:
        return const Color(0xFFF87171); // red
    }
  }
}

// ─── Gradient Circular Gauge ────────────────────────────────────────────────

class _GradientGauge extends StatelessWidget {
  final int score;
  final Color accentColor;

  const _GradientGauge({required this.score, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GradientGaugePainter(
        progress: score / 100,
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$score',
              style: TextStyle(
                color: accentColor,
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

class _GradientGaugePainter extends CustomPainter {
  final double progress;

  _GradientGaugePainter({required this.progress});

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

    if (progress <= 0) return;

    // Progress arc with red -> yellow -> green gradient
    final progressPaint = Paint()
      ..shader = _createGradientShader(center, radius, startAngle, sweepFull)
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

  static Shader _createGradientShader(
    Offset center,
    double radius,
    double startAngle,
    double sweepFull,
  ) {
    return const SweepGradient(
      colors: [
        Color(0xFFF87171), // red
        Color(0xFFFBBF24), // yellow
        Color(0xFF4ADE80), // green
      ],
      stops: [0.0, 0.5, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldRepaint(_GradientGaugePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ─── Breakdown Row ──────────────────────────────────────────────────────────

class _BreakdownRow extends StatelessWidget {
  final Map<String, double> breakdown;
  const _BreakdownRow({required this.breakdown});

  static const _labels = {
    'sleep': 'Uyku',
    'activity': 'Aktivite',
    'stress': 'Stres',
    'hrv': 'HRV',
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

class _EnergyCardShimmer extends StatelessWidget {
  const _EnergyCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 0, sigmaY: 0),
          child: Container(
            height: 300,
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
