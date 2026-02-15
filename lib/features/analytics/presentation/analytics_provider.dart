import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/category_models.dart';
import '../../../core/services/app_refresh.dart';
import '../../../core/services/category_providers.dart';
import '../../../core/utils/date_keys.dart';

enum ChartScale { day, week, month }

class ChartScaleNotifier extends Notifier<ChartScale> {
  @override
  ChartScale build() => ChartScale.day;

  void setScale(ChartScale scale) => state = scale;
}

final chartScaleProvider =
    NotifierProvider<ChartScaleNotifier, ChartScale>(ChartScaleNotifier.new);

class DayPoint {
  final DateTime date;
  final String dateKey; // yyyy-MM-dd
  final int score;

  const DayPoint({
    required this.date,
    required this.dateKey,
    required this.score,
  });
}

class ChartPoint {
  final DateTime bucketStart;
  final String label;
  final double value; // 0..3

  const ChartPoint({
    required this.bucketStart,
    required this.label,
    required this.value,
  });
}

class StackedPoint {
  final DateTime bucketStart;
  final String label;
  final List<double> values; // aligned to categories list

  const StackedPoint({
    required this.bucketStart,
    required this.label,
    required this.values,
  });
}

class CategoryDataPoint {
  final DateTime date;
  final String dateKey;
  final double value;
  final String? note;
  final String? source;

  const CategoryDataPoint({
    required this.date,
    required this.dateKey,
    required this.value,
    this.note,
    this.source,
  });
}

class CategoryAnalyticsState {
  final String categoryId;
  final int days;
  final List<CategoryDataPoint> dataPoints; // oldest -> newest
  final List<ChartPoint> chartSeries;
  final double maxValue;

  const CategoryAnalyticsState({
    required this.categoryId,
    required this.days,
    required this.dataPoints,
    required this.chartSeries,
    required this.maxValue,
  });
}

class WeekBucket {
  final String label; // e.g. "W-3", "W-2", "W-1", "W"
  final double avgScore; // 0..3
  final double workoutRate; // 0..1
  final double dietRate; // 0..1
  final double financeRate; // 0..1

  const WeekBucket({
    required this.label,
    required this.avgScore,
    required this.workoutRate,
    required this.dietRate,
    required this.financeRate,
  });
}

class AnalyticsRange {
  final DateTime start;
  final DateTime end;
  final String label;

  const AnalyticsRange({
    required this.start,
    required this.end,
    required this.label,
  });

  int get days => end.difference(start).inDays + 1;
}

class AnalyticsState {
  final AnalyticsRange range;
  final List<DayPoint> series; // oldest -> newest

  final int workoutDays;
  final int dietDays;
  final int financeDays;
  final int totalScore; // sum(score)
  final double avgScore; // totalScore / days
  final int maxScorePerDay;
  final List<StackedPoint> stackedSeries; // based on chart scale
  final double stackedMaxY;
  final List<ChartPoint> normalizedSeries;

  final List<ChartPoint> chartSeries; // based on chart scale

  final int bestWorkoutStreak;
  final int bestDietStreak;
  final int bestFinanceStreak;
  final int bestOverallStreak;
  final String? lastEntryDateKey;
  final String? mostConsistentTitle;
  final double? mostConsistentRate;
  final String? topCategoryTitle;
  final double? topCategoryValue;
  final double? last7AvgScore;
  final double? prev7AvgScore;
  final bool hasEntriesInRange;

  final List<WeekBucket> last4Weeks; // oldest -> newest (4 items)

  // weakest
  final int zeroScoreDays;
  final List<int> weakestWeekdays; // weekday numbers 1..7 (Mon..Sun), top 3 by zero-score frequency

