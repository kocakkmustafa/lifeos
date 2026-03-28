import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/services/personal_baseline_service.dart';
import 'package:lifeos/features/health/domain/services/readiness_score_service.dart';
import 'package:lifeos/features/health/domain/services/sleep_score_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';

// ─── Service Providers ──────────────────────────────────────────────────────

final personalBaselineServiceProvider =
    Provider<PersonalBaselineService>((ref) => PersonalBaselineService());

final readinessScoreServiceProvider =
    Provider<ReadinessScoreService>((ref) => const ReadinessScoreService());

// ─── Readiness Score Provider ───────────────────────────────────────────────

/// Computes the daily Readiness Score from sleep, HRV, RHR, strain, and
/// stress data.
///
/// Depends on data providers in `health_providers_v2.dart` for biometric
/// readings and uses [PersonalBaselineService] for 30-day rolling baselines.
final readinessScoreProvider = FutureProvider<ReadinessScore>((ref) async {
  final service = ref.watch(readinessScoreServiceProvider);
  final baselineService = ref.watch(personalBaselineServiceProvider);

  // ── Gather raw data ───────────────────────────────────────────────────
  final sleepDurations = await ref.watch(sleepDurationsProvider.future);
  final hrvValues = await ref.watch(hrvValuesProvider.future);
  final restingHRValues = await ref.watch(restingHRValuesProvider.future);

  // ── Sleep score (reuse existing SleepScoreService) ────────────────────
  final sleepSubScore = SleepScoreService.compute(
    sleepDurationsHours: sleepDurations,
    recentHRVValues: hrvValues,
    recentRestingHR: restingHRValues,
  );
  final sleepScore = sleepSubScore.value;

  // ── Sleep debt ────────────────────────────────────────────────────────
  final recentSleep = sleepDurations.length > 7
      ? sleepDurations.sublist(sleepDurations.length - 7)
      : sleepDurations;
  final sleepDebt = SleepScoreService.computeSleepDebt(recentSleep);

  // ── HRV baseline via PersonalBaselineService ──────────────────────────
  final currentHrv = hrvValues.isNotEmpty ? hrvValues.last : null;
  double? baselineHrv;
  if (currentHrv != null) {
    final hrvBaseline = await baselineService.compare(
      metricId: 'hrv_rmssd',
      label: 'HRV',
      todayValue: currentHrv,
    );
    baselineHrv = hrvBaseline.baselineValue;
  }

  // ── Resting HR baseline via PersonalBaselineService ───────────────────
  final currentRhr =
      restingHRValues.isNotEmpty ? restingHRValues.last : null;
  double? baselineRhr;
  if (currentRhr != null) {
    final rhrBaseline = await baselineService.compare(
      metricId: 'resting_hr',
      label: 'Resting HR',
      todayValue: currentRhr,
    );
    baselineRhr = rhrBaseline.baselineValue;
  }

  // ── Stress (invert from health-score where 100 = no stress) ──────────
  final stressValues = ref.watch(dailyStressValuesProvider);
  double stressScore = 50; // default neutral
  if (stressValues.isNotEmpty) {
    final avg =
        stressValues.fold(0.0, (a, b) => a + b) / stressValues.length;
    // stressValues are 0-10 (higher = more stress). Scale to 0-100.
    stressScore = (avg / 10 * 100).clamp(0, 100);
  }

  // ── Previous day strain (use system strain if available, else default)
  double previousDayLoad = 50;
  try {
    final strain = await ref.watch(systemStrainProvider.future);
    previousDayLoad = strain.finalScore;
  } catch (_) {
    // System strain unavailable; keep default.
  }

  // ── Compute readiness ─────────────────────────────────────────────────
  return service.compute(ReadinessInput(
    sleepScore: sleepScore,
    currentHrv: currentHrv,
    baselineHrv: baselineHrv,
    currentRhr: currentRhr,
    baselineRhr: baselineRhr,
    previousDayLoadScore: previousDayLoad,
    stressScore: stressScore,
    sleepDebtHours: sleepDebt,
  ));
});
