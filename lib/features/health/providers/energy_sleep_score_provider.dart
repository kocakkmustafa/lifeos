import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/domain/services/energy_score_service.dart';
import 'package:lifeos/features/health/domain/services/sleep_score_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/providers/readiness_provider.dart';

// ─── Sleep Composite Data Providers ─────────────────────────────────────────

/// Sleep efficiency (time asleep / time in bed). Null when unavailable.
final sleepEfficiencyProvider = FutureProvider<double?>((ref) async {
  final repo = ref.watch(healthRepoV2Provider);
  final from = DateTime.now().subtract(const Duration(days: 7));
  final readings =
      await repo.getBiometrics('sleep_efficiency', from, DateTime.now());
  if (readings.isEmpty) return null;
  // Average efficiency over the period
  final sum = readings.fold(0.0, (a, r) => a + r.value);
  return sum / readings.length;
});

/// Bedtime offsets in minutes from midnight over recent nights.
final bedtimeMinutesProvider = FutureProvider<List<int>?>((ref) async {
  final repo = ref.watch(healthRepoV2Provider);
  final from = DateTime.now().subtract(const Duration(days: 7));
  final readings =
      await repo.getBiometrics('bedtime_minutes', from, DateTime.now());
  if (readings.isEmpty) return null;
  return readings.map((r) => r.value.round()).toList();
});

/// Waketime offsets in minutes from midnight over recent nights.
final waketimeMinutesProvider = FutureProvider<List<int>?>((ref) async {
  final repo = ref.watch(healthRepoV2Provider);
  final from = DateTime.now().subtract(const Duration(days: 7));
  final readings =
      await repo.getBiometrics('waketime_minutes', from, DateTime.now());
  if (readings.isEmpty) return null;
  return readings.map((r) => r.value.round()).toList();
});

/// Deep sleep percentage (fraction 0.0-1.0). Null when no stage data.
final deepSleepPercentProvider = FutureProvider<double?>((ref) async {
  final repo = ref.watch(healthRepoV2Provider);
  final from = DateTime.now().subtract(const Duration(days: 7));
  final readings =
      await repo.getBiometrics('deep_sleep_pct', from, DateTime.now());
  if (readings.isEmpty) return null;
  final sum = readings.fold(0.0, (a, r) => a + r.value);
  return sum / readings.length;
});

/// REM sleep percentage (fraction 0.0-1.0). Null when no stage data.
final remSleepPercentProvider = FutureProvider<double?>((ref) async {
  final repo = ref.watch(healthRepoV2Provider);
  final from = DateTime.now().subtract(const Duration(days: 7));
  final readings =
      await repo.getBiometrics('rem_sleep_pct', from, DateTime.now());
  if (readings.isEmpty) return null;
  final sum = readings.fold(0.0, (a, r) => a + r.value);
  return sum / readings.length;
});

// ─── Composite Sleep Score Provider ─────────────────────────────────────────

/// Computes the composite Sleep Score from duration, efficiency, consistency,
/// and depth data.
final compositeSleepScoreProvider =
    FutureProvider<CompositeSleepScore>((ref) async {
  final sleepDurations = await ref.watch(sleepDurationsProvider.future);
  final hrvValues = await ref.watch(hrvValuesProvider.future);
  final restingHRValues = await ref.watch(restingHRValuesProvider.future);
  final psqi = ref.watch(latestPSQIProvider);

  // Optional composite inputs
  final efficiency = await ref.watch(sleepEfficiencyProvider.future);
  final bedtimes = await ref.watch(bedtimeMinutesProvider.future);
  final waketimes = await ref.watch(waketimeMinutesProvider.future);
  final deepPct = await ref.watch(deepSleepPercentProvider.future);
  final remPct = await ref.watch(remSleepPercentProvider.future);

  return SleepScoreService.computeComposite(
    sleepDurationsHours: sleepDurations,
    sleepEfficiency: efficiency,
    bedtimeMinutesFromMidnight: bedtimes,
    waketimeMinutesFromMidnight: waketimes,
    deepSleepPercent: deepPct,
    remSleepPercent: remPct,
    psqiResult: psqi,
    recentHRVValues: hrvValues,
    recentRestingHR: restingHRValues,
    sources: ['sleep_duration', 'hrv', 'resting_hr'],
  );
});

// ─── Activity Minutes Provider ──────────────────────────────────────────────

/// Total activity minutes today (from workouts).
final todayActivityMinutesProvider = FutureProvider<double>((ref) async {
  final repo = ref.watch(healthRepoV2Provider);
  final todayStart = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );
  final workouts = await repo.getWorkouts(todayStart, DateTime.now());
  return workouts.fold<double>(0.0, (sum, w) => sum + w.durationMinutes);
});

// ─── Energy Score Provider ──────────────────────────────────────────────────

/// Computes the daily Energy Score from sleep, activity, stress, and HRV.
final energyScoreProvider = FutureProvider<EnergyScore>((ref) async {
  final baselineService = ref.watch(personalBaselineServiceProvider);

  // ── Sleep score ─────────────────────────────────────────────────────────
  final sleepResult = await ref.watch(compositeSleepScoreProvider.future);
  final sleepScore = sleepResult.score.toDouble();

  // ── Activity ────────────────────────────────────────────────────────────
  final activityMinutes =
      await ref.watch(todayActivityMinutesProvider.future);

  // ── Stress (0-100 where 100 = max stress) ──────────────────────────────
  final stressValues = ref.watch(dailyStressValuesProvider);
  double stressScore = 50; // neutral default
  if (stressValues.isNotEmpty) {
    final avg =
        stressValues.fold(0.0, (a, b) => a + b) / stressValues.length;
    stressScore = (avg / 10 * 100).clamp(0, 100);
  }

  // ── HRV baseline ───────────────────────────────────────────────────────
  final hrvValues = await ref.watch(hrvValuesProvider.future);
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

  // ── Steps ──────────────────────────────────────────────────────────────
  final stepsTarget = ref.watch(stepsGoalProvider);

  return EnergyScoreService.compute(
    sleepScore: sleepScore,
    activityMinutes: activityMinutes,
    activityTarget: 30,
    stepsTarget: stepsTarget,
    stressScore: stressScore,
    currentHrv: currentHrv,
    baselineHrv: baselineHrv,
  );
});
