import 'package:flutter/material.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';

class GlobalLifeScoreWidget extends StatelessWidget {
  final GlobalLifeScore score;

  const GlobalLifeScoreWidget({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          // Score
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${score.currentScore}',
                style: const TextStyle(
                  fontSize: 72,
                  fontWeight:
                      FontWeight.w200, // Minimalist thin font like Apple Stocks
                  height: 1,
                  letterSpacing: -2,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '/ 100',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Trends
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildTrendPill('7d', score.weeklyTrend),
              const SizedBox(width: 12),
              _buildTrendPill('30d', score.monthlyTrend),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrendPill(String label, double value) {
    final isPositive = value >= 0;
    final color = isPositive
        ? const Color(0xFF4AF2A1)
        : const Color(0xFFFF5252); // Apple Health Green/Red
    final icon =
        isPositive ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: TextStyle(
                  color: color.withValues(alpha: 0.8),
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
          const SizedBox(width: 4),
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 2),
          Text(
            '${value.abs().toStringAsFixed(1)}%',
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
