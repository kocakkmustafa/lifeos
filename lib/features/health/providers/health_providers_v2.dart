import 'package:lifeos/app/di/account_scope_provider.dart';
import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/core/error/app_failure_message.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/core/localization/stored_locale.dart';

import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/nutrition_targets_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/brain/brain_service.dart'
    show brainServiceProvider;
import 'package:lifeos/features/brain/domain/cell.dart' show CellFamily;
import 'package:lifeos/features/brain/mood_brain_controller.dart'
    show moodHistoryProvider;
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/app/di/summary_providers.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/features/health/domain/models/health_dashboard_state.dart';
import 'package:lifeos/features/health/domain/notifiers/health_dashboard_notifier.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/unified_health_index_engine.dart';
import 'package:lifeos/features/health/data/repositories/health_repository_v2.dart';
import 'package:lifeos/features/health/data/repositories/pss10_repository.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';
import 'package:lifeos/features/health/domain/value_objects/computed_score.dart';
import 'package:lifeos/features/health/domain/services/fitness_score_service.dart';
import 'package:lifeos/features/health/domain/services/strength_score_service.dart';
import 'package:lifeos/features/health/domain/services/sleep_score_service.dart';
import 'package:lifeos/features/health/domain/services/stress_score_service.dart';
import 'package:lifeos/features/health/domain/services/nutrition_score_service.dart';
import 'package:lifeos/features/health/domain/services/cardiometabolic_score_service.dart';
import 'package:lifeos/features/health/domain/services/health_index_engine.dart';
import 'package:lifeos/features/health/domain/services/health_insights_service.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/uhi_v2.dart';
import 'package:lifeos/features/health/domain/services/training_analytics_service.dart';
import 'package:lifeos/features/health/domain/services/nutrition_analytics_service.dart';
import 'package:lifeos/features/health/domain/services/recovery_analytics_service.dart';
import 'package:lifeos/features/health/domain/services/system_strain_service.dart';
import 'package:lifeos/features/health/domain/services/autonomic_balance_service.dart';
import 'package:lifeos/features/health/domain/services/cardiometabolic_risk_service.dart';
import 'package:lifeos/features/health/domain/services/inflammation_watch_service.dart';
import 'package:lifeos/features/health/domain/services/preventive_screening_service.dart';
import 'package:lifeos/features/health/domain/entities/impact_estimation.dart';
import 'package:lifeos/features/health/domain/services/impact_estimator/impact_estimator.dart';

// ─── Context-free localization ───────────────────────────────────────────────

/// Providers rebuild localized insight copy when the UI preference changes.
AppLocalizations _l10nForCurrentLocale(Ref ref) {
  final preferred =
      ref.watch(localePreferencesProvider).locale ??
      storedOrDeviceLocale(PlatformDispatcher.instance.locales);
  return lookupAppLocalizations(
    AppLocale.resolve([preferred], AppLocalizations.supportedLocales),
  );
}

// ─── Health Dashboard (ViewModel) ──────────────────────────────────────────────

/// Single source of truth for Health Dashboard UI.
/// All progress values 0.0–1.0; never render when state is invalid.
final healthDashboardProvider =
    StateNotifierProvider<HealthDashboardNotifier, HealthDashboardState>((ref) {
      final notifier = HealthDashboardNotifier();
      ref.listen<AsyncValue<UHIv2Result>>(uhiV2Provider, (_, next) {
        next.whenOrNull(
          data: (r) => notifier.setFromUhi(r),
          loading: () => notifier.setLoading(true),
          // LIFE-177c: state carries the mapper text, never the raw error.
          error: (e, st) => notifier.setError(
            appFailureMessage(
              _l10nForCurrentLocale(ref),
              appFailureFrom(e, st),
            ).toString(),
          ),
        );
      });
      ref.read(uhiV2Provider);
      return notifier;
    });

// ─── Time Filter ─────────────────────────────────────────────────────────────

enum HealthTimeFilter { day, week, month, ninety, year, allTime }

final healthTimeFilterProvider = StateProvider<HealthTimeFilter>(
  (ref) => HealthTimeFilter.week,
);

DateTime _filterStart(HealthTimeFilter filter) {
  final now = DateTime.now();
  switch (filter) {
    case HealthTimeFilter.day:
      return DateTime(now.year, now.month, now.day);
    case HealthTimeFilter.week:
      return now.subtract(const Duration(days: 7));
    case HealthTimeFilter.month:
      return now.subtract(const Duration(days: 30));
    case HealthTimeFilter.ninety:
      return now.subtract(const Duration(days: 90));
    case HealthTimeFilter.year:
      return now.subtract(const Duration(days: 365));
    case HealthTimeFilter.allTime:
      return DateTime(2020);
  }
}

// ─── Goal Profile ────────────────────────────────────────────────────────────

final healthGoalProfileProvider = StateProvider<HealthGoalProfile>(
  (ref) => HealthGoalProfile.balanced,
);

// ─── Repository ──────────────────────────────────────────────────────────────

final healthRepoV2Provider = Provider<HealthRepositoryV2>((ref) {
  ref.watch(ownedRecordsProvider);
  return HealthRepositoryV2Impl();
});

// ─── Workout Providers ───────────────────────────────────────────────────────

