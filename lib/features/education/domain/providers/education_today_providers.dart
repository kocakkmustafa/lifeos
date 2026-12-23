import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/models/education/education_task_item.dart';
import 'package:lifeos/domain/models/education/daily_task_progress.dart';
import 'package:lifeos/features/education/data/repositories/education_task_repository.dart';
import 'package:lifeos/features/education/data/repositories/daily_task_progress_repository.dart';
import 'package:lifeos/domain/compute/education/education_compute_service.dart';

// ─── Repository singletons ───────────────────────────────────────

final educationTaskRepoProvider = Provider<EducationTaskRepository>((ref) {
  ref.watch(ownedRecordsProvider);
  return EducationTaskRepository(const SystemClock());
});

final dailyTaskProgressRepoProvider =
    Provider<DailyTaskProgressRepository>((ref) {
  ref.watch(ownedRecordsProvider);
  return DailyTaskProgressRepository();
});

// ─── Selected date ───────────────────────────────────────────────

final educationTodayDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

// ─── Education Tasks Notifier ────────────────────────────────────

class EducationTasksNotifier extends StateNotifier<List<EducationTaskItem>> {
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
      // No mock seeding: tasks start empty and are user-created. (Seeded demo
      // tasks like "Review Pull Requests" read as placeholder/incomplete content
      // to store reviewers and violate the no-mock-data product rule.)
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

class DailyProgressNotifier extends StateNotifier<List<DailyTaskProgress>> {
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

// EducationSummary and TaskWithProgress moved to EducationComputeService

/// Computed summary — auto-invalidates when tasks or progress change.
final educationSummaryProvider =
    Provider.family<EducationSummary, DateTime>((ref, date) {
  final tasks = ref.watch(educationTasksProvider(date));
  final progressEntries = ref.watch(educationDailyProgressProvider(date));
  final progressRepo = ref.read(dailyTaskProgressRepoProvider);

  final summary = EducationComputeService.computeEducationSummary(
    tasks: tasks,
    progressEntries: progressEntries,
  );

  // Side effect: Notify if all done
  if (summary.allCompleted && !progressRepo.wasNotifiedToday(date)) {
    progressRepo.markNotified(date);
  }

  return summary;
});

// _AggProgress moved to EducationComputeService
