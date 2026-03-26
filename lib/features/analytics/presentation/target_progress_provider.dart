import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/analytics/streak_engine.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/storage/hive_service.dart';

class TargetProgressState {
  final double? todayAgg;
  final bool todayHasData;
  final bool? todaySuccess;
  final int currentStreak;
  final int bestStreak;

  const TargetProgressState({
    required this.todayAgg,
    required this.todayHasData,
    required this.todaySuccess,
    required this.currentStreak,
    required this.bestStreak,
  });
}

final targetProgressProvider =
    Provider.family<TargetProgressState, String>((ref, trackerId) {
  ref.watch(appRefreshProvider);
  final trackers = ref.watch(allTrackersProvider);
  final tracker = trackers.firstWhere(
    (t) => t.id == trackerId,
    orElse: () => const Tracker(
      id: '',
      title: '',
      icon: 'category',
      colorHex: '#5B8DEF',
      sortOrder: 0,
      isArchived: false,
      valueType: TrackerValueType.numeric,
      unit: '',
      createdAtEpochMs: 0,
      updatedAtEpochMs: 0,
    ),
  );
  if (tracker.id.isEmpty || tracker.targetValue == null) {
    return const TargetProgressState(
      todayAgg: null,
      todayHasData: false,
      todaySuccess: null,
      currentStreak: 0,
      bestStreak: 0,
    );
  }

  final entries = ref.watch(categoryEntriesProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final start = today.subtract(const Duration(days: 364));
  final dailyAgg = buildDailyAggMap(
    entries: entries,
    tracker: tracker,
    start: start,
    end: today,
  );
  if (dailyAgg.invalidCount > 0) {
    Future.microtask(() {
      HiveService.appendLog({
        'level': 'warn',
        'tag': 'target',
        'message': 'invalid_entry_values',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {
          'categoryId': tracker.id,
          'count': dailyAgg.invalidCount,
        },
      });
    });
  }
  final progress = computeTargetProgress(
    dailyAgg: dailyAgg,
    tracker: tracker,
    today: today,
    start: start,
    end: today,
  );
  return TargetProgressState(
    todayAgg: progress.todayAgg,
    todayHasData: progress.todayHasData,
    todaySuccess: progress.todaySuccess,
    currentStreak: progress.currentStreak,
    bestStreak: progress.bestStreak,
  );
});
