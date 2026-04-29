import 'package:lifeos/features/education/domain/entities/education_tracker.dart';

/// Task/assignment status.
enum EducationTaskStatus {
  todo,
  done,
  deferred,
  rescheduled,
}

/// Risk level for deadline display (computed from due date and status).
enum TaskRiskLevel {
  green,
  yellow,
  red,
}

/// Assignment or task linked optionally to a tracker.
class EducationTaskEntity {
  final String id;
  final String title;
  final String? description;
  final String? trackerId;
  final DateTime? dueDateTime;
  final EducationPriority priority;
  final int? estimatedMinutes;
  final EducationTaskStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;

  const EducationTaskEntity({
    required this.id,
    required this.title,
    this.description,
    this.trackerId,
    this.dueDateTime,
    this.priority = EducationPriority.medium,
    this.estimatedMinutes,
    this.status = EducationTaskStatus.todo,
    required this.createdAt,
    this.completedAt,
  });

  /// Red: overdue or due within 24h. Yellow: due within 3 days. Green: else.
  static TaskRiskLevel riskLevel(DateTime? due, EducationTaskStatus status) {
    if (status == EducationTaskStatus.done || due == null) {
      return TaskRiskLevel.green;
    }
    final now = DateTime.now();
    if (due.isBefore(now) || due.difference(now).inHours <= 24) {
      return TaskRiskLevel.red;
    }
    if (due.difference(now).inDays <= 3) {
      return TaskRiskLevel.yellow;
    }
    return TaskRiskLevel.green;
  }

  TaskRiskLevel get riskLevelComputed =>
      EducationTaskEntity.riskLevel(dueDateTime, status);

  EducationTaskEntity copyWith({
    String? title,
    String? description,
    String? trackerId,
    DateTime? dueDateTime,
    EducationPriority? priority,
    int? estimatedMinutes,
    EducationTaskStatus? status,
    DateTime? completedAt,
  }) {
    return EducationTaskEntity(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      trackerId: trackerId ?? this.trackerId,
      dueDateTime: dueDateTime ?? this.dueDateTime,
      priority: priority ?? this.priority,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      status: status ?? this.status,
      createdAt: createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
