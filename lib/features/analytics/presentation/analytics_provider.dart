// ignore_for_file: unused_import
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/analytics/domain/services/analytics_compute_service.dart';
export '../domain/services/analytics_compute_service.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';

String _two(int v) => v.toString().padLeft(2, '0');
String _dayLabel(DateTime dt) => '${_two(dt.month)}/${_two(dt.day)}';

class ChartScaleNotifier extends Notifier<ChartScale> {
  @override
  ChartScale build() => ChartScale.day;

  void setScale(ChartScale scale) => state = scale;
}

final chartScaleProvider =
    NotifierProvider<ChartScaleNotifier, ChartScale>(ChartScaleNotifier.new);

final analyticsRangeProvider =
    NotifierProvider<_AnalyticsRangeNotifier, AnalyticsRange>(
        _AnalyticsRangeNotifier.new);

final analyticsExpandedTrackersProvider =
    NotifierProvider<_ExpandedTrackersNotifier, Set<String>>(
        _ExpandedTrackersNotifier.new);

class _ExpandedTrackersNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void toggle(String trackerId) {
    final next = Set<String>.from(state);
    if (next.contains(trackerId)) {
      next.remove(trackerId);
    } else {
      next.add(trackerId);
    }
    state = next;
  }
}

class _AnalyticsRangeNotifier extends Notifier<AnalyticsRange> {
  @override
  AnalyticsRange build() {
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day);
    final start = end.subtract(const Duration(days: 29));
    return AnalyticsRange(start: start, end: end, label: 'Last 30 days');
  }

  void setDays(int days) {
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day);
    final start = end.subtract(Duration(days: days - 1));
    state = AnalyticsRange(
      start: start,
      end: end,
      label: 'Last $days days',
    );
  }

  void setCustom(DateTimeRange range) {
    final start =
        DateTime(range.start.year, range.start.month, range.start.day);
    final end = DateTime(range.end.year, range.end.month, range.end.day);
    state = AnalyticsRange(
      start: start,
      end: end,
      label: '${_dayLabel(start)} - ${_dayLabel(end)}',
    );
  }
}



final analyticsProvider = Provider<AnalyticsState>((ref) {
  ref.watch(appRefreshProvider);
  final range = ref.watch(analyticsRangeProvider);
  final chartScale = ref.watch(chartScaleProvider);
  final categories = ref.watch(trackersProvider);
  final entries = ref.watch(categoryEntriesProvider);
  return AnalyticsComputeService.computeAnalyticsState(
    now: DateTime.now(),
    range: range,
    chartScale: chartScale,
    categories: categories,
    entries: entries,
  );
});

final categoryAnalyticsProvider = Provider.autoDispose
    .family<CategoryAnalyticsState, String>((ref, categoryId) {
  ref.watch(appRefreshProvider);
  final range = ref.watch(analyticsRangeProvider);
  final chartScale = ref.watch(chartScaleProvider);
  final entries = ref.watch(categoryEntriesProvider);
  final trackers = ref.watch(trackersProvider);
  /* final tracker = trackers.firstWhere(
    (t) => t.id == categoryId,
    orElse: () => Tracker(
      id: categoryId,
      title: '',
      icon: 'category',
      colorHex: '#5B8DEF',
      sortOrder: 0,
      isArchived: false,
      pinnedRank: null,
      valueType: TrackerValueType.numeric,
      unit: '',
      createdAtEpochMs: 0,
      updatedAtEpochMs: 0,
    ),
  );
 */

  return AnalyticsComputeService.computeCategoryAnalyticsState(
    categoryId: categoryId,
    now: DateTime.now(),
    range: range,
    chartScale: chartScale,
    categories: trackers,
    entries: entries,
  );
});
