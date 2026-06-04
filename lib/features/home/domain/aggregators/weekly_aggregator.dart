import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/providers/finance_provider.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/features/education/providers/education_provider.dart';
import 'package:lifeos/features/life/providers/life_provider.dart';

class WeeklyData {
  // Finance
  final double avgNetWorth;
  final double avgSavingsRate;

  // Health
  final double avgVitality;
  final double avgSleep;
  final double avgRecovery;

  // Education
  final double totalStudyHours;
  final double avgStudyConsistency;

  // Life
  final double avgAlignment;

  const WeeklyData({
    required this.avgNetWorth,
    required this.avgSavingsRate,
    required this.avgVitality,
    required this.avgSleep,
    required this.avgRecovery,
    required this.totalStudyHours,
    required this.avgStudyConsistency,
    required this.avgAlignment,
  });

  factory WeeklyData.empty() => const WeeklyData(
        avgNetWorth: 0,
        avgSavingsRate: 0,
        avgVitality: 0,
        avgSleep: 0,
        avgRecovery: 0,
        totalStudyHours: 0,
        avgStudyConsistency: 0,
        avgAlignment: 0,
      );
}

// ─── WEEKLY AGGREGATOR PROVIDER ──────────────────────────────────────────────

final weeklyAggregatorProvider = FutureProvider<WeeklyData>((ref) async {
  // In a real app, this would query historical data from Hive for the last 7 days.
  // For now, we simulate aggregation by taking current values and potentially
  // identifying "trends" if history was available.

  final financialHealth = await ref.watch(financialHealthProvider.future);
  final portfolio = await ref.watch(portfolioProvider.future);

  final now = DateTime.now();
  // Use a date-only key so the .family cache is stable across the day and
  // doesn't churn on every millisecond change of DateTime.now().
  final today = DateTime(now.year, now.month, now.day);
  final healthScore = await ref.watch(healthScoreProvider(today).future);

  final educationState = ref.watch(educationProvider);
  final lifeState = ref.watch(lifeProvider);

  // Mock Aggregation Logic (Smoothing)
  // Real implementation would be: sum(last 7 days) / 7

  // If we had historical vitals, iterate here.
  // Using current snapshot as proxy for "avg" for this milestone

  return WeeklyData(
    avgNetWorth: portfolio
        .netWorth, // Smoothing: take a 7-day moving avg if real history exists
    avgSavingsRate: financialHealth.savingsRate,
    avgVitality: (healthScore.fitnessScore +
            healthScore.recoveryScore +
            healthScore.sleepScore +
            healthScore.dietScore) /
        4,
    avgSleep: 7.2, // Mock smoothed value
    avgRecovery: 85, // Mock smoothed value
    totalStudyHours: educationState.dailySnapshot.totalStudyTimeHours *
        3, // Mock projection/sum
    avgStudyConsistency: 0.8,
    avgAlignment: lifeState.alignmentScore.value,
  );
});
