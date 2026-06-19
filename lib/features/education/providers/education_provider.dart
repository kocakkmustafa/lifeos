import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/features/education/models/education_models.dart';

// ── STATE ─────────────────────────────────────────────────────────────────────

class EducationState {
  final EducationDailySnapshot dailySnapshot;
  final List<EducationCourse> courses;
  final List<EducationTask> tasks;
  final List<PlannedScheduleItem> schedule;
  final List<FocusSession> recentSessions;
  final bool isLoading;

  EducationState({
    required this.dailySnapshot,
    this.courses = const [],
    this.tasks = const [],
    this.schedule = const [],
    this.recentSessions = const [],
    this.isLoading = false,
  });

  EducationState copyWith({
    EducationDailySnapshot? dailySnapshot,
    List<EducationCourse>? courses,
    List<EducationTask>? tasks,
    List<PlannedScheduleItem>? schedule,
    List<FocusSession>? recentSessions,
    bool? isLoading,
  }) {
    return EducationState(
      dailySnapshot: dailySnapshot ?? this.dailySnapshot,
      courses: courses ?? this.courses,
      tasks: tasks ?? this.tasks,
      schedule: schedule ?? this.schedule,
      recentSessions: recentSessions ?? this.recentSessions,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  // Derived Getters
  List<EducationTask> get todaysTasks {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    return tasks.where((t) {
      if (t.status == TaskStatus.completed || t.status == TaskStatus.archived) {
        return false;
      }
      if (t.dueDate == null) return false;
      return t.dueDate!.isBefore(tomorrow);
    }).toList();
  }

  List<EducationTask> get upcomingTasks {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    return tasks.where((t) {
      if (t.status == TaskStatus.completed || t.status == TaskStatus.archived) {
        return false;
      }
      if (t.dueDate == null) return true; // No date means backlog/upcoming
      return t.dueDate!.isAfter(tomorrow);
    }).toList();
  }
}

// ── PROVIDER ──────────────────────────────────────────────────────────────────

final educationProvider =
    StateNotifierProvider<EducationNotifier, EducationState>((ref) {
  return EducationNotifier();
});

class EducationNotifier extends StateNotifier<EducationState> {
  static const _uuid = Uuid();

  EducationNotifier()
      : super(EducationState(
          dailySnapshot: EducationDailySnapshot(date: DateTime.now()),
          isLoading: true,
        )) {
    loadData();
  }

  Future<void> loadData() async {
    // TOD0: Replace with Hive load
    await Future.delayed(const Duration(milliseconds: 500));

    // MOCK INIT
    final courses = _generateMockCourses();
    final tasks = _generateMockTasks(courses);

    state = state.copyWith(
      courses: courses,
      tasks: tasks,
      isLoading: false,
    );

    _checkDailyReset();
  }

  Future<void> refresh() async => loadData();

  void _checkDailyReset() {
    final lastSnapshotDate = state.dailySnapshot.date;
    final now = DateTime.now();

    // If last snapshot was not today (different day, month, or year)
    if (lastSnapshotDate.year != now.year ||
        lastSnapshotDate.month != now.month ||
        lastSnapshotDate.day != now.day) {
      startNewDay();
    }
  }

  // ── ACTIONS ────────────────────────────────────────────────────────────────

  void addTask(EducationTask task) {
    state = state.copyWith(tasks: [...state.tasks, task]);
  }

  void completeTask(String taskId) {
    final taskIndex = state.tasks.indexWhere((t) => t.id == taskId);
    if (taskIndex == -1) return;

    final task = state.tasks[taskIndex];
    if (task.status == TaskStatus.completed) return;

    final updatedTask = task.copyWith(status: TaskStatus.completed);
    final updatedTasks = [...state.tasks];
    updatedTasks[taskIndex] = updatedTask;

    // Update Daily Snapshot
    final snap = state.dailySnapshot;
    final updatedSnap = snap.copyWith(
      tasksCompleted: snap.tasksCompleted + 1,
      completedTaskIds: [...snap.completedTaskIds, taskId],
    );

    // Update Course Progress (Simple Mock Logic)
    List<EducationCourse> updatedCourses = state.courses;
    if (task.courseId.isNotEmpty) {
      updatedCourses = state.courses.map((c) {
        if (c.id == task.courseId) {
          // Increment completed hours mock
          return c.copyWith(
              completedHoursThisWeek: c.completedHoursThisWeek +
                  (task.estimatedDuration.inMinutes / 60));
        }
        return c;
      }).toList();
    }

    state = state.copyWith(
      tasks: updatedTasks,
      dailySnapshot: updatedSnap,
      courses: updatedCourses,
    );
  }

  void logFocusSession(
      {String? courseId,
      String? taskId,
      required int minutes,
      int focusScore = 5,
      String? notes}) {
    final end = DateTime.now();
    final start = end.subtract(Duration(minutes: minutes));

    final session = FocusSession(
      id: _uuid.v4(),
      courseId: courseId,
      taskId: taskId,
      startTime: start,
      endTime: end,
      focusScore: focusScore,
      notes: notes,
    );

    // Update snapshot
    final newTotalHours =
        state.dailySnapshot.totalStudyTimeHours + (minutes / 60.0);

    // Update course stats
    List<EducationCourse> updatedCourses = state.courses;
    if (courseId != null) {
      updatedCourses = state.courses.map((c) {
        if (c.id == courseId) {
          return c.copyWith(
              completedHoursThisWeek:
                  c.completedHoursThisWeek + (minutes / 60.0));
        }
        return c;
      }).toList();
    }

    state = state.copyWith(
      recentSessions: [...state.recentSessions, session],
      dailySnapshot:
          state.dailySnapshot.copyWith(totalStudyTimeHours: newTotalHours),
      courses: updatedCourses,
    );
  }

  void updateWeeklyPlan(Map<String, double> allocations) {
    final updatedCourses = state.courses.map((c) {
      final newTarget = allocations[c.id];
      if (newTarget != null && newTarget != c.weeklyHoursTarget) {
        return EducationCourse(
          id: c.id,
          title: c.title,
          description: c.description,
          weeklyHoursTarget: newTarget,
          completedHoursThisWeek: c.completedHoursThisWeek,
          estimatedCompletionDate: c.estimatedCompletionDate,
          modules: c.modules,
          skillTree: c.skillTree,
          priority: c.priority,
          iconEmoji: c.iconEmoji,
          isArchived: c.isArchived,
          manualProgress: c.manualProgress,
        );
      }
      return c;
    }).toList();
    state = state.copyWith(courses: updatedCourses);
  }

  void startNewDay() {
    // Archive yesterday's snapshot logic would go here (saving state.dailySnapshot to history)

    // Reset for new day
    state = state.copyWith(
      dailySnapshot: EducationDailySnapshot(date: DateTime.now()),
    );

    // Move unfinished tasks from "today" to backlog?
    // For now we just keep them as is (they will naturally fall out of "today" view if due date passed, or stay if overdue)
    // If we want to explicitly tag them or move them, we can do it here.
  }

  // ── MOCK DATA GENERATOR ────────────────────────────────────────────────────

  List<EducationCourse> _generateMockCourses() {
    return [
      EducationCourse(
        id: _uuid.v4(),
        title: 'Advanced Flutter Architecture',
        description: 'Mastering clean architecture, Riverpod, and testing.',
        weeklyHoursTarget: 8.0,
        completedHoursThisWeek: 3.5,
        priority: CoursePriority.high,
        iconEmoji: '🐦',
        modules: [
          EducationModule(
              id: _uuid.v4(),
              title: 'Dependency Injection',
              lessons: [],
              progress: 1.0),
          EducationModule(
              id: _uuid.v4(),
              title: 'State Management',
              lessons: [],
              progress: 0.5),
        ],
      ),
      EducationCourse(
        id: _uuid.v4(),
        title: 'System Design Interview',
        description: 'Scalability, distributed systems, and data modeling.',
        weeklyHoursTarget: 5.0,
        completedHoursThisWeek: 1.0,
        priority: CoursePriority.high,
        iconEmoji: '🏗️',
      ),
      EducationCourse(
        id: _uuid.v4(),
        title: 'Spanish Language',
        description: 'Conversational Spanish.',
        weeklyHoursTarget: 3.0,
        completedHoursThisWeek: 2.5,
        priority: CoursePriority.medium,
        iconEmoji: '🇪🇸',
      ),
    ];
  }

  List<EducationTask> _generateMockTasks(List<EducationCourse> courses) {
    if (courses.isEmpty) return [];
    return [
      EducationTask(
        id: _uuid.v4(),
        title: 'Implement Riverpod Provider',
        courseId: courses[0].id,
        dueDate: DateTime.now().add(const Duration(hours: 4)),
        priority: CoursePriority.high,
        difficultyTag: 'Hard',
      ),
      EducationTask(
        id: _uuid.v4(),
        title: 'Read Chapter 4: Sharding',
        courseId: courses[1].id,
        dueDate: DateTime.now().add(const Duration(days: 1)),
        priority: CoursePriority.medium,
        difficultyTag: 'Medium',
      ),
    ];
  }
}

// ── VIEW MODELS ──────────────────────────────────────────────────────────────

class EducationAnalyticsVM {
  final List<double> weeklyStudyHours;
  final double maxHours;

  const EducationAnalyticsVM({
    required this.weeklyStudyHours,
    required this.maxHours,
  });
}

final educationAnalyticsVMProvider = Provider<EducationAnalyticsVM>((ref) {
  final state = ref.watch(educationProvider);
  final todayHours = state.dailySnapshot.totalStudyTimeHours;

  // Build weekly study hours from recent focus sessions
  final now = DateTime.now();
  final weeklyStudyHours = List.generate(7, (i) {
    final day = now.subtract(Duration(days: 6 - i));
    if (i == 6) return todayHours; // Today's live value
    // Sum sessions for each past day
    final dayStart = DateTime(day.year, day.month, day.day);
    final dayEnd = dayStart.add(const Duration(days: 1));
    final dayMinutes = state.recentSessions
        .where((s) => !s.startTime.isBefore(dayStart) && s.startTime.isBefore(dayEnd))
        .fold<double>(0, (sum, s) => sum + s.duration.inMinutes / 60.0);
    return dayMinutes;
  });

  final maxHours = weeklyStudyHours.isEmpty
      ? 2.0
      : (weeklyStudyHours.reduce((curr, next) => curr > next ? curr : next) + 2)
          .toDouble();

  return EducationAnalyticsVM(
    weeklyStudyHours: weeklyStudyHours,
    maxHours: maxHours,
  );
});
