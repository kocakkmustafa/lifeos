import 'package:flutter/material.dart';
import 'package:lifeos/features/finance/models/finance_models.dart';

class FinancialHealthPanel extends StatelessWidget {
  final NetWorth netWorth;
  final List<FinanceAsset> assets;

  const FinancialHealthPanel(
      {super.key, required this.netWorth, required this.assets});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("HEALTH CHECK",
              style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2)),
          const SizedBox(height: 16),
          _HealthMetric(
            label: "Savings Rate",
            value: "${netWorth.savingsRate.toStringAsFixed(1)}%",
            status: netWorth.savingsRate > 20
                ? MetricStatus.good
                : MetricStatus.warning,
          ),
          const Divider(height: 24),
          const _HealthMetric(
            label: "Liquidity",
            value: "4.2 Mo", // Mock calculation
            status: MetricStatus.good,
          ),
          const Divider(height: 24),
          const _HealthMetric(
            label: "Debt/Asset",
            value: "12%", // Mock calculation
            status: MetricStatus.excellent,
          ),
          const Divider(height: 24),
          const _HealthMetric(
            label: "Div. Yield",
            value: "1.8%", // Mock
            status: MetricStatus.neutral,
          ),
        ],
      ),
    );
  }
}

enum MetricStatus { excellent, good, neutral, warning, danger }

class _HealthMetric extends StatelessWidget {
  final String label;
  final String value;
  final MetricStatus status;

  const _HealthMetric(
      {required this.label, required this.value, required this.status});

  Color _getColor(MetricStatus s) {
    switch (s) {
      case MetricStatus.excellent:
        return Colors.green.shade700;
      case MetricStatus.good:
        return Colors.green;
      case MetricStatus.neutral:
        return Colors.grey.shade700;
      case MetricStatus.warning:
        return Colors.orange;
      case MetricStatus.danger:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.w500, color: Colors.black87)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: _getColor(status).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            value,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: _getColor(status),
                fontSize: 13),
          ),
        ),
      ],
    );
  }
}
