import 'package:lifeos/core/domain/category_models.dart';

class CategoryInsights {
  final String categoryId;
  final double? avg7;
  final double? avg30;
  final double? delta;
  final double? deltaPct;
  final InsightWarning? warning;
  final DayStat? bestDay;
  final DayStat? worstDay;
  final List<WeekdayStat> weekdayPattern;
  final int dataPoints7;
  final int dataPoints30;

  const CategoryInsights({
    required this.categoryId,
    required this.avg7,
    required this.avg30,
    required this.delta,
    required this.deltaPct,
    required this.warning,
    required this.bestDay,
    required this.worstDay,
    required this.weekdayPattern,
    required this.dataPoints7,
    required this.dataPoints30,
  });

  bool get hasContent =>
      avg7 != null ||
      avg30 != null ||
      warning != null ||
      bestDay != null ||
      worstDay != null ||
      weekdayPattern.any((w) => w.value != null);
}

class InsightWarning {
  final String type;
  final String message;
  final Map<String, dynamic> details;

  const InsightWarning({
    required this.type,
    required this.message,
    required this.details,
  });
}

class DayStat {
  final String dateKey;
  final double value;

  const DayStat({required this.dateKey, required this.value});
}

class WeekdayStat {
  final int weekday;
  final double? value;

  const WeekdayStat({required this.weekday, required this.value});
}

CategoryInsights computeCategoryInsights({
  required Tracker tracker,
  required Map<String, double> dailyAgg,
  required DateTime rangeStart,
  required DateTime rangeEnd,
  required DateTime anchorEnd,
  int avg7Days = 7,
  int avg30Days = 30,
  int missWindowDays = 30,
  double dropThreshold = 0.20,
  double tolerance = 0.001,
}) {
  final window7Start = anchorEnd.subtract(Duration(days: avg7Days - 1));
  final window30Start = anchorEnd.subtract(Duration(days: avg30Days - 1));
  final avg7 = _avgForWindow(
    dailyAgg,
    _maxDate(rangeStart, window7Start),
    anchorEnd,
  );
  final avg30 = _avgForWindow(
    dailyAgg,
    _maxDate(rangeStart, window30Start),
    anchorEnd,
  );
  final delta = (avg7 != null && avg30 != null) ? avg7 - avg30 : null;
  final deltaPct =
      (avg7 != null && avg30 != null && avg30 > 0) ? delta! / avg30 : null;

  final bestWorst = _bestWorst(dailyAgg, rangeStart, rangeEnd);
  final weekdayPattern = _weekdayPattern(dailyAgg, rangeStart, rangeEnd);

  final dataPoints7 =
      _dataPoints(dailyAgg, _maxDate(rangeStart, window7Start), anchorEnd);
  final dataPoints30 =
      _dataPoints(dailyAgg, _maxDate(rangeStart, window30Start), anchorEnd);

  InsightWarning? warning;
  if (tracker.targetValue != null) {
    final missStart = _maxDate(
      rangeStart,
      anchorEnd.subtract(Duration(days: missWindowDays - 1)),
    );
    final missCount = _consecutiveMisses(
      dailyAgg,
      missStart,
      anchorEnd,
      tracker,
      tolerance,
    );
    if (dataPoints30 >= 3 && missCount >= 3) {
      warning = InsightWarning(
        type: 'three_misses',
        message: '3+ misses in a row (no data counts as miss)',
        details: {'missCount': missCount, 'windowDays': missWindowDays},
      );
    }
  } else if (avg7 != null && avg30 != null && avg30 > 0 && dataPoints30 >= 3) {
    if (avg7 < avg30 * (1 - dropThreshold)) {
      warning = InsightWarning(
        type: 'drop_20pct',
        message: '7d avg is down >20% vs 30d',
        details: {'avg7': avg7, 'avg30': avg30, 'threshold': dropThreshold},
      );
    }
  }

  return CategoryInsights(
    categoryId: tracker.id,
    avg7: avg7,
    avg30: avg30,
    delta: delta,
    deltaPct: deltaPct,
    warning: warning,
    bestDay: bestWorst.best,
    worstDay: bestWorst.worst,
    weekdayPattern: weekdayPattern,
    dataPoints7: dataPoints7,
    dataPoints30: dataPoints30,
  );
}

double? _avgForWindow(
  Map<String, double> dailyAgg,
  DateTime start,
  DateTime end,
) {
  double sum = 0;
  int count = 0;
  for (final day in _buildRange(start, end)) {
    final key = _dateKey(day);
    final value = dailyAgg[key];
    if (value == null) continue;
    sum += value;
    count++;
  }
  if (count == 0) return null;
  return sum / count;
}

int _dataPoints(
  Map<String, double> dailyAgg,
  DateTime start,
  DateTime end,
) {
  int count = 0;
  for (final day in _buildRange(start, end)) {
    if (dailyAgg.containsKey(_dateKey(day))) count++;
  }
  return count;
}

_BestWorst _bestWorst(
  Map<String, double> dailyAgg,
  DateTime start,
  DateTime end,
) {
  DayStat? best;
  DayStat? worst;
  for (final day in _buildRange(start, end)) {
    final key = _dateKey(day);
    final value = dailyAgg[key];
    if (value == null) continue;
    if (best == null || value > best.value) {
      best = DayStat(dateKey: key, value: value);
    }
    if (worst == null || value < worst.value) {
      worst = DayStat(dateKey: key, value: value);
    }
  }
  return _BestWorst(best: best, worst: worst);
}

List<WeekdayStat> _weekdayPattern(
  Map<String, double> dailyAgg,
  DateTime start,
  DateTime end,
) {
  final sums = List<double>.filled(8, 0);
  final counts = List<int>.filled(8, 0);
  for (final day in _buildRange(start, end)) {
    final value = dailyAgg[_dateKey(day)];
    if (value == null) continue;
    sums[day.weekday] += value;
    counts[day.weekday] += 1;
  }
  final out = <WeekdayStat>[];
  for (var wd = DateTime.monday; wd <= DateTime.sunday; wd++) {
    final value = counts[wd] == 0 ? null : (sums[wd] / counts[wd]);
    out.add(WeekdayStat(weekday: wd, value: value));
  }
  return out;
}

int _consecutiveMisses(
  Map<String, double> dailyAgg,
  DateTime start,
  DateTime end,
  Tracker tracker,
  double tolerance,
) {
  final days = _buildRange(start, end);
  int count = 0;
  for (int i = days.length - 1; i >= 0; i--) {
    final day = days[i];
    final key = _dateKey(day);
    final value = dailyAgg[key];
    final success = value != null &&
        _isSuccess(value, tracker.targetDirectionEnum, tracker.targetValue!,
            tolerance);
    if (success) break;
    count++;
  }
  return count;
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

DateTime _maxDate(DateTime a, DateTime b) => a.isAfter(b) ? a : b;

String _dateKey(DateTime dt) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${dt.year}-${two(dt.month)}-${two(dt.day)}';
}

class _BestWorst {
  final DayStat? best;
  final DayStat? worst;

  const _BestWorst({required this.best, required this.worst});
}
