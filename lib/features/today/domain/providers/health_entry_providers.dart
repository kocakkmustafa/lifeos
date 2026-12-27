import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/models/plan_models.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/logic/stress_index_calculator.dart';
import 'package:lifeos/features/today/domain/services/today_compute_service.dart';
import 'package:lifeos/features/today/domain/providers/plan_providers.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/domain/services/nutrition_analytics_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';

// ─── Repository singleton ─────────────────────────────────────────
final dailyEntryRepositoryProvider = Provider<DailyEntryRepository>((ref) {
  return DailyEntryRepository();
});

// ─── Today (moves on at midnight and when the app comes back) ─────
final todayDateProvider = Provider<DateTime>(
  (ref) => ref.watch(appDayProvider),
);

/// L2-080: changes of day entries made through the write gate (a save in the
/// chat, a correction or deletion in the history, an undo). A provider that
/// reads the repository by itself watches this to be told.
final healthEntryChangesProvider = Provider<int>((ref) {
  void onChange() => ref.invalidateSelf();
  HealthEntryStore.changes.addListener(onChange);
  ref.onDispose(() => HealthEntryStore.changes.removeListener(onChange));
  return HealthEntryStore.changes.value;
});

// ─── Health Entries Notifier (drives live updates) ────────────────
class HealthEntriesNotifier extends StateNotifier<List<DailyEntry>> {
  final DailyEntryRepository _repo;
  final DateTime _date;

  HealthEntriesNotifier(this._repo, this._date)
    : super(_repo.listEntriesByDate(_date)) {
    // If the box wasn't open yet (hot reload scenario),
    // open it asynchronously and refresh state.
    if (!_repo.isReady) {
      _openBoxAndRefresh();
    }
    // L2-080: a change made through the write gate (the chat, the history,
    // an undo) is read again at once.
    HealthEntryStore.changes.addListener(_told);
  }

  void _told() {
    if (mounted) refresh();
  }

  @override
  void dispose() {
    HealthEntryStore.changes.removeListener(_told);
    super.dispose();
  }

  Future<void> _openBoxAndRefresh() async {
    try {
      await _repo.ensureBoxOpen();
      state = _repo.listEntriesByDate(_date);
      debugPrint('HealthEntriesNotifier: Box opened');
    } catch (_) {
      debugPrint('HealthEntriesNotifier: Failed to open box');
    }
  }

  void refresh() {
    state = _repo.listEntriesByDate(_date);
  }

  Future<DailyEntry> addEntry(DailyEntry entry) async {
    final saved = await _repo.addEntry(entry);
    state = _repo.listEntriesByDate(_date);
    return saved;
  }

  Future<void> deleteEntry(String id) async {
    await _repo.deleteEntry(id);
    state = _repo.listEntriesByDate(_date);
  }

  Future<void> updateEntry(
    String id, {
    double? value,
    Map<String, dynamic>? meta,
  }) async {
    await _repo.updateEntry(id, value: value, meta: meta);
    state = _repo.listEntriesByDate(_date);
  }
}

/// Family provider — one notifier per date.
final healthEntriesProvider =
    StateNotifierProvider.family<
      HealthEntriesNotifier,
      List<DailyEntry>,
      DateTime
    >((ref, date) {
      // LIFE-246: kayıtlar hesaba bağlı; hesap değişiminde (app.dart
      // `appRefreshProvider` artırır) liste yeni hesabın kapsamından yeniden
      // okunur, önceki hesabın önbelleği ekranda kalmaz.
      ref.watch(appRefreshProvider);
      ref.watch(ownedRecordsProvider);
      final repo = ref.watch(dailyEntryRepositoryProvider);
      return HealthEntriesNotifier(repo, date);
    });

// ─── Health Aggregates ────────────────────────────────────────────

class HealthAggregates {
  final int dietKcal;
  final int dietTargetKcal;
  final int hydrationMl;
  final int hydrationTargetMl;
  final double sleepTstMinutes;
  final double sleepSePct;
  final int stressScore;
  final String stressLabel;
  final int medsTaken;
  final int medsTotal;
  final int suppsTaken;
  final int suppsTotal;
  final ProgramProgress workoutProgress;
  final ProgramProgress cardioProgress;
  final ProgramProgress stretchProgress;
  final String nextMeal;

  // Macros
  final int proteinG;
  final int proteinTargetG;
  final int carbsG;
  final int carbsTargetG;
  final int fatG;
  final int fatTargetG;

  const HealthAggregates({
    this.dietKcal = 0,
    this.dietTargetKcal = 2200,
    this.hydrationMl = 0,
    this.hydrationTargetMl = 3000,
    this.sleepTstMinutes = 0,
    this.sleepSePct = 0,
    this.stressScore = 0,
    this.stressLabel = 'Unknown',
    this.medsTaken = 0,
    this.medsTotal = 0,
    this.suppsTaken = 0,
    this.suppsTotal = 0,
    this.workoutProgress = const ProgramProgress(completed: 0, total: 0),
    this.cardioProgress = const ProgramProgress(completed: 0, total: 0),
    this.stretchProgress = const ProgramProgress(completed: 0, total: 0),
    this.nextMeal = '',
    this.proteinG = 0,
    this.proteinTargetG = 150,
    this.carbsG = 0,
    this.carbsTargetG = 200,
    this.fatG = 0,
    this.fatTargetG = 70,
  });

  double get dietProgress =>
      dietTargetKcal > 0 ? (dietKcal / dietTargetKcal).clamp(0.0, 1.5) : 0.0;
  double get hydrationProgress => hydrationTargetMl > 0
      ? (hydrationMl / hydrationTargetMl).clamp(0.0, 1.5)
      : 0.0;
  double get sleepHours => sleepTstMinutes / 60;
  bool get sleepTargetMet => sleepTstMinutes >= 420; // 7h
  int get totalMedsDosesTaken => medsTaken + suppsTaken;
  int get totalMedsDosesScheduled => medsTotal + suppsTotal;

