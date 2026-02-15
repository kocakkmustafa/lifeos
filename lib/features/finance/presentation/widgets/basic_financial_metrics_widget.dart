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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Basic Financial Metrics', // Modified title to be less aggressive
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _MetricItem(label: 'Savings Rate', value: '${savingsRate.toStringAsFixed(1)}%', icon: Icons.savings_outlined, color: Colors.blue),
              _MetricItem(label: 'Liquidity', value: '${liquidityMonths.toStringAsFixed(1)} Mo', icon: Icons.water_drop_outlined, color: Colors.cyan),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          Row(
             mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _MetricItem(label: 'Debt/Asset', value: (debtAssetRatio * 100).toStringAsFixed(1) + '%', icon: Icons.account_balance_wallet_outlined, color: Colors.orange),
              _MetricItem(label: 'Risk Level', value: _getRiskLabel(riskScore), icon: Icons.speed, color: _getRiskColor(riskScore)),
            ],
          ),
        ],
      ),
    );
  }

  String _getRiskLabel(double score) {
    if (score < 30) return 'Low';
    if (score < 60) return 'Moderate';
    return 'High';
  }

  Color _getRiskColor(double score) {
    if (score < 30) return Colors.green;
    if (score < 60) return Colors.orange;
    return Colors.red;
  }
}

class _MetricItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricItem({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }
}