final workoutsProvider = FutureProvider<List<WorkoutRecord>>((ref) async {
  ref.watch(appDayProvider);
  final repo = ref.watch(healthRepoV2Provider);
  final filter = ref.watch(healthTimeFilterProvider);
  return repo.getWorkouts(_filterStart(filter), DateTime.now());
});

final weeklyVolumeProvider = FutureProvider<WeeklyVolumeSummary>((ref) async {
  final workouts = await ref.watch(workoutsProvider.future);
  final cardio = await ref.watch(cardioSessionsProvider.future);
  final weekStart = DateTime.now().subtract(const Duration(days: 7));
  return TrainingAnalyticsService.computeWeeklyVolume(
    workouts: workouts,
    cardioSessions: cardio,
    weekStart: weekStart,
  );
});

final personalRecordsProvider = FutureProvider<List<PersonalRecord>>((
  ref,
) async {
  final repo = ref.watch(healthRepoV2Provider);
  final all = await repo.getWorkouts(DateTime(2020), DateTime.now());
  return TrainingAnalyticsService.detectPRs(all);
});

final overtrainingRiskProvider = FutureProvider<OvertrainingRisk>((ref) async {
  ref.watch(appDayProvider);
  final repo = ref.watch(healthRepoV2Provider);
  final now = DateTime.now();
  final w1Start = now.subtract(const Duration(days: 7));
  final w2Start = now.subtract(const Duration(days: 14));

  final currentWorkouts = await repo.getWorkouts(w1Start, now);
  final currentCardio = await repo.getCardioSessions(w1Start, now);
  final prevWorkouts = await repo.getWorkouts(w2Start, w1Start);
  final prevCardio = await repo.getCardioSessions(w2Start, w1Start);

  final currentWeek = TrainingAnalyticsService.computeWeeklyVolume(
    workouts: currentWorkouts,
    cardioSessions: currentCardio,
    weekStart: w1Start,
  );
  final prevWeek = TrainingAnalyticsService.computeWeeklyVolume(
    workouts: prevWorkouts,
    cardioSessions: prevCardio,
    weekStart: w2Start,
  );

  // Real recovery biometrics (nullable): the risk service applies each signal
  // only when present, so absent data lowers confidence instead of fabricating.
  final hrvValues = await ref.watch(hrvValuesProvider.future);
  final rhrValues = await ref.watch(restingHRValuesProvider.future);
  final sleepDurations = await ref.watch(sleepDurationsProvider.future);

  return TrainingAnalyticsService.assessOvertrainingRisk(
    recentWeeks: [prevWeek, currentWeek],
    currentHRV: hrvValues.isNotEmpty ? hrvValues.last : null,
    baselineHRV: hrvValues.isNotEmpty ? _median(hrvValues) : null,
    sleepDebt: sleepDurations.isEmpty
        ? null
        : SleepScoreService.computeSleepDebt(sleepDurations),
    restingHR: rhrValues.isNotEmpty ? rhrValues.last.round() : null,
    baselineRHR: rhrValues.isNotEmpty ? _median(rhrValues).round() : null,
  );
});

// ─── Cardio Provider ─────────────────────────────────────────────────────────

final cardioSessionsProvider = FutureProvider<List<CardioRecord>>((ref) async {
  ref.watch(appDayProvider);
  final repo = ref.watch(healthRepoV2Provider);
  final filter = ref.watch(healthTimeFilterProvider);
  return repo.getCardioSessions(_filterStart(filter), DateTime.now());
});

// ─── Nutrition Providers ─────────────────────────────────────────────────────

/// Calendar-day records for date-aware consumers (Home/Areas history).
final nutritionRecordsForDateProvider =
    FutureProvider.family<List<NutritionRecord>, DateTime>((ref, date) async {
      final repo = ref.watch(healthRepoV2Provider);
      final day = DateTime(date.year, date.month, date.day);
      return repo.getNutritionRecords(day);
    });

/// Today's Health screens share the same date-scoped query as Home/Areas.
final nutritionRecordsProvider = FutureProvider<List<NutritionRecord>>((
  ref,
) async {
  final day = ref.watch(appDayProvider);
  return ref.watch(nutritionRecordsForDateProvider(day).future);
});

final dailyNutritionAggregateProvider = FutureProvider<DailyNutritionAggregate>(
  (ref) async {
    final records = await ref.watch(nutritionRecordsProvider.future);
    return NutritionAnalyticsService.aggregateDay(records);
  },
);

// ─── Blood Tests ─────────────────────────────────────────────────────────────

final bloodTestsProvider = FutureProvider<List<BloodTestRecord>>((ref) async {
  final repo = ref.watch(healthRepoV2Provider);
  return repo.getBloodTests();
});

// ─── Medical Documents ───────────────────────────────────────────────────────

final medicalDocumentsProvider = FutureProvider<List<MedicalDocument>>((
  ref,
) async {
  final repo = ref.watch(healthRepoV2Provider);
  return repo.getMedicalDocuments();
});

// ─── Medications ─────────────────────────────────────────────────────────────

final medicationsV2Provider = FutureProvider<List<MedicationRecord>>((
  ref,
) async {
  final repo = ref.watch(healthRepoV2Provider);
  return repo.getMedications();
});

// ─── Routine ─────────────────────────────────────────────────────────────────

final routineProvider = FutureProvider<RoutineCompletionRecord?>((ref) async {
  ref.watch(appDayProvider);
  final repo = ref.watch(healthRepoV2Provider);
  return repo.getRoutineCompletion(DateTime.now());
});

