import 'dart:ui';
import 'package:flutter/material.dart';

class BasicFinancialMetricsWidget extends StatelessWidget {
  final double savingsRate; // e.g., 18.5
  final double liquidityMonths; // e.g., 2.4
  final double debtAssetRatio; // e.g., 0.35
  final double riskScore; // 0-100

  const BasicFinancialMetricsWidget({
    super.key,
    required this.savingsRate,
    required this.liquidityMonths,
    required this.debtAssetRatio,
    required this.riskScore,
  });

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
                const Text(
                  'Basic Financial Metrics', // Modified title to be less aggressive
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _MetricItem(
                        label: 'Savings Rate',
                        value: '${savingsRate.toStringAsFixed(1)}%',
                        icon: Icons.savings_outlined,
                        color: const Color(0xFF5A6B8E)),
                    _MetricItem(
                        label: 'Liquidity',
                        value: '${liquidityMonths.toStringAsFixed(1)} Mo',
                        icon: Icons.water_drop_outlined,
                        color: const Color(0xFF6B8E5A)),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, color: Color(0xFFE2DFD7)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _MetricItem(
                        label: 'Debt/Asset',
                        value: '${(debtAssetRatio * 100).toStringAsFixed(1)}%',
                        icon: Icons.account_balance_wallet_outlined,
                        color: const Color(0xFFC86B3C)),
                    _MetricItem(
                        label: 'Risk Level',
                        value: _getRiskLabel(riskScore),
                        icon: Icons.speed,
                        color: _getRiskColor(riskScore)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getRiskLabel(double score) {
    if (score < 30) return 'Low';
    if (score < 60) return 'Moderate';
    return 'High';
  }

  Color _getRiskColor(double score) {
    if (score < 30) return const Color(0xFF6B8E5A);
    if (score < 60) return const Color(0xFFC86B3C);
    return const Color(0xFFA84A3A);
  }
}

class _MetricItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricItem(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF5C5A53))),
              Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }
}
