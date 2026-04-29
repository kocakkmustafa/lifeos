/// BMR (Basal Metabolic Rate) and TDEE (Total Daily Energy Expenditure) calculator.
///
/// This service implements multiple evidence-based equations for calculating
/// basal metabolic rate and daily caloric expenditure. Different equations are
/// recommended for different scenarios based on research and body composition.
///
/// BMR represents the number of calories your body burns at rest to maintain
/// basic physiological functions (breathing, circulation, cell production, etc.).
/// TDEE multiplies BMR by an activity factor to estimate total daily expenditure.
///
/// References:
/// - Mifflin, M. D., St Jeor, S. T., Hill, L. A., Scott, B. J., Daugherty, S. A.,
///   & Koh, Y. O. (1990). A new predictive equation for resting energy expenditure
///   in healthy individuals. American Journal of Clinical Nutrition, 51(2), 241-247.
/// - Katch, F. I., & McArdle, W. D. (1973). Prediction of body density from simple
///   anthropometric measurements in college-age women and men. Human Biology, 45(3), 445-454.
/// - McArdle, W. D., Katch, F. I., & Katch, V. L. (2010). Exercise physiology:
///   nutrition, energy, and human performance (7th ed.). Lippincott Williams & Wilkins.
library;


enum BiologicalSex { male, female }

/// Represents the result of a BMR calculation with method metadata.
class BmrResult {
  /// The calculated Basal Metabolic Rate (calories/day)
  final double bmrCalories;

  /// The method used for calculation
  final String method;

  /// Brief description of the method
  final String description;

  /// Total Daily Energy Expenditure (TDEE) at given activity level
  final double tdeeCalories;

  /// Activity factor multiplied
  final double activityFactor;

  const BmrResult({
    required this.bmrCalories,
    required this.method,
    required this.description,
    required this.tdeeCalories,
    required this.activityFactor,
  });
}

/// Calculator for BMR and TDEE using multiple equations.
///
/// Provides:
/// - Mifflin-St Jeor equation (recommended by ADA, accurate for most people)
/// - Katch-McArdle formula (more accurate when body fat % is known)
/// - Harris-Benedict equation (legacy, less accurate)
/// - TDEE calculation with activity factors
class BmrCalculator {
  /// Calculate BMR using Mifflin-St Jeor equation.
  ///
  /// This is the most recommended equation by the American Dietetic Association
  /// (ADA) and is considered most accurate for sedentary to moderately active
  /// individuals in typical body composition ranges.
  ///
  /// Formula:
  /// For men: BMR = (10 × weight_kg) + (6.25 × height_cm) - (5 × age_years) + 5
  /// For women: BMR = (10 × weight_kg) + (6.25 × height_cm) - (5 × age_years) - 161
  ///
  /// Parameters:
  ///   - weightKg: Body weight in kilograms
  ///   - heightCm: Height in centimeters
  ///   - ageYears: Age in years
  ///   - sex: Biological sex (male/female)
  ///
  /// Returns: Estimated BMR in calories per day
  static double calculateMifflinStJeor({
    required double weightKg,
    required double heightCm,
    required int ageYears,
    required BiologicalSex sex,
  }) {
    final baseCalc = (10 * weightKg) + (6.25 * heightCm) - (5 * ageYears);

    if (sex == BiologicalSex.male) {
      return baseCalc + 5;
    } else {
      return baseCalc - 161;
    }
  }

  /// Calculate BMR using Katch-McArdle equation.
  ///
  /// This formula is more accurate when body fat percentage is known, as it
  /// uses lean body mass directly. Recommended for individuals with known
  /// body composition (measured via DEXA, hydrostatic weighing, etc.).
  ///
  /// The Katch-McArdle formula doesn't account for age, but is highly accurate
  /// for calculating metabolic rate based on lean tissue.
  ///
  /// Formula: BMR = 370 + (21.6 × lean_body_mass_kg)
  ///
  /// Where: Lean Body Mass = weight_kg × (1 - body_fat_percentage / 100)
  ///
  /// Parameters:
  ///   - weightKg: Body weight in kilograms
  ///   - bodyFatPercent: Body fat percentage (0-100)
  ///
  /// Returns: Estimated BMR in calories per day
  static double calculateKatchMcArdle({
    required double weightKg,
    required double bodyFatPercent,
  }) {
    // Validate body fat percentage
    if (bodyFatPercent < 0 || bodyFatPercent > 100) {
      throw ArgumentError('Body fat percentage must be between 0 and 100');
    }

    final leanBodyMassKg = weightKg * (1 - (bodyFatPercent / 100));
    return 370 + (21.6 * leanBodyMassKg);
  }

