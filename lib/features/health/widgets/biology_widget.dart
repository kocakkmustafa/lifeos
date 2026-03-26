import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/features/health/widgets/base_health_widget.dart';
import 'package:lifeos/features/health/screens/biology_detail_screen.dart';

class BiologyWidget extends ConsumerWidget {
  const BiologyWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(selectedDateProvider);
    final vitalsAsync = ref.watch(vitalsProvider(date));

    return BaseHealthWidget(
      title: 'Biology',
      icon: Icons.fingerprint,
      color: Colors.purple,
      collapsedContent: vitalsAsync.when(
        data: (vitals) => _buildCollapsed(context, vitals),
        loading: () => const LinearProgressIndicator(),
        error: (e, _) => const Text('Error loading vitals',
            style: TextStyle(color: Colors.white)),
      ),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const BiologyDetailScreen()),
        );
      },
    );
  }

  Widget _buildCollapsed(
      BuildContext context, List<VitalMeasurementModel> vitals) {
    if (vitals.isEmpty) {
      return const Text('No recent vitals recorded',
          style: TextStyle(color: Colors.white70));
    }

    // Horizontal scrollable list of mini-cards
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: vitals.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final vital = vitals[index];
          return Container(
            width: 100,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_getIconForType(vital.type),
                    size: 20, color: Colors.purple.withValues(alpha: 0.7)),
                const SizedBox(height: 4),
                Text(
                  '${vital.value} ${vital.unit}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.white),
                ),
                Text(
                  _getShortName(vital.type),
                  style: const TextStyle(fontSize: 10, color: Colors.white70),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  IconData _getIconForType(HealthMetricType type) {
    switch (type) {
      case HealthMetricType.heartRate:
        return Icons.favorite;
      case HealthMetricType.bloodOxygen:
        return Icons.air;
      case HealthMetricType.bodyTemp:
        return Icons.thermostat;
      default:
        return Icons.health_and_safety;
    }
  }

  String _getShortName(HealthMetricType type) {
    switch (type) {
      case HealthMetricType.heartRate:
        return 'HR';
      case HealthMetricType.bloodOxygen:
        return 'SpO2';
      case HealthMetricType.bodyTemp:
        return 'Temp';
      default:
        return type.name;
    }
  }
}
