import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/features/health/widgets/base_health_widget.dart';
import 'package:lifeos/features/health/screens/health_score_detail_screen.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

class HealthOverviewRingWidget extends ConsumerWidget {
  const HealthOverviewRingWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(selectedDateProvider);
    final scoreAsync = ref.watch(healthScoreProvider(date));

    return BaseHealthWidget(
      title: 'Activity Rings',
      icon: Icons
          .pie_chart_outline, // Changed to a simpler icon if donut_large is not what we want, but donut_large is standard.
      color: GlassTheme.healthColor,
      collapsedContent: scoreAsync.when(
        data: (score) => _buildCollapsedContent(context, score),
        loading: () => const SizedBox(
            height: 200, child: Center(child: CircularProgressIndicator())),
        error: (err, stack) =>
            Text('Error: $err', style: const TextStyle(color: GlassTheme.textPrimary)),
      ),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const HealthScoreDetailScreen()),
        );
      },
    );
  }

  Widget _buildCollapsedContent(BuildContext context, HealthScoreModel score) {
    return SizedBox(
      height: 180, // Fixed height for the rings row
      child: Row(
        children: [
          // Left: Nested Rings
          Expanded(
            flex: 2,
            child: Center(
              child: SizedBox(
                height: 160,
                width: 160,
                child: CustomPaint(
                  painter: _RingsPainter(
                    rings: [
                      _RingData(
                          color: GlassTheme.healthColor,
                          percentage: score.fitnessScore / 100),
                      _RingData(
                          color: GlassTheme.success,
                          percentage: score.dietScore / 100),
                      _RingData(
                          color: GlassTheme.info,
                          percentage: score.recoveryScore / 100),
                      _RingData(
                          color: GlassTheme.lifeColor,
                          percentage: score.sleepScore / 100),
                    ],
                    strokeWidth: 10,
                    gap: 3,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Right: Legend
          Expanded(
            flex: 3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LegendItem(
                    color: GlassTheme.healthColor,
                    label: 'Fitness',
                    value: '${score.fitnessScore.toInt()}%'),
                _LegendItem(
                    color: GlassTheme.success,
                    label: 'Diet',
                    value: '${score.dietScore.toInt()}%'),
                _LegendItem(
                    color: GlassTheme.info,
                    label: 'Recovery',
                    value: '${score.recoveryScore.toInt()}%'),
                _LegendItem(
                    color: GlassTheme.lifeColor,
                    label: 'Sleep',
                    value: '${score.sleepScore.toInt()}%'),
                const Divider(color: GlassTheme.textTertiary),
                _LegendItem(
                    color: GlassTheme.warning,
                    label: 'Stress',
                    value: '${score.stressLevel.toInt()}/10'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final String value;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(label,
              style: GlassTheme.bodyMedium),
          const Spacer(),
          Text(value,
              style: GlassTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: GlassTheme.textPrimary)),
        ],
      ),
    );
  }
}

class _RingData {
  final Color color;
  final double percentage;
  _RingData({required this.color, required this.percentage});
}

class _RingsPainter extends CustomPainter {
  final List<_RingData> rings;
  final double strokeWidth;
  final double gap;

  _RingsPainter({
    required this.rings,
    this.strokeWidth = 12,
    this.gap = 4,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = min(size.width, size.height) / 2;

    for (int i = 0; i < rings.length; i++) {
      final ring = rings[i];
      // Calculate radius for this specific ring, starting from outside
      final radius = maxRadius - (i * (strokeWidth + gap));

      if (radius <= strokeWidth / 2) {
        break; // Prevent drawing too small or negative
      }

      // Draw background circle (dimmed)
      final bgPaint = Paint()
        ..color = ring.color.withValues(alpha: 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawCircle(center, radius, bgPaint);

      // Draw progress arc
      final progressPaint = Paint()
        ..color = ring.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      const startAngle = -pi / 2;
      final sweepAngle = 2 * pi * ring.percentage;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
