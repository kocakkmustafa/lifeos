import 'package:flutter/material.dart';
import '../widgets/shared/metric_card.dart';
import 'package:lifeos/features/health/models/health_types.dart';

class HealthBiologyTab extends StatelessWidget {
  const HealthBiologyTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: MetricCard(
                  title: 'Heart Rate',
                  value: '72',
                  unit: 'bpm',
                  icon: Icons.favorite,
                  color: Colors.red,
                  subtitle: 'Resting: 58',
                )),
                const SizedBox(width: 12),
                Expanded(child: MetricCard(
                  title: 'Blood Oxygen',
                  value: '98',
                  unit: '%',
                  icon: Icons.water_drop,
                  color: Colors.blue,
                )),
              ],
            ),
             const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: MetricCard(
                  title: 'Body Temp',
                  value: '36.6',
                  unit: '°C',
                  icon: Icons.thermostat,
                  color: Colors.orange,
                )),
                const SizedBox(width: 12),
                Expanded(child: MetricCard(
                  title: 'Resp Rate',
                  value: '14',
                  unit: 'rpm',
                  icon: Icons.air,
                  color: Colors.teal,
                )),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              height: 200,
              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(16)),
              child: const Center(child: Text('Biometric Trends Graph (7d / 30d)', style: TextStyle(color: Colors.grey))),
            ),
          ],
        ),
      ),
    );
  }
}
