import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/domain/services/finance_projection_service.dart';
import 'package:lifeos/features/finance/providers/finance_advanced_providers.dart';

/// Portfolio Stability Score — the meta-score for LifeOS Finance.
class PortfolioStabilityWidget extends ConsumerWidget {
  const PortfolioStabilityWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stabilityAsync = ref.watch(stabilityScoreProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14161A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: stabilityAsync.when(
        data: (score) => _buildContent(score),
        loading: () => const SizedBox(
          height: 120,
          child: Center(
            child: CircularProgressIndicator(
                color: Color(0xFFE2DFD7), strokeWidth: 2),
          ),
        ),
        error: (e, _) => Text('Error: $e',
            style: const TextStyle(color: Color(0xFFA84A3A), fontSize: 10)),
      ),
    );
  }

  Widget _buildContent(PortfolioStabilityScore score) {
    final color = _scoreColor(score.totalScore);
    final label = _scoreLabel(score.totalScore);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'PORTFOLIO STABILITY SCORE',
              style: TextStyle(
                color: Color(0xFF8A887F),
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color.withValues(alpha: 0.2)),
              ),
              child: Text(label,
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.bold, fontSize: 10)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Score ring
        Center(
          child: SizedBox(
            width: 100,
            height: 100,
            child: CustomPaint(
              painter: _StabilityRingPainter(
                score: score.totalScore,
                color: color,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      score.totalScore.toStringAsFixed(0),
                      style: TextStyle(
                        color: color,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text('/100',
                        style: TextStyle(color: Colors.white24, fontSize: 10)),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Component breakdown
        _ComponentRow('Risk-Adj Return', score.riskAdjComponent, 0.25),
        const SizedBox(height: 6),
        _ComponentRow('Drawdown', score.drawdownComponent, 0.20),
        const SizedBox(height: 6),
        _ComponentRow('Liquidity', score.liquidityComponent, 0.20),
        const SizedBox(height: 6),
        _ComponentRow('Diversification', score.diversComponent, 0.20),
        const SizedBox(height: 6),
        _ComponentRow('Savings Rate', score.savingsComponent, 0.15),
      ],
    );
  }

  Color _scoreColor(double s) {
    if (s >= 80) return const Color(0xFF6B8E5A);
    if (s >= 60) return const Color(0xFF6B8E5A);
    if (s >= 40) return const Color(0xFFC86B3C);
    return const Color(0xFFA84A3A);
  }

  String _scoreLabel(double s) {
    if (s >= 80) return 'Excellent';
    if (s >= 60) return 'Good';
    if (s >= 40) return 'Moderate';
    return 'Weak';
  }
}

class _ComponentRow extends StatelessWidget {
  final String label;
  final double value;
  final double weight;

  const _ComponentRow(this.label, this.value, this.weight);

  @override
  Widget build(BuildContext context) {
    final color = value >= 70
        ? const Color(0xFF6B8E5A)
        : value >= 40
            ? const Color(0xFFC86B3C)
            : const Color(0xFFA84A3A);
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(label,
              style: const TextStyle(color: Color(0xFF8A887F), fontSize: 9),
              maxLines: 1),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: (value / 100).clamp(0, 1),
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              valueColor: AlwaysStoppedAnimation(color.withValues(alpha: 0.6)),
              minHeight: 5,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 28,
          child: Text(value.toStringAsFixed(0),
              style: TextStyle(
                  color: color, fontSize: 9, fontWeight: FontWeight.bold),
              textAlign: TextAlign.right),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: 28,
          child: Text('${(weight * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.16), fontSize: 7),
              textAlign: TextAlign.right),
        ),
      ],
    );
  }
}

class _StabilityRingPainter extends CustomPainter {
  final double score;
  final Color color;

  _StabilityRingPainter({required this.score, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    // Background ring
    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = Colors.white.withValues(alpha: 0.06);
    canvas.drawCircle(center, radius, bgPaint);

    // Score arc
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..color = color;
    final sweep = (score / 100) * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _StabilityRingPainter old) =>
      old.score != score || old.color != color;
}
