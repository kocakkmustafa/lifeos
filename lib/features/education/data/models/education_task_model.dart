import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Lightweight education task model stored as JSON in Hive.
/// Used by the Today > Education daily task engine.
class EducationTaskItem {
  final String id;
  final String title;
  final String? description;
  final int? estimatedDurationMin;
  final double targetProgress; // default 100
  final DateTime? dueDate;
  final bool isRecurring;
  final DateTime createdAt;

  EducationTaskItem({
    String? id,
    required this.title,
    this.description,
    this.estimatedDurationMin,
    this.targetProgress = 100,
    this.dueDate,
    this.isRecurring = false,
    DateTime? createdAt,
  })  : id = id ?? _uuid.v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'estimatedDurationMin': estimatedDurationMin,
        'targetProgress': targetProgress,
        'dueDate': dueDate?.toIso8601String(),
        'isRecurring': isRecurring,
        'createdAt': createdAt.toIso8601String(),
      };

  factory EducationTaskItem.fromJson(Map<String, dynamic> json) {
    return EducationTaskItem(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      estimatedDurationMin: json['estimatedDurationMin'] as int?,
      targetProgress: (json['targetProgress'] as num?)?.toDouble() ?? 100,
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'] as String)
          : null,
      isRecurring: json['isRecurring'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  EducationTaskItem copyWith({
    String? title,
    String? description,
    int? estimatedDurationMin,
    double? targetProgress,
    DateTime? dueDate,
    bool? isRecurring,
  }) {
    return EducationTaskItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      estimatedDurationMin:
          estimatedDurationMin ?? this.estimatedDurationMin,
      targetProgress: targetProgress ?? this.targetProgress,
      dueDate: dueDate ?? this.dueDate,
      isRecurring: isRecurring ?? this.isRecurring,
      createdAt: createdAt,
    );
  }

  /// Whether this task is due today or earlier (overdue).
  bool isDueOnOrBefore(DateTime date) {
    if (dueDate == null) return false;
    final bucket = DateTime(date.year, date.month, date.day + 1);
    return dueDate!.isBefore(bucket);
  }
}
