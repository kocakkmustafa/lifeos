import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/domain/today/entities/today_view_model.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// AI-generated cross-domain insight card.
///
/// Generates a contextual insight based on real data from health aggregates
/// and TodayViewModel completion patterns.
class CrossDomainInsightCard extends ConsumerWidget {
  const CrossDomainInsightCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayDateProvider);
    final agg = ref.watch(healthAggregatesProvider(today));
    final vmAsync = ref.watch(todayViewModelProvider);
    final vm = vmAsync.valueOrNull;

    final insight = _generateInsight(agg, vm);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: GlassTheme.cardDecoration(
        radius: 16,
        color: GlassTheme.lifeColor.withValues(alpha: 0.04),
        border: GlassTheme.lifeColor.withValues(alpha: 0.12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: GlassTheme.lifeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.insights_rounded,
                  color: GlassTheme.lifeColor,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Cross-Domain Insight',
                style: GlassTheme.label.copyWith(
                  color: GlassTheme.lifeColor,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            insight.message,
            style: GlassTheme.bodyMedium.copyWith(
              color: GlassTheme.textPrimary.withValues(alpha: 0.85),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: insight.domains
                .map((d) => Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: _domainDot(
                        GlassTheme.moduleColor(d),
                        _capitalize(d),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  _InsightData _generateInsight(HealthAggregates agg, TodayViewModel? vm) {
    // Prioritize insights based on available data

    // Sleep + productivity correlation
    if (agg.sleepHours > 0 && vm != null && vm.cards.isNotEmpty) {
      final completionRate = vm.requiredCount > 0
          ? vm.completedCount / vm.requiredCount
          : 0.0;

      if (agg.sleepHours >= 7 && completionRate >= 0.5) {
        return _InsightData(
          'Good sleep (${agg.sleepHours.toStringAsFixed(1)}h) is helping your task completion rate today. Keep this pattern going.',
          ['health', 'education'],
        );
      }
      if (agg.sleepHours < 6) {
        return _InsightData(
          'Only ${agg.sleepHours.toStringAsFixed(1)}h of sleep logged. Consider lighter tasks today and prioritize rest tonight.',
          ['health', 'life'],
        );
      }
    }

    // Hydration + stress correlation
    if (agg.hydrationMl > 0 && agg.stressScore > 0) {
      if (agg.hydrationProgress < 0.5 && agg.stressScore > 60) {
        return _InsightData(
          'Hydration is at ${(agg.hydrationProgress * 100).round()}% and stress is elevated. Drinking water can help reduce cortisol levels.',
          ['health'],
        );
      }
    }

    // Routine streak insight
    if (vm != null && vm.routineCards.isNotEmpty) {
      final maxStreak = vm.routineCards
          .map((c) => c.streak)
          .fold<int>(0, (a, b) => a > b ? a : b);
      if (maxStreak >= 7) {
        return _InsightData(
          'You have a $maxStreak-day routine streak! Consistency compounds -- this habit is becoming automatic.',
          ['life', 'health'],
        );
      }
      final missedCount = vm.routineCards.where((c) => c.missedYesterday).length;
      if (missedCount > 0) {
        return _InsightData(
          '$missedCount routine${missedCount > 1 ? 's were' : ' was'} missed yesterday. A small recovery today builds resilience.',
          ['life'],
        );
      }
    }

    // Diet + finance correlation
    if (agg.dietKcal > 0 && vm?.hasFinance == true) {
      return const _InsightData(
        'Tracking both nutrition and finances builds awareness. Patterns in one area often predict the other.',
        ['health', 'finance'],
      );
    }

    // Default fallback with actual data acknowledgment
    if (vm != null && vm.cards.isNotEmpty) {
      return _InsightData(
        'You have ${vm.cards.length + vm.routineCards.length} items today. Focus on completing required tasks first for maximum impact.',
        ['life', 'education'],
      );
    }

    return const _InsightData(
      'Start tracking your routines to unlock cross-domain insights. Patterns emerge when you have consistent data.',
      ['life'],
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  Widget _domainDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GlassTheme.bodySmall.copyWith(color: GlassTheme.textTertiary),
        ),
      ],
    );
  }
}

class _InsightData {
  final String message;
  final List<String> domains;
  const _InsightData(this.message, this.domains);
}