  const AnalyticsState({
    required this.range,
    required this.series,
    required this.workoutDays,
    required this.dietDays,
    required this.financeDays,
    required this.totalScore,
    required this.avgScore,
    required this.maxScorePerDay,
    required this.stackedSeries,
    required this.stackedMaxY,
    required this.normalizedSeries,
    required this.chartSeries,
    required this.bestWorkoutStreak,
    required this.bestDietStreak,
    required this.bestFinanceStreak,
    required this.bestOverallStreak,
    required this.lastEntryDateKey,
    required this.mostConsistentTitle,
    required this.mostConsistentRate,
    required this.topCategoryTitle,
    required this.topCategoryValue,
    required this.last7AvgScore,
    required this.prev7AvgScore,
    required this.hasEntriesInRange,
    required this.last4Weeks,
    required this.zeroScoreDays,
    required this.weakestWeekdays,
  });
}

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
    final start = DateTime(range.start.year, range.start.month, range.start.day);
    final end = DateTime(range.end.year, range.end.month, range.end.day);
    state = AnalyticsRange(
      start: start,
      end: end,
      label: '${_dayLabel(start)} - ${_dayLabel(end)}',
    );
  }
}

int _bestStreakFromSeries(List<bool> valuesOldestToNewest) {
  int best = 0;
  int current = 0;
  for (final v in valuesOldestToNewest) {
    if (v) {
      current++;
      if (current > best) best = current;
    } else {
      current = 0;
    }
  }
  return best;
}

DateTime _weekStart(DateTime dt) {
  final date = DateTime(dt.year, dt.month, dt.day);
  return date.subtract(Duration(days: dt.weekday - 1));
}

Map<String, double> _aggregateByTracker(
  List<CategoryEntry> entries,
  Map<String, Category> trackerById,
) {
  final grouped = <String, List<CategoryEntry>>{};
  for (final entry in entries) {
    grouped.putIfAbsent(entry.categoryId, () => []).add(entry);
  }
  final out = <String, double>{};
  for (final item in grouped.entries) {
    final tracker = trackerById[item.key];
    if (tracker == null) continue;
    final values = item.value;
    switch (tracker.valueType) {
      case CategoryValueType.numeric:
        out[item.key] = values.fold<double>(
          0.0,
          (sum, e) => sum + (e.valueNum ?? e.value),
        );
        break;
      case CategoryValueType.scale:
        final nums = values.map((e) => e.valueNum ?? e.value).toList();
        out[item.key] =
            nums.isEmpty ? 0.0 : nums.reduce((a, b) => a + b) / nums.length;
        break;
      case CategoryValueType.boolean:
        out[item.key] =
            values.where((e) => e.valueBool == true || e.value > 0).length.toDouble();
        break;
      case CategoryValueType.text:
        out[item.key] =
            values.where((e) => (e.valueText ?? '').isNotEmpty).length.toDouble();
        break;
    }
  }
  return out;
}

String _two(int v) => v.toString().padLeft(2, '0');

String _monthLabel(DateTime dt) {
  const names = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];
  return '${names[dt.month - 1]} ${dt.year}';
}

String _dayLabel(DateTime dt) => '${_two(dt.month)}/${_two(dt.day)}';

String _weekLabel(DateTime weekStart) => 'Wk ${_two(weekStart.month)}/${_two(weekStart.day)}';

List<ChartPoint> _buildChartSeries(List<DayPoint> points, ChartScale scale) {
  if (points.isEmpty) return const [];

  if (scale == ChartScale.day) {
    return points
        .map((p) => ChartPoint(
              bucketStart: p.date,
              label: _dayLabel(p.date),
              value: p.score.toDouble(),
            ))
        .toList();
  }

  final buckets = <DateTime, _ChartBucket>{};
  for (final p in points) {
    final key = scale == ChartScale.week
        ? _weekStart(p.date)
        : DateTime(p.date.year, p.date.month, 1);

    buckets.putIfAbsent(key, () => _ChartBucket()).add(p.score);
  }

  final orderedKeys = buckets.keys.toList()..sort((a, b) => a.compareTo(b));
  return orderedKeys.map((k) {
    final bucket = buckets[k]!;
    final label = scale == ChartScale.week ? _weekLabel(k) : _monthLabel(k);
    return ChartPoint(
      bucketStart: k,
      label: label,
      value: bucket.avgScore,
    );
  }).toList();
}

