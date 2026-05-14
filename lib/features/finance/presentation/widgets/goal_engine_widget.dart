import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/providers/finance_viewmodels_provider.dart';

/// Multi-Goal Capital Engine — per-goal success probability and allocation.
class GoalEngineWidget extends ConsumerWidget {
  const GoalEngineWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vm = ref.watch(goalAnalysisVMProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14161A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.flag_outlined, color: Color(0xFFB88A3E), size: 14),
              SizedBox(width: 8),
              Text(
                'MULTI-GOAL CAPITAL ENGINE',
                style: TextStyle(
                  color: Color(0xFF8A887F),
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            children: vm.goals.map((g) => _GoalCard(goal: g)).toList(),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final GoalItemVM goal;
  const _GoalCard({required this.goal});

  @override
  Widget build(BuildContext context) {
    final prob = goal.probability;
    final color = _getStatusColor(goal.statusColor);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          // Success ring
          SizedBox(
            width: 48,
            height: 48,
            child: CustomPaint(
              painter: _GoalRingPainter(progress: prob / 100, color: color),
              child: Center(
                child: Text(
                  goal.probabilityStr,
                  style: TextStyle(
                      color: color, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Goal details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(_categoryIcon(goal.categoryIconKey),
                        color: const Color(0xFF8A887F), size: 12),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        goal.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _GoalMetric('Target', '\$${goal.targetStr}'),
                    const SizedBox(width: 10),
                    _GoalMetric('Projected', '\$${goal.projectedStr}'),
                    const SizedBox(width: 10),
                    _GoalMetric('${goal.years}yr', 'horizon'),
                  ],
                ),
                if (goal.shortfall > 0) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Color(0xFFC86B3C), size: 10),
                      const SizedBox(width: 4),
                      Text(
                        'Shortfall: \$${goal.shortfallStr} · Need \$${goal.requiredMonthlyStr}/mo',
                        style: const TextStyle(
                            color: Color(0xFFC86B3C), fontSize: 9),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String colorKey) {
    switch (colorKey) {
      case 'green':
        return const Color(0xFF6B8E5A);
      case 'orange':
        return const Color(0xFFC86B3C);
      default:
        return const Color(0xFFA84A3A);
    }
  }

  IconData _categoryIcon(String categoryKey) {
    switch (categoryKey) {
      case 'retirement':
        return Icons.beach_access;
      case 'house':
        return Icons.home;
      case 'vehicle':
        return Icons.directions_car;
      case 'education':
        return Icons.school;
      case 'emergency':
        return Icons.local_hospital;
      default:
        return Icons.star;
    }
  }
}

class _GoalMetric extends StatelessWidget {
  final String label;
  final String value;
  const _GoalMetric(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white24, fontSize: 7)),
        Text(value,
            style: const TextStyle(
                color: Color(0xFF8A887F),
                fontSize: 9,
                fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _GoalRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _GoalRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.white.withValues(alpha: 0.06);
    canvas.drawCircle(center, radius, bgPaint);

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      progress.clamp(0, 1) * 2 * math.pi,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GoalRingPainter old) =>
      old.progress != progress || old.color != color;
}
