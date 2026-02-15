import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/models/health_types.dart';
import '../providers/health_provider.dart';
import '../widgets/shared/radial_progress_widget.dart';
import '../widgets/shared/gradient_bar_widget.dart';
import '../widgets/shared/metric_card.dart';
import '../widgets/shared/timeline_item.dart';

class HealthHomeTab extends ConsumerWidget {
  const HealthHomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthState = ref.watch(healthProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Top Section - Circular Progress Overview
            _buildProgressRow(healthState.summary),
            const SizedBox(height: 24),

            // 2. Stress & Energy Section
            _buildStressEnergySection(healthState.summary),
            const SizedBox(height: 24),

            // 3. Health Monitor Section (Grid)
            _buildHealthMonitorGrid(healthState.latestMetrics),
            const SizedBox(height: 24),

            // 4. Timeline Section
            const Text(
              'Timeline',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildTimeline(healthState.latestMetrics), // Using latest metrics as timeline data for now
          ],
        ),
      ),
    );
  }

  Widget _buildProgressRow(DailyHealthSummary summary) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        RadialProgressWidget(
          value: summary.fitnessScore / 100,
          color: Colors.redAccent,
          label: 'Fitness',
          subLabel: '${summary.fitnessScore.toInt()}%',
          icon: Icons.fitness_center,
          size: 80,
        ),
        RadialProgressWidget(
          value: summary.dietScore / 100,
          color: Colors.green,
          label: 'Diet',
          subLabel: '${summary.dietScore.toInt()}%',
          icon: Icons.restaurant,
          size: 80,
        ),
        RadialProgressWidget(
          value: summary.recoveryScore / 100,
          color: Colors.blue,
          label: 'Recovery',
          subLabel: '${summary.recoveryScore.toInt()}%',
          icon: Icons.battery_charging_full,
          size: 80,
        ),
        RadialProgressWidget(
          value: summary.sleepScore / 100,
          color: Colors.purple,
          label: 'Sleep',
          subLabel: '${summary.sleepScore.toInt()}%',
          icon: Icons.bedtime,
          size: 80,
        ),
      ],
    );
  }

  Widget _buildStressEnergySection(DailyHealthSummary summary) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          GradientBarWidget(
            label: 'Stress',
            valueLabel: '${summary.stressLevel.toStringAsFixed(1)}/10',
            value: summary.stressLevel,
            icon: Icons.psychology,
            gradientColors: const [Colors.green, Colors.yellow, Colors.red],
          ),
          const SizedBox(height: 16),
          GradientBarWidget(
            label: 'Energy',
            valueLabel: '${summary.energyLevel.toStringAsFixed(1)}/10',
            value: summary.energyLevel,
            icon: Icons.bolt,
            gradientColors: const [Colors.red, Colors.yellow, Colors.green],
          ),
        ],
      ),
    );
  }

  Widget _buildHealthMonitorGrid(List<HealthMetric> metrics) {
    // Filter for key biometrics
    final keyMetrics = metrics.where((m) => [
      HealthMetricType.heartRate,
      HealthMetricType.bloodOxygen,
      HealthMetricType.bodyTemp,
      HealthMetricType.activeMinutes
    ].contains(m.type)).toList();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12, // Reduced spacing
        childAspectRatio: 1.6, // Adjusted aspect ratio
      ),
      itemCount: keyMetrics.length,
      itemBuilder: (context, index) {
        final metric = keyMetrics[index];
        return MetricCard(
          title: _getLabelForType(metric.type),
          value: '${metric.value}',
          unit: metric.unit,
          icon: _getIconForType(metric.type),
          color: _getColorForType(metric.type),
        );
      },
    );
  }
  
  Widget _buildTimeline(List<HealthMetric> metrics) {
    // Sort by time descending
    final sorted = List<HealthMetric>.from(metrics)..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sorted.length,
      itemBuilder: (context, index) {
        return TimelineItem(metric: sorted[index]);
      },
    );
  }

  String _getLabelForType(HealthMetricType type) {
    if (type == HealthMetricType.heartRate) return 'Heart Rate';
    if (type == HealthMetricType.bloodOxygen) return 'Blood Oxygen';
    if (type == HealthMetricType.bodyTemp) return 'Body Temp';
    if (type == HealthMetricType.activeMinutes) return 'Activity';
    return type.name;
  }

  IconData _getIconForType(HealthMetricType type) {
    if (type == HealthMetricType.heartRate) return Icons.favorite;
    if (type == HealthMetricType.bloodOxygen) return Icons.water_drop;
    if (type == HealthMetricType.bodyTemp) return Icons.thermostat;
    if (type == HealthMetricType.activeMinutes) return Icons.directions_run;
    return Icons.circle;
  }

  Color _getColorForType(HealthMetricType type) {
    if (type == HealthMetricType.heartRate) return Colors.red;
    if (type == HealthMetricType.bloodOxygen) return Colors.lightBlue;
    if (type == HealthMetricType.bodyTemp) return Colors.orange;
    if (type == HealthMetricType.activeMinutes) return Colors.green;
    return Colors.grey;
  }
}
