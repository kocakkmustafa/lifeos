/// Medication or supplement definition (dashboard management layer).
/// Intake marking remains Today-only.
class MedManagementModel {
  final String id;
  final String name;
  final String type; // med | supplement
  final String dose;
  final String frequency; // daily | weekly
  final List<String> intakeTiming; // morning, noon, evening, custom
  final DateTime? startDate;
  final DateTime? endDate;
  final String? goal;
  final String notes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MedManagementModel({
    required this.id,
    required this.name,
    required this.type,
    required this.dose,
    this.frequency = 'daily',
    this.intakeTiming = const [],
    this.startDate,
    this.endDate,
    this.goal,
    this.notes = '',
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'dose': dose,
        'frequency': frequency,
        'intakeTiming': intakeTiming,
        'startDate': startDate?.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'goal': goal,
        'notes': notes,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory MedManagementModel.fromJson(Map<String, dynamic> json) =>
      MedManagementModel(
        id: json['id'] as String,
        name: json['name'] as String,
        type: json['type'] as String,
        dose: json['dose'] as String,
        frequency: json['frequency'] as String? ?? 'daily',
        intakeTiming:
            (json['intakeTiming'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
                [],
        startDate: json['startDate'] != null
            ? DateTime.parse(json['startDate'] as String)
            : null,
        endDate: json['endDate'] != null
            ? DateTime.parse(json['endDate'] as String)
            : null,
        goal: json['goal'] as String?,
        notes: json['notes'] as String? ?? '',
        isActive: json['isActive'] as bool? ?? true,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  MedManagementModel copyWith({
    String? id,
    String? name,
    String? type,
    String? dose,
    String? frequency,
    List<String>? intakeTiming,
    DateTime? startDate,
    DateTime? endDate,
    String? goal,
    String? notes,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      MedManagementModel(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type ?? this.type,
        dose: dose ?? this.dose,
        frequency: frequency ?? this.frequency,
        intakeTiming: intakeTiming ?? this.intakeTiming,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        goal: goal ?? this.goal,
        notes: notes ?? this.notes,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
