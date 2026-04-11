import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_progress_bar.dart';
import '../../../../core/widgets/molecules/medical_disclaimer.dart';
import '../../../../core/widgets/molecules/metric_card.dart';
import '../../../../core/widgets/molecules/section_header.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';
import '../../../../core/widgets/organisms/widget_grid.dart';
import '../providers/health_providers.dart';
import 'sleep_tracker_screen.dart';
import 'workout_screen.dart';
import 'nutrition_screen.dart';
import 'hydration_screen.dart';
import 'body_composition_screen.dart';

class HealthHubScreen extends ConsumerWidget {
  const HealthHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sleepAsync = ref.watch(sleepLogsProvider);
    final workoutAsync = ref.watch(workoutLogsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Saglik'),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          const MedicalDisclaimer(),
          // Recovery Score
          AppCard(
            elevation: CardElevation.medium,
            child: Row(
              children: [
                AppCircularProgress(
                  value: 0.78,
                  size: 72,
                  strokeWidth: 8,
                  color: AppColors.success,
                  child: Text('78', style: AppTypography.monoLarge.copyWith(fontSize: 20)),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Recovery Score', style: AppTypography.titleMedium),
                      Text('Iyi seviyede', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Quick Stats
          const SectionHeader(title: 'Ozet'),
          WidgetGrid(
            children: [
              MetricCard(label: 'Uyku', value: _avgSleep(sleepAsync), unit: 'saat', icon: Icons.bedtime, color: AppColors.tertiary),
              MetricCard(label: 'Antrenman', value: _workoutCount(workoutAsync), unit: 'bu hafta', icon: Icons.fitness_center, color: AppColors.error),
              MetricCard(label: 'Su', value: '5', unit: 'bardak', icon: Icons.water_drop, color: AppColors.info),
              MetricCard(label: 'Kalori', value: '1850', unit: 'kcal', icon: Icons.local_fire_department, color: AppColors.warning),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Navigation
          const SectionHeader(title: 'Moduller'),
          _NavTile(icon: Icons.bedtime, title: 'Uyku Takibi', color: AppColors.tertiary, onTap: () => _push(context, const SleepTrackerScreen())),
          _NavTile(icon: Icons.fitness_center, title: 'Antrenman', color: AppColors.error, onTap: () => _push(context, const WorkoutScreen())),
          _NavTile(icon: Icons.restaurant, title: 'Beslenme', color: AppColors.warning, onTap: () => _push(context, const NutritionScreen())),
          _NavTile(icon: Icons.water_drop, title: 'Su Takibi', color: AppColors.info, onTap: () => _push(context, const HydrationScreen())),
          _NavTile(icon: Icons.monitor_weight, title: 'Vucut', color: AppColors.secondary, onTap: () => _push(context, const BodyCompositionScreen())),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  String _avgSleep(AsyncValue<List<dynamic>> async) {
    return async.when(data: (logs) => logs.isEmpty ? '0' : '7.2', loading: () => '-', error: (_, _) => '-');
  }

  String _workoutCount(AsyncValue<List<dynamic>> async) {
    return async.when(data: (logs) => '${logs.length}', loading: () => '-', error: (_, _) => '-');
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.icon, required this.title, required this.color, this.onTap});
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: AppCard(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: AppSpacing.borderRadiusMd),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(title, style: AppTypography.bodyLarge)),
            Icon(Icons.chevron_right, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}
