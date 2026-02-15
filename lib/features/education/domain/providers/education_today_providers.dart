import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/education_task_model.dart';
import '../../data/models/daily_task_progress.dart';
import '../../data/repositories/education_task_repository.dart';
import '../../data/repositories/daily_task_progress_repository.dart';

// ─── Repository singletons ───────────────────────────────────────

final educationTaskRepoProvider = Provider<EducationTaskRepository>((ref) {
  return EducationTaskRepository();
});

final dailyTaskProgressRepoProvider =
    Provider<DailyTaskProgressRepository>((ref) {
  return DailyTaskProgressRepository();
});

// ─── Selected date ───────────────────────────────────────────────

final educationTodayDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

// ─── Education Tasks Notifier ────────────────────────────────────

class EducationTasksNotifier
    extends StateNotifier<List<EducationTaskItem>> {
  final EducationTaskRepository _taskRepo;
  final DateTime _date;

  EducationTasksNotifier(this._taskRepo, this._date)
      : super(_taskRepo.listTasksDueOn(_date)) {
    // Always run async init to ensure box is open and seeded
    _initAndRefresh();
  }

  Future<void> _initAndRefresh() async {
    try {
      await _taskRepo.ensureBoxOpen();
      await _taskRepo.seedIfEmpty();
      final tasks = _taskRepo.listTasksDueOn(_date);
      state = tasks;
      debugPrint(
          'EducationTasksNotifier: Loaded ${tasks.length} tasks for $_date');
    } catch (e) {
      debugPrint('EducationTasksNotifier: Failed to init: $e');
    }
  }

  void refresh() {
    state = _taskRepo.listTasksDueOn(_date);
  }

  Future<EducationTaskItem> addTask(EducationTaskItem task) async {
    final saved = await _taskRepo.addTask(task);
    state = _taskRepo.listTasksDueOn(_date);
    return saved;
  }

  Future<void> updateTask(EducationTaskItem task) async {
    await _taskRepo.updateTask(task);
    state = _taskRepo.listTasksDueOn(_date);
  }

  Future<void> deleteTask(String id) async {
    await _taskRepo.deleteTask(id);
    state = _taskRepo.listTasksDueOn(_date);
  }
}

/// Family provider — one notifier per date.
final educationTasksProvider = StateNotifierProvider.family<
    EducationTasksNotifier, List<EducationTaskItem>, DateTime>(
  (ref, date) {
    final repo = ref.watch(educationTaskRepoProvider);
    return EducationTasksNotifier(repo, date);
  },
);

// ─── Daily Progress Notifier ─────────────────────────────────────

class DailyProgressNotifier
    extends StateNotifier<List<DailyTaskProgress>> {
  final DailyTaskProgressRepository _progressRepo;
  final DateTime _date;

  DailyProgressNotifier(this._progressRepo, this._date)
      : super(_progressRepo.listByDate(_date)) {
    // Always run async init to ensure boxes are open
    _initAndRefresh();
  }

  Future<void> _initAndRefresh() async {
    try {
      await _progressRepo.ensureBoxOpen();
      final entries = _progressRepo.listByDate(_date);
      state = entries;
      debugPrint(
          'DailyProgressNotifier: Loaded ${entries.length} progress entries');
    } catch (e) {
      debugPrint('DailyProgressNotifier: Failed to init: $e');
    }
  }

  void refresh() {
    state = _progressRepo.listByDate(_date);
  }

  Future<DailyTaskProgress> addProgress(DailyTaskProgress entry) async {
    final saved = await _progressRepo.addProgress(entry);
    state = _progressRepo.listByDate(_date);
    return saved;
  }

  Future<void> deleteProgress(String id) async {
    await _progressRepo.deleteProgress(id);
    state = _progressRepo.listByDate(_date);
  }
}

/// Family provider — one notifier per date.
final educationDailyProgressProvider = StateNotifierProvider.family<
    DailyProgressNotifier, List<DailyTaskProgress>, DateTime>(
  (ref, date) {
    final repo = ref.watch(dailyTaskProgressRepoProvider);
    return DailyProgressNotifier(repo, date);
  },
);

// ─── Education Summary ───────────────────────────────────────────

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

/// A task paired with its aggregated daily progress.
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

/// Computed summary — auto-invalidates when tasks or progress change.
final educationSummaryProvider =
    Provider.family<EducationSummary, DateTime>((ref, date) {
  final tasks = ref.watch(educationTasksProvider(date));
  final progressEntries = ref.watch(educationDailyProgressProvider(date));
  final progressRepo = ref.read(dailyTaskProgressRepoProvider);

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
        anyCompleted: existing.anyCompleted ||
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
  final avgProgress =
      totalTasks > 0 ? sumProgress / totalTasks : 0.0;
  final allDone = totalTasks > 0 && completedCount == totalTasks;

  // Check notification flag
  if (allDone && !progressRepo.wasNotifiedToday(date)) {
    // Fire-and-forget; the UI will show the badge
    progressRepo.markNotified(date);
  }

  return EducationSummary(
    totalTasks: totalTasks,
    completedTasks: completedCount,
    totalMinutes: totalMinutes,
    totalProgressPercent: avgProgress,
    activeTasks: activeTasks,
    completedTasksList: completedTasksList,
    allCompleted: allDone,
  );
});

/// Internal helper for aggregation.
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