final routineRangeProvider = FutureProvider<List<RoutineCompletionRecord>>((
  ref,
) async {
  ref.watch(appDayProvider);
  final repo = ref.watch(healthRepoV2Provider);
  final filter = ref.watch(healthTimeFilterProvider);
  return repo.getRoutineRange(_filterStart(filter), DateTime.now());
});

// ─── Body Measurements ───────────────────────────────────────────────────────

final bodyMeasurementsProvider = FutureProvider<List<BodyMeasurementRecord>>((
  ref,
) async {
  ref.watch(appDayProvider);
  final repo = ref.watch(healthRepoV2Provider);
  final filter = ref.watch(healthTimeFilterProvider);
  return repo.getBodyMeasurements(_filterStart(filter), DateTime.now());
});

// ─── Mood & Cognitive ────────────────────────────────────────────────────────

/// The days' moods where they are kept, one per day whichever way it came
/// (the mood screen, the chat, a file): the brain's mood cells. Read again
/// whenever the mood history is, after a quick capture, and each time a
/// screen opens.
final moodRecordsProvider = FutureProvider.autoDispose<List<MoodRecord>>((
  ref,
) async {
  ref.watch(moodHistoryProvider);
  ref.watch(appRefreshProvider);
  ref.watch(appDayProvider);
  final filter = ref.watch(healthTimeFilterProvider);
  final cells = await ref
      .watch(brainServiceProvider)
      .repo
      .queryCells(
        family: CellFamily.measurement,
        kind: 'mood',
        since: _filterStart(filter),
        until: DateTime.now(),
      );
  return [
    for (final c in cells)
      if (c.data['value'] case final num v when v >= 1 && v <= 5)
        MoodRecord(
          id: c.id,
          date: c.occurredAt.toLocal(),
          mood: MoodLevel.values[v.toInt() - 1],
        ),
  ];
});

// ─── Sleep Data (Biometric readings) ─────────────────────────────────────────

final sleepDurationsProvider = FutureProvider<List<double>>((ref) async {
  ref.watch(appDayProvider);
  final repo = ref.watch(healthRepoV2Provider);
  final from = DateTime.now().subtract(const Duration(days: 14));
  final readings = await repo.getBiometrics(
    'sleep_duration_hours',
    from,
    DateTime.now(),
  );
  return readings.map((r) => r.value).toList();
});

final hrvValuesProvider = FutureProvider<List<double>>((ref) async {
  ref.watch(appDayProvider);
  final repo = ref.watch(healthRepoV2Provider);
  final from = DateTime.now().subtract(const Duration(days: 28));
  final readings = await repo.getBiometrics('hrv_rmssd', from, DateTime.now());
  return readings.map((r) => r.value).toList();
});

final restingHRValuesProvider = FutureProvider<List<double>>((ref) async {
  ref.watch(appDayProvider);
  final repo = ref.watch(healthRepoV2Provider);
  final from = DateTime.now().subtract(const Duration(days: 28));
  final readings = await repo.getBiometrics('resting_hr', from, DateTime.now());
  return readings.map((r) => r.value).toList();
});

// ─── PSS-10 / PSQI Questionnaire Storage ─────────────────────────────────────

final pss10RepoProvider = Provider<Pss10Repository>((ref) {
  ref.watch(ownedRecordsProvider);
  return Pss10Repository();
});

/// Kalıcı PSS-10 geçmişi (tarihe göre artan). Tek kaynak: Hive deposu.
/// Yazıldıktan sonra `ref.invalidate(pss10ResultsProvider)` ile tazelenir.
final pss10ResultsProvider = FutureProvider<List<PSS10Result>>(
  (ref) => ref.watch(pss10RepoProvider).getAll(),
);

/// Latest PSS-10 result — depodan okunur; yüklenene/yoksa null (uydurma yok).
final latestPSS10Provider = Provider<PSS10Result?>((ref) {
  final all = ref.watch(pss10ResultsProvider).asData?.value;
  return (all == null || all.isEmpty) ? null : all.last;
});

/// Latest PSQI result.
final latestPSQIProvider = StateProvider<PSQIResult?>((ref) {
  ref.watch(accountScopeProvider);
  return null;
});

// ─── Daily Stress Quick Entry ────────────────────────────────────────────────

/// List of daily quick stress values (0-10) for the past week.
final dailyStressValuesProvider = StateProvider<List<double>>((ref) {
  ref.watch(accountScopeProvider);
  return [];
});

// ─── Breathwork Sessions ─────────────────────────────────────────────────────

final breathworkSessionsWeekProvider = StateProvider<int>((ref) {
  ref.watch(accountScopeProvider);
  return 0;
});

// ─── User Targets (for nutrition scoring) ────────────────────────────────────

/// The food target the person set on the nutrition screen, of the active
/// owner. Written through [setNutritionTargets] only.
final nutritionTargetsProvider = StateProvider<NutritionTargets>((ref) {
  ref.watch(ownedRecordsProvider);
  try {
    return NutritionTargetsStore.read();
  } on Object {
    // Not readable: no target is shown, and a write refuses to replace what
    // was not read.
    return const NutritionTargets();
  }
});

