import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/education_task_entity.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';

/// Models for Dashboard consumption
class EducationDashboardMetrics {
  final int totalMinutes;
  final String totalHoursFormatted; // "3h 20m"
  final double goalCompletionRate; // 0.0 - 1.0 (weighted by target minutes)
  final int tasksDueInRange;
  final int tasksCompletedInRange;
  final int currentStreakDays;
  final List<EducationTracker>
      trackersWithStats; // Trackers populated with computed fields
  final List<EducationTaskEntity> deadlineRadar; // Next 3 tasks
  final String momentumLabel; // "On Track", "Behind"
  final String formattedGoalCompletion; // "85% Goal"
  final String formattedTasksRatio; // "5/10 Tasks"
  final String rangeSubtitle; // "This Week"
  final int momentumColorValue; // ARGB hex value as int

  const EducationDashboardMetrics({
    required this.totalMinutes,
    required this.totalHoursFormatted,
    required this.goalCompletionRate,
    required this.tasksDueInRange,
    required this.tasksCompletedInRange,
    required this.currentStreakDays,
    required this.trackersWithStats,
    required this.deadlineRadar,
    required this.momentumLabel,
    required this.formattedGoalCompletion,
    required this.formattedTasksRatio,
    required this.rangeSubtitle,
    required this.momentumColorValue,
  });

  factory EducationDashboardMetrics.empty() => const EducationDashboardMetrics(
        totalMinutes: 0,
        totalHoursFormatted: "0h",
        goalCompletionRate: 0,
        tasksDueInRange: 0,
        tasksCompletedInRange: 0,
        currentStreakDays: 0,
        trackersWithStats: [],
        deadlineRadar: [],
        momentumLabel: "-",
        formattedGoalCompletion: "0% Goal",
        formattedTasksRatio: "0/0 Tasks",
        rangeSubtitle: "Current Range",
        momentumColorValue: 0xFF9E9E9E, // grey
      );
}

class EducationAnalyticsService {
  final Ref ref;

  EducationAnalyticsService(this.ref);