List<ChartPoint> _buildCategoryChartSeries(
  List<CategoryDataPoint> points,
  ChartScale scale,
) {
  if (points.isEmpty) return const [];

  if (scale == ChartScale.day) {
    return points
        .map((p) => ChartPoint(
              bucketStart: p.date,
              label: _dayLabel(p.date),
              value: p.value,
            ))
        .toList();
  }

  final buckets = <DateTime, _ChartBucketDouble>{};
  for (final p in points) {
    final key = scale == ChartScale.week
        ? _weekStart(p.date)
        : DateTime(p.date.year, p.date.month, 1);

    buckets.putIfAbsent(key, () => _ChartBucketDouble()).add(p.value);
  }

  final orderedKeys = buckets.keys.toList()..sort((a, b) => a.compareTo(b));
  return orderedKeys.map((k) {
    final bucket = buckets[k]!;
    final label = scale == ChartScale.week ? _weekLabel(k) : _monthLabel(k);
    return ChartPoint(
      bucketStart: k,
      label: label,
      value: bucket.avgValue,
    );
  }).toList();
}

List<ChartPoint> _buildNormalizedSeries(
  List<DateTime> days,
  List<double> values,
  ChartScale scale,
) {
  if (days.isEmpty) return const [];
  if (scale == ChartScale.day) {
    return List.generate(
      days.length,
      (i) => ChartPoint(
        bucketStart: days[i],
        label: _dayLabel(days[i]),
        value: values[i],
      ),
    );
  }

  final buckets = <DateTime, _ChartBucketDouble>{};
  for (int i = 0; i < days.length; i++) {
    final dt = days[i];
    final key = scale == ChartScale.week
        ? _weekStart(dt)
        : DateTime(dt.year, dt.month, 1);
    buckets.putIfAbsent(key, () => _ChartBucketDouble()).add(values[i]);
  }

  final orderedKeys = buckets.keys.toList()..sort((a, b) => a.compareTo(b));
  return orderedKeys.map((k) {
    final bucket = buckets[k]!;
    final label = scale == ChartScale.week ? _weekLabel(k) : _monthLabel(k);
    return ChartPoint(
      bucketStart: k,
      label: label,
      value: bucket.avgValue,
    );
  }).toList();
}

List<DateTime> _buildDateRange(DateTime start, DateTime end) {
  final days = <DateTime>[];
  for (DateTime dt = start;
      !dt.isAfter(end);
      dt = dt.add(const Duration(days: 1))) {
    days.add(DateTime(dt.year, dt.month, dt.day));
  }
  return days;
}

List<StackedPoint> _buildStackedSeries({
  required DateTime now,
  required int days,
  required List<Category> categories,
  required Map<String, List<CategoryEntry>> entriesByDate,
  required ChartScale scale,
}) {
  if (categories.isEmpty) return const [];
  final trackerById = {for (final c in categories) c.id: c};

  List<double> _dayValues(String dateKey) {
    final dayEntries = entriesByDate[dateKey] ?? const [];
    final valuesByCategory = _aggregateByTracker(dayEntries, trackerById);
    return categories
        .map((c) => (valuesByCategory[c.id] ?? 0).toDouble())
        .toList();
  }

  if (scale == ChartScale.day) {
    final points = <StackedPoint>[];
    for (int i = days - 1; i >= 0; i--) {
      final dt = now.subtract(Duration(days: i));
      final key = dateKeyFromDate(dt);
      points.add(StackedPoint(
        bucketStart: dt,
        label: _dayLabel(dt),
        values: _dayValues(key),
      ));
    }
    return points;
  }

  final buckets = <DateTime, _StackedBucket>{};
  for (int i = days - 1; i >= 0; i--) {
    final dt = now.subtract(Duration(days: i));
    final key = dateKeyFromDate(dt);
    final bucketKey = scale == ChartScale.week
        ? _weekStart(dt)
        : DateTime(dt.year, dt.month, 1);
    buckets.putIfAbsent(bucketKey, () => _StackedBucket(categories.length)).add(_dayValues(key));
  }

  final orderedKeys = buckets.keys.toList()..sort((a, b) => a.compareTo(b));
  return orderedKeys.map((k) {
    final bucket = buckets[k]!;
    final label = scale == ChartScale.week ? _weekLabel(k) : _monthLabel(k);
    return StackedPoint(
      bucketStart: k,
      label: label,
      values: bucket.avgValues,
    );
  }).toList();
}

class _ChartBucket {
  int totalScore = 0;
  int days = 0;

  void add(int score) {
    totalScore += score;
    days++;
  }