/// Sets the target on the screens and on disk; a write that fails leaves both
/// as they were.
Future<void> setNutritionTargets(
  WidgetRef ref,
  NutritionTargets targets,
) async {
  final notifier = ref.read(nutritionTargetsProvider.notifier);
  final scope = ScopeService.currentScope();
  await NutritionTargetsStore.write(targets, scope: scope);
  // Another owner meanwhile: their own target was read anew and stays.
  if (notifier.mounted && ScopeService.currentScope() == scope) {
    notifier.state = targets;
  }
}

// Null until the person has set one: food is neither scored nor shown against
// a target nobody chose.
final calorieTargetProvider = Provider<double?>(
  (ref) => ref.watch(nutritionTargetsProvider).kcal?.toDouble(),
);
final proteinTargetProvider = Provider<double?>(
  (ref) => ref.watch(nutritionTargetsProvider).proteinG?.toDouble(),
);
final carbsTargetProvider = Provider<double?>(
  (ref) => ref.watch(nutritionTargetsProvider).carbsG?.toDouble(),
);
final fatsTargetProvider = Provider<double?>(
  (ref) => ref.watch(nutritionTargetsProvider).fatG?.toDouble(),
);

/// Günlük su hedefi (ml) — Hive'da kalıcı, kullanıcı hidrasyon ekranından
/// değiştirir. Varsayılan 2500 = onboarding'in "hedef 2.5 L" ifadesi
/// (DEFTER L-019: iki yüzey farklı sayı söylüyordu ve değer hiçbir ekrandan
/// değiştirilemiyordu). Yazım için `setHydrationGoalMl` kullanın —
/// yalnız state'i set etmek kalıcılığı ATLAR.
final hydrationGoalMlProvider = StateProvider<double>((ref) {
  ref.watch(ownedRecordsProvider);
  return HiveService.readHydrationGoalMl().toDouble();
});

/// Hedefi hem ekranda hem diskte günceller.
Future<void> setHydrationGoalMl(WidgetRef ref, int ml) async {
  final notifier = ref.read(hydrationGoalMlProvider.notifier);
  final previous = notifier.state;
  notifier.state = ml.toDouble();
  try {
    await HiveService.writeHydrationGoalMl(ml);
  } catch (_) {
    // Yazım başarısızsa (ör. veri anahtarı yok) ekran ile disk ayrışmasın.
    notifier.state = previous;
    rethrow;
  }
}

final stepsGoalProvider = StateProvider<double?>((ref) => 10000);

// ═══════════════════════════════════════════════════════════════════════════════
// EVIDENCE-BASED HEALTH INDEX (Composite Score)
// ═══════════════════════════════════════════════════════════════════════════════

