import 'package:uuid/uuid.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/entities/education_task_entity.dart';

const _uuid = Uuid();

String _priorityStr(EducationPriority p) => p.name;
EducationPriority _priorityFrom(String? v) {
  switch (v) {
    case 'high':
      return EducationPriority.high;
    case 'low':
      return EducationPriority.low;
    default:
      return EducationPriority.medium;
  }
}

String _statusStr(EducationTaskStatus s) => s.name;
EducationTaskStatus _statusFrom(String? v) {
  switch (v) {
    case 'done':
      return EducationTaskStatus.done;
    case 'deferred':
      return EducationTaskStatus.deferred;
    case 'rescheduled':
      return EducationTaskStatus.rescheduled;
    default:
      return EducationTaskStatus.todo;
  }
}

EducationTaskEntity taskEntityFromJson(Map<String, dynamic> json) {
  return EducationTaskEntity(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    trackerId: json['trackerId'] as String?,
    dueDateTime: json['dueDateTime'] != null
        ? DateTime.parse(json['dueDateTime'] as String)
        : null,
    priority: _priorityFrom(json['priority'] as String?),
    estimatedMinutes: json['estimatedMinutes'] as int?,
    status: _statusFrom(json['status'] as String?),
    createdAt: json['createdAt'] != null
        ? DateTime.parse(json['createdAt'] as String)
        : DateTime.now(),
    completedAt: json['completedAt'] != null
        ? DateTime.parse(json['completedAt'] as String)
        : null,
  );
}

Map<String, dynamic> taskEntityToJson(EducationTaskEntity t) => {
      'id': t.id,
      'title': t.title,
      'trackerId': t.trackerId,
      'dueDateTime': t.dueDateTime?.toIso8601String(),
      'priority': _priorityStr(t.priority),
      'estimatedMinutes': t.estimatedMinutes,
      'status': _statusStr(t.status),
      'createdAt': t.createdAt.toIso8601String(),
      'completedAt': t.completedAt?.toIso8601String(),
    };

EducationTaskEntity createTaskEntity({
  String? id,
  required String title,
  String? trackerId,
  DateTime? dueDateTime,
  EducationPriority priority = EducationPriority.medium,
  int? estimatedMinutes,
  EducationTaskStatus status = EducationTaskStatus.todo,
  DateTime? createdAt,
}) {
  return EducationTaskEntity(
    id: id ?? _uuid.v4(),
    title: title,
    trackerId: trackerId,
    dueDateTime: dueDateTime,
    priority: priority,
    estimatedMinutes: estimatedMinutes,
    status: status,
    createdAt: createdAt ?? DateTime.now(),
  );
}
