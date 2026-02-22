/// Routine definition for daily/weekly routine management (dashboard layer).
/// Progress/completion is tracked on Today screen only.
class RoutineModel {
  final String id;
  final String name;
  final String type; // daily | weekly
  final String category; // health, mindset, mobility, recovery, etc.
  final int? frequency; // for weekly: times per week
  final bool reminderEnabled;
  final List<int> targetDays; // 1-7 for weekly
  final String notes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const RoutineModel({
    required this.id,
    required this.name,
    required this.type,
    this.category = 'health',
    this.frequency,
    this.reminderEnabled = false,
    this.targetDays = const [],
    this.notes = '',
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'category': category,
        'frequency': frequency,
        'reminderEnabled': reminderEnabled,
        'targetDays': targetDays,
        'notes': notes,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory RoutineModel.fromJson(Map<String, dynamic> json) => RoutineModel(
        id: json['id'] as String,
        name: json['name'] as String,
        type: json['type'] as String,
        category: json['category'] as String? ?? 'health',
        frequency: json['frequency'] as int?,
        reminderEnabled: json['reminderEnabled'] as bool? ?? false,
        targetDays: (json['targetDays'] as List<dynamic>?)
                ?.map((e) => e as int)
                .toList() ??
            [],
        notes: json['notes'] as String? ?? '',
        isActive: json['isActive'] as bool? ?? true,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  RoutineModel copyWith({
    String? id,
    String? name,
    String? type,
    String? category,
    int? frequency,
    bool? reminderEnabled,
    List<int>? targetDays,
    String? notes,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      RoutineModel(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type ?? this.type,
        category: category ?? this.category,
        frequency: frequency ?? this.frequency,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        targetDays: targetDays ?? this.targetDays,
        notes: notes ?? this.notes,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
