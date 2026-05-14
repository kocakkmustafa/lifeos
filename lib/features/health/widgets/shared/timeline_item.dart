import 'package:flutter/material.dart';
import 'package:lifeos/features/health/models/health_types.dart';
import 'package:intl/intl.dart';

class TimelineItem extends StatelessWidget {
  final HealthMetric metric;

  const TimelineItem({super.key, required this.metric});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTimeColumn(),
          const SizedBox(width: 12),
          _buildTimelineIndicator(),
          const SizedBox(width: 12),
          Expanded(child: _buildCard()),
        ],
      ),
    );
  }

  Widget _buildTimeColumn() {
    return SizedBox(
      width: 45,
      child: Text(
        DateFormat('HH:mm').format(metric.timestamp),
        style: const TextStyle(
          color: Color(0xFF8A887F),
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
        textAlign: TextAlign.right,
      ),
    );
  }

  Widget _buildTimelineIndicator() {
    return Column(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: _getColorForType(metric.type),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: _getColorForType(metric.type).withValues(alpha: 0.3),
                blurRadius: 4,
              ),
            ],
          ),
        ),
        Container(
          width: 2,
          height: 40,
          color: const Color(0xFFE2DFD7),
        ),
      ],
    );
  }

  Widget _buildCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F1EC), // Very light grey
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(_getIconForType(metric.type), size: 20, color: const Color(0xFF1F1E1B)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getLabelForType(metric.type),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Text(
                  '${metric.value} ${metric.unit}',
                  style: const TextStyle(color: Color(0xFF5C5A53), fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getColorForType(HealthMetricType type) {
    switch (type) {
      case HealthMetricType.heartRate:
        return const Color(0xFFA84A3A);
      case HealthMetricType.bloodOxygen:
        return const Color(0xFF5A6B8E);
      case HealthMetricType.activeMinutes:
        return const Color(0xFFC86B3C);
      case HealthMetricType.sleepDuration:
        return const Color(0xFFC86B3C);
      default:
        return const Color(0xFF6B8E5A);
    }
  }

  IconData _getIconForType(HealthMetricType type) {
    switch (type) {
      case HealthMetricType.heartRate:
        return Icons.favorite;
      case HealthMetricType.bloodOxygen:
        return Icons.water_drop; // approximate
      case HealthMetricType.activeMinutes:
        return Icons.directions_run;
      case HealthMetricType.sleepDuration:
        return Icons.bed;
      default:
        return Icons.monitor_heart;
    }
  }

  String _getLabelForType(HealthMetricType type) {
    // Convert camelCase to Title Case
    final name = type.name;
    return name[0].toUpperCase() +
        name
            .substring(1)
            .replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m.group(0)}');
  }
}
