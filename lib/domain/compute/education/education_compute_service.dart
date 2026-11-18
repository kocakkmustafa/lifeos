import 'package:lifeos/domain/models/education/education_task_item.dart';
import 'package:lifeos/domain/models/education/daily_task_progress.dart';

class EducationSummary {
  final int totalTasks;
  final int completedTasks;
  final int totalMinutes;
  final double totalProgressPercent;
  final List<TaskWithProgress> activeTasks;
  final List<TaskWithProgress> completedTasksList;
  final bool allCompleted;

  const EducationSummary({
    this.totalTasks = 0,
    this.completedTasks = 0,
    this.totalMinutes = 0,
    this.totalProgressPercent = 0,
    this.activeTasks = const [],
    this.completedTasksList = const [],
    this.allCompleted = false,
  });

  double get focusedHours => totalMinutes / 60.0;
  double get overallProgress =>
      totalTasks > 0 ? (completedTasks / totalTasks).clamp(0.0, 1.0) : 0.0;
}

class TaskWithProgress {
  final EducationTaskItem task;
  final double progressPercent;
  final int minutesWorked;
  final bool completed;

  const TaskWithProgress({
    required this.task,
    this.progressPercent = 0,
    this.minutesWorked = 0,
    this.completed = false,
  });
}

class EducationComputeService {
  /// Distributes `targetWeeklyHours` evenly into daily minutes over the given `availableDays`.
  /// For instance: 10 target hours = 600 minutes.
  /// Across 5 available days = 120 minutes/day.
  int calculateDailyBaseMinutes({
    required double targetWeeklyHours,
    required List<String> availableDays,
  }) {
    if (availableDays.isEmpty || targetWeeklyHours <= 0) return 0;

    final totalWeeklyMinutes = (targetWeeklyHours * 60).round();
    final dailyMinutes = (totalWeeklyMinutes / availableDays.length).round();

    return dailyMinutes;
  }

  /// Takes a list of selected courses and available days, and calculates
  /// how many minutes to assign per course per day to reach the overall weekly target.
  /// If a course has a `targetWeeklyMinutes` specified, it isolates those minutes first.
  Map<String, Map<String, int>> distributeStudyMinutes({
    required double targetWeeklyHours,
    required List<String> availableDays,
    required List<Map<String, dynamic>>
    courses, // expected: id, targetWeeklyMinutes (optional)
  }) {
    if (availableDays.isEmpty || courses.isEmpty) return {};

    final result = <String, Map<String, int>>{};

    int totalWeeklyTarget = (targetWeeklyHours * 60).round();

    // First pass: fulfill strict targets if any exist.
    for (var course in courses) {
      final courseId = course['id'] as String;
      final strictTarget = course['targetWeeklyMinutes'] as int?;

      if (strictTarget != null && strictTarget > 0) {
        final dailyStrict = (strictTarget / availableDays.length).round();
        result[courseId] = {for (var day in availableDays) day: dailyStrict};
        totalWeeklyTarget -= strictTarget;
      }
    }

    if (totalWeeklyTarget <= 0) {
      return result; // We ran out of time allocating strict targets.
    }

    // Remaining courses (without a custom strict target) get the leftovers split evenly.
    final remainingCourses = courses
        .where((c) => (c['targetWeeklyMinutes'] as int?) == null)
        .toList();
    if (remainingCourses.isEmpty) return result;

    final leftoverPerCourse = (totalWeeklyTarget / remainingCourses.length)
        .round();
    final leftoverPerDay = (leftoverPerCourse / availableDays.length).round();

    for (var course in remainingCourses) {
      final courseId = course['id'] as String;
      result[courseId] ??= {};
      for (var day in availableDays) {
        result[courseId]![day] = leftoverPerDay;
      }
    }

    return result;
  }

  static EducationSummary computeEducationSummary({
    required List<EducationTaskItem> tasks,
    required List<DailyTaskProgress> progressEntries,
  }) {
    // Build per-task progress map
    final taskProgressMap = <String, _AggProgress>{};
    for (final entry in progressEntries) {
      final existing = taskProgressMap[entry.taskId];
      if (existing == null) {
        taskProgressMap[entry.taskId] = _AggProgress(
          maxProgress: entry.progressPercent,
          totalMinutes: entry.minutesWorked,
          anyCompleted: entry.completed || entry.progressPercent >= 100,
        );
      } else {
        taskProgressMap[entry.taskId] = _AggProgress(
          maxProgress: entry.progressPercent > existing.maxProgress
              ? entry.progressPercent
              : existing.maxProgress,
          totalMinutes: existing.totalMinutes + entry.minutesWorked,
          anyCompleted:
              existing.anyCompleted ||
              entry.completed ||
              entry.progressPercent >= 100,
        );
      }
    }

    final activeTasks = <TaskWithProgress>[];
    final completedTasksList = <TaskWithProgress>[];
    int totalMinutes = 0;
    double sumProgress = 0;
    int completedCount = 0;

    for (final task in tasks) {
      final agg = taskProgressMap[task.id];
      final progress = agg?.maxProgress ?? 0;
      final minutes = agg?.totalMinutes ?? 0;
      final isCompleted = agg?.anyCompleted ?? false;

      totalMinutes += minutes;
      sumProgress += progress;

      final twp = TaskWithProgress(
        task: task,
        progressPercent: progress,
        minutesWorked: minutes,
        completed: isCompleted,
      );

      if (isCompleted) {
        completedCount++;
        completedTasksList.add(twp);
      } else {
        activeTasks.add(twp);
      }
    }

    final totalTasks = tasks.length;
    final avgProgress = totalTasks > 0 ? sumProgress / totalTasks : 0.0;
    final allDone = totalTasks > 0 && completedCount == totalTasks;

    return EducationSummary(
      totalTasks: totalTasks,
      completedTasks: completedCount,
      totalMinutes: totalMinutes,
      totalProgressPercent: avgProgress,
      activeTasks: activeTasks,
      completedTasksList: completedTasksList,
      allCompleted: allDone,
    );
  }
}

class _AggProgress {
  final double maxProgress;
  final int totalMinutes;
  final bool anyCompleted;

  const _AggProgress({
    required this.maxProgress,
    required this.totalMinutes,
    required this.anyCompleted,
  });
}
