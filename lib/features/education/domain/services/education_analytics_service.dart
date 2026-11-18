import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/entities/education_log.dart';
import 'package:lifeos/features/education/domain/entities/education_task_entity.dart';

/// Time range for dashboard aggregation.
enum EducationTimeRange { week, month, year }

/// Task risk counts for radar (overdue, due soon, ok).
class TaskRiskCounts {
  final int overdue;
  final int dueSoon; // <=3 days
  final int ok;

  const TaskRiskCounts({this.overdue = 0, this.dueSoon = 0, this.ok = 0});
}

/// Daily minutes for charts (date key -> minutes).
typedef DailyMinutesSeries = Map<DateTime, int>;

/// Tracker health: 0-100 score + label.
class TrackerHealthScore {
  final int score;
  final String label; // On Track / Slightly Behind / At Risk
  final List<String> reasons;

  const TrackerHealthScore({
    required this.score,
    required this.label,
    this.reasons = const [],
  });
}

/// Forecast for a tracker (pace, projected %, probability).
class TrackerForecast {
  final double avgWeeklyMinutes;
  final double projectedYearlyMinutes;
  final double probabilityReachingTarget; // 0-1
  final String summary;

  const TrackerForecast({
    required this.avgWeeklyMinutes,
    required this.projectedYearlyMinutes,
    required this.probabilityReachingTarget,
    required this.summary,
  });
}

/// Result of analytics for a selected range.
class EducationRangeAnalytics {
  final DateTime rangeStart;
  final DateTime rangeEnd;
  final int totalMinutes;
  final int totalTasksCompleted;
  final int totalTasksInRange;
  final double completionRatePercent; // 0-100, overall goal momentum
  final int remainingMinutesToTarget;
  final double avgDailyMinutes;
  final EducationTracker? topTrackerByMinutes;
  final EducationTracker? bottomTrackerByCompletionRate;
  final List<EducationTaskEntity> nextDeadlines; // up to 3, status != done
  final TaskRiskCounts riskCounts;
  final List<EducationTracker> behindTrackers; // sorted by behindByMinutes desc
  final DailyMinutesSeries dailyMinutesSeries;

  const EducationRangeAnalytics({
    required this.rangeStart,
    required this.rangeEnd,
    this.totalMinutes = 0,
    this.totalTasksCompleted = 0,
    this.totalTasksInRange = 0,
    this.completionRatePercent = 0,
    this.remainingMinutesToTarget = 0,
    this.avgDailyMinutes = 0,
    this.topTrackerByMinutes,
    this.bottomTrackerByCompletionRate,
    this.nextDeadlines = const [],
    this.riskCounts = const TaskRiskCounts(),
    this.behindTrackers = const [],
    this.dailyMinutesSeries = const {},
  });
}

/// Consistency metrics (streak, days with >= min minutes).
class ConsistencyMetrics {
  final int currentStreakDays;
  final int bestStreakDays;
  final double consistencyPercent; // days with >= minMinutes in range
  final int daysWithMinimumMinutes;
  final int totalDaysInRange;

  const ConsistencyMetrics({
    this.currentStreakDays = 0,
    this.bestStreakDays = 0,
    this.consistencyPercent = 0,
    this.daysWithMinimumMinutes = 0,
    this.totalDaysInRange = 0,
  });
}

/// Aggregation and goal layer: weekly/monthly/yearly totals, completion rates,
/// deadline radar, consistency.
class EducationAnalyticsService {
  /// Range bounds (local date) for week/month/year from anchor date.
  static ({DateTime start, DateTime end}) rangeBounds(
    EducationTimeRange range,
    DateTime anchorDate,
  ) {
    final anchor = DateTime(anchorDate.year, anchorDate.month, anchorDate.day);
    switch (range) {
      case EducationTimeRange.week:
        final weekday = anchor.weekday;
        final monday = anchor.subtract(Duration(days: weekday - 1));
        return (start: monday, end: monday.add(const Duration(days: 6)));
      case EducationTimeRange.month:
        return (
          start: DateTime(anchor.year, anchor.month, 1),
          end: DateTime(anchor.year, anchor.month + 1, 0),
        );
      case EducationTimeRange.year:
        return (
          start: DateTime(anchor.year, 1, 1),
          end: DateTime(anchor.year, 12, 31),
        );
    }
  }

