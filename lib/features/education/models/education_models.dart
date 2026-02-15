import 'package:uuid/uuid.dart';
import 'package:hive/hive.dart';

part 'education_models.g.dart';

@HiveType(typeId: 100)
enum CoursePriority {
  @HiveField(0)
  high,
  @HiveField(1)
  medium,
  @HiveField(2)
  low,
}

@HiveType(typeId: 101)
enum TaskStatus {
  @HiveField(0)
  todo,
  @HiveField(1)
  inProgress,
  @HiveField(2)
  completed,
  @HiveField(3)
  archived,
}

@HiveType(typeId: 102)
enum SkillMasteryLevel {
  @HiveField(0)
  novice,
  @HiveField(1)
  beginner,
  @HiveField(2)
  competent,
  @HiveField(3)
  proficient,
  @HiveField(4)
  expert,
}

@HiveType(typeId: 103)
class SkillNode {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final String description;
  @HiveField(3)
  final String? parentId;
  @HiveField(4)
  final SkillMasteryLevel masteryLevel;
  @HiveField(5)
  final double progressPercent; // 0.0 to 1.0
  @HiveField(6)
  final bool isUnlocked;

  SkillNode({
    required this.id,
    required this.title,
    required this.description,
    this.parentId,
    this.masteryLevel = SkillMasteryLevel.novice,
    this.progressPercent = 0.0,
    this.isUnlocked = false,
  });

  SkillNode copyWith({
    SkillMasteryLevel? masteryLevel,
    double? progressPercent,
    bool? isUnlocked,
  }) {
    return SkillNode(
      id: id,
      title: title,
      description: description,
      parentId: parentId,
      masteryLevel: masteryLevel ?? this.masteryLevel,
      progressPercent: progressPercent ?? this.progressPercent,
      isUnlocked: isUnlocked ?? this.isUnlocked,
    );
  }
}

@HiveType(typeId: 104)
class EducationTask {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final String courseId;
  @HiveField(3)
  final DateTime? dueDate;
  @HiveField(4)
  final Duration estimatedDuration;
  @HiveField(5)
  final CoursePriority priority;
  @HiveField(6)
  final TaskStatus status;
  @HiveField(7)
  final String? difficultyTag; // e.g. "Hard", "Quick win"
  @HiveField(8)
  final bool isAssignment;
  @HiveField(9)
  final DateTime createdAt;