  double get avgScore => days == 0 ? 0 : totalScore / days;
}

class _ChartBucketDouble {
  double total = 0;
  int days = 0;

  void add(double value) {
    total += value;
    days++;
  }

  double get avgValue => days == 0 ? 0 : total / days;
}

class _StackedBucket {
  final List<double> sums;
  int days = 0;

  _StackedBucket(int categoryCount) : sums = List.filled(categoryCount, 0.0);

  void add(List<double> dayValues) {
    for (int i = 0; i < sums.length; i++) {
      sums[i] += dayValues[i];
    }
    days++;
  }

  List<double> get avgValues =>
      days == 0 ? List.filled(sums.length, 0.0) : sums.map((v) => v / days).toList();
}

final analyticsProvider = Provider<AnalyticsState>((ref) {
  ref.watch(appRefreshProvider);
  final range = ref.watch(analyticsRangeProvider);
  final chartScale = ref.watch(chartScaleProvider);
  final categories = ref.watch(trackersProvider);
  final entries = ref.watch(categoryEntriesProvider);
  final trackerById = {for (final t in categories) t.id: t};

  final now = DateTime.now();
  final dateRange = _buildDateRange(range.start, range.end);
  final days = dateRange.length;

  final points = <DayPoint>[];

  int workoutDays = 0, dietDays = 0, financeDays = 0;
  int totalScore = 0;

  final workoutVals = <bool>[];
  final dietVals = <bool>[];
  final finVals = <bool>[];
  final completedDaysByCategory = <String, int>{};

  // track weakest weekday distribution for score=0
  final zeroByWeekday = <int, int>{}; // weekday 1..7
  int zeroScoreDays = 0;

  final entriesByDate = <String, List<CategoryEntry>>{};
  for (final entry in entries) {
    entriesByDate.putIfAbsent(entry.dateKey, () => []).add(entry);
  }

  final workoutId = null;
  final dietId = null;
  final financeId = null;

  // oldest -> newest
  for (final dt in dateRange) {
    final key = dateKeyFromDate(dt);
    final dayEntries = entriesByDate[key] ?? const [];
    final completed = <String>{};
    final valuesByCategory = _aggregateByTracker(dayEntries, trackerById);
    valuesByCategory.forEach((id, value) {
      if (value > 0) completed.add(id);
    });
    for (final id in completed) {
      completedDaysByCategory[id] = (completedDaysByCategory[id] ?? 0) + 1;
    }

    final score = completed.length;
    totalScore += score;

    final workoutOk = workoutId != null && completed.contains(workoutId);
    final dietOk = dietId != null && completed.contains(dietId);
    final financeOk = financeId != null && completed.contains(financeId);

    if (workoutOk) workoutDays++;
    if (dietOk) dietDays++;
    if (financeOk) financeDays++;

    workoutVals.add(workoutOk);
    dietVals.add(dietOk);
    finVals.add(financeOk);

    if (score == 0) {
      zeroScoreDays++;
      zeroByWeekday[dt.weekday] = (zeroByWeekday[dt.weekday] ?? 0) + 1;
    }

    points.add(DayPoint(
      date: dt,
      dateKey: key,
      score: score,
    ));
  }

  final avg = days == 0 ? 0.0 : totalScore / days;
  final maxScorePerDay = categories.isEmpty ? 1 : categories.length;
  int currentStreak = 0;
  int bestOverallStreak = 0;
  for (final point in points) {
    if (point.score > 0) {
      currentStreak++;
      if (currentStreak > bestOverallStreak) bestOverallStreak = currentStreak;
    } else {
      currentStreak = 0;
    }
  }

  final entriesInRange = <CategoryEntry>[];
  DateTime? lastEntry;
  for (final entry in entries) {
    if (entry.entryDate.isBefore(range.start) ||
        entry.entryDate.isAfter(range.end)) {
      continue;
    }
    entriesInRange.add(entry);
    if (lastEntry == null || entry.occurredAt.isAfter(lastEntry!)) {
      lastEntry = entry.occurredAt;
    }
  }
  final lastEntryDateKey =
      lastEntry == null ? null : dateKeyFromDate(lastEntry!);

  String? mostConsistentTitle;
  double? mostConsistentRate;
  if (days > 0 && categories.isNotEmpty) {
    for (final tracker in categories) {
      final count = completedDaysByCategory[tracker.id] ?? 0;
      final rate = count / days;
      if (mostConsistentRate == null || rate > mostConsistentRate!) {
        mostConsistentRate = rate;
        mostConsistentTitle = tracker.title;
      }
    }
  }

  String? topCategoryTitle;
  double? topCategoryValue;
  if (entriesInRange.isNotEmpty && categories.isNotEmpty) {
    final totals = _aggregateByTracker(entriesInRange, trackerById);
    for (final tracker in categories) {
      final value = totals[tracker.id] ?? 0.0;
      if (topCategoryValue == null || value > topCategoryValue!) {
        topCategoryValue = value;
        topCategoryTitle = tracker.title;
      }
    }
  }

  double? last7AvgScore;
  double? prev7AvgScore;
  if (points.length >= 7) {
    final recent = points.sublist(points.length - 7);
    last7AvgScore =
        recent.fold<double>(0.0, (sum, p) => sum + p.score) / 7.0;
  }
  if (points.length >= 14) {
    final prev = points.sublist(points.length - 14, points.length - 7);
    prev7AvgScore =
        prev.fold<double>(0.0, (sum, p) => sum + p.score) / 7.0;
  }
  final stackedSeries = _buildStackedSeries(
    now: now,
    days: days,
    categories: categories,
    entriesByDate: entriesByDate,
    scale: chartScale,
  );
  double stackedMaxY = 0.0;
  for (final point in stackedSeries) {
    final total = point.values.fold<double>(0.0, (sum, v) => sum + v);
    if (total > stackedMaxY) stackedMaxY = total;
  }
  if (stackedMaxY <= 0) stackedMaxY = 1.0;

  final categoryMax = <String, double>{};
  for (final category in categories) {
    double max = 0.0;
    if (category.valueType == CategoryValueType.boolean ||
        category.valueType == CategoryValueType.text) {
      max = 1.0;
    } else if (category.valueType == CategoryValueType.scale) {
      max = category.scaleMax ?? 0.0;
    }
    categoryMax[category.id] = max;
  }
  for (final entry in entries) {
    if (!categoryMax.containsKey(entry.categoryId)) continue;
    if (entry.value > (categoryMax[entry.categoryId] ?? 0)) {
      categoryMax[entry.categoryId] = entry.value;
    }
  }

  final normalizedValues = <double>[];
  for (final dt in dateRange) {
    final key = dateKeyFromDate(dt);
    final dayEntries = entriesByDate[key] ?? const [];
    final valuesByCategory = _aggregateByTracker(dayEntries, trackerById);
    double totalNorm = 0.0;
    int count = 0;
    for (final category in categories) {
      final max = categoryMax[category.id] ?? 0;
      final value = valuesByCategory[category.id] ?? 0;
      if (max <= 0) {
        totalNorm += 0;
      } else {
        final normalized = category.valueType == CategoryValueType.boolean ||
                category.valueType == CategoryValueType.text
            ? (value > 0 ? 1.0 : 0.0)
            : (value / max).clamp(0.0, 1.0);
        totalNorm += normalized;
      }
      count++;
    }
    normalizedValues.add(count == 0 ? 0.0 : totalNorm / count);
  }
  final normalizedSeries =
      _buildNormalizedSeries(dateRange, normalizedValues, chartScale);

  final bestWorkout = _bestStreakFromSeries(workoutVals);
  final bestDiet = _bestStreakFromSeries(dietVals);
  final bestFin = _bestStreakFromSeries(finVals);

  // last 4 weeks buckets based on calendar weeks starting Monday
  // We'll bucket the last 28 days ending today (inclusive) into 4 chunks of 7 days: W-3..W
  final last4 = <WeekBucket>[];
  for (int w = 3; w >= 0; w--) {
    final start = now.subtract(Duration(days: (w + 1) * 7 - 1)); // oldest day in that week-window
    // But we want exact 7-day windows:
    final windowStart = now.subtract(Duration(days: (w + 1) * 7 - 1));
    final windowEnd = now.subtract(Duration(days: w * 7)); // inclusive
    // We'll iterate 7 days: windowStart..windowEnd
    int scoreSum = 0;
    int wCount = 0, dCount = 0, fCount = 0;

    for (int k = 0; k < 7; k++) {
      final dt = windowStart.add(Duration(days: k));
      final key = dateKeyFromDate(dt);
    final dayEntries = entriesByDate[key] ?? const [];
    final completed = <String>{};
    final valuesByCategory = _aggregateByTracker(dayEntries, trackerById);
    valuesByCategory.forEach((id, value) {
      if (value > 0) completed.add(id);
    });
      final score = completed.length;
      scoreSum += score;
      if (workoutId != null && completed.contains(workoutId)) wCount++;
      if (dietId != null && completed.contains(dietId)) dCount++;
      if (financeId != null && completed.contains(financeId)) fCount++;
    }

    final label = w == 0 ? 'W' : 'W-$w';
    last4.add(WeekBucket(
      label: label,
      avgScore: scoreSum / 7.0,
      workoutRate: wCount / 7.0,
      dietRate: dCount / 7.0,
      financeRate: fCount / 7.0,
    ));
  }

  final weakestWeekdays = zeroByWeekday.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final top3 = weakestWeekdays.take(3).map((e) => e.key).toList();

  return AnalyticsState(
    range: range,
    series: points,
    workoutDays: workoutDays,
    dietDays: dietDays,
    financeDays: financeDays,
    totalScore: totalScore,
    avgScore: avg,
    maxScorePerDay: maxScorePerDay,
    stackedSeries: stackedSeries,
    stackedMaxY: stackedMaxY,
    normalizedSeries: normalizedSeries,
    chartSeries: _buildChartSeries(points, chartScale),
    bestWorkoutStreak: bestWorkout,
    bestDietStreak: bestDiet,
    bestFinanceStreak: bestFin,
    bestOverallStreak: bestOverallStreak,
    lastEntryDateKey: lastEntryDateKey,
    mostConsistentTitle: mostConsistentTitle,
    mostConsistentRate: mostConsistentRate,
    topCategoryTitle: topCategoryTitle,
    topCategoryValue: topCategoryValue,
    last7AvgScore: last7AvgScore,
    prev7AvgScore: prev7AvgScore,
    hasEntriesInRange: entriesInRange.isNotEmpty,
    last4Weeks: last4,
    zeroScoreDays: zeroScoreDays,
    weakestWeekdays: top3,
  );
});

