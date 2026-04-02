import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/features/health/widgets/base_health_widget.dart';
import 'package:lifeos/features/health/screens/medication_detail_screen.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

class MedicationWidget extends ConsumerWidget {
  const MedicationWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(selectedDateProvider);
    final medsAsync = ref.watch(medicationProvider(date));

    return BaseHealthWidget(
      title: 'Medications',
      icon: Icons.medication_liquid,
      color: GlassTheme.warning,
      collapsedContent: medsAsync.when(
        data: (meds) => _buildCollapsed(context, meds),
        loading: () => const LinearProgressIndicator(),
        error: (e, _) => const Text('Error loading medications',
            style: TextStyle(color: GlassTheme.textPrimary)),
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
          style: GlassTheme.bodyMedium);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$taken/$total taken',
              style: GlassTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold),
            ),
            Text(
              '${((taken / total) * 100).toInt()}%',
              style: GlassTheme.bodyMedium,
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: taken / total,
          backgroundColor: GlassTheme.warning.withValues(alpha: 0.1),
          valueColor: const AlwaysStoppedAnimation(GlassTheme.warning),
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 12),
        // Next due medication or brief list
        if (taken < total)
          Row(
            children: [
              const Icon(Icons.schedule, size: 14, color: GlassTheme.textTertiary),
              const SizedBox(width: 4),
              Text(
                'Next: ${meds.where((m) => !m.isTaken).firstOrNull?.name ?? 'Unknown'}',
                style: GlassTheme.bodyMedium.copyWith(color: GlassTheme.textPrimary),
              ),
            ],
          ),
      ],
    );
  }
}
