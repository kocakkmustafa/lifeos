/// Nutrition plan definition (dashboard management layer).
/// No calorie logging here; logging remains Today-only.
class NutritionPlanModel {
  final String id;
  final String name;
  final String type; // daily | weekly
  final double targetCalories;
  final double proteinG;
  final double carbsG;
  final double fatsG;
  final int mealCount;
  final double? hydrationGoalMl;
  final String notes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const NutritionPlanModel({
    required this.id,
    required this.name,
    required this.type,
    this.targetCalories = 2000,
    this.proteinG = 150,
    this.carbsG = 250,
    this.fatsG = 65,
    this.mealCount = 4,
    this.hydrationGoalMl,
    this.notes = '',
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type,
        'targetCalories': targetCalories,
        'proteinG': proteinG,
        'carbsG': carbsG,
        'fatsG': fatsG,
        'mealCount': mealCount,
        'hydrationGoalMl': hydrationGoalMl,
        'notes': notes,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory NutritionPlanModel.fromJson(Map<String, dynamic> json) =>
      NutritionPlanModel(
        id: json['id'] as String,
        name: json['name'] as String,
        type: json['type'] as String,
        targetCalories: (json['targetCalories'] as num?)?.toDouble() ?? 2000,
        proteinG: (json['proteinG'] as num?)?.toDouble() ?? 150,
        carbsG: (json['carbsG'] as num?)?.toDouble() ?? 250,
        fatsG: (json['fatsG'] as num?)?.toDouble() ?? 65,
        mealCount: json['mealCount'] as int? ?? 4,
        hydrationGoalMl: (json['hydrationGoalMl'] as num?)?.toDouble(),
        notes: json['notes'] as String? ?? '',
        isActive: json['isActive'] as bool? ?? true,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  NutritionPlanModel copyWith({
    String? id,
    String? name,
    String? type,
    double? targetCalories,
    double? proteinG,
    double? carbsG,
    double? fatsG,
    int? mealCount,
    double? hydrationGoalMl,
    String? notes,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      NutritionPlanModel(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type ?? this.type,
        targetCalories: targetCalories ?? this.targetCalories,
        proteinG: proteinG ?? this.proteinG,
        carbsG: carbsG ?? this.carbsG,
        fatsG: fatsG ?? this.fatsG,
        mealCount: mealCount ?? this.mealCount,
        hydrationGoalMl: hydrationGoalMl ?? this.hydrationGoalMl,
        notes: notes ?? this.notes,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
