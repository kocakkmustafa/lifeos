import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/lifecenter_models.dart';
import '../../data/repositories/lifecenter_repository.dart';
import '../../../education/domain/providers/education_today_providers.dart';
import '../../../today/domain/providers/health_entry_providers.dart';
import '../../../finance/domain/providers/finance_today_providers.dart';

// ─── Repository singleton ────────────────────────────────────────

final lifeCenterRepoProvider = Provider<LifeCenterRepository>((ref) {
  return LifeCenterRepository();
});

// ─── Selected date (shares with Today) ───────────────────────────

final lifeCenterDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

// ─── Entries Notifier ────────────────────────────────────────────

class LifeCenterEntriesNotifier extends StateNotifier<List<LifeCenterEntry>> {
  final LifeCenterRepository _repo;
  final DateTime _date;

  LifeCenterEntriesNotifier(this._repo, this._date)
      : super(_repo.listEntriesByDate(_date)) {
    _init();
  }

  Future<void> _init() async {
    try {
      await _repo.ensureBoxOpen();
      state = _repo.listEntriesByDate(_date);
    } catch (e) {
      debugPrint('LifeCenterEntriesNotifier: init error: $e');
    }
  }

  void refresh() => state = _repo.listEntriesByDate(_date);

  Future<LifeCenterEntry> addEntry(LifeCenterEntry entry) async {
    final saved = await _repo.addEntry(entry);
    state = _repo.listEntriesByDate(_date);
    return saved;
  }

  Future<void> deleteEntry(String id) async {
    await _repo.deleteEntry(id);
    state = _repo.listEntriesByDate(_date);
  }
}

final lifeCenterEntriesProvider = StateNotifierProvider.family<
    LifeCenterEntriesNotifier, List<LifeCenterEntry>, DateTime>(
  (ref, date) {
    final repo = ref.watch(lifeCenterRepoProvider);
    return LifeCenterEntriesNotifier(repo, date);
  },
);

// ─── Alignment Score Engine (0–100) ──────────────────────────────

/// Weighted score model:
///   Education 25%  |  Health 25%  |  Finance 20%  |  LifeCenter 20%  |  Sleep 10%
class AlignmentResult {
  final int score;
  final double educationScore;
  final double healthScore;
  final double financeScore;
  final double lifeCenterScore;
  final double sleepScore;
  final String suggestion;

  const AlignmentResult({
    this.score = 0,
    this.educationScore = 0,
    this.healthScore = 0,
    this.financeScore = 0,
    this.lifeCenterScore = 0,
    this.sleepScore = 0,
    this.suggestion = '',
  });
}

final alignmentScoreProvider =
    Provider.family<AlignmentResult, DateTime>((ref, date) {
  // ── Education score (0–1): completedTasks / totalTasks
  final eduSummary = ref.watch(educationSummaryProvider(date));
  final educationScore = eduSummary.totalTasks > 0
      ? (eduSummary.completedTasks / eduSummary.totalTasks).clamp(0.0, 1.0)
      : 0.0;

  // ── Health adherence (0–1): composite from diet + hydration + workout + meds
  final health = ref.watch(healthAggregatesProvider(date));
  final dietRatio = health.dietTargetKcal > 0
      ? (health.dietKcal / health.dietTargetKcal).clamp(0.0, 1.0)
      : 0.0;
  final hydrationRatio = health.hydrationTargetMl > 0
      ? (health.hydrationMl / health.hydrationTargetMl).clamp(0.0, 1.0)
      : 0.0;
  final medsRatio = health.totalMedsDosesScheduled > 0
      ? (health.totalMedsDosesTaken / health.totalMedsDosesScheduled)
          .clamp(0.0, 1.0)
      : 0.0;
  final workoutRatio = health.workoutProgress.total > 0
      ? (health.workoutProgress.completed / health.workoutProgress.total)
          .clamp(0.0, 1.0)
      : 0.0;
  final healthScore =
      (dietRatio * 0.3 + hydrationRatio * 0.2 + medsRatio * 0.2 + workoutRatio * 0.3)
          .clamp(0.0, 1.0);

  // ── Finance discipline (0–1)
  final finSummary = ref.watch(financeSummaryProvider(date));
  double financeScore;
  if (finSummary.dailyNet > 0) {
    financeScore = 1.0;
  } else if (finSummary.dailyNet == 0) {
    financeScore = 0.6;
  } else {
    financeScore = 0.3;
  }
  // Bonus if savings logged
  if (finSummary.dailySavings > 0) {
    financeScore = (financeScore + 0.1).clamp(0.0, 1.0);
  }

  // ── LifeCenter entries (0–1)
  final lcEntries = ref.watch(lifeCenterEntriesProvider(date));
  double lifeCenterScore;
  if (lcEntries.isEmpty) {
    lifeCenterScore = 0.0;
  } else if (lcEntries.length == 1) {
    lifeCenterScore = 0.6;
  } else {
    lifeCenterScore = 1.0;
  }

  // ── Sleep score (0–1)
  final sleepScore = (health.sleepSePct / 100).clamp(0.0, 1.0);

  // ── Weighted sum
  final raw = educationScore * 0.25 +
      healthScore * 0.25 +
      financeScore * 0.20 +
      lifeCenterScore * 0.20 +
      sleepScore * 0.10;

  final score = (raw * 100).round().clamp(0, 100);

  // ── Rule-based suggestion (replaceable by AI later)
  String suggestion;
  if (educationScore < 0.5) {
    suggestion = 'Push one critical task.';
  } else if (healthScore < 0.5) {
    suggestion = 'Fix your physical routine.';
  } else if (financeScore < 0.5) {
    suggestion = 'Control your spending.';
  } else if (lifeCenterScore < 0.5) {
    suggestion = 'Log something for your long-term goals.';
  } else if (sleepScore < 0.5) {
    suggestion = 'Improve your sleep quality.';
  } else {
    suggestion = 'Solid discipline today.';
  }

  // Save snapshot
  final repo = ref.read(lifeCenterRepoProvider);
  repo.saveSnapshot(DailyAlignmentSnapshot(date: date, score: score));

  return AlignmentResult(
    score: score,
    educationScore: educationScore,
    healthScore: healthScore,
    financeScore: financeScore,
    lifeCenterScore: lifeCenterScore,
    sleepScore: sleepScore,
    suggestion: suggestion,
  );
});