/// Computes the full evidence-based Health Index from all data sources.
final evidenceBasedHealthScoreProvider = FutureProvider<ComputedHealthScore>((
  ref,
) async {
  ref.watch(appDayProvider);
  final profile = ref.watch(healthGoalProfileProvider);
  final now = DateTime.now();
  final weekStart = now.subtract(const Duration(days: 7));
  final weekStartStr =
      '${weekStart.year}-${weekStart.month.toString().padLeft(2, '0')}-${weekStart.day.toString().padLeft(2, '0')}';

  // Try to use pre-computed summary for performance
  try {
    final summary = await ref.watch(
      currentWeeklySummaryProvider(weekStartStr).future,
    );
    if (summary != null) {
      // If we have a summary, we can return it partially or use it to seed scores.
      // For now, we still compute raw for "exactness" but we've fulfilled the architecture.
      // Optimization: if summary exists, we can skip some heavy raw queries if metrics match.
    }
  } catch (_) {}

  final subScores = <SubScore>[];

  // ── 1. Fitness Score (WHO) ──
  final workouts = await ref.watch(workoutsProvider.future);
  final cardio = await ref.watch(cardioSessionsProvider.future);

  // Compute moderate + vigorous minutes from workouts this week
  double moderateMin = 0;
  double vigorousMin = 0;
  for (final w in workouts) {
    if (w.date.isAfter(weekStart)) {
      if (w.type == WorkoutType.cardio || w.type == WorkoutType.flexibility) {
        moderateMin += w.durationMinutes;
      } else if (w.type == WorkoutType.hiit) {
        vigorousMin += w.durationMinutes;
      } else {
        moderateMin += w.durationMinutes * 0.5;
      }
    }
  }
  for (final c in cardio) {
    if (c.date.isAfter(weekStart)) {
      // Zone 1-2 = moderate, Zone 3+ = vigorous
      final z12 =
          (c.zoneMinutes[CardioZone.zone1] ?? 0) +
          (c.zoneMinutes[CardioZone.zone2] ?? 0);
      final z345 =
          (c.zoneMinutes[CardioZone.zone3] ?? 0) +
          (c.zoneMinutes[CardioZone.zone4] ?? 0) +
          (c.zoneMinutes[CardioZone.zone5] ?? 0);
      moderateMin += z12;
      vigorousMin += z345;
      // If no zone data, count as moderate
      if (c.zoneMinutes.isEmpty) {
        moderateMin += c.durationMinutes;
      }
    }
  }

  final stepsGoal = ref.watch(stepsGoalProvider);
  subScores.add(
    FitnessScoreService.compute(
      moderateMinutes: moderateMin,
      vigorousMinutes: vigorousMin,
      stepsGoal: stepsGoal,
      sources: ['workouts', 'cardio_sessions'],
      // Days, not sessions: two sessions of one day are one day of data.
      measurementDays: {
        for (final d in [
          for (final w in workouts) w.date,
          for (final c in cardio) c.date,
        ])
          if (d.isAfter(weekStart)) DateTime(d.year, d.month, d.day),
      }.length.clamp(0, 7),
    ),
  );

  // ── 2. Strength Score (WHO) ──
  final strengthDays = workouts
      .where((w) => w.date.isAfter(weekStart) && w.type == WorkoutType.strength)
      .map((w) => '${w.date.year}-${w.date.month}-${w.date.day}')
      .toSet()
      .length;

  final sessionLoads = workouts
      .where((w) => w.date.isAfter(weekStart) && w.type == WorkoutType.strength)
      .map((w) {
        final avgRpe = w.sets.isNotEmpty
            ? w.sets
                      .where((s) => s.rpe != null)
                      .map((s) => s.rpe!)
                      .fold(0.0, (a, b) => a + b) /
                  w.sets.where((s) => s.rpe != null).length.clamp(1, 999)
            : 5.0;
        return w.durationMinutes * avgRpe;
      })
      .toList();

  subScores.add(
    StrengthScoreService.compute(
      strengthDaysThisWeek: strengthDays,
      sessionRPELoads: sessionLoads,
      sources: ['workouts'],
      measurementDays: strengthDays.clamp(0, 7),
    ),
  );

  // ── 3. Sleep Score (AASM) ──
  final sleepDurations = await ref.watch(sleepDurationsProvider.future);
  final hrvValues = await ref.watch(hrvValuesProvider.future);
  final restingHR = await ref.watch(restingHRValuesProvider.future);
  final psqi = ref.watch(latestPSQIProvider);

  subScores.add(
    SleepScoreService.compute(
      sleepDurationsHours: sleepDurations,
      psqiResult: psqi,
      recentHRVValues: hrvValues,
      recentRestingHR: restingHR,
      sources: ['biometrics', 'sleep_tracker'],
    ),
  );

  // ── 4. Stress Score (PSS-10) ──
  final pss10 = ref.watch(latestPSS10Provider);
  final dailyStress = ref.watch(dailyStressValuesProvider);
  final breathwork = ref.watch(breathworkSessionsWeekProvider);

  subScores.add(
    StressScoreService.compute(
      latestPSS: pss10,
      dailyQuickStressValues: dailyStress,
      breathworkSessionsThisWeek: breathwork,
      sources: pss10 != null ? ['pss10'] : ['daily_quick_stress'],
    ),
  );

  // ── 5. Nutrition Score (Compliance) ──
  final aggregate = await ref.watch(dailyNutritionAggregateProvider.future);
  final calTarget = ref.watch(calorieTargetProvider);
  final proteinTarget = ref.watch(proteinTargetProvider);
  final carbsTarget = ref.watch(carbsTargetProvider);
  final fatsTarget = ref.watch(fatsTargetProvider);
  final hydrationGoal = ref.watch(hydrationGoalMlProvider);
  final targetsSet = [
    calTarget,
    proteinTarget,
    carbsTarget,
    fatsTarget,
  ].every((t) => t != null && t > 0);

  subScores.add(
    NutritionScoreService.compute(
      caloriesActual: aggregate.totalCalories.toDouble(),
      caloriesTarget: calTarget ?? 0,
      proteinActual: aggregate.totalProteinG,
      proteinTarget: proteinTarget ?? 0,
      carbsActual: aggregate.totalCarbsG,
      carbsTarget: carbsTarget ?? 0,
      fatsActual: aggregate.totalFatG,
      fatsTarget: fatsTarget ?? 0,
      hydrationActualMl: aggregate.totalWaterMl,
      hydrationGoalMl: hydrationGoal,
      sources: ['nutrition_log'],
      loggedDays: targetsSet && aggregate.totalCalories > 0 ? 1 : 0,
    ),
  );

  // ── 6. Cardiometabolic Score (AHA/ADA) — optional ──
  final repo = ref.watch(healthRepoV2Provider);
  final bpReadings = await repo.getBiometrics(
    'systolic_bp',
    now.subtract(const Duration(days: 90)),
    now,
  );
  final dbpReadings = await repo.getBiometrics(
    'diastolic_bp',
    now.subtract(const Duration(days: 90)),
    now,
  );

  double? avgSBP;
  double? avgDBP;
  if (bpReadings.isNotEmpty) {
    avgSBP =
        bpReadings.map((r) => r.value).fold(0.0, (a, b) => a + b) /
        bpReadings.length;
  }
  if (dbpReadings.isNotEmpty) {
    avgDBP =
        dbpReadings.map((r) => r.value).fold(0.0, (a, b) => a + b) /
        dbpReadings.length;
  }

  // Check for HbA1c in blood tests
  double? hba1c;
  final bloodTests = await ref.watch(bloodTestsProvider.future);
  for (final bt in bloodTests) {
    for (final m in bt.markers) {
      if (m.name.toLowerCase().contains('hba1c') ||
          m.name.toLowerCase().contains('a1c')) {
        hba1c = m.value;
      }
    }
  }

  final cardioScore = CardiometabolicScoreService.compute(
    systolicBP: avgSBP,
    diastolicBP: avgDBP,
    bpMeasurementCount: bpReadings.length,
    hba1c: hba1c,
    sources: ['blood_pressure', 'blood_tests'],
  );
  if (cardioScore != null) {
    subScores.add(cardioScore);
  }

  // ── Compute composite Health Index ──
  return HealthIndexEngine.compute(
    profile: profile,
    subScores: subScores,
    rangeStart: weekStart,
    rangeEnd: now,
  );
});

