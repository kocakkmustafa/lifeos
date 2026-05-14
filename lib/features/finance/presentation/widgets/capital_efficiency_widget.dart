import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/providers/finance_advanced_providers.dart';

/// Capital Efficiency Score — composite score with AI interpretation.
class CapitalEfficiencyWidget extends ConsumerWidget {
  const CapitalEfficiencyWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final effAsync = ref.watch(capitalEfficiencyProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14161A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: effAsync.when(
        data: (eff) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header + Score circle
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CAPITAL EFFICIENCY',
                        style: TextStyle(
                          color: Color(0xFF8A887F),
                          fontSize: 10,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'How effectively your capital is deployed',
                        style: TextStyle(color: Colors.white24, fontSize: 9),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 52,
                  height: 52,
                  child: CustomPaint(
                    painter: _ScoreRingPainter(
                      score: eff.totalScore,
                      color: _scoreColor(eff.totalScore),
                    ),
                    child: Center(
                      child: Text(
                        eff.totalScore.toStringAsFixed(0),
                        style: TextStyle(
                          color: _scoreColor(eff.totalScore),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Component bars
            _ComponentBar('Savings', eff.savingsScore, '30%'),
            const SizedBox(height: 6),
            _ComponentBar('Liquidity Eff.', eff.liquidityEfficiency, '25%'),
            const SizedBox(height: 6),
            _ComponentBar('Risk-Adj Return', eff.riskAdjustedReturn, '25%'),
            const SizedBox(height: 6),
            _ComponentBar('Allocation', eff.allocationOptimization, '20%'),
            const SizedBox(height: 12),

            // AI Interpretation
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _scoreColor(eff.totalScore).withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: _scoreColor(eff.totalScore).withValues(alpha: 0.12)),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome,
                      color: _scoreColor(eff.totalScore), size: 14),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      eff.interpretation,
                      style: TextStyle(
                        color: _scoreColor(eff.totalScore),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        loading: () => const SizedBox(
          height: 120,
          child: Center(
              child: CircularProgressIndicator(
                  color: Color(0xFFE2DFD7), strokeWidth: 2)),
        ),
        error: (err, _) => Text('Error: $err',
            style: const TextStyle(color: Color(0xFFA84A3A), fontSize: 10)),
      ),
    );
  }

  Color _scoreColor(double score) {
    if (score >= 70) return const Color(0xFF6B8E5A);
    if (score >= 45) return const Color(0xFFC86B3C);
    return const Color(0xFFA84A3A);
  }
}

class _ComponentBar extends StatelessWidget {
  final String label;
  final double value;
  final String weight;
  const _ComponentBar(this.label, this.value, this.weight);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(label,
              style: const TextStyle(color: Color(0xFF8A887F), fontSize: 10),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: (value / 100).clamp(0.0, 1.0),
              backgroundColor: Colors.white.withValues(alpha: 0.04),
              valueColor: AlwaysStoppedAnimation<Color>(
                value >= 70
                    ? const Color(0xFF6B8E5A).withValues(alpha: 0.7)
                    : value >= 40
                        ? const Color(0xFFC86B3C).withValues(alpha: 0.7)
                        : const Color(0xFFA84A3A).withValues(alpha: 0.7),
              ),
              minHeight: 4,
            ),
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 24,
          child: Text(weight,
              style: const TextStyle(color: Colors.white24, fontSize: 8),
              textAlign: TextAlign.right),
        ),
      ],
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  final double score;
  final Color color;
  _ScoreRingPainter({required this.score, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;

    // Background ring
    canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.05)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4);

    // Score arc
    final sweepAngle = (score / 100) * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreRingPainter old) =>
      old.score != score || old.color != color;
}