  /// Compute analytics for the given range and data.
  static EducationRangeAnalytics computeRangeAnalytics({
    required DateTime rangeStart,
    required DateTime rangeEnd,
    required List<EducationTracker> trackersWithComputed,
    required List<EducationLog> logsInRange,
    required List<EducationTaskEntity> allTasks,
  }) {
    final totalMinutes = logsInRange.fold<int>(
      0,
      (sum, l) => sum + l.minutesStudied,
    );
    final totalTasksInRange = allTasks.length;
    final totalTasksCompleted = allTasks
        .where((t) => t.status == EducationTaskStatus.done)
        .length;

    int totalTargetMinutes = 0;
    int progressMinutes = 0;
    final days = rangeEnd.difference(rangeStart).inDays + 1;
    for (final t in trackersWithComputed) {
      totalTargetMinutes += _targetForRange(rangeStart, rangeEnd, t);
      progressMinutes += _progressForRange(rangeStart, rangeEnd, t);
    }

    final completionRatePercent = totalTargetMinutes > 0
        ? (progressMinutes / totalTargetMinutes * 100).clamp(0.0, 200.0)
        : 0.0;
    final remainingMinutesToTarget = (totalTargetMinutes - progressMinutes)
        .clamp(0, 999999);
    final avgDailyMinutes = days > 0 ? totalMinutes / days : 0.0;

    final activeWithTarget = trackersWithComputed
        .where((t) => _targetForRange(rangeStart, rangeEnd, t) > 0)
        .toList();
    final topTrackerByMinutes = activeWithTarget.isEmpty
        ? null
        : activeWithTarget.reduce((a, b) {
            final aMin = _progressForRange(rangeStart, rangeEnd, a);
            final bMin = _progressForRange(rangeStart, rangeEnd, b);
            return aMin >= bMin ? a : b;
          });
    final bottomTrackerByCompletionRate = activeWithTarget.isEmpty
        ? null
        : activeWithTarget.reduce((a, b) {
            final ar = _completionForRange(rangeStart, rangeEnd, a);
            final br = _completionForRange(rangeStart, rangeEnd, b);
            return ar <= br ? a : b;
          });

    final incomplete = allTasks
        .where(
          (t) => t.status != EducationTaskStatus.done && t.dueDateTime != null,
        )
        .toList();
    incomplete.sort((a, b) => (a.dueDateTime!).compareTo(b.dueDateTime!));
    final nextDeadlines = incomplete.take(3).toList();

    var overdue = 0;
    var dueSoon = 0;
    var ok = 0;
    final now = DateTime.now();
    for (final t in allTasks) {
      if (t.status == EducationTaskStatus.done) continue;
      final due = t.dueDateTime;
      if (due == null) {
        ok++;
        continue;
      }
      final daysLeft = due
          .difference(DateTime(now.year, now.month, now.day))
          .inDays;
      if (daysLeft < 0) {
        overdue++;
      } else if (daysLeft <= 3) {
        dueSoon++;
      } else {
        ok++;
      }
    }
    final riskCounts = TaskRiskCounts(
      overdue: overdue,
      dueSoon: dueSoon,
      ok: ok,
    );

    final behindTrackers =
        trackersWithComputed
            .where((t) => t.behindByMinutes > 0 && t.isActive)
            .toList()
          ..sort((a, b) => b.behindByMinutes.compareTo(a.behindByMinutes));

    final dayTotals = <DateTime, int>{};
    for (final l in logsInRange) {
      final d = DateTime(l.date.year, l.date.month, l.date.day);
      dayTotals[d] = (dayTotals[d] ?? 0) + l.minutesStudied;
    }
    final dailyMinutesSeries = Map<DateTime, int>.from(dayTotals);

    return EducationRangeAnalytics(
      rangeStart: rangeStart,
      rangeEnd: rangeEnd,
      totalMinutes: totalMinutes,
      totalTasksCompleted: totalTasksCompleted,
      totalTasksInRange: totalTasksInRange,
      completionRatePercent: completionRatePercent,
      remainingMinutesToTarget: remainingMinutesToTarget,
      avgDailyMinutes: avgDailyMinutes,
      topTrackerByMinutes: topTrackerByMinutes,
      bottomTrackerByCompletionRate: bottomTrackerByCompletionRate,
      nextDeadlines: nextDeadlines,
      riskCounts: riskCounts,
      behindTrackers: behindTrackers,
      dailyMinutesSeries: dailyMinutesSeries,
    );
  }

