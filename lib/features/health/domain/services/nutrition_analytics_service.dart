import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';

/// Nutrient deficiency alert.
class NutrientAlert {
  final String nutrient;
  final double currentIntake;
  final double recommendedIntake;
  final String unit;
  final String severity; // low / moderate / critical

  const NutrientAlert({
    required this.nutrient,
    required this.currentIntake,
    required this.recommendedIntake,
    required this.unit,
    required this.severity,
  });
}

/// Daily nutrition aggregate.
class DailyNutritionAggregate {
  final DateTime date;
  final int totalCalories;
  final double totalProteinG;
  final double totalCarbsG;
  final double totalFatG;
  final double totalFiberG;
  final double totalWaterMl;
  final int mealCount;
  final double? fastingWindowHours;
  final double foodQualityScore;

  const DailyNutritionAggregate({
    required this.date,
    required this.totalCalories,
    required this.totalProteinG,
    required this.totalCarbsG,
    required this.totalFatG,
    required this.totalFiberG,
    required this.totalWaterMl,
    required this.mealCount,
    this.fastingWindowHours,
    required this.foodQualityScore,
  });
}

/// Bodyweight vs calorie correlation result.
class WeightCalorieCorrelation {
  final double correlationCoefficient;
  final String interpretation;
  final double avgCalories;
  final double weightChange;

  const WeightCalorieCorrelation({
    required this.correlationCoefficient,
    required this.interpretation,
    required this.avgCalories,
    required this.weightChange,
  });
}

/// Service for nutrition and metabolic analytics.
class NutritionAnalyticsService {
  NutritionAnalyticsService._();

  /// Aggregate daily nutrition from individual meal records.
  static DailyNutritionAggregate aggregateDay(List<NutritionRecord> meals) {
    if (meals.isEmpty) {
      return DailyNutritionAggregate(
        date: DateTime.now(),
        totalCalories: 0,
        totalProteinG: 0,
        totalCarbsG: 0,
        totalFatG: 0,
        totalFiberG: 0,
        totalWaterMl: 0,
        mealCount: 0,
        foodQualityScore: 0,
      );
    }

    int cal = 0;
    double protein = 0, carbs = 0, fat = 0, fiber = 0;
    double water = 0;

    for (final m in meals) {
      cal += m.calories;
      protein += m.proteinG;
      carbs += m.carbsG;
      fat += m.fatG;
      fiber += m.fiberG ?? 0;
      water += m.waterMl ?? 0;
    }

    // Estimate fasting window from first and last meal times
    double? fastingWindow;
    final mealTimes =
        meals.where((m) => m.mealTime != null).map((m) => m.mealTime!).toList()
          ..sort();
    if (mealTimes.length >= 2) {
      final eatingWindow =
          mealTimes.last.difference(mealTimes.first).inMinutes / 60.0;
      fastingWindow = 24.0 - eatingWindow;
    }

    final quality = computeFoodQualityScore(
      calories: cal,
      proteinG: protein,
      fiberG: fiber,
      meals: meals,
    );

    return DailyNutritionAggregate(
      date: meals.first.date,
      totalCalories: cal,
      totalProteinG: protein,
      totalCarbsG: carbs,
      totalFatG: fat,
      totalFiberG: fiber,
      totalWaterMl: water,
      mealCount: meals.length,
      fastingWindowHours: fastingWindow,
      foodQualityScore: quality,
    );
  }

  /// Estimate glycemic load for a meal.
  /// Simplified: GL = (carbs * GI_average) / 100.
  /// Without per-food GI data, we use a heuristic based on fiber content.
  static double estimateGlycemicLoad({
    required double carbsG,
    required double? fiberG,
  }) {
    // High fiber reduces effective GI
    final estimatedGI = fiberG != null && fiberG > 5
        ? 45.0 // low-GI estimate when high fiber
        : 60.0; // moderate-GI default
    return (carbsG * estimatedGI) / 100;
  }

  /// Compute protein per kg of body weight.
  static double computeProteinPerKg({
    required double totalProteinG,
    required double bodyweightKg,
  }) {
    if (bodyweightKg <= 0) return 0;
    return totalProteinG / bodyweightKg;
  }

