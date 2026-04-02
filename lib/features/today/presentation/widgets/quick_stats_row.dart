import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/domain/today/entities/card_completion_status.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// 4 mini stat cards in a horizontal row: Energy, Streak, Tasks, Mood.
///
/// Watches real providers for dynamic data:
/// - Energy: computed from health aggregates (sleep + stress + hydration)
/// - Streak: longest current routine streak from TodayViewModel
/// - Tasks: completedCount / requiredCount from TodayViewModel
/// - Mood: last mood score from health entries, or "--"
class QuickStatsRow extends ConsumerWidget {
  const QuickStatsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayDateProvider);
    final agg = ref.watch(healthAggregatesProvider(today));
    final vmAsync = ref.watch(todayViewModelProvider);

    // Energy: composite score from sleep, stress, hydration (0-100)
    final energy = _computeEnergy(agg);

    // From TodayViewModel
    final vmData = vmAsync.valueOrNull;
    final completed = vmData?.completedCount ?? 0;
    final required = vmData?.requiredCount ?? 0;
    final allCards = [
      ...?vmData?.cards,
      ...?vmData?.routineCards,
    ];
    final totalTasks = allCards.isNotEmpty ? allCards.length : required;
    final doneTasks = allCards.isNotEmpty
        ? allCards
            .where((c) =>
                c.status ==
                    CardCompletionStatus.done ||
                c.isDone)
            .length
        : completed;

    // Streak: max streak across all routine cards
    final maxStreak = allCards.isEmpty
        ? 0
        : allCards
            .map((c) => c.streak)
            .fold<int>(0, (a, b) => a > b ? a : b);

    // Mood: from health entries (look for mood type, fall back to stress inverse)
    final moodValue = _computeMood(agg);

    return Row(
      children: [
        Expanded(
          child: _MiniStatCard(
            label: 'Energy',
            value: '$energy',
            icon: Icons.bolt_rounded,
            color: GlassTheme.warning,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniStatCard(
            label: 'Streak',
            value: maxStreak > 0 ? '${maxStreak}d' : '--',
            icon: Icons.local_fire_department_rounded,
            color: GlassTheme.secondary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniStatCard(
            label: 'Tasks',
            value: '$doneTasks/$totalTasks',
            icon: Icons.check_circle_outline_rounded,
            color: GlassTheme.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniStatCard(
            label: 'Mood',
            value: moodValue,
            icon: Icons.sentiment_satisfied_alt_rounded,
            color: GlassTheme.lifeColor,
          ),
        ),
      ],
    );
  }

  /// Composite energy score (0-100) from sleep, stress, and hydration.
  int _computeEnergy(HealthAggregates agg) {
    // Sleep component: 7h = 100%, scale linearly
    final sleepScore = (agg.sleepHours / 7.0).clamp(0.0, 1.0);
    // Stress component: lower stress = higher energy (0-100 scale, invert)
    final stressScore =
        agg.stressScore > 0 ? (1.0 - (agg.stressScore / 100.0)).clamp(0.0, 1.0) : 0.5;
    // Hydration component
    final hydrationScore = agg.hydrationProgress.clamp(0.0, 1.0);

    // Weighted average
    final raw = (sleepScore * 0.45 + stressScore * 0.30 + hydrationScore * 0.25) * 100;
    return raw.round().clamp(0, 100);
  }

  /// Mood display: use stress as proxy (invert to positivity scale).
  String _computeMood(HealthAggregates agg) {
    if (agg.stressScore > 0) {
      // Convert stress (0-100 bad) to mood (0-10 good)
      final mood = ((100 - agg.stressScore) / 10.0);
      return mood.toStringAsFixed(1);
    }
    return '--';
  }
}

class _MiniStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MiniStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: GlassTheme.cardDecoration(radius: 16),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: GlassTheme.headingSmall.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GlassTheme.label,
          ),
        ],
      ),
    );
  }
}
