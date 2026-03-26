import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/analytics/insight_engine.dart';
import 'package:lifeos/core/analytics/streak_engine.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/analytics/presentation/analytics_provider.dart';

final analyticsInsightsProvider = Provider<List<CategoryInsights>>((ref) {
  ref.watch(appRefreshProvider);
  final trackers = ref.watch(trackersProvider);
  final entries = ref.watch(categoryEntriesProvider);
  final range = ref.watch(analyticsRangeProvider);

  final start = DateTime(range.start.year, range.start.month, range.start.day);
  final end = DateTime(range.end.year, range.end.month, range.end.day);

  final byTracker = <String, List<TrackerEntry>>{};
  for (final entry in entries) {
    byTracker.putIfAbsent(entry.trackerId, () => []).add(entry);
  }

  final insights = <CategoryInsights>[];
  int invalidTotal = 0;
  int warningsThree = 0;
  int warningsDrop = 0;

  for (final tracker in trackers) {
    final list = byTracker[tracker.id] ?? const <TrackerEntry>[];
    final dailyAgg = buildDailyAggMap(
      entries: list,
      tracker: tracker,
      start: start,
      end: end,
    );
    invalidTotal += dailyAgg.invalidCount;
    final insight = computeCategoryInsights(
      tracker: tracker,
      dailyAgg: dailyAgg.byDateKey,
      rangeStart: start,
      rangeEnd: end,
      anchorEnd: end,
    );
    if (insight.warning?.type == 'three_misses') warningsThree++;
    if (insight.warning?.type == 'drop_20pct') warningsDrop++;
    insights.add(insight);
  }

  if (invalidTotal > 0) {
    Future.microtask(() {
      HiveService.appendLog({
        'level': 'warn',
        'tag': 'insights',
        'message': 'insights_invalid_entries',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {'count': invalidTotal},
      });
    });
  }
  if (warningsThree > 0 || warningsDrop > 0) {
    Future.microtask(() {
      HiveService.appendLog({
        'level': 'info',
        'tag': 'insights',
        'message': 'insights_warnings',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {
          'three_misses': warningsThree,
          'drop_20pct': warningsDrop,
        },
      });
    });
  }

  return insights;
});
