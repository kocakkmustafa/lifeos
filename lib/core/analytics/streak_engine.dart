import 'package:lifeos/core/domain/category_models.dart';

class DailyAggResult {
  final Map<String, double> byDateKey;
  final int invalidCount;

  const DailyAggResult({
    required this.byDateKey,
    required this.invalidCount,
  });
}

class TargetProgress {
  final double? todayAgg;
  final bool todayHasData;
  final bool? todaySuccess;
  final int currentStreak;
  final int bestStreak;
  final int invalidCount;

  const TargetProgress({
    required this.todayAgg,
    required this.todayHasData,
    required this.todaySuccess,
    required this.currentStreak,
    required this.bestStreak,
    required this.invalidCount,
  });
}

DailyAggResult buildDailyAggMap({
  required List<TrackerEntry> entries,
  required Tracker tracker,
  required DateTime start,
  required DateTime end,
}) {
  final map = <String, _AggBucket>{};
  var invalid = 0;
  for (final entry in entries) {
    if (entry.trackerId != tracker.id) continue;
    final date = entry.entryDate;
    if (date.isBefore(start) || date.isAfter(end)) continue;
    final key = entry.dateKey;
    final value = entry.valueNum ?? entry.value;
    if (!value.isFinite) {
      invalid++;
      continue;
    }
    final bucket = map.putIfAbsent(key, () => _AggBucket());
    bucket.add(
      value: value,
      occurredAt: entry.occurredAt,
      aggregation: tracker.aggregationEnum,
    );
  }

  final out = <String, double>{};
  map.forEach((key, bucket) {
    out[key] = bucket.result;
  });
  return DailyAggResult(byDateKey: out, invalidCount: invalid);
}

TargetProgress computeTargetProgress({
  required DailyAggResult dailyAgg,
  required Tracker tracker,
  required DateTime today,
  required DateTime start,
  required DateTime end,
  double tolerance = 0.001,
}) {
  final target = tracker.targetValue;
  if (target == null) {
    return TargetProgress(
      todayAgg: null,
      todayHasData: false,
      todaySuccess: null,
      currentStreak: 0,
      bestStreak: 0,
      invalidCount: dailyAgg.invalidCount,
    );
  }
  final todayKey = _dateKey(today);
  final todayAgg = dailyAgg.byDateKey[todayKey];
  final todayHasData = todayAgg != null;
  final todaySuccess = todayHasData
      ? _isSuccess(todayAgg, tracker.targetDirectionEnum, target, tolerance)
      : null;

  int currentStreak = 0;
  int bestStreak = 0;
  int running = 0;

  final days = _buildRange(start, end);
  for (final date in days) {
    final key = _dateKey(date);
    final agg = dailyAgg.byDateKey[key];
    final success = agg != null &&
        _isSuccess(agg, tracker.targetDirectionEnum, target, tolerance);
    if (success) {
      running++;
      if (running > bestStreak) bestStreak = running;
    } else {
      running = 0;
    }
  }

  // current streak ending today
  for (int i = days.length - 1; i >= 0; i--) {
    final key = _dateKey(days[i]);
    final agg = dailyAgg.byDateKey[key];
    final success = agg != null &&
        _isSuccess(agg, tracker.targetDirectionEnum, target, tolerance);
    if (success) {
      currentStreak++;
    } else {
      break;
    }
  }

  return TargetProgress(
    todayAgg: todayAgg,
    todayHasData: todayHasData,
    todaySuccess: todaySuccess,
    currentStreak: currentStreak,
    bestStreak: bestStreak,
    invalidCount: dailyAgg.invalidCount,
  );
}

bool _isSuccess(
    double value, TargetDirection direction, double target, double tolerance) {
  switch (direction) {
    case TargetDirection.atLeast:
      return value >= target;
    case TargetDirection.atMost:
      return value <= target;
    case TargetDirection.exact:
      return (value - target).abs() <= tolerance;
  }
}

List<DateTime> _buildRange(DateTime start, DateTime end) {
  final days = <DateTime>[];
  var cursor = DateTime(start.year, start.month, start.day);
  final last = DateTime(end.year, end.month, end.day);
  while (!cursor.isAfter(last)) {
    days.add(cursor);
    cursor = cursor.add(const Duration(days: 1));
  }
  return days;
}

String _dateKey(DateTime dt) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${dt.year}-${two(dt.month)}-${two(dt.day)}';
}

class _AggBucket {
  double sum = 0;
  int count = 0;
  double? last;
  DateTime? lastAt;
  TargetAggregation? aggregation;

  void add({
    required double value,
    required DateTime occurredAt,
    required TargetAggregation aggregation,
  }) {
    this.aggregation = aggregation;
    sum += value;
    count++;
    if (lastAt == null || occurredAt.isAfter(lastAt!)) {
      lastAt = occurredAt;
      last = value;
    }
  }

  double get result {
    switch (aggregation) {
      case TargetAggregation.avg:
        return count == 0 ? 0.0 : sum / count;
      case TargetAggregation.last:
        return last ?? 0.0;
      case TargetAggregation.sum:
      default:
        return sum;
    }
  }
}