  /// Rule-based risk probability 0-100 for a task (Premium).
  static int taskRiskPercent(
    EducationTaskEntity task,
    List<EducationTracker> trackersWithProgress,
    double avgDailyMinutes,
  ) {
    if (task.status == EducationTaskStatus.done || task.dueDateTime == null) {
      return 0;
    }
    final due = task.dueDateTime!;
    final now = DateTime.now();
    final daysLeft = due
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
    double base = 0.0;
    if (daysLeft < 0) {
      base = 1.0;
    } else if (daysLeft == 0) {
      base = 0.9;
    } else if (daysLeft <= 1) {
      base = 0.7;
    } else if (daysLeft <= 3) {
      base = 0.4;
    }
    if (task.trackerId != null) {
      for (final tr in trackersWithProgress) {
        if (tr.id == task.trackerId && tr.behindByMinutes > 0) {
          base += 0.15;
          break;
        }
      }
    }
    if (avgDailyMinutes < 30) base += 0.1;
    return (base.clamp(0.0, 1.0) * 100).round();
  }

  /// Tracker health score 0-100 + label (Premium).
  static TrackerHealthScore computeTrackerHealth(
    EducationTracker t,
    int expectedDaysInRange,
  ) {
    final days = expectedDaysInRange > 0 ? expectedDaysInRange : 7;
    final cr = t.completionRateWeekly.clamp(0.0, 1.0);
    final goalAdherence = (cr * 60).round();
    final activeDays = (cr * days).round();
    final consistency = (activeDays / days * 20).round().clamp(0, 20);
    var deadlinePressure = 20;
    if (t.goal.deadlineDate != null && t.behindByMinutes > 0) {
      final daysToDeadline = t.goal.deadlineDate!
          .difference(DateTime.now())
          .inDays;
      if (daysToDeadline <= 7) {
        deadlinePressure = 5;
      } else if (daysToDeadline <= 30) {
        deadlinePressure = 10;
      }
    }
    final score = (goalAdherence + consistency + deadlinePressure).clamp(
      0,
      100,
    );
    String label;
    if (score >= 70) {
      label = 'On Track';
    } else if (score >= 45) {
      label = 'Slightly Behind';
    } else {
      label = 'At Risk';
    }
    final reasons = <String>[];
    if (cr < 0.7) reasons.add('Below target this period');
    if (consistency < 10) reasons.add('Inconsistent study days');
    if (t.goal.deadlineDate != null && t.behindByMinutes > 0) {
      reasons.add('Behind before deadline');
    }
    return TrackerHealthScore(score: score, label: label, reasons: reasons);
  }

  /// Long-term forecast for a tracker (Premium).
  static TrackerForecast computeTrackerForecast(
    EducationTracker t,
    double avgWeeklyMinutesLastWeeks,
  ) {
    final yearlyTarget = t.goal.yearlyTargetMinutes;
    final weeksLeft =
        52 -
        (DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays /
                7)
            .floor();
    final requiredWeekly = weeksLeft > 0 && yearlyTarget > 0
        ? (yearlyTarget - t.progressYearlyMinutes) / weeksLeft
        : 0.0;
    final projected =
        avgWeeklyMinutesLastWeeks * (weeksLeft > 0 ? weeksLeft : 52);
    final projectedYearly = t.progressYearlyMinutes + projected;
    final probability = yearlyTarget <= 0
        ? 1.0
        : (avgWeeklyMinutesLastWeeks >= requiredWeekly
              ? 0.9
              : (avgWeeklyMinutesLastWeeks / (requiredWeekly + 1)).clamp(
                  0.0,
                  0.8,
                ));
    final pct = yearlyTarget > 0
        ? (projectedYearly / yearlyTarget * 100).clamp(0.0, 150.0)
        : 100.0;
    final summary =
        'At current pace you\'ll reach ~${pct.toStringAsFixed(0)}% of yearly goal.';
    return TrackerForecast(
      avgWeeklyMinutes: avgWeeklyMinutesLastWeeks,
      projectedYearlyMinutes: projectedYearly,
      probabilityReachingTarget: probability,
      summary: summary,
    );
  }

  static int _targetForRange(DateTime start, DateTime end, EducationTracker t) {
    final days = end.difference(start).inDays + 1;
    if (days <= 7) return t.goal.weeklyTargetMinutes;
    if (days <= 31) return t.goal.monthlyTargetMinutes;
    return t.goal.yearlyTargetMinutes;
  }