  /// Calculate BMR using Harris-Benedict equation (revised).
  ///
  /// This is a legacy equation, generally less accurate than Mifflin-St Jeor.
  /// Included for completeness and historical comparison.
  ///
  /// Formula (revised 1984):
  /// For men: BMR = 88.362 + (13.397 × weight_kg) + (4.799 × height_cm) - (5.677 × age_years)
  /// For women: BMR = 447.593 + (9.247 × weight_kg) + (3.098 × height_cm) - (4.330 × age_years)
  ///
  /// Parameters:
  ///   - weightKg: Body weight in kilograms
  ///   - heightCm: Height in centimeters
  ///   - ageYears: Age in years
  ///   - sex: Biological sex (male/female)
  ///
  /// Returns: Estimated BMR in calories per day
  static double calculateHarrisBenedict({
    required double weightKg,
    required double heightCm,
    required int ageYears,
    required BiologicalSex sex,
  }) {
    if (sex == BiologicalSex.male) {
      return 88.362 +
          (13.397 * weightKg) +
          (4.799 * heightCm) -
          (5.677 * ageYears);
    } else {
      return 447.593 +
          (9.247 * weightKg) +
          (3.098 * heightCm) -
          (4.330 * ageYears);
    }
  }

  /// Calculate Total Daily Energy Expenditure (TDEE).
  ///
  /// TDEE = BMR × Activity Factor
  ///
  /// This represents the total calories burned in a day including activity.
  /// Activity factors range from 1.2 (sedentary) to 1.9 (very active).
  ///
  /// Parameters:
  ///   - bmr: Basal Metabolic Rate (calories/day)
  ///   - activityFactor: Multiplier based on activity level (1.2-1.9)
  ///
  /// Returns: Estimated TDEE in calories per day
  static double calculateTdee({
    required double bmr,
    required double activityFactor,
  }) {
    if (activityFactor < 1.0 || activityFactor > 2.5) {
      throw ArgumentError('Activity factor should be between 1.0 and 2.5');
    }
    return bmr * activityFactor;
  }

  /// Get activity factor for lifestyle description.
  ///
  /// Returns the appropriate multiplier for common activity levels.
  static double getActivityFactor(ActivityLevel level) {
    switch (level) {
      case ActivityLevel.sedentary:
        return 1.2; // Little or no exercise
      case ActivityLevel.lightExercise:
        return 1.375; // 1-3 days per week
      case ActivityLevel.moderateExercise:
        return 1.55; // 3-5 days per week
      case ActivityLevel.heavyExercise:
        return 1.725; // 6-7 days per week
      case ActivityLevel.veryHeavyExercise:
        return 1.9; // Physical job or training twice daily
    }
  }

  /// Get activity level description.
  static String getActivityLevelDescription(ActivityLevel level) {
    switch (level) {
      case ActivityLevel.sedentary:
        return 'Sedentary (little or no exercise)';
      case ActivityLevel.lightExercise:
        return 'Light exercise (1-3 days per week)';
      case ActivityLevel.moderateExercise:
        return 'Moderate exercise (3-5 days per week)';
      case ActivityLevel.heavyExercise:
        return 'Heavy exercise (6-7 days per week)';
      case ActivityLevel.veryHeavyExercise:
        return 'Very heavy exercise (physical job or twice daily training)';
    }
  }

