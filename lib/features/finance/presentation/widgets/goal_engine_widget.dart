import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/services/goal_allocation_service.dart';
import '../../providers/finance_advanced_providers.dart';

/// Multi-Goal Capital Engine — per-goal success probability and allocation.
class GoalEngineWidget extends ConsumerWidget {
  const GoalEngineWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysisAsync = ref.watch(goalAnalysisProvider);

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
              Icon(Icons.flag_outlined, color: Colors.amber, size: 14),
              SizedBox(width: 8),
              Text(
                'MULTI-GOAL CAPITAL ENGINE',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          analysisAsync.when(
            data: (goals) => Column(
              children: goals.map((g) => _GoalCard(goal: g)).toList(),
            ),
            loading: () => const SizedBox(
              height: 100,
              child: Center(
                child: CircularProgressIndicator(
                    color: Colors.white12, strokeWidth: 2),
              ),
            ),
            error: (e, _) => Text('Error: $e',
                style: const TextStyle(color: Colors.redAccent, fontSize: 10)),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final GoalAnalysisResult goal;
  const _GoalCard({required this.goal});

  @override
  Widget build(BuildContext context) {
    final prob = goal.successProbability;
    final color = prob >= 70
        ? Colors.greenAccent
        : prob >= 40
            ? Colors.orangeAccent
            : Colors.redAccent;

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
              painter: _GoalRingPainter(
                  progress: prob / 100, color: color),
              child: Center(
                child: Text(
                  '${prob.toStringAsFixed(0)}%',
                  style: TextStyle(
                      color: color,
                      fontSize: 10,
                      fontWeight: FontWeight.bold),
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
                    Icon(_categoryIcon(goal.category),
                        color: Colors.white54, size: 12),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        goal.goalName,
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
                    _GoalMetric(
                        'Target', '\$${_fmt(goal.targetAmount)}'),
                    const SizedBox(width: 10),
                    _GoalMetric(
                        'Projected', '\$${_fmt(goal.projectedAmount)}'),
                    const SizedBox(width: 10),
                    _GoalMetric('${goal.yearsRemaining}yr', 'horizon'),
                  ],
                ),
                if (goal.shortfall > 0) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Colors.orangeAccent, size: 10),
                      const SizedBox(width: 4),
                      Text(
                        'Shortfall: \$${_fmt(goal.shortfall)} · Need \$${goal.requiredMonthly.toStringAsFixed(0)}/mo',
                        style: const TextStyle(
                            color: Colors.orangeAccent, fontSize: 9),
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

  IconData _categoryIcon(GoalCategory cat) {
    switch (cat) {
      case GoalCategory.retirement:
        return Icons.beach_access;
      case GoalCategory.house:
        return Icons.home;
      case GoalCategory.vehicle:
        return Icons.directions_car;
      case GoalCategory.education:
        return Icons.school;
      case GoalCategory.emergency:
        return Icons.local_hospital;
      case GoalCategory.custom:
        return Icons.star;
    }
  }

  String _fmt(double v) {
    if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(0)}k';
    return v.toStringAsFixed(0);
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
        Text(label,
            style: const TextStyle(color: Colors.white24, fontSize: 7)),
        Text(value,
            style: const TextStyle(
                color: Colors.white54,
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
