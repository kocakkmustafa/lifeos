/// Training program definition (dashboard management layer).
/// No progress tracking here; structure only.
class TrainingProgramModel {
  final String id;
  final String name;
  final String type; // strength | cardio | stretch | sport
  final int weeklyFrequency;
  final int durationMinutes;
  final String intensityLevel; // low | moderate | high
  final List<String> targetMuscleGroups;
  final String notes;
  final bool isActive;
  final String? sportBranch;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TrainingProgramModel({
    required this.id,
    required this.name,
    required this.type,
    this.weeklyFrequency = 3,
    this.durationMinutes = 45,
    this.intensityLevel = 'moderate',
    this.targetMuscleGroups = const [],
    this.notes = '',
    this.isActive = true,
    this.sportBranch,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'weeklyFrequency': weeklyFrequency,
        'durationMinutes': durationMinutes,
        'intensityLevel': intensityLevel,
        'targetMuscleGroups': targetMuscleGroups,
        'notes': notes,
        'isActive': isActive,
        'sportBranch': sportBranch,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory TrainingProgramModel.fromJson(Map<String, dynamic> json) =>
      TrainingProgramModel(
        id: json['id'] as String,
        name: json['name'] as String,
        type: json['type'] as String,
        weeklyFrequency: json['weeklyFrequency'] as int? ?? 3,
        durationMinutes: json['durationMinutes'] as int? ?? 45,
        intensityLevel: json['intensityLevel'] as String? ?? 'moderate',
        targetMuscleGroups:
            (json['targetMuscleGroups'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
                [],
        notes: json['notes'] as String? ?? '',
        isActive: json['isActive'] as bool? ?? true,
        sportBranch: json['sportBranch'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  TrainingProgramModel copyWith({
    String? id,
    String? name,
    String? type,
    int? weeklyFrequency,
    int? durationMinutes,
    String? intensityLevel,
    List<String>? targetMuscleGroups,
    String? notes,
    bool? isActive,
    String? sportBranch,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      TrainingProgramModel(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type ?? this.type,
        weeklyFrequency: weeklyFrequency ?? this.weeklyFrequency,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        intensityLevel: intensityLevel ?? this.intensityLevel,
        targetMuscleGroups: targetMuscleGroups ?? this.targetMuscleGroups,
        notes: notes ?? this.notes,
        isActive: isActive ?? this.isActive,
        sportBranch: sportBranch ?? this.sportBranch,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
