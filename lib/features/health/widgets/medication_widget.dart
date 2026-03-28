import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/features/health/widgets/base_health_widget.dart';
import 'package:lifeos/features/health/screens/medication_detail_screen.dart';

class MedicationWidget extends ConsumerWidget {
  const MedicationWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(selectedDateProvider);
    final medsAsync = ref.watch(medicationProvider(date));

    return BaseHealthWidget(
      title: 'Medications',
      icon: Icons.medication_liquid,
      color: Colors.orange,
      collapsedContent: medsAsync.when(
        data: (meds) => _buildCollapsed(context, meds),
        loading: () => const LinearProgressIndicator(),
        error: (e, _) => const Text('Error loading medications',
            style: TextStyle(color: Colors.white)),
      ),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const MedicationDetailScreen()),
        );
      },
    );
  }

  Widget _buildCollapsed(
      BuildContext context, List<MedicationScheduleModel> meds) {
    final total = meds.length;
    final taken = meds.where((m) => m.isTaken).length;

    if (total == 0) {
      return const Text('No medications scheduled',
          style: TextStyle(color: Colors.white70));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$taken/$total taken',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.white),
            ),
            Text(
              '${((taken / total) * 100).toInt()}%',
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: taken / total,
          backgroundColor: Colors.orange.withValues(alpha: 0.1),
          valueColor: const AlwaysStoppedAnimation(Colors.orange),
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 12),
        // Next due medication or brief list
        if (taken < total)
          Row(
            children: [
              const Icon(Icons.schedule, size: 14, color: Colors.white54),
              const SizedBox(width: 4),
              Text(
                'Next: ${meds.where((m) => !m.isTaken).firstOrNull?.name ?? 'Unknown'}',
                style: const TextStyle(fontSize: 14, color: Colors.white),
              ),
            ],
          ),
      ],
    );
  }
}
