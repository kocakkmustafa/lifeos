import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';

class FitnessDetailScreen extends ConsumerWidget {
  const FitnessDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(selectedDateProvider);
    final fitnessAsync = ref.watch(fitnessProgressProvider(date));
    final bodyCompAsync = ref.watch(bodyCompositionProvider(date));

    return Scaffold(
      appBar: AppBar(title: const Text('Fitness & Body')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Weekly Progress',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            const SizedBox(
              height: 200,
              child: Card(
                child: Center(child: Text("Weekly Charts Placeholder")),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Training Program',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            fitnessAsync.when(
              data: (data) => _buildTrainingCard(data),
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 24),
            const Text('Body Composition',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            bodyCompAsync.when(
              data: (data) => data == null
                  ? const Text('No data')
                  : _buildBodyCompCard(data),
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.camera_alt),
                label: const Text('AI Body Analyzer (Future)'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrainingCard(FitnessProgressModel data) {
    return Card(
      child: ListTile(
        title: Text(data.workoutPlanName ?? 'No workout plan'),
        subtitle: Text('${data.activeMinutes} active minutes'),
        trailing: data.workoutCompleted
            ? const Icon(Icons.check_circle, color: Colors.green)
            : const Icon(Icons.circle_outlined),
      ),
    );
  }

  Widget _buildBodyCompCard(BodyCompositionModel data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem('Weight', '${data.weight} kg'),
            _buildStatItem('Body Fat', '${data.bodyFatPercentage ?? '-'}%'),
            _buildStatItem('Muscle', '${data.muscleMassPercentage ?? '-'}%'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
