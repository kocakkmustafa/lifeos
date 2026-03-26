import 'package:flutter/material.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';

class StrategicModuleCard extends StatelessWidget {
  final StrategicModuleData data;
  final VoidCallback? onTap;
  final Widget? trailingGraph;

  const StrategicModuleCard({
    super.key,
    required this.data,
    this.onTap,
    this.trailingGraph,
  });

  Color get _statusColor {
    switch (data.status) {
      case ModuleStatus.strong:
        return const Color(0xFF4AF2A1);
      case ModuleStatus.stable:
        return const Color(0xFFFFCC00);
      case ModuleStatus.declining:
        return const Color(0xFFFF5252);
      case ModuleStatus.critical:
        return Colors.deepPurpleAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _statusColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: _statusColor.withValues(alpha: 0.4),
                              blurRadius: 6,
                              spreadRadius: 1),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      data.title.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    if (trailingGraph != null)
                      SizedBox(height: 20, width: 60, child: trailingGraph),
                  ],
                ),
                const SizedBox(height: 12),

                // MAIN KPI AREA
                _buildMainContent(),

                const SizedBox(height: 12),
                Divider(color: Colors.white.withValues(alpha: 0.05), height: 1),
                const SizedBox(height: 10),

                // INSIGHT
                Text(
                  data.insight,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    if (data is FinanceModuleData) {
      final d = data as FinanceModuleData;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildValueRow('Net Worth', '\$${d.netWorth.toStringAsFixed(0)}'),
          const SizedBox(height: 4),
          _buildValueRow(
              'Savings Rate', '${(d.savingsRate * 100).toStringAsFixed(1)}%'),
        ],
      );
    } else if (data is HealthModuleData) {
      final d = data as HealthModuleData;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildValueRow('Adherence', '${d.totalAdherenceScore}/35'),
          const SizedBox(height: 4),
          _buildValueRow('Sleep', '${d.sleepAdherence}/7'),
        ],
      );
    } else if (data is EducationModuleData) {
      final d = data as EducationModuleData;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildValueRow('Study Hours', '${d.weeklyHours.toStringAsFixed(1)}h'),
          const SizedBox(height: 4),
          _buildValueRow(
              'Consistency', '${(d.learningConsistency * 100).round()}%'),
        ],
      );
    } else {
      return Text(data.title,
          style: const TextStyle(color: Colors.white, fontSize: 18));
    }
  }

  Widget _buildValueRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 15)),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
      ],
    );
  }
}