  /// Food quality score (0-100) based on nutrient density.
  static double computeFoodQualityScore({
    required int calories,
    required double proteinG,
    required double fiberG,
    required List<NutritionRecord> meals,
  }) {
    double score = 50; // baseline

    // Protein adequacy (>= 1.6g/kg for active, using 120g as proxy)
    if (proteinG >= 120) {
      score += 10;
    } else if (proteinG >= 80) {
      score += 5;
    }

    // Fiber adequacy (>= 25g)
    if (fiberG >= 25) {
      score += 10;
    } else if (fiberG >= 15) {
      score += 5;
    }

    // Meal regularity (3-5 meals is optimal)
    if (meals.length >= 3 && meals.length <= 5) score += 5;

    // Micronutrient coverage bonus
    int microCount = 0;
    for (final m in meals) {
      if (m.omega3G != null && m.omega3G! > 0) microCount++;
      if (m.vitDIu != null && m.vitDIu! > 0) microCount++;
      if (m.ironMg != null && m.ironMg! > 0) microCount++;
      if (m.magnesiumMg != null && m.magnesiumMg! > 0) microCount++;
    }
    score += (microCount / 4.0 * 10).clamp(0, 10);

    // Calorie reasonableness (1500-3000)
    if (calories >= 1500 && calories <= 3000) {
      score += 5;
    } else if (calories < 1200 || calories > 4000) {
      score -= 10;
    }

    // Processing penalty heuristic: if lots of meals have no micronutrients logged
    final noMicros = meals
        .where((m) => m.fiberG == null && m.omega3G == null && m.vitDIu == null)
        .length;
    if (noMicros > meals.length * 0.7) score -= 5;

    return score.clamp(0, 100).toDouble();
  }

  /// Detect nutrient deficiencies based on weekly averages.
  static List<NutrientAlert> detectDeficiencies({
    required List<DailyNutritionAggregate> weekData,
    required double bodyweightKg,
    required int sexAtBirth,
  }) {
    if (weekData.isEmpty) return [];

    final alerts = <NutrientAlert>[];
    final days = weekData.length;

    final avgProtein = weekData.fold(0.0, (s, d) => s + d.totalProteinG) / days;
    final avgFiber = weekData.fold(0.0, (s, d) => s + d.totalFiberG) / days;
    final avgWater = weekData.fold(0.0, (s, d) => s + d.totalWaterMl) / days;

    // Protein: 1.6g/kg for active
    final proteinTarget = bodyweightKg * 1.6;
    if (avgProtein < proteinTarget * 0.7) {
      alerts.add(
        NutrientAlert(
          nutrient: 'Protein',
          currentIntake: avgProtein,
          recommendedIntake: proteinTarget,
          unit: 'g',
          severity: avgProtein < proteinTarget * 0.5 ? 'critical' : 'moderate',
        ),
      );
    }

    // Fiber: 25g+ (women), 38g+ (men)
    final fiberTarget = sexAtBirth == 1 ? 38.0 : 25.0;
    if (avgFiber < fiberTarget * 0.6) {
      alerts.add(
        NutrientAlert(
          nutrient: 'Fiber',
          currentIntake: avgFiber,
          recommendedIntake: fiberTarget,
          unit: 'g',
          severity: avgFiber < fiberTarget * 0.4 ? 'critical' : 'low',
        ),
      );
    }

    // Water: 2500ml+ (men), 2000ml+ (women)
    final waterTarget = sexAtBirth == 1 ? 2500.0 : 2000.0;
    if (avgWater < waterTarget * 0.7) {
      alerts.add(
        NutrientAlert(
          nutrient: 'Water',
          currentIntake: avgWater,
          recommendedIntake: waterTarget,
          unit: 'ml',
          severity: 'moderate',
        ),
      );
    }

    return alerts;
  }

  /// Correlate bodyweight trend with calorie intake.
  static WeightCalorieCorrelation? correlateWeightCalories({
    required List<double> dailyCalories,
    required List<double> dailyWeights,
  }) {
    if (dailyCalories.length < 7 || dailyWeights.length < 7) return null;
    final n = dailyCalories.length < dailyWeights.length
        ? dailyCalories.length
        : dailyWeights.length;

    double sumX = 0, sumY = 0, sumXY = 0, sumX2 = 0, sumY2 = 0;
    for (int i = 0; i < n; i++) {
      sumX += dailyCalories[i];
      sumY += dailyWeights[i];
      sumXY += dailyCalories[i] * dailyWeights[i];
      sumX2 += dailyCalories[i] * dailyCalories[i];
      sumY2 += dailyWeights[i] * dailyWeights[i];
    }

    final numerator = n * sumXY - sumX * sumY;
    final denominator = (n * sumX2 - sumX * sumX) * (n * sumY2 - sumY * sumY);
    if (denominator <= 0) return null;

    final r = numerator / _sqrt(denominator);

    String interpretation;
    if (r > 0.5) {
      interpretation =
          'Strong positive: higher calories correlate with weight gain';
    } else if (r > 0.2) {
      interpretation = 'Moderate positive correlation';
    } else if (r < -0.5) {
      interpretation = 'Unexpected: higher calories correlate with weight loss';
    } else {
      interpretation = 'Weak correlation -- other factors dominate';
    }

    return WeightCalorieCorrelation(
      correlationCoefficient: r,
      interpretation: interpretation,
      avgCalories: sumX / n,
      weightChange: dailyWeights.last - dailyWeights.first,
    );
  }

  static double _sqrt(double x) =>
      x > 0 ? x * 0.5 + x / (2 * (x * 0.5 > 0 ? x * 0.5 : 1)) : 0;
}