  static int _progressForRange(
    DateTime start,
    DateTime end,
    EducationTracker t,
  ) {
    final days = end.difference(start).inDays + 1;
    if (days <= 7) return t.progressWeeklyMinutes;
    if (days <= 31) return t.progressMonthlyMinutes;
    return t.progressYearlyMinutes;
  }

  static double _completionForRange(
    DateTime start,
    DateTime end,
    EducationTracker t,
  ) {
    final target = _targetForRange(start, end, t);
    if (target == 0) return 1.0;
    final progress = _progressForRange(start, end, t);
    return (progress / target).clamp(0.0, 2.0);
  }

  /// Fill computed fields on trackers from logs and range.
  static List<EducationTracker> withComputedProgress({
    required List<EducationTracker> trackers,
    required List<EducationLog> logsInRange,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) {
    final days = rangeEnd.difference(rangeStart).inDays + 1;
    final isWeek = days <= 7;
    final isMonth = days <= 31;

    return trackers.map((t) {
      final trackerLogs = logsInRange
          .where((l) => l.trackerId == t.id)
          .toList();
      int weekly = 0, monthly = 0, yearly = 0;
      for (final l in trackerLogs) {
        final min = l.minutesStudied;
        weekly += min;
        monthly += min;
        yearly += min;
      }
      if (!isWeek) {
        weekly = 0;
        // If range is month, we don't have per-week breakdown; use monthly for display
        if (isMonth) weekly = monthly;
      }
      if (!isMonth) monthly = 0;
      if (days <= 365) yearly = monthly; // same range

      double crW = t.goal.weeklyTargetMinutes > 0
          ? (weekly / t.goal.weeklyTargetMinutes).clamp(0.0, 2.0)
          : 0.0;
      double crM = t.goal.monthlyTargetMinutes > 0
          ? (monthly / t.goal.monthlyTargetMinutes).clamp(0.0, 2.0)
          : 0.0;
      double crY = t.goal.yearlyTargetMinutes > 0
          ? (yearly / t.goal.yearlyTargetMinutes).clamp(0.0, 2.0)
          : 0.0;
      final target = isWeek
          ? t.goal.weeklyTargetMinutes
          : isMonth
          ? t.goal.monthlyTargetMinutes
          : t.goal.yearlyTargetMinutes;
      final progress = isWeek
          ? weekly
          : isMonth
          ? monthly
          : yearly;
      final behind = (target - progress).clamp(0, 999999);

      return t.withComputed(
        progressWeeklyMinutes: weekly,
        progressMonthlyMinutes: monthly,
        progressYearlyMinutes: yearly,
        completionRateWeekly: crW,
        completionRateMonthly: crM,
        completionRateYearly: crY,
        behindByMinutes: behind,
      );
    }).toList();
  }

  /// Consistency: days with >= minMinutes in range, current and best streak.
  static ConsistencyMetrics computeConsistency({
    required List<EducationLog> logsInRange,
    required DateTime rangeStart,
    required DateTime rangeEnd,
    required int minimumDailyMinutes,
  }) {
    final dayTotals = <DateTime, int>{};
    for (final l in logsInRange) {
      final d = DateTime(l.date.year, l.date.month, l.date.day);
      dayTotals[d] = (dayTotals[d] ?? 0) + l.minutesStudied;
    }
    final totalDays = rangeEnd.difference(rangeStart).inDays + 1;
    var daysWithMinimum = 0;
    var currentStreak = 0;
    var bestStreak = 0;
    var run = 0;
    final today = DateTime(rangeEnd.year, rangeEnd.month, rangeEnd.day);
    for (var i = 0; i < totalDays; i++) {
      final d = rangeStart.add(Duration(days: i));
      final mins = dayTotals[d] ?? 0;
      if (mins >= minimumDailyMinutes) {
        daysWithMinimum++;
        run++;
        if (run > bestStreak) bestStreak = run;
      } else {
        if (d.isAtSameMomentAs(today) || d.isBefore(today)) {
          currentStreak = run;
        }
        run = 0;
      }
    }
    if (run > 0 && rangeEnd.isAtSameMomentAs(today)) {
      currentStreak = run;
    }
    if (currentStreak > bestStreak) bestStreak = currentStreak;
    final consistencyPercent = totalDays > 0
        ? (daysWithMinimum / totalDays * 100)
        : 0.0;

    return ConsistencyMetrics(
      currentStreakDays: currentStreak,
      bestStreakDays: bestStreak,
      consistencyPercent: consistencyPercent,
      daysWithMinimumMinutes: daysWithMinimum,
      totalDaysInRange: totalDays,
    );
  }
}