final categoryAnalyticsProvider =
    Provider.autoDispose.family<CategoryAnalyticsState, String>((ref, categoryId) {
  ref.watch(appRefreshProvider);
  final range = ref.watch(analyticsRangeProvider);
  final chartScale = ref.watch(chartScaleProvider);
  final entries = ref.watch(categoryEntriesProvider);
  final trackers = ref.watch(trackersProvider);
  final tracker = trackers.firstWhere(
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

  final now = DateTime.now();
  final dateRange = _buildDateRange(range.start, range.end);
  final points = <CategoryDataPoint>[];
  final byDate = <String, List<CategoryEntry>>{};
  for (final entry in entries) {
    if (entry.categoryId != categoryId) continue;
    byDate.putIfAbsent(entry.dateKey, () => []).add(entry);
  }

  for (final dt in dateRange) {
    final key = dateKeyFromDate(dt);
    final dayEntries = byDate[key] ?? const [];
    final value = _aggregateByTracker(dayEntries, {tracker.id: tracker})[tracker.id] ?? 0.0;
    final note = dayEntries.isNotEmpty ? dayEntries.last.note : null;
    final source = dayEntries.isNotEmpty
        ? (dayEntries.last.meta == null
            ? null
            : dayEntries.last.meta!['source']?.toString())
        : null;

    points.add(CategoryDataPoint(
      date: dt,
      dateKey: key,
      value: value,
      note: note,
      source: source,
    ));
  }

  double maxValue = 0.0;
  for (final p in points) {
    if (p.value > maxValue) maxValue = p.value;
  }
  if (maxValue <= 0) maxValue = 1.0;

  return CategoryAnalyticsState(
    categoryId: categoryId,
    days: dateRange.length,
    dataPoints: points,
    chartSeries: _buildCategoryChartSeries(points, chartScale),
    maxValue: maxValue,
  );
});
