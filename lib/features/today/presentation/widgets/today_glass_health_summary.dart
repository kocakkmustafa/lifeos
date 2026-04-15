import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';

class TodayGlassHealthSummary extends ConsumerWidget {
  const TodayGlassHealthSummary({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(todayDateProvider);
    final agg = ref.watch(healthAggregatesProvider(date));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Main Calories & Macros Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: GlassTheme.cardDecoration(radius: 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: GlassTheme.healthColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('Nutrition', style: GlassTheme.label.copyWith(letterSpacing: 1.0)),
                    ],
                  ),
                  const Text(
                    'Daily Goal',
                    style: GlassTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildMainRing(agg),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMacroRow('Protein', agg.proteinProgress,
                            GlassTheme.educationColor),
                        const SizedBox(height: 12),
                        _buildMacroRow(
                            'Carbs', agg.carbsProgress, GlassTheme.warning),
                        const SizedBox(height: 12),
                        _buildMacroRow(
                            'Fat', agg.fatProgress, GlassTheme.primary),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Activity Widgets Row
        Row(
          children: [
            Expanded(
                child: _buildActivityWidget(
              context,
              'Steps',
              '6,432',
              Icons.directions_walk_rounded,
              GlassTheme.warning,
              () {},
            )),
            const SizedBox(width: 10),
            Expanded(
                child: _buildActivityWidget(
              context,
              'Water',
              '${agg.hydrationMl}ml',
              Icons.water_drop_rounded,
              GlassTheme.educationColor,
              () => context.push('/today/health/hydration'),
            )),
            const SizedBox(width: 10),
            Expanded(
                child: _buildActivityWidget(
              context,
              'Sleep',
              '${agg.sleepHours.toStringAsFixed(1)}h',
              Icons.bedtime_rounded,
              GlassTheme.lifeColor,
              () => context.push('/today/health/sleep'),
            )),
          ],
        ),
      ],
    );
  }

  Widget _buildMainRing(HealthAggregates agg) {
    final progress = agg.dietProgress.clamp(0.0, 1.0);
    return SizedBox(
      width: 110,
      height: 110,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CircularProgressIndicator(
            value: 1.0,
            strokeWidth: 8,
            color: GlassTheme.cardGlass,
          ),
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 8,
            color: GlassTheme.healthColor,
            backgroundColor: Colors.transparent,
            strokeCap: StrokeCap.round,
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${agg.dietKcal}',
                  style: GlassTheme.headingMedium.copyWith(fontSize: 22),
                ),
                Text(
                  '/${agg.dietTargetKcal} kcal',
                  style: GlassTheme.bodySmall,
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMacroRow(String label, double progress, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: GlassTheme.label.copyWith(color: GlassTheme.textPrimary)),
            Text(
              '${(progress * 100).toInt()}%',
              style: GlassTheme.label.copyWith(color: color),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: GlassTheme.cardGlass,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 4,
          ),
        ),
      ],
    );
  }

  Widget _buildActivityWidget(BuildContext context, String title, String value,
      IconData icon, Color accentColor, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: GlassTheme.cardDecoration(radius: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accentColor, size: 18),
            const SizedBox(height: 10),
            Text(title, style: GlassTheme.bodySmall),
            const SizedBox(height: 2),
            Text(
              value,
              style: GlassTheme.headingSmall.copyWith(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
