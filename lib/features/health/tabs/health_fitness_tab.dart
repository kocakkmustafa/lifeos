import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/models/health_types.dart';
import '../providers/health_provider.dart';
import '../widgets/shared/metric_card.dart';
import '../widgets/visual/photo_timeline.dart';
import '../widgets/visual/photo_upload_sheet.dart';
import '../widgets/visual/comparison_view.dart';

class HealthFitnessTab extends ConsumerWidget {
  const HealthFitnessTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final healthState = ref.watch(healthProvider);
    final comp = healthState.bodyComposition;
    final visualLogs = healthState.visualLogs;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 0. Visual Progress
             PhotoTimelineWidget(
               logs: visualLogs,
               onAddPressed: () {
                 showModalBottomSheet(
                   context: context,
                   isScrollControlled: true,
                   builder: (context) => const PhotoUploadSheet(),
                 );
               },
               onPhotoTap: (log) {
                 Navigator.push(context, MaterialPageRoute(builder: (_) => ComparisonView(log: log)));
               },
             ),
             const SizedBox(height: 24),
            
            // 1. Monthly Progress - Placeholder Chart
            _buildSectionHeader('Monthly Activity'),
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(child: Text('Monthly Activity Chart (Mock)', style: TextStyle(color: Colors.grey))),
            ),
            const SizedBox(height: 24),
            
            // 2. Today Performance
            _buildSectionHeader('Today\'s Performance'),
             Row(
              children: [
                Expanded(child: MetricCard(
                  title: 'Active Time',
                  value: '45',
                  unit: 'min',
                  icon: Icons.timer,
                  color: Colors.orange,
                )),
                const SizedBox(width: 12),
                Expanded(child: MetricCard(
                  title: 'Intensity',
                  value: 'High',
                  unit: '',
                  icon: Icons.local_fire_department,
                  color: Colors.red,
                )),
              ],
            ),
            const SizedBox(height: 24),

            // 4. Strength / Body Dev
            _buildSectionHeader('Body Composition'),
            _buildBodyCompCard(comp),
            const SizedBox(height: 12),
            _buildRegionGrid(comp.regionMeasurements),
            const SizedBox(height: 24),
            
            // 6. Weekly Plan
            _buildSectionHeader('Weekly Plan'),
            _buildWeeklyPlanGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildBodyCompCard(BodyComposition comp) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildDarkStat('Weight', '${comp.weight} kg'),
          _buildDarkStat('Body Fat', '${comp.bodyFatPercentage}%'),
          _buildDarkStat('Muscle', '${comp.muscleMassPercentage}%'),
        ],
      ),
    );
  }

  Widget _buildDarkStat(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildRegionGrid(Map<BodyRegion, double> regions) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.0,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: regions.length,
      itemBuilder: (context, index) {
        final region = regions.keys.elementAt(index);
        final value = regions[region];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade200),
            borderRadius: BorderRadius.circular(12),
            color: Colors.white, // Ensure white background
            boxShadow: [
              BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(region.name.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              Text('${value} cm', style: const TextStyle(color: Colors.grey)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWeeklyPlanGrid() {
    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 7,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isRest = index % 3 == 0;
          return Container(
            width: 70,
            decoration: BoxDecoration(
              color: isRest ? Colors.green.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isRest ? Colors.green : Colors.blue, width: 1.5),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  ['M','T','W','T','F','S','S'][index],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  isRest ? 'Rest' : 'Train',
                  style: TextStyle(fontSize: 10, color: isRest ? Colors.green : Colors.blue),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
