import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/storage/hive_service.dart';

class HomeDomainSummary {
  final double financeValue;
  final double financeChangePct;
  final List<double> financeSeries;
  final double healthIn;
  final double healthOut;
  final double healthTarget;
  final String educationGoal;
  final double educationProgress;
  final String lifeSummary;
  final double lifeMood;

  const HomeDomainSummary({
    required this.financeValue,
    required this.financeChangePct,
    required this.financeSeries,
    required this.healthIn,
    required this.healthOut,
    required this.healthTarget,
    required this.educationGoal,
    required this.educationProgress,
    required this.lifeSummary,
    required this.lifeMood,
  });
}

final homeDomainSummaryProvider = Provider<HomeDomainSummary>((ref) {
  final trackers = ref.watch(trackersProvider);
  final entries = ref.watch(trackerEntriesProvider);

  double sumTodayForTracker(Tracker tracker) {
    final today = DateTime.now();
    final key = DateTime(today.year, today.month, today.day);
    return entries
        .where((e) => e.trackerId == tracker.id && e.entryDate == key)
        .map((e) => e.valueNum ?? e.value)
        .fold<double>(0.0, (a, b) => a + b);
  }

  Tracker? findTrackerByTitle(String keyword) {
    for (final t in trackers) {
      if (t.title.toLowerCase().contains(keyword)) return t;
    }
    return null;
  }

  Tracker? findTrackerByUnit(String unit) {
    for (final t in trackers) {
      if (t.unit.toLowerCase().contains(unit)) return t;
    }
    return null;
  }

  final dietTracker = findTrackerByUnit('kcal') ?? findTrackerByTitle('diet');
  final workoutTracker = findTrackerByTitle('workout');
  final healthIn = dietTracker == null ? 0.0 : sumTodayForTracker(dietTracker);
  final healthOut =
      workoutTracker == null ? 0.0 : sumTodayForTracker(workoutTracker);
  final healthTarget = dietTracker?.targetValue ?? 2500.0;

  final financeSeries = <double>[100, 102, 101, 104, 106, 108, 110];
  final financeValue = financeSeries.last * 1000;
  final financeChangePct =
      (financeSeries.last - financeSeries.first) / financeSeries.first;

  const educationGoal = 'Read 20 pages';
  const educationProgress = 0.4;

  final notes = HiveService.readDailyNotes();
  notes.sort((a, b) {
    final aMs = a['updatedAtEpochMs'] as int? ?? 0;
    final bMs = b['updatedAtEpochMs'] as int? ?? 0;
    return bMs.compareTo(aMs);
  });
  final latestNote =
      notes.isNotEmpty ? (notes.first['note']?.toString() ?? '') : '';
  final lifeSummary = latestNote.isEmpty ? 'No summary yet' : latestNote;
  const lifeMood = 3.5;

  return HomeDomainSummary(
    financeValue: financeValue,
    financeChangePct: financeChangePct,
    financeSeries: financeSeries,
    healthIn: healthIn,
    healthOut: healthOut,
    healthTarget: healthTarget,
    educationGoal: educationGoal,
    educationProgress: educationProgress,
    lifeSummary: lifeSummary,
    lifeMood: lifeMood,
  );
});