  Future<EducationDashboardMetrics> computeMetrics() async {
    final range = ref.read(educationRangeProvider);
    final logs = await ref.read(educationLogsInRangeProvider.future);
    final trackers = ref.read(activeTrackersProvider);
    final allTasks = ref.read(educationTasksProvider).asData?.value ?? [];

    // 1. Total Minutes
    final totalMinutes =
        logs.fold<int>(0, (sum, log) => sum + log.minutesStudied);
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    final totalHoursStr = "${h}h ${m}m";

    // 2. Aggregate per tracker
    final Map<String, int> trackerMinutes = {};
    for (final log in logs) {
      trackerMinutes[log.trackerId] =
          (trackerMinutes[log.trackerId] ?? 0) + log.minutesStudied;
    }

    // 3. Populate Trackers with Range Stats
    final List<EducationTracker> enrichedTrackers = [];
    double totalWeightedCompletion = 0;
    int totalTargetMinutesSum = 0;

    for (final t in trackers) {
      final actual = trackerMinutes[t.id] ?? 0;
      int target = 0;

      // Determine target based on range type
      switch (range.type) {
        case TimeRangeType.week:
          target = t.goal.weeklyTargetMinutes;
          break;
        case TimeRangeType.month:
          target = t.goal.monthlyTargetMinutes;
          break;
        case TimeRangeType.year:
          target = t.goal.yearlyTargetMinutes;
          break;
      }

      final double completion =
          target > 0 ? (actual / target).clamp(0.0, 1.5) : 0.0;
      final int behind = target > actual ? target - actual : 0;

      // Accumulate for global
      if (target > 0) {
        totalWeightedCompletion +=
            completion * target; // Weight by size of goal
        totalTargetMinutesSum += target;
      }

      // Add enriched
      // We map range-specific stats to the generic 'progressWeekly' etc fields
      // OR we just use auxiliary fields. The EducationTracker entity has 'computed' fields.
      // Let's use loose mapping: 'weekly' fields will temporarily hold valid range data
      // or we rely on UI to read 'progressWeeklyMinutes' as 'Minutes in Selected Range'.
      // Better: reuse the fields but simpler to map "Range" -> "Weekly" slots conceptually?
      // No, that's confusing. Let's assume UI uses these specific fields only if range matches.
      // Actually, for the dashboard list, we want generic "progressInScope".
      // Let's repurpose 'progressWeeklyMinutes' as 'progressInRange' for this view model?
      // Or cleaner: extend generic "progress" field in a View Object.
      // We'll stick to mutating the Entity's un-persisted fields for now or use `param` trick.
      // The entity has `progressWeeklyMinutes`. Let's assume we fill the one matching the RangeType.

      var et = t;
      if (range.type == TimeRangeType.week) {
        et = et.withComputed(
          progressWeeklyMinutes: actual,
          completionRateWeekly: completion,
          behindByMinutes: behind,
          healthScore: (completion * 100).toInt().clamp(0, 100),
        );
      } else if (range.type == TimeRangeType.month) {
        et = et.withComputed(
          progressMonthlyMinutes: actual,
          completionRateMonthly: completion,
          behindByMinutes: behind,
          healthScore: (completion * 100).toInt().clamp(0, 100),
        );
      } else {
        et = et.withComputed(
          progressYearlyMinutes: actual,
          completionRateYearly: completion,
          healthScore: (completion * 100).toInt().clamp(0, 100),
        );
      }
      enrichedTrackers.add(et);
    }

    // Global Completion
    final globalRate = totalTargetMinutesSum > 0
        ? (totalWeightedCompletion / totalTargetMinutesSum)
        : (totalMinutes > 0 ? 1.0 : 0.0);

    // 4. Tasks Stats
    final tasksDue = allTasks.where((t) {
      if (t.dueDateTime == null) return false;
      return t.dueDateTime!.isAfter(range.start) &&
          t.dueDateTime!.isBefore(range.end);
    }).length;

    final tasksDone = allTasks.where((t) {
      if (t.completedAt == null) return false;
      return t.completedAt!.isAfter(range.start) &&
          t.completedAt!.isBefore(range.end);
    }).length;

    // 5. Radar (Next 3 pending)
    final pendingTasks = allTasks
        .where((t) =>
            t.status != EducationTaskStatus.done && t.dueDateTime != null)
        .toList()
      ..sort((a, b) => a.dueDateTime!.compareTo(b.dueDateTime!));
    final radar = pendingTasks.take(3).toList();

    // 6. Streak
    // Simple calc: Count consecutive days ending yesterday/today > threshold
    // We need daily logs for strictly every day.
    // This requires iterating backwards from today.
    // EducationLogRepository adapter isn't efficient for single-day queries in loop?
    // Let's disable deep streak calc for now or mock it to 0.
    // Calculate real streak: count consecutive days with study activity
    // Pre-group logs by date key for O(365 + N) instead of O(365 * N)
    final logsByDate = <String, int>{};
    for (final l in logs) {
      final key = '${l.date.year}-${l.date.month}-${l.date.day}';
      logsByDate[key] = (logsByDate[key] ?? 0) + l.minutesStudied;
    }

    int streak = 0;
    final today = DateTime.now();
    for (int i = 0; i < 365; i++) {
      final checkDate = today.subtract(Duration(days: i));
      final key = '${checkDate.year}-${checkDate.month}-${checkDate.day}';
      final minutes = logsByDate[key] ?? 0;
      if (minutes > 0) {
        streak++;
      } else if (i > 0) {
        // Skip today if no logs yet (day isn't over)
        break;
      }
    }

    final momentumLabel = globalRate > 0.8
        ? "On Track"
        : (globalRate > 0.5 ? "Steady" : "Behind");

    String rangeSubtitle = "This Week";
    switch (range.type) {
      case TimeRangeType.week:
        rangeSubtitle = "This Week";
        break;
      case TimeRangeType.month:
        rangeSubtitle = "This Month";
        break;
      case TimeRangeType.year:
        rangeSubtitle = "This Year";
        break;
    }

    int momentumColorValue = 0xFFA5D6A7; // Green Accent
    if (momentumLabel == "Steady") momentumColorValue = 0xFFFFE082; // Amber Accent
    if (momentumLabel == "Behind") momentumColorValue = 0xFFEF9A9A; // Red Accent

    return EducationDashboardMetrics(
      totalMinutes: totalMinutes,
      totalHoursFormatted: totalHoursStr,
      goalCompletionRate: globalRate,
      tasksDueInRange: tasksDue,
      tasksCompletedInRange: tasksDone,
      currentStreakDays: streak,
      trackersWithStats: enrichedTrackers,
      deadlineRadar: radar,
      momentumLabel: momentumLabel,
      formattedGoalCompletion: "${(globalRate * 100).toInt()}% Goal",
      formattedTasksRatio: "$tasksDone/$tasksDue Tasks",
      rangeSubtitle: rangeSubtitle,
      momentumColorValue: momentumColorValue,
    );
  }
}
