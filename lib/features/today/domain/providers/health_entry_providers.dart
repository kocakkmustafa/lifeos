import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/daily_entry.dart';
import '../../data/models/plan_models.dart';
import '../../data/repositories/daily_entry_repository.dart';
import '../logic/stress_index_calculator.dart';
import 'plan_providers.dart';

// ─── Repository singleton ─────────────────────────────────────────
final dailyEntryRepositoryProvider = Provider<DailyEntryRepository>((ref) {
  return DailyEntryRepository();
});

// ─── Selected date (defaults to today) ────────────────────────────
final todayDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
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
  }

  Future<void> _openBoxAndRefresh() async {
    try {
      await _repo.ensureBoxOpen();
      state = _repo.listEntriesByDate(_date);
      debugPrint('HealthEntriesNotifier: Box opened, ${state.length} entries loaded');
    } catch (e) {
      debugPrint('HealthEntriesNotifier: Failed to open box: $e');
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

  Future<void> updateEntry(String id,
      {double? value, Map<String, dynamic>? meta}) async {
    await _repo.updateEntry(id, value: value, meta: meta);
    state = _repo.listEntriesByDate(_date);
  }
}

/// Family provider — one notifier per date.
final healthEntriesProvider = StateNotifierProvider.family<
    HealthEntriesNotifier, List<DailyEntry>, DateTime>(
  (ref, date) {
    final repo = ref.watch(dailyEntryRepositoryProvider);
    return HealthEntriesNotifier(repo, date);
  },
);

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
}

/// Computed aggregates — auto-invalidates when entries or plans change.
final healthAggregatesProvider =
    Provider.family<HealthAggregates, DateTime>((ref, date) {
  final entries = ref.watch(healthEntriesProvider(date));
  final workoutPlan = ref.watch(workoutPlanProvider);
  final cardioPlan = ref.watch(cardioPlanProvider);
  final stretchPlan = ref.watch(stretchPlanProvider);
  final dietPlan = ref.watch(dietPlanProvider);
  final medPlan = ref.watch(medPlanProvider);

  // ─ Diet kcal (exclude AI estimates from progress) ──────────────
  int dietKcal = 0;
  for (final e in entries) {
    if (e.trackerType == TrackerTypes.dietKcal &&
        e.source != EntrySources.aiEstimated) {
      dietKcal += e.value.toInt();
    }
  }

  // ─ Hydration ───────────────────────────────────────────────────
  int hydrationMl = 0;
  for (final e in entries) {
    if (e.trackerType == TrackerTypes.hydrationMl) {
      hydrationMl += e.value.toInt();
    }
  }

  // ─ Sleep (latest TST + SE) ────────────────────────────────────
  double sleepTst = 0;
  double sleepSe = 0;
  final sleepEntries = entries
      .where((e) => e.trackerType == TrackerTypes.sleepTstMin)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  if (sleepEntries.isNotEmpty) sleepTst = sleepEntries.first.value;
  final seEntries = entries
      .where((e) => e.trackerType == TrackerTypes.sleepSePct)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  if (seEntries.isNotEmpty) sleepSe = seEntries.first.value;

  // ─ Stress (latest score) ──────────────────────────────────────
  int stressScore = 0;
  String stressLabel = 'Unknown';
  final stressEntries = entries
      .where((e) => e.trackerType == TrackerTypes.stressScore)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  if (stressEntries.isNotEmpty) {
    stressScore = stressEntries.first.value.toInt();
    stressLabel = StressIndexCalculator.labelFor(stressScore);
  }

  // ─ Workout progress (sets completed) ──────────────────────────
  int workoutCompleted =
      entries.where((e) => e.trackerType == TrackerTypes.workoutSetDone).length;
  int workoutTotal = workoutPlan.totalSets;

  // ─ Cardio (sum minutes) ───────────────────────────────────────
  double cardioMin = 0;
  for (final e in entries) {
    if (e.trackerType == TrackerTypes.cardioMinutes) cardioMin += e.value;
  }
  int cardioTotal = cardioPlan.totalTargetMinutes;

  // ─ Stretch (sum minutes) ──────────────────────────────────────
  double stretchMin = 0;
  for (final e in entries) {
    if (e.trackerType == TrackerTypes.stretchMinutes) stretchMin += e.value;
  }
  int stretchTotal = stretchPlan.totalTargetMinutes;

  // ─ Meds & Supps ───────────────────────────────────────────────
  int medsTaken =
      entries.where((e) => e.trackerType == TrackerTypes.medTaken).length;
  int suppsTaken =
      entries.where((e) => e.trackerType == TrackerTypes.suppTaken).length;
  int medsTotal =
      medPlan.medications.fold(0, (s, m) => s + m.totalDoses);
  int suppsTotal =
      medPlan.supplements.fold(0, (s, m) => s + m.totalDoses);

  // ─ Next meal ──────────────────────────────────────────────────
  final eatenItemIds = entries
      .where((e) => e.trackerType == TrackerTypes.dietKcal)
      .map((e) => e.meta?['itemId'] as String?)
      .whereType<String>()
      .toSet();
  String nextMeal = '';
  for (final meal in dietPlan.mealOrder) {
    final mealItems = dietPlan.items.where((i) => i.mealName == meal);
    if (mealItems.any((i) => !eatenItemIds.contains(i.id))) {
      nextMeal = meal;
      break;
    }
  }

  return HealthAggregates(
    dietKcal: dietKcal,
    dietTargetKcal: dietPlan.targetKcal,
    hydrationMl: hydrationMl,
    hydrationTargetMl: 3000,
    sleepTstMinutes: sleepTst,
    sleepSePct: sleepSe,
    stressScore: stressScore,
    stressLabel: stressLabel,
    medsTaken: medsTaken,
    medsTotal: medsTotal,
    suppsTaken: suppsTaken,
    suppsTotal: suppsTotal,
    workoutProgress:
        ProgramProgress(completed: workoutCompleted, total: workoutTotal),
    cardioProgress: ProgramProgress(
        completed: cardioMin.toInt().clamp(0, cardioTotal),
        total: cardioTotal),
    stretchProgress: ProgramProgress(
        completed: stretchMin.toInt().clamp(0, stretchTotal),
        total: stretchTotal),
    nextMeal: nextMeal,
  );
});
