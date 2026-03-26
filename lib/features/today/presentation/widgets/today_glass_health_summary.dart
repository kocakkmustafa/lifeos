import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';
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
        GlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Daily Goal',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                  Icon(Icons.more_horiz, color: Colors.white54),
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
                            Colors.blueAccent),
                        const SizedBox(height: 12),
                        _buildMacroRow(
                            'Carbs', agg.carbsProgress, GlassTheme.accentOrange),
                        const SizedBox(height: 12),
                        _buildMacroRow(
                            'Fat', agg.fatProgress, GlassTheme.accentGreen),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Activity & Data Widgets Row
        Row(
          children: [
            Expanded(
                child: _buildActivityWidget(
              context,
              'Steps',
              '6,432',
              Icons.directions_walk,
              GlassTheme.accentOrange,
              () => {},
            )),
            const SizedBox(width: 12),
            Expanded(
                child: _buildActivityWidget(
              context,
              'Water',
              '${agg.hydrationMl}ml',
              Icons.water_drop,
              Colors.blueAccent,
              () => context.push('/today/health/hydration'),
            )),
            const SizedBox(width: 12),
            Expanded(
                child: _buildActivityWidget(
              context,
              'Sleep',
              '${agg.sleepHours.toStringAsFixed(1)}h',
              Icons.bedtime,
              Colors.deepPurpleAccent,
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
      width: 120,
      height: 120,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: 1.0,
            strokeWidth: 10,
            color: GlassTheme.glassWhite.withValues(alpha: 0.1),
          ),
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 10,
            color: GlassTheme.accentGreen,
            backgroundColor: Colors.transparent,
            strokeCap: StrokeCap.round,
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${agg.dietKcal}',
                  style: const TextStyle(
                    color: GlassTheme.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '/${agg.dietTargetKcal} kcal',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMacroRow(String label, double progress, Color glowColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold)),
            Text('${(progress * 100).toInt()}%',
                style: TextStyle(
                    color: glowColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 6),
        Stack(
          children: [
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: GlassTheme.glassWhite.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            FractionallySizedBox(
              widthFactor: progress.clamp(0.0, 1.0),
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: glowColor,
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: [
                    BoxShadow(
                        color: glowColor.withValues(alpha: 0.5), blurRadius: 4),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActivityWidget(BuildContext context, String title, String value,
      IconData icon, Color accentColor, VoidCallback onTap) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accentColor, size: 20),
          const SizedBox(height: 12),
          Text(title,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
