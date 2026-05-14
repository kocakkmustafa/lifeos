import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lifeos/features/finance/domain/entities/financial_health.dart';

class FinancialHealthWidget extends StatelessWidget {
  final FinancialHealthScore healthScore;

  const FinancialHealthWidget({super.key, required this.healthScore});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D24).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 0, sigmaY: 0),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Financial Health Intelligence',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Based on global financial standards',
                          style: TextStyle(fontSize: 12, color: Color(0xFF5C5A53)),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _getScoreColor(healthScore.totalScore)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        healthScore.totalScore.toStringAsFixed(1),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _getScoreColor(healthScore.totalScore),
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _MetricRow(
                  label: 'Savings Rate',
                  value: healthScore.savingsRate,
                  target: '> 20%',
                  max: 50, // 50% max for visual scaling
                  color: const Color(0xFF5A6B8E),
                ),
                const SizedBox(height: 16),
                _MetricRow(
                  label: 'Emergency Fund',
                  value: healthScore.emergencyFundCoverage,
                  target: '3-6 Mo',
                  max: 12,
                  unit: 'Mo',
                  color: const Color(0xFF6B8E5A),
                ),
                const SizedBox(height: 16),
                _MetricRow(
                  label: 'Debt-to-Asset',
                  value: healthScore.debtToAssetRatio *
                      100, // Convert to % if needed or keep ratio
                  target: '< 30%',
                  max: 100,
                  isInverse: true, // Lower is better
                  color: const Color(0xFFC86B3C),
                ),
                const SizedBox(height: 16),
                _MetricRow(
                  label: 'Diversification',
                  value: healthScore.diversificationScore,
                  target: 'High',
                  max: 100,
                  color: const Color(0xFF8E6BA0),
                ),
                if (healthScore.suggestions.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Text(
                    'ACTIONABLE INTELLIGENCE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                      color: Color(0xFF8A887F),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...healthScore.suggestions.map((suggestion) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.info_outline,
                                size: 16, color: Color(0xFF8A887F)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                suggestion,
                                style: const TextStyle(
                                    fontSize: 13, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      )),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return const Color(0xFF6B8E5A);
    if (score >= 50) return const Color(0xFFC86B3C);
    return const Color(0xFFA84A3A);
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final double value;
  final String target;
  final double max;
  final String unit;
  final Color color;
  final bool isInverse;

  const _MetricRow({
    required this.label,
    required this.value,
    required this.target,
    required this.max,
    this.unit = '%',
    required this.color,
    this.isInverse = false,
  });

  @override
  Widget build(BuildContext context) {
    double progress = (value / max).clamp(0.0, 1.0);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style:
                    const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
            Row(
              children: [
                const Text('Ideal: ',
                    style: TextStyle(color: Color(0xFF8A887F), fontSize: 11)),
                Text(target,
                    style: const TextStyle(
                        color: Color(0xFF8A887F),
                        fontSize: 11,
                        fontWeight: FontWeight.w500)),
                const SizedBox(width: 8),
                Text(
                  'You: ${value.toStringAsFixed(1)}$unit',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: const Color(0xFFE2DFD7),
                color: color,
                minHeight: 8,
              ),
            ),
            // Ideal Indicator (Mocked position at 70% for example)
            Positioned(
              left: MediaQuery.of(context).size.width *
                  0.5, // 50% mock position for 'Ideal' marker
              child: Container(
                width: 2,
                height: 8,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
