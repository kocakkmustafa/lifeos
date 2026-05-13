import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';

class BiologyDetailScreen extends ConsumerWidget {
  const BiologyDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(selectedDateProvider);
    final vitalsAsync = ref.watch(vitalsProvider(date));

    return Scaffold(
      appBar: AppBar(title: const Text('Biology & Vitals')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Vital Trends',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            vitalsAsync.when(
              data: (vitals) => Column(
                children:
                    vitals.map((vital) => _buildVitalCard(vital)).toList(),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
            const SizedBox(height: 24),
            const Text('Blood Test Data',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Card(
              child: ListTile(
                title: Text('Last Blood Panel'),
                subtitle: Text('Oct 15, 2025'),
                trailing: Text('Normal',
                    style: TextStyle(
                        color: Color(0xFF6B8E5A), fontWeight: FontWeight.bold)),
              ),
            ),

            // NEW SECTION: Nutrient Blood Panel
            const SizedBox(height: 24),
            const Text('Nutrient Blood Panel',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildNutrientRow('Vitamin D', '45 ng/mL', true),
                    const Divider(),
                    _buildNutrientRow('Vitamin B12', '450 pg/mL', true),
                    const Divider(),
                    _buildNutrientRow('Ferritin', '30 ng/mL', false,
                        warning: 'Low'),
                    const Divider(),
                    _buildNutrientRow('Magnesium', '2.1 mg/dL', true),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
            const Text('Health Records',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Card(
              child: ListTile(
                leading: Icon(Icons.description_outlined),
                title: Text('Allergies'),
                subtitle: Text('None recorded'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVitalCard(VitalMeasurementModel vital) {
    IconData icon;
    Color color;
    switch (vital.type) {
      case HealthMetricType.heartRate:
        icon = Icons.favorite;
        color = Color(0xFFA84A3A);
        break;
      case HealthMetricType.bloodOxygen:
        icon = Icons.air;
        color = Color(0xFF5A6B8E);
        break;
      case HealthMetricType.bodyTemp:
        icon = Icons.thermostat;
        color = Color(0xFFC86B3C);
        break;
      default:
        icon = Icons.monitor_heart;
        color = Color(0xFF8A887F);
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(_formatMetricType(vital.type)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${vital.value}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 4),
            Text(vital.unit, style: const TextStyle(color: Color(0xFF8A887F))),
          ],
        ),
      ),
    );
  }

  String _formatMetricType(HealthMetricType type) {
    switch (type) {
      case HealthMetricType.heartRate:
        return 'Heart Rate';
      case HealthMetricType.bloodOxygen:
        return 'Blood Oxygen';
      case HealthMetricType.bodyTemp:
        return 'Body Temp';
      case HealthMetricType.bloodGlucose:
        return 'Blood Glucose';
      default:
        return type.name;
    }
  }

  Widget _buildNutrientRow(String name, String value, bool isNormal,
      {String? warning}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.w500)),
          Row(
            children: [
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
              if (warning != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Color(0xFFC86B3C).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    warning,
                    style: const TextStyle(
                        color: Color(0xFFC86B3C),
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              Icon(
                isNormal ? Icons.check_circle : Icons.warning,
                color: isNormal ? Color(0xFF6B8E5A) : Color(0xFFC86B3C),
                size: 16,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