  double get proteinProgress =>
      proteinTargetG > 0 ? (proteinG / proteinTargetG).clamp(0.0, 1.5) : 0.0;
  double get carbsProgress =>
      carbsTargetG > 0 ? (carbsG / carbsTargetG).clamp(0.0, 1.5) : 0.0;
  double get fatProgress =>
      fatTargetG > 0 ? (fatG / fatTargetG).clamp(0.0, 1.5) : 0.0;
}

/// Computed aggregates — auto-invalidates when entries or plans change.
final healthAggregatesProvider = Provider.family<HealthAggregates, DateTime>((
  ref,
  date,
) {
  final entries = ref.watch(healthEntriesProvider(date));
  final workoutPlan = ref.watch(workoutPlanProvider);
  final cardioPlan = ref.watch(cardioPlanProvider);
  final stretchPlan = ref.watch(stretchPlanProvider);
  final dietPlan = ref.watch(dietPlanProvider);
  final medPlan = ref.watch(medPlanProvider);

  // 1. Diet
  final diet = TodayComputeService.computeDiet(
    plan: dietPlan,
    entries: entries,
  );
  // The meal-log sheet writes HealthRepositoryV2, while older quick entries
  // live in DailyEntryRepository. Both are real user records; summaries must
  // count each store once and refresh when the V2 meal provider is invalidated.
  final day = DateTime(date.year, date.month, date.day);
  final v2Records = ref
      .watch(nutritionRecordsForDateProvider(day))
      .asData
      ?.value;
  final v2Meals = v2Records == null
      ? <NutritionRecord>[]
      : v2Records
            .where(
              (record) =>
                  record.date.year == date.year &&
                  record.date.month == date.month &&
                  record.date.day == date.day,
            )
            .toList();
  final v2Diet = NutritionAnalyticsService.aggregateDay(v2Meals);

  // 2. Hydration
  final hydration = TodayComputeService.computeHydration(entries: entries);

  // 3. Cardio & Stretch
  final cardio = TodayComputeService.computeCardio(
    plan: cardioPlan,
    entries: entries,
  );
  final stretch = TodayComputeService.computeStretch(
    plan: stretchPlan,
    entries: entries,
  );

  // ─ Sleep (latest TST + SE) ──────────────
  double sleepTst = 0;
  double sleepSe = 0;
  final sleepEntries =
      entries.where((e) => e.trackerType == TrackerTypes.sleepTstMin).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  if (sleepEntries.isNotEmpty) sleepTst = sleepEntries.first.value;
  final seEntries =
      entries.where((e) => e.trackerType == TrackerTypes.sleepSePct).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  if (seEntries.isNotEmpty) sleepSe = seEntries.first.value;

  // ─ Stress (latest score) ──────────────
  int stressScore = 0;
  String stressLabel = 'Unknown';
  final stressEntries =
      entries.where((e) => e.trackerType == TrackerTypes.stressScore).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  if (stressEntries.isNotEmpty) {
    stressScore = stressEntries.first.value.toInt();
    // Stable level key (e.g. 'optimal'/'high') — localize at any render site.
    stressLabel = StressIndexCalculator.levelFor(stressScore).name;
  }

  // ─ Meds & Supps ──────────────
  int medsTaken = entries
      .where((e) => e.trackerType == TrackerTypes.medTaken)
      .length;
  int suppsTaken = entries
      .where((e) => e.trackerType == TrackerTypes.suppTaken)
      .length;
  int medsTotal = medPlan.medications.fold(0, (s, m) => s + m.totalDoses);
  int suppsTotal = medPlan.supplements.fold(0, (s, m) => s + m.totalDoses);

  // ─ Workout ──────────────
  int workoutCompleted = entries
      .where((e) => e.trackerType == TrackerTypes.workoutSetDone)
      .length;
  int workoutTotal = workoutPlan.totalSets;

  // ─ Next meal ──────────────
  String nextMeal = '';
  for (final meal in dietPlan.mealOrder) {
    final mealItems = dietPlan.items.where((i) => i.mealName == meal);
    if (mealItems.any((i) => !diet.eatenIds.contains(i.id))) {
      nextMeal = meal;
      break;
    }
  }

  return HealthAggregates(
    dietKcal: diet.consumed + v2Diet.totalCalories,
    dietTargetKcal: dietPlan.targetKcal,
    hydrationMl: hydration.totalMl,
    hydrationTargetMl: hydration.targetMl,
    sleepTstMinutes: sleepTst,
    sleepSePct: sleepSe,
    stressScore: stressScore,
    stressLabel: stressLabel,
    medsTaken: medsTaken,
    medsTotal: medsTotal,
    suppsTaken: suppsTaken,
    suppsTotal: suppsTotal,
    workoutProgress: ProgramProgress(
      completed: workoutCompleted,
      total: workoutTotal,
    ),
    cardioProgress: ProgramProgress(
      completed: cardio.totalLogged.toInt(),
      total: cardio.targetMinutes,
    ),
    stretchProgress: ProgramProgress(
      completed: stretch.totalLogged.toInt(),
      total: stretch.targetMinutes,
    ),
    nextMeal: nextMeal,
    proteinG: diet.protein + v2Diet.totalProteinG.round(),
    proteinTargetG: dietPlan.targetProtein,
    carbsG: diet.carbs + v2Diet.totalCarbsG.round(),
    carbsTargetG: dietPlan.targetCarbs,
    fatG: diet.fat + v2Diet.totalFatG.round(),
    fatTargetG: dietPlan.targetFat,
  );
});
