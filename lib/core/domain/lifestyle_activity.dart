import 'package:uuid/uuid.dart';

enum ActivityCategory { watch, read, play, hobby }

enum ActivityStatus { todo, inProgress, completed, dropped }

class LifestyleActivity {
  final String id;
  final ActivityCategory category;
  final String title;
  final ActivityStatus status;
  final double? rating;
  final String? notes;
  final DateTime createdAt;
  final DateTime? completedAt;

  const LifestyleActivity({
    required this.id,
    required this.category,
    required this.title,
    required this.status,
    this.rating,
    this.notes,
    required this.createdAt,
    this.completedAt,
  });

  factory LifestyleActivity.create({
    required ActivityCategory category,
    required String title,
    ActivityStatus status = ActivityStatus.todo,
    double? rating,
    String? notes,
  }) {
    return LifestyleActivity(
      id: const Uuid().v4(),
      category: category,
      title: title,
      status: status,
      rating: rating,
      notes: notes,
      createdAt: DateTime.now(),
    );
  }

  factory LifestyleActivity.fromMap(Map<String, dynamic> map) {
    final categoryRaw = map['category']?.toString() ?? 'watch';
    final category = ActivityCategory.values.firstWhere(
      (c) => c.name == categoryRaw,
      orElse: () => ActivityCategory.watch,
    );
    final statusRaw = map['status']?.toString() ?? 'todo';
    final status = ActivityStatus.values.firstWhere(
      (s) => s.name == statusRaw,
      orElse: () => ActivityStatus.todo,
    );
    final ratingRaw = map['rating'];
    final rating = ratingRaw is num
        ? ratingRaw.toDouble()
        : ratingRaw is String
            ? double.tryParse(ratingRaw)
            : null;
    final createdAtMs = map['createdAtEpochMs'] as int? ?? 0;
    final completedAtMs = map['completedAtEpochMs'] as int?;
    return LifestyleActivity(
      id: map['id'] as String,
      category: category,
      title: map['title'] as String? ?? '',
      status: status,
      rating: rating,
      notes: map['notes'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs),
      completedAt: completedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(completedAtMs)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category.name,
      'title': title,
      'status': status.name,
      'rating': rating,
      'notes': notes,
      'createdAtEpochMs': createdAt.millisecondsSinceEpoch,
      'completedAtEpochMs': completedAt?.millisecondsSinceEpoch,
    };
  }

  LifestyleActivity copyWith({
    ActivityCategory? category,
    String? title,
    ActivityStatus? status,
    double? rating,
    String? notes,
    DateTime? completedAt,
    bool clearRating = false,
    bool clearCompletedAt = false,
  }) {
    return LifestyleActivity(
      id: id,
      category: category ?? this.category,
      title: title ?? this.title,
      status: status ?? this.status,
      rating: clearRating ? null : (rating ?? this.rating),
      notes: notes ?? this.notes,
      createdAt: createdAt,
      completedAt:
          clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }
}
