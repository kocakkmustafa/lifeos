import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/services/correlation_engine.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';

// ─── CORRELATION ENGINE SINGLETON ───────────────────────────────────────────

final correlationEngineProvider = Provider<CorrelationEngine>((ref) {
  return CorrelationEngine();
});

// ─── METRIC COLLECTION DATE RANGE ───────────────────────────────────────────

/// The number of days to look back when collecting metrics for correlation.
const int _correlationDaysBack = 30;

// ─── METRIC SERIES COLLECTOR ────────────────────────────────────────────────

/// Collects metric series from all modules for the last [_correlationDaysBack] days.
///
/// This provider gathers data from health, education, finance, and life modules,
/// then feeds them into the correlation engine.
final correlationMetricsProvider =
    FutureProvider<List<MetricSeries>>((ref) async {
  final healthRepo = ref.watch(healthRepositoryProvider);

  final today = DateTime.now();
  final dates = List.generate(
    _correlationDaysBack,
    (i) => DateTime(today.year, today.month, today.day)
        .subtract(Duration(days: i)),
  );

  // Collect health metrics across all dates
  final sleepValues = <DateTime, double>{};
  final stressValues = <DateTime, double>{};
  final energyValues = <DateTime, double>{};
  final fitnessScoreValues = <DateTime, double>{};
  final dietScoreValues = <DateTime, double>{};
  final recoveryScoreValues = <DateTime, double>{};

  for (final date in dates) {
    try {
      final score = await healthRepo.getDailyScore(date);
      if (score.sleepScore > 0) sleepValues[date] = score.sleepScore;
      if (score.stressLevel > 0) stressValues[date] = score.stressLevel;
      if (score.energyLevel > 0) energyValues[date] = score.energyLevel;
      if (score.fitnessScore > 0) {
        fitnessScoreValues[date] = score.fitnessScore;
      }
      if (score.dietScore > 0) dietScoreValues[date] = score.dietScore;
      if (score.recoveryScore > 0) {
        recoveryScoreValues[date] = score.recoveryScore;
      }
    } catch (_) {
      // Skip dates with fetch errors
    }
  }

  return [
    MetricSeries(
      id: 'sleep_score',
      label: 'Uyku Puani',
      module: 'health',
      values: sleepValues,
    ),
    MetricSeries(
      id: 'stress_level',
      label: 'Stres Seviyesi',
      module: 'health',
      values: stressValues,
    ),
    MetricSeries(
      id: 'energy_level',
      label: 'Enerji Seviyesi',
      module: 'health',
      values: energyValues,
    ),
    MetricSeries(
      id: 'fitness_score',
      label: 'Fitness Puani',
      module: 'health',
      values: fitnessScoreValues,
    ),
    MetricSeries(
      id: 'diet_score',
      label: 'Beslenme Puani',
      module: 'health',
      values: dietScoreValues,
    ),
    MetricSeries(
      id: 'recovery_score',
      label: 'Toparlanma Puani',
      module: 'health',
      values: recoveryScoreValues,
    ),
  ];
});

// ─── TOP CORRELATIONS PROVIDER ──────────────────────────────────────────────

/// Returns the top 10 most significant correlations across all modules.
final topCorrelationsProvider =
    FutureProvider<List<CorrelationResult>>((ref) async {
  final metrics = await ref.watch(correlationMetricsProvider.future);
  final engine = ref.watch(correlationEngineProvider);

  return engine.topCorrelations(metrics, n: 10);
});

/// Invalidates the correlation cache and forces a recomputation.
void invalidateCorrelations(WidgetRef ref) {
  ref.read(correlationEngineProvider).clearCache();
  ref.invalidate(correlationMetricsProvider);
  ref.invalidate(topCorrelationsProvider);
}