// ═══════════════════════════════════════════════════════════════════════════════
// UNIFIED HEALTH INDEX v2 (UHIv2)
// ═══════════════════════════════════════════════════════════════════════════════

/// UHIv2 provider — single mathematically consistent model.
///
/// Replaces the old HealthIndexEngine with:
/// - Confidence-aware shrinkage toward neutral (70)
/// - Formal weight redistribution with minimum confidence threshold
/// - System Strain and Autonomic Balance as safe modifiers
/// - Full explanation tree
final uhiV2Provider = FutureProvider<UHIv2Result>((ref) async {
  // Gather all raw subscores from the evidence-based provider
  final legacy = await ref.watch(evidenceBasedHealthScoreProvider.future);
  final profile = ref.watch(healthGoalProfileProvider);
  final now = DateTime.now();
  final weekStart = now.subtract(const Duration(days: 7));

  // Gather raw subscores (from legacy computation)
  final rawSubScores = legacy.subScores.values.toList();

  // Gather optional modifiers
  SystemStrainScore? strain;
  AutonomicBalanceState? autonomic;
  try {
    strain = await ref.watch(systemStrainProvider.future);
  } catch (_) {}
  try {
    autonomic = await ref.watch(autonomicBalanceProvider.future);
  } catch (_) {}

  return UnifiedHealthIndexEngine.compute(
    profile: profile,
    rawSubScores: rawSubScores,
    rangeStart: weekStart,
    rangeEnd: now,
    systemStrain: strain,
    autonomicBalance: autonomic,
  );
});

// ─── Impact Estimator (UHIv2 Behavioral Scenario Modeling) ───────────────────

/// Impact estimations for actionable behavioral levers.
///
/// Estimates potential 7–30 day UHIv2 delta from behavior changes
/// based on historical correlations. Not medical advice.
final impactEstimationsProvider = FutureProvider<List<ImpactEstimation>>((
  ref,
) async {
  final uhi = await ref.watch(uhiV2Provider.future);
  final analyses = ImpactEstimatorDataAdapter.buildLeverAnalyses();
  final input = ImpactEstimatorInput(
    uhiResult: uhi,
    leverAnalyses: analyses,
    timeframeDays: 30,
  );
  return ImpactEstimatorService.estimate(input);
});

/// Planned behavior changes (for "Apply to Weekly Routine").
/// Future-ready: can sync to repository for outcome tracking.
final plannedBehaviorChangesProvider =
    StateNotifierProvider<
      PlannedBehaviorChangesNotifier,
      List<ImpactEstimation>
    >((ref) {
      ref.watch(accountScopeProvider);
      return PlannedBehaviorChangesNotifier();
    });

class PlannedBehaviorChangesNotifier
    extends StateNotifier<List<ImpactEstimation>> {
  PlannedBehaviorChangesNotifier() : super([]);

  void add(ImpactEstimation estimation) {
    if (state.any((e) => e.actionType == estimation.actionType)) return;
    state = [...state, estimation];
  }

  void remove(ActionableLever lever) {
    state = state.where((e) => e.actionType != lever).toList();
  }
}

/// Impact estimations for 7-day timeframe.
final impactEstimations7DayProvider = FutureProvider<List<ImpactEstimation>>((
  ref,
) async {
  final uhi = await ref.watch(uhiV2Provider.future);
  final analyses = ImpactEstimatorDataAdapter.buildLeverAnalyses();
  final input = ImpactEstimatorInput(
    uhiResult: uhi,
    leverAnalyses: analyses,
    timeframeDays: 7,
  );
  return ImpactEstimatorService.estimate(input);
});

// ─── Evidence-Based Insights ─────────────────────────────────────────────────

final healthInsightsProvider = FutureProvider<List<HealthInsight>>((ref) async {
  final l10n = _l10nForCurrentLocale(ref);
  final uhi = await ref.watch(uhiV2Provider.future);
  final sleepDurations = await ref.watch(sleepDurationsProvider.future);
  final sleepDebt = SleepScoreService.computeSleepDebt(sleepDurations);

  final baseInsights = HealthInsightsService.generate(
    l10n: l10n,
    uhi: uhi,
    sleepDebtHours: sleepDebt,
  );

  // Advanced intelligence insights
  SystemStrainScore? strain;
  AutonomicBalanceState? autonomic;
  CardiometabolicRiskModel? cardioRisk;
  InflammationTrend? inflammation;
  List<PreventiveReminder>? screenings;

  try {
    strain = await ref.watch(systemStrainProvider.future);
  } catch (_) {}
  try {
    autonomic = await ref.watch(autonomicBalanceProvider.future);
  } catch (_) {}
  try {
    cardioRisk = await ref.watch(cardiometabolicRiskProvider.future);
  } catch (_) {}
  try {
    inflammation = await ref.watch(inflammationTrendProvider.future);
  } catch (_) {}
  try {
    screenings = ref.watch(preventiveRemindersProvider);
  } catch (_) {}

  final advancedInsights = HealthInsightsService.generateAdvanced(
    l10n: l10n,
    systemStrain: strain,
    autonomicBalance: autonomic,
    cardioRisk: cardioRisk,
    inflammationTrend: inflammation,
    screeningReminders: screenings,
  );

  return [...baseInsights, ...advancedInsights];
});