  /// Calculate BMR and TDEE with Mifflin-St Jeor (simplified method).
  ///
  /// Convenience method that calculates BMR and TDEE in one call.
  ///
  /// Returns: BmrResult with calculated values and metadata
  static BmrResult calculateWithMifflinStJeor({
    required double weightKg,
    required double heightCm,
    required int ageYears,
    required BiologicalSex sex,
    required ActivityLevel activityLevel,
  }) {
    final bmr = calculateMifflinStJeor(
      weightKg: weightKg,
      heightCm: heightCm,
      ageYears: ageYears,
      sex: sex,
    );

    final activityFactor = getActivityFactor(activityLevel);
    final tdee = calculateTdee(bmr: bmr, activityFactor: activityFactor);

    return BmrResult(
      bmrCalories: double.parse(bmr.toStringAsFixed(1)),
      method: 'Mifflin-St Jeor',
      description:
          'Recommended by the American Dietetic Association. Most accurate for typical individuals.',
      tdeeCalories: double.parse(tdee.toStringAsFixed(1)),
      activityFactor: activityFactor,
    );
  }

  /// Calculate BMR and TDEE with Katch-McArdle (if body fat % is available).
  ///
  /// Convenience method that calculates BMR and TDEE in one call.
  /// This method is more accurate when body composition is known.
  ///
  /// Returns: BmrResult with calculated values and metadata
  static BmrResult calculateWithKatchMcArdle({
    required double weightKg,
    required double bodyFatPercent,
    required ActivityLevel activityLevel,
  }) {
    final bmr = calculateKatchMcArdle(
      weightKg: weightKg,
      bodyFatPercent: bodyFatPercent,
    );

    final activityFactor = getActivityFactor(activityLevel);
    final tdee = calculateTdee(bmr: bmr, activityFactor: activityFactor);

    return BmrResult(
      bmrCalories: double.parse(bmr.toStringAsFixed(1)),
      method: 'Katch-McArdle',
      description:
          'More accurate when body fat percentage is measured. Uses lean body mass.',
      tdeeCalories: double.parse(tdee.toStringAsFixed(1)),
      activityFactor: activityFactor,
    );
  }

  /// Get caloric deficit/surplus for weight loss/gain goal.
  ///
  /// Standard recommendations:
  /// - Weight loss: 500 cal/day deficit = ~0.5 kg/week loss
  /// - Weight gain: 500 cal/day surplus = ~0.5 kg/week gain
  ///
  /// Parameters:
  ///   - tdee: Total Daily Energy Expenditure (calories)
  ///   - goal: Weight management goal
  ///
  /// Returns: Target daily caloric intake
  static double getTargetCalories({
    required double tdee,
    required WeightGoal goal,
  }) {
    switch (goal) {
      case WeightGoal.maintainWeight:
        return tdee;
      case WeightGoal.mildWeightLoss:
        return tdee - 250; // ~0.25 kg/week
      case WeightGoal.moderateWeightLoss:
        return tdee - 500; // ~0.5 kg/week
      case WeightGoal.aggressiveWeightLoss:
        return tdee - 750; // ~0.75 kg/week (max recommended)
      case WeightGoal.mildWeightGain:
        return tdee + 250; // ~0.25 kg/week
      case WeightGoal.moderateWeightGain:
        return tdee + 500; // ~0.5 kg/week
    }
  }

  /// Get weight management goal description.
  static String getWeightGoalDescription(WeightGoal goal) {
    switch (goal) {
      case WeightGoal.maintainWeight:
        return 'Maintain current weight';
      case WeightGoal.mildWeightLoss:
        return 'Mild weight loss (~0.25 kg/week)';
      case WeightGoal.moderateWeightLoss:
        return 'Moderate weight loss (~0.5 kg/week)';
      case WeightGoal.aggressiveWeightLoss:
        return 'Aggressive weight loss (~0.75 kg/week)';
      case WeightGoal.mildWeightGain:
        return 'Mild weight gain (~0.25 kg/week)';
      case WeightGoal.moderateWeightGain:
        return 'Moderate weight gain (~0.5 kg/week)';
    }
  }
}

/// Activity level for TDEE calculation.
enum ActivityLevel {
  sedentary,
  lightExercise,
  moderateExercise,
  heavyExercise,
  veryHeavyExercise,
}

/// Weight management goals for caloric targeting.
enum WeightGoal {
  maintainWeight,
  mildWeightLoss,
  moderateWeightLoss,
  aggressiveWeightLoss,
  mildWeightGain,
  moderateWeightGain,
}

/// Extension to round double to specified decimal places.
extension DoubleRounding on double {
  double roundToDouble(int places) {
    final mod = 10.0 * places;
    return ((this * mod).round().toDouble() / mod);
  }
}
