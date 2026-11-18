/// 12-Week Quarterly Planner models inspired by Notion Life OS and Garmin goals.
library;

class QuarterlyPlan {
  final String id;
  final String title; // e.g., "2026 Q2"
  final DateTime startDate;
  final DateTime endDate;
  final String? vision; // free text vision statement
  final List<QuarterlyGoal> goals;

  QuarterlyPlan({
    required this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    this.vision,
    this.goals = const [],
  });

  /// Computed: which week (1-12) we are currently in.
  int get currentWeek {
    final now = DateTime.now();
    if (now.isBefore(startDate)) return 0;
    if (now.isAfter(endDate)) return 12;
    final daysSinceStart = now.difference(startDate).inDays;
    return (daysSinceStart ~/ 7) + 1;
  }

  /// Overall progress across all goals (0.0 - 1.0).
  double get overallProgress {
    if (goals.isEmpty) return 0.0;
    final total = goals.fold<double>(0, (sum, g) => sum + g.progressFraction);
    return total / goals.length;
  }

  bool get isActive {
    final now = DateTime.now();
    return !now.isBefore(startDate) && !now.isAfter(endDate);
  }

  QuarterlyPlan copyWith({
    String? id,
    String? title,
    DateTime? startDate,
    DateTime? endDate,
    String? vision,
    List<QuarterlyGoal>? goals,
  }) {
    return QuarterlyPlan(
      id: id ?? this.id,
      title: title ?? this.title,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      vision: vision ?? this.vision,
      goals: goals ?? this.goals,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'vision': vision,
    'goals': goals.map((g) => g.toJson()).toList(),
  };

  factory QuarterlyPlan.fromJson(Map<String, dynamic> json) {
    return QuarterlyPlan(
      id: json['id'] as String,
      title: json['title'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      vision: json['vision'] as String?,
      goals:
          (json['goals'] as List<dynamic>?)
              ?.map(
                (e) =>
                    QuarterlyGoal.fromJson(Map<String, dynamic>.from(e as Map)),
              )
              .toList() ??
          [],
    );
  }
}

class QuarterlyGoal {
  final String id;
  final String title;
  final String? description;
  final String module; // 'health', 'education', 'finance', 'life'
  final double targetValue;
  final String unit;
  final double currentValue;
  final int priority; // 1-4 (max 4 goals like Garmin)
  final List<WeeklyMilestone> weeklyMilestones;

  QuarterlyGoal({
    required this.id,
    required this.title,
    this.description,
    required this.module,
    required this.targetValue,
    this.unit = '',
    this.currentValue = 0,
    this.priority = 4,
    this.weeklyMilestones = const [],
  });

  double get progressFraction {
    if (targetValue <= 0) return 0;
    return (currentValue / targetValue).clamp(0.0, 1.0);
  }

  QuarterlyGoal copyWith({
    String? id,
    String? title,
    String? description,
    String? module,
    double? targetValue,
    String? unit,
    double? currentValue,
    int? priority,
    List<WeeklyMilestone>? weeklyMilestones,
  }) {
    return QuarterlyGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      module: module ?? this.module,
      targetValue: targetValue ?? this.targetValue,
      unit: unit ?? this.unit,
      currentValue: currentValue ?? this.currentValue,
      priority: priority ?? this.priority,
      weeklyMilestones: weeklyMilestones ?? this.weeklyMilestones,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'module': module,
    'targetValue': targetValue,
    'unit': unit,
    'currentValue': currentValue,
    'priority': priority,
    'weeklyMilestones': weeklyMilestones.map((m) => m.toJson()).toList(),
  };

  factory QuarterlyGoal.fromJson(Map<String, dynamic> json) {
    return QuarterlyGoal(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      module: json['module'] as String,
      targetValue: (json['targetValue'] as num).toDouble(),
      unit: json['unit'] as String? ?? '',
      currentValue: (json['currentValue'] as num?)?.toDouble() ?? 0,
      priority: json['priority'] as int? ?? 4,
      weeklyMilestones:
          (json['weeklyMilestones'] as List<dynamic>?)
              ?.map(
                (e) => WeeklyMilestone.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList() ??
          [],
    );
  }
}

class WeeklyMilestone {
  final int weekNumber; // 1-12
  final String task;
  final bool isCompleted;

  WeeklyMilestone({
    required this.weekNumber,
    required this.task,
    this.isCompleted = false,
  });

  WeeklyMilestone copyWith({int? weekNumber, String? task, bool? isCompleted}) {
    return WeeklyMilestone(
      weekNumber: weekNumber ?? this.weekNumber,
      task: task ?? this.task,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
    'weekNumber': weekNumber,
    'task': task,
    'isCompleted': isCompleted,
  };

  factory WeeklyMilestone.fromJson(Map<String, dynamic> json) {
    return WeeklyMilestone(
      weekNumber: json['weekNumber'] as int,
      task: json['task'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}
