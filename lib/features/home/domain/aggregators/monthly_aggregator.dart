import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/home/domain/aggregators/weekly_aggregator.dart';

class MonthlyData {
  final double netWorthTrend; // % Change
  final double healthStability; // Variance
  final double learningMomentum; // Slope of hours
  final double lifeBalanceDelta; // Change in alignment

  // Aggregated scores for Radar (smoothed over 30 days)
  final double radarFreedom;
  final double radarDiscipline;
  final double radarGrowth;
  final double radarEnergy;
  final double radarAlignment;
  final double radarSatisfaction;

  const MonthlyData({
    required this.netWorthTrend,
    required this.healthStability,
    required this.learningMomentum,
    required this.lifeBalanceDelta,
    required this.radarFreedom,
    required this.radarDiscipline,
    required this.radarGrowth,
    required this.radarEnergy,
    required this.radarAlignment,
    required this.radarSatisfaction,
  });
}

final monthlyAggregatorProvider = FutureProvider<MonthlyData>((ref) async {
  final weekly = await ref.watch(weeklyAggregatorProvider.future);

  // 1. Calculate Trends based on Weekly snapshots
  // In real db, compare Week 4 vs Week 1

  // Mock Logic for trends:
  const nwTrend = 0.05; // +5%

  // Stability: 1.0 - Variance
  const healthStability = 0.9;

  return MonthlyData(
    netWorthTrend: nwTrend,
    healthStability: healthStability,
    learningMomentum: 1.2, // Positive slope
    lifeBalanceDelta: 0.1,

    // Smooth Radar Data
    // We map weekly avg directly to radar axes for now, but
    // ideally this is a 30-day moving average.
    radarFreedom: (weekly.avgNetWorth / 100000 * 10).clamp(0.0, 10.0),
    radarDiscipline: (weekly.avgStudyConsistency * 10).clamp(0.0, 10.0),
    radarGrowth: 7.5, // Mocked 30-day growth score
    radarEnergy: (weekly.avgVitality / 10).clamp(0.0, 10.0),
    radarAlignment: weekly.avgAlignment,
    radarSatisfaction: 7.8, // Mocked 30-day avg
  );
});
