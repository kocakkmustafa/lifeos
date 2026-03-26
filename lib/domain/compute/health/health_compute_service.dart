class HealthComputeService {
  /// Calculates BMR using the Mifflin-St Jeor Equation.
  /// Male: 10 * weight(kg) + 6.25 * height(cm) - 5 * age + 5
  /// Female: 10 * weight(kg) + 6.25 * height(cm) - 5 * age - 161
  double calculateBMR({
    required double weightKg,
    required double heightCm,
    required int age,
    required bool isMale,
  }) {
    if (weightKg <= 0 || heightCm <= 0 || age <= 0) return 0.0;

    double base = (10 * weightKg) + (6.25 * heightCm) - (5 * age);
    return isMale ? base + 5 : base - 161;
  }

  /// Calculates Total Daily Energy Expenditure (TDEE).
  /// Multiplies BMR by an activity factor (default 1.2 for sedentary).
  double calculateTDEE(double bmr, {required double activityFactor}) {
    if (bmr <= 0 || activityFactor <= 0) return 0.0;
    return bmr * activityFactor;
  }

  /// Adjusts TDEE based on the user's goal.
  /// cut: -15%, bulk: +10%, maintain/recomposition: 0%
  double calculateGoalTDEE(double tdee, {required String goalType}) {
    switch (goalType.toLowerCase()) {
      case 'cut':
        return tdee * 0.85;
      case 'bulk':
        return tdee * 1.10;
      case 'maintain':
      case 'recomposition':
      default:
        return tdee;
    }
  }

  /// Computes macronutrients based on adjusted calorie target, weight, and goal.
  /// Returns a map with 'proteinG', 'fatsG', 'carbsG'.
  Map<String, int> calculateMacros({
    required double targetCalories,
    required double weightKg,
    required String goalType,
  }) {
    if (targetCalories <= 0 || weightKg <= 0) {
      return {'proteinG': 0, 'fatsG': 0, 'carbsG': 0};
    }

    // Determine protein ratio
    double proteinPerKg = 1.5; // maintain default
    final lowerGoal = goalType.toLowerCase();
    if (lowerGoal == 'cut' || lowerGoal == 'recomposition') {
      proteinPerKg = 1.8;
    } else if (lowerGoal == 'bulk') {
      proteinPerKg = 1.6;
    }

    // Protein: 4 kcal/g
    int proteinG = (weightKg * proteinPerKg).round();
    double proteinKcal = proteinG * 4.0;

    // Fats: 25% of total calories. 9 kcal/g.
    int fatsG = ((targetCalories * 0.25) / 9.0).round();
    double fatsKcal = fatsG * 9.0;

    // Carbs: Remainder. 4 kcal/g.
    double remainingKcal = targetCalories - (proteinKcal + fatsKcal);
    int carbsG = (remainingKcal > 0 ? remainingKcal / 4.0 : 0).round();

    return {
      'proteinG': proteinG,
      'fatsG': fatsG,
      'carbsG': carbsG,
    };
  }

  /// Calculates a daily adherence score (0-100) based on health logs vs targets.
  ///
  /// Weights:
  /// - Calories (35%): proximity to target
  /// - Hydration (15%): ml / target ml
  /// - Sleep (25%): hours / target hours
  /// - Workout (25%): boolean completed
  double calculateDailyAdherenceScore({
    required double? caloriesConsumed,
    required double? targetCalories,
    required double? waterMlConsumed,
    required double? targetWaterMl,
    required double? sleepHours,
    required double? targetSleepHours,
    required bool workoutCompleted,
  }) {
    double caloriesScore = 0.0;
    if (targetCalories != null && targetCalories > 0) {
      if (caloriesConsumed == null) {
        caloriesScore = 0.0;
      } else {
        // Evaluate distance from target. Assume +/- 20% is acceptable dropoff.
        double diffRatio =
            (caloriesConsumed - targetCalories).abs() / targetCalories;
        // 0 diff -> 1.0 score. 50% diff -> 0.0 score.
        caloriesScore = (1.0 - (diffRatio * 2)).clamp(0.0, 1.0);
      }
    } else {
      // If no caloric target, give full credit for this component if any food is logged, or assume neutral.
      caloriesScore = 1.0;
    }

    double hydrationScore = 0.0;
    if (targetWaterMl != null && targetWaterMl > 0) {
      hydrationScore =
          ((waterMlConsumed ?? 0.0) / targetWaterMl).clamp(0.0, 1.0);
    } else {
      hydrationScore = 1.0;
    }

    double sleepScore = 0.0;
    if (targetSleepHours != null && targetSleepHours > 0) {
      sleepScore = ((sleepHours ?? 0.0) / targetSleepHours).clamp(0.0, 1.0);
    } else {
      sleepScore = 1.0;
    }

    double workoutScore = workoutCompleted ? 1.0 : 0.0;

    // Apply weights
    return (caloriesScore * 35.0) +
        (hydrationScore * 15.0) +
        (sleepScore * 25.0) +
        (workoutScore * 25.0);
  }

  /// Calculate current health streak length given a chronologically sorted list of recent daily scores
  /// Assumes `dailyScores` is sorted descending (newest first).
  /// Threshold for a "success" day is >= 70 score.
  int calculateCurrentStreak(List<double> dailyScoresDesc) {
    int streak = 0;
    for (double score in dailyScoresDesc) {
      if (score >= 70.0) {
        streak++;
      } else {
        break; // Streak broken
      }
    }
    return streak;
  }
}