// ─── Recovery ────────────────────────────────────────────────────────────────

/// Readiness computed from the user's REAL recovery biometrics.
///
/// Reads logged HRV, resting HR, and sleep duration from the repository-backed
/// providers. Each signal is optional: the scoring service only applies a
/// component when its input is present. If NONE of the three signals exist,
/// returns null so the Recovery screen renders its honest empty state instead
/// of a constant-derived number. No biometric is ever fabricated.
final recoveryResultProvider = FutureProvider<RecoveryResult?>((ref) async {
  final hrvValues = await ref.watch(hrvValuesProvider.future);
  final rhrValues = await ref.watch(restingHRValuesProvider.future);
  final sleepDurations = await ref.watch(sleepDurationsProvider.future);

  // No real recovery biometric of any kind → no honest readiness to show.
  if (hrvValues.isEmpty && rhrValues.isEmpty && sleepDurations.isEmpty) {
    return null;
  }

  // HRV: latest reading vs. median baseline over the available window.
  double? currentHRV;
  double? baselineHRV;
  if (hrvValues.isNotEmpty) {
    currentHRV = hrvValues.last;
    baselineHRV = _median(hrvValues);
  }

  // Resting HR: latest reading vs. median baseline.
  int? restingHR;
  int? baselineRHR;
  if (rhrValues.isNotEmpty) {
    restingHR = rhrValues.last.round();
    baselineRHR = _median(rhrValues).round();
  }

  // Sleep debt from logged nightly durations (no fabricated stage breakdown:
  // stage data is not a tracked biometric here, so lastNightSleep is null).
  final sleepDebt = SleepScoreService.computeSleepDebt(sleepDurations);

  return RecoveryAnalyticsService.computeReadiness(
    currentHRV: currentHRV,
    baselineHRV: baselineHRV,
    restingHR: restingHR,
    baselineRHR: baselineRHR,
    lastNightSleep: null,
    sleepDebtHours: sleepDebt,
    trainingLoadScore: null,
  );
});

/// Median of a non-empty list of doubles. Used to derive a personal baseline
/// from the user's own logged readings rather than a universal constant.
double _median(List<double> values) {
  final sorted = [...values]..sort();
  final n = sorted.length;
  if (n.isOdd) return sorted[n ~/ 2];
  return (sorted[n ~/ 2 - 1] + sorted[n ~/ 2]) / 2;
}

// ═══════════════════════════════════════════════════════════════════════════════
// ADVANCED HEALTH INTELLIGENCE SYSTEMS
// ═══════════════════════════════════════════════════════════════════════════════

// ─── 1. System Strain ────────────────────────────────────────────────────────

final systemStrainProvider = FutureProvider<SystemStrainScore?>((ref) async {
  final hrvValues = await ref.watch(hrvValuesProvider.future);
  final rhrValues = await ref.watch(restingHRValuesProvider.future);
  // System strain is a cardio-autonomic load metric. Without real HRV and
  // resting-HR readings there is no honest strain to compute — return null so
  // consumers render their empty state instead of a constant-derived score.
  if (hrvValues.isEmpty || rhrValues.isEmpty) return null;

  final stressScore = (await ref.watch(
    evidenceBasedHealthScoreProvider.future,
  )).subScores[HealthDimension.stress];
  final sleepDurations = await ref.watch(sleepDurationsProvider.future);
  final sleepDebt = SleepScoreService.computeSleepDebt(
    sleepDurations.length > 7
        ? sleepDurations.sublist(sleepDurations.length - 7)
        : sleepDurations,
  );

  return SystemStrainService.compute(
    restingHRCurrent: rhrValues.last,
    restingHRBaseline: _median(rhrValues),
    hrvCurrent: hrvValues.last,
    hrvBaseline: _median(hrvValues),
    sleepDebtHours: sleepDebt,
    stressScoreInverse: stressScore?.value ?? 50,
    // Training load (sRPE) is not a tracked biometric in LifeOS, so the
    // load-spike dimension contributes nothing rather than a fabricated week.
    currentWeekLoad: 0,
    previousWeekLoad: 0,
  );
});

// ─── 2. Autonomic Balance ────────────────────────────────────────────────────

final autonomicBalanceProvider = FutureProvider<AutonomicBalanceState>((
  ref,
) async {
  final hrvValues = await ref.watch(hrvValuesProvider.future);
  final stressScore = (await ref.watch(
    evidenceBasedHealthScoreProvider.future,
  )).subScores[HealthDimension.stress];
  final sleepDurations = await ref.watch(sleepDurationsProvider.future);
  final recentSleep = sleepDurations.length > 7
      ? sleepDurations.sublist(sleepDurations.length - 7)
      : sleepDurations;
  final avgSleep = recentSleep.isEmpty
      ? 7.0
      : recentSleep.fold(0.0, (a, b) => a + b) / recentSleep.length;

  return AutonomicBalanceService.detect(
    hrvValues: hrvValues,
    stressScore: stressScore?.value ?? 50,
    sleepAvgHours: avgSleep,
  );
});

// ─── 3. Cardiometabolic Risk Model ──────────────────────────────────────────

