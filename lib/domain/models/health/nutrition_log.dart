class NutritionLog {
  final double protein;
  final double carbs;
  final double fat;
  final double sugar;
  final double fiber;
  final double sodium;
  final int waterMl;
  final int waterTargetMl;
  final int caffeineMg;
  final DateTime? lastMealTime;
  final bool isFastingActive;
  final DateTime? fastingStart;

  NutritionLog({
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
    this.sugar = 0,
    this.fiber = 0,
    this.sodium = 0,
    this.waterMl = 0,
    this.waterTargetMl = 2500,
    this.caffeineMg = 0,
    this.lastMealTime,
    this.isFastingActive = false,
    this.fastingStart,
  });

  Map<String, dynamic> toMap() => {
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'sugar': sugar,
        'fiber': fiber,
        'sodium': sodium,
        'waterMl': waterMl,
        'waterTargetMl': waterTargetMl,
        'caffeineMg': caffeineMg,
        'lastMealTime': lastMealTime?.toIso8601String(),
        'isFastingActive': isFastingActive,
        'fastingStart': fastingStart?.toIso8601String(),
        'category': 'nutrition',
      };
}