  EducationTask({
    required this.id,
    required this.title,
    required this.courseId,
    this.dueDate,
    this.estimatedDuration = const Duration(minutes: 30),
    this.priority = CoursePriority.medium,
    this.status = TaskStatus.todo,
    this.difficultyTag,
    this.isAssignment = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  EducationTask copyWith({
    TaskStatus? status,
    DateTime? dueDate,
    CoursePriority? priority,
    String? title,
  }) {
    return EducationTask(
      id: id,
      title: title ?? this.title,
      courseId: courseId,
      dueDate: dueDate ?? this.dueDate,
      estimatedDuration: estimatedDuration,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      difficultyTag: difficultyTag,
      isAssignment: isAssignment,
      createdAt: createdAt,
    );
  }
}

@HiveType(typeId: 105)
class EducationLesson {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final Duration duration;
  @HiveField(3)
  final bool isCompleted;
  @HiveField(4)
  final String? contentSummary; // For AI summary

  EducationLesson({
    required this.id,
    required this.title,
    required this.duration,
    this.isCompleted = false,
    this.contentSummary,
  });
}

@HiveType(typeId: 106)
class EducationModule {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final List<EducationLesson> lessons;
  @HiveField(3)
  final double progress; // 0.0 to 1.0

  EducationModule({
    required this.id,
    required this.title,
    required this.lessons,
    this.progress = 0.0,
  });
}

@HiveType(typeId: 107)
class EducationCourse {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final String description;
  @HiveField(3)
  final double weeklyHoursTarget;
  @HiveField(4)
  final double completedHoursThisWeek;
  @HiveField(5)
  final DateTime? estimatedCompletionDate;
  @HiveField(6)
  final List<EducationModule> modules;
  @HiveField(7)
  final List<SkillNode> skillTree;
  @HiveField(8)
  final CoursePriority priority;
  @HiveField(9)
  final String? iconEmoji; // e.g. 📚, 💻
  @HiveField(10)
  final bool isArchived;
  @HiveField(11)
  final double manualProgress; // 0.0 to 1.0, overrides module calculation if needed

  EducationCourse({
    required this.id,
    required this.title,
    required this.description,
    this.weeklyHoursTarget = 5.0,
    this.completedHoursThisWeek = 0.0,
    this.estimatedCompletionDate,
    this.modules = const [],
    this.skillTree = const [],
    this.priority = CoursePriority.medium,
    this.iconEmoji,
    this.isArchived = false,
    this.manualProgress = 0.0,
  });

  double get totalProgress {
    if (modules.isEmpty) return manualProgress;
    final totalModules = modules.length;
    final completedModules = modules.map((m) => m.progress).fold(0.0, (a, b) => a + b);
    return (completedModules / totalModules).clamp(0.0, 1.0);
  }

  EducationCourse copyWith({
    double? completedHoursThisWeek,
    bool? isArchived,
  }) {
    return EducationCourse(
      id: id,
      title: title,
      description: description,
      weeklyHoursTarget: weeklyHoursTarget,
      completedHoursThisWeek: completedHoursThisWeek ?? this.completedHoursThisWeek,
      estimatedCompletionDate: estimatedCompletionDate,
      modules: modules,
      skillTree: skillTree,
      priority: priority,
      iconEmoji: iconEmoji,
      isArchived: isArchived ?? this.isArchived,
      manualProgress: manualProgress,
    );
  }
}

@HiveType(typeId: 108)
class FocusSession {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String? courseId;
  @HiveField(2)
  final String? taskId;
  @HiveField(3)
  final DateTime startTime;
  @HiveField(4)
  final DateTime endTime;
  @HiveField(5)
  final int focusScore; // 1-10
  @HiveField(6)
  final String? notes;

  FocusSession({
    required this.id,
    this.courseId,
    this.taskId,
    required this.startTime,
    required this.endTime,
    this.focusScore = 5,
    this.notes,
  });

  Duration get duration => endTime.difference(startTime);
}

@HiveType(typeId: 109)
class EducationDailySnapshot {
  @HiveField(0)
  final DateTime date;
  @HiveField(1)
  final double totalStudyTimeHours;
  @HiveField(2)
  final int tasksCompleted;
  @HiveField(3)
  final int tasksTotal;
  @HiveField(4)
  final List<String> completedTaskIds;
  @HiveField(5)
  final double moodScore; // Optional, for "how did you feel about studying today"

  EducationDailySnapshot({
    required this.date,
    this.totalStudyTimeHours = 0.0,
    this.tasksCompleted = 0,
    this.tasksTotal = 0,
    this.completedTaskIds = const [],
    this.moodScore = 0.0,
  });

  EducationDailySnapshot copyWith({
    double? totalStudyTimeHours,
    int? tasksCompleted,
    int? tasksTotal,
    List<String>? completedTaskIds,
    double? moodScore,
  }) {
    return EducationDailySnapshot(
      date: date,
      totalStudyTimeHours: totalStudyTimeHours ?? this.totalStudyTimeHours,
      tasksCompleted: tasksCompleted ?? this.tasksCompleted,
      tasksTotal: tasksTotal ?? this.tasksTotal,
      completedTaskIds: completedTaskIds ?? this.completedTaskIds,
      moodScore: moodScore ?? this.moodScore,
    );
  }
}

@HiveType(typeId: 110)
class PlannedScheduleItem {
    @HiveField(0)
    final String id;
    @HiveField(1)
    final String courseId;
    @HiveField(2)
    final int dayOfWeek; // 1 = Monday, 7 = Sunday
    @HiveField(3)
    final DateTime startTime; // Time part matters
    @HiveField(4)
    final DateTime endTime; // Time part matters
    @HiveField(5)
    final bool isRecurring;

    PlannedScheduleItem({
        required this.id,
        required this.courseId,
        required this.dayOfWeek,
        required this.startTime,
        required this.endTime,
        this.isRecurring = true,
    });
}