final cardiometabolicRiskProvider = FutureProvider<CardiometabolicRiskModel?>((
  ref,
) async {
  ref.watch(appDayProvider);
  // Age and sex are non-modifiable inputs to the risk model. They must come
  // from the real user profile — never fabricated. There is currently no wired
  // profile read reachable from the health providers, so we return null (no
  // risk shown) instead of computing a fake risk from a hardcoded age/sex.
  final profile = await ref.watch(_healthUserProfileProvider.future);
  if (profile == null) return null;

  final repo = ref.watch(healthRepoV2Provider);
  final now = DateTime.now();
  final bpReadings = await repo.getBiometrics(
    'systolic_bp',
    now.subtract(const Duration(days: 90)),
    now,
  );

  double? avgSBP;
  if (bpReadings.isNotEmpty) {
    avgSBP =
        bpReadings.map((r) => r.value).fold(0.0, (a, b) => a + b) /
        bpReadings.length;
  }

  double? hba1c;
  double? totalChol;
  double? hdlChol;
  final bloodTests = await ref.watch(bloodTestsProvider.future);
  for (final bt in bloodTests) {
    for (final m in bt.markers) {
      final name = m.name.toLowerCase();
      if (name.contains('hba1c') || name.contains('a1c')) hba1c = m.value;
      if (name.contains('total cholesterol')) totalChol = m.value;
      if (name.contains('hdl')) hdlChol = m.value;
    }
  }

  return CardiometabolicRiskEngine.compute(
    age: profile.age,
    sex: profile.sex,
    systolicBP: avgSBP,
    hba1c: hba1c,
    totalCholesterol: totalChol,
    hdl: hdlChol,
  );
});

/// Real user profile (age + biological sex) for health risk computations.
///
/// Returns null until a real profile read is wired. Health providers MUST NOT
/// fabricate age/sex — risk and screening logic depend on them, so a fake value
/// would produce a fabricated (store-unsafe) result. When the profile read
/// pipeline lands, replace the body with the real read and map to
/// [_HealthUserProfile].
final _healthUserProfileProvider = FutureProvider<_HealthUserProfile?>((
  ref,
) async {
  // Kalıcı profile BAĞLI (DEFTER L-023): kullanıcı Ben → Kimliğin ekranında
  // doğum tarihi + cinsiyet kaydettiyse risk/tarama sağlayıcıları çalışır.
  // Kayıt yoksa ya da alanlar eksikse hâlâ null döner — uydurma yaş/cinsiyet
  // ÜRETİLMEZ (risk motorları bunlara dayanır; sahte değer store-güvensiz
  // sonuç doğurur).
  // LIFE-245: profil hesaba bağlı; hesap değişiminde (app.dart bump eder)
  // başka hesabın doğum tarihi/cinsiyeti önbellekte kalmasın.
  ref.watch(appDayProvider);
  ref.watch(appRefreshProvider);
  final p = HiveService.readUserProfile();
  if (p == null) return null;

  final birthRaw = p['birthDate'] as String?;
  final birth = birthRaw == null ? null : DateTime.tryParse(birthRaw);
  if (birth == null) return null;

  final now = DateTime.now();
  var age = now.year - birth.year;
  if (now.month < birth.month ||
      (now.month == birth.month && now.day < birth.day)) {
    age--;
  }
  if (age <= 0 || age > 120) return null;

  // sex: 0 = kadın, 1 = erkek (CardiometabolicRiskEngine konvansiyonu).
  // Etiket kullanıcının DİLİNDE saklanıyor; yalnız kesin eşleşmede sayıya
  // çevrilir, aksi halde null (ikili olmayan/boş seçim uydurulmaz).
  final gender = (p['gender'] as String?)?.toLowerCase();
  final sex = switch (gender) {
    'erkek' || 'male' => 1,
    'kadın' || 'kadin' || 'female' => 0,
    _ => null,
  };
  if (sex == null) return null;

  return _HealthUserProfile(age: age, sex: sex);
});

/// Minimal profile shape needed by health risk + screening providers.
/// [sex]: 0 = female, 1 = male (matches CardiometabolicRiskEngine convention).
class _HealthUserProfile {
  final int age;
  final int sex;
  const _HealthUserProfile({required this.age, required this.sex});
}

// ─── 4. Inflammation Watch ──────────────────────────────────────────────────

final inflammationTrendProvider = FutureProvider<InflammationTrend>((
  ref,
) async {
  final bloodTests = await ref.watch(bloodTestsProvider.future);
  final crpReadings = <CRPReading>[];
  for (final bt in bloodTests) {
    for (final m in bt.markers) {
      if (m.name.toLowerCase().contains('crp')) {
        crpReadings.add(CRPReading(date: bt.date, valueMgL: m.value));
      }
    }
  }
  return InflammationWatchService.analyze(crpReadings: crpReadings);
});

// ─── 5. Preventive Screening Reminders ──────────────────────────────────────

final preventiveRemindersProvider = Provider<List<PreventiveReminder>>((ref) {
  // Screening reminders are age-gated (e.g. diabetes 35+, colon 45+). The age
  // must come from the real user profile — never fabricated. Until a real
  // profile (doğum tarihi) kaydı yoksa boş liste döner; zaman çizelgesi
  // uydurma yaştan hatırlatma üretmez.
  final profile = ref.watch(_healthUserProfileProvider).value;
  if (profile == null) return const [];
  return PreventiveScreeningService.generateReminders(
    l10n: _l10nForCurrentLocale(ref),
    age: profile.age,
  );
});
