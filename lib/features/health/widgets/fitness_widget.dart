import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/features/health/widgets/base_health_widget.dart';
import 'package:lifeos/features/health/screens/fitness_detail_screen.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

class FitnessWidget extends ConsumerWidget {
  const FitnessWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(selectedDateProvider);
    final fitnessAsync = ref.watch(fitnessProgressProvider(date));

    return BaseHealthWidget(
      title: 'Fitness',
      icon: Icons.fitness_center,
      color: GlassTheme.healthColor,
      collapsedContent: fitnessAsync.when(
        data: (data) => _buildCollapsed(context, data),
        loading: () => const LinearProgressIndicator(),
        error: (e, _) => const Text('Error loading fitness data',
            style: TextStyle(color: GlassTheme.textPrimary)),
      ),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const FitnessDetailScreen()),
        );
      },
    );
  }

  Widget _buildCollapsed(BuildContext context, FitnessProgressModel data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          data.workoutPlanName ?? 'Rest Day',
          style: GlassTheme.bodyLarge.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: data.completionPercentage,
          backgroundColor: GlassTheme.healthColor.withValues(alpha: 0.1),
          valueColor: const AlwaysStoppedAnimation(GlassTheme.healthColor),
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildStat(
                Icons.local_fire_department, '${data.caloriesBurned} kcal'),
            _buildStat(Icons.directions_walk, '${data.steps} steps'),
            _buildStat(Icons.timer, '${data.activeMinutes} min'),
          ],
        )
      ],
    );
  }

  Widget _buildStat(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: GlassTheme.textTertiary),
        const SizedBox(width: 4),
        Text(label,
            style: GlassTheme.bodyMedium),
      ],
    );
  }
}
