import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// A single progress log entry for an education task on a specific day.
/// Multiple entries per task per day are supported.
///
/// Aggregation rules:
///   progressPercent for the day = max of all entries
///   minutesWorked for the day = sum of all entries
///   completed = any entry with completed == true OR progressPercent >= 100
class DailyTaskProgress {
  final String id;
  final String taskId;
  final DateTime date; // bucketed by day
  final double progressPercent; // 0-100
  final int minutesWorked;
  final bool completed;
  final String source; // "manual" | "ai_estimated"
  final DateTime updatedAt;

  DailyTaskProgress({
    String? id,
    required this.taskId,
    required this.date,
    this.progressPercent = 0,
    this.minutesWorked = 0,
    this.completed = false,
    this.source = 'manual',
    DateTime? updatedAt,
  })  : id = id ?? _uuid.v4(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'taskId': taskId,
        'date': DateTime(date.year, date.month, date.day).toIso8601String(),
        'progressPercent': progressPercent,
        'minutesWorked': minutesWorked,
        'completed': completed,
        'source': source,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory DailyTaskProgress.fromJson(Map<String, dynamic> json) {
    return DailyTaskProgress(
      id: json['id'] as String,
      taskId: json['taskId'] as String? ?? '',
      date: DateTime.parse(json['date'] as String),
      progressPercent:
          (json['progressPercent'] as num?)?.toDouble() ?? 0,
      minutesWorked: json['minutesWorked'] as int? ?? 0,
      completed: json['completed'] as bool? ?? false,
      source: json['source'] as String? ?? 'manual',
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  DailyTaskProgress copyWith({
    double? progressPercent,
    int? minutesWorked,
    bool? completed,
    String? source,
  }) {
    return DailyTaskProgress(
      id: id,
      taskId: taskId,
      date: date,
      progressPercent: progressPercent ?? this.progressPercent,
      minutesWorked: minutesWorked ?? this.minutesWorked,
      completed: completed ?? this.completed,
      source: source ?? this.source,
      updatedAt: DateTime.now(),
    );
  }
}

/// Notification-once-per-day flag.
class DailyEducationCompletion {
  final DateTime date;
  final bool notified;

  DailyEducationCompletion({required this.date, this.notified = false});

  Map<String, dynamic> toJson() => {
        'date': DateTime(date.year, date.month, date.day).toIso8601String(),
        'notified': notified,
      };

  factory DailyEducationCompletion.fromJson(Map<String, dynamic> json) {
    return DailyEducationCompletion(
      date: DateTime.parse(json['date'] as String),
      notified: json['notified'] as bool? ?? false,
    );
  }
}
