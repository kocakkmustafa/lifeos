import 'package:lifeos/features/health/domain/value_objects/computed_score.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';

/// Evidence-based Nutrition scoring using target compliance.
///
/// No speculative nutrition scoring. Uses:
/// A) Calorie compliance to user goal (+-10% band)  → 0..40
/// B) Macro compliance (protein/carbs/fats targets)  → 0..40
/// C) Micro nutrient compliance vs RDA reference    → 0..20 (optional)
///
/// If micro data absent, the 20 points are redistributed to A and B.
/// Hydration adds up to +5 cap (optional, not mandatory).
class NutritionScoreService {
  NutritionScoreService._();

  /// Compute nutrition subscore.
  ///
  /// [caloriesActual]: actual daily calorie intake (averaged over period)
  /// [caloriesTarget]: user's calorie target
  /// [proteinActual], [carbsActual], [fatsActual]: actual macro grams
  /// [proteinTarget], [carbsTarget], [fatsTarget]: user's macro targets
  /// [microComplianceRatio]: 0..1 ratio of micro nutrients meeting RDA (null = no data)
  /// [hydrationActualMl]: actual daily water intake in ml
  /// [hydrationGoalMl]: user's daily water goal in ml
  static SubScore compute({
    required double caloriesActual,
    required double caloriesTarget,
    required double proteinActual,
    required double proteinTarget,
    required double carbsActual,
    required double carbsTarget,
    required double fatsActual,
    required double fatsTarget,
    double? microComplianceRatio,
    double? hydrationActualMl,
    double? hydrationGoalMl,
    List<String> sources = const [],
    int loggedDays = 7,
  }) {
    final explain = <String>[];
    final bool hasMicroData = microComplianceRatio != null;

    // Max points: 40 cal + 40 macro + 20 micro (or redistributed)
    final double calMax = hasMicroData ? 40 : 50;
    final double macroMax = hasMicroData ? 40 : 50;
    final double microMax = hasMicroData ? 20 : 0;

    // A) Calorie compliance (+-10% band = perfect)
    double calScore = 0;
    if (caloriesTarget > 0) {
      final ratio = caloriesActual / caloriesTarget;
      final deviation = (ratio - 1.0).abs();
      if (deviation <= 0.10) {
        calScore = calMax; // within 10% band
        explain.add(
          'Calories on target: ${caloriesActual.round()}/${caloriesTarget.round()} kcal',
        );
      } else if (deviation <= 0.25) {
        calScore = calMax * (1 - (deviation - 0.10) / 0.15);
        explain.add(
          'Calories slightly off: ${caloriesActual.round()}/${caloriesTarget.round()} kcal',
        );
      } else {
        calScore =
            calMax * 0.2 * (1 - (deviation - 0.25).clamp(0, 0.75) / 0.75);
        explain.add(
          'Calories significantly off: ${caloriesActual.round()}/${caloriesTarget.round()} kcal',
        );
      }
    } else {
      explain.add('No calorie target set');
    }

    // B) Macro compliance (each macro contributes equally to the macro portion)
    double macroScore = 0;
    final macroThird = macroMax / 3;

    macroScore += _macroCompliance(
      proteinActual,
      proteinTarget,
      'Protein',
      macroThird,
      explain,
    );
    macroScore += _macroCompliance(
      carbsActual,
      carbsTarget,
      'Carbs',
      macroThird,
      explain,
    );
    macroScore += _macroCompliance(
      fatsActual,
      fatsTarget,
      'Fats',
      macroThird,
      explain,
    );

    // C) Micro nutrient compliance
    double microScore = 0;
    if (microComplianceRatio != null) {
      microScore = microMax * microComplianceRatio.clamp(0, 1);
      explain.add(
        'Micronutrient compliance: ${(microComplianceRatio * 100).round()}% of RDA targets',
      );
    } else if (loggedDays > 0) {
      explain.add(
        'No micronutrient data logged; redistribution applied to cal/macro',
      );
    }

    double score = calScore + macroScore + microScore;

    // Optional hydration bonus (+5 cap)
    if (hydrationActualMl != null &&
        hydrationGoalMl != null &&
        hydrationGoalMl > 0) {
      final hydrationRatio = (hydrationActualMl / hydrationGoalMl).clamp(
        0.0,
        1.0,
      );
      final hydrationBonus = hydrationRatio * 5;
      score = (score + hydrationBonus).clamp(0, 100).toDouble();
      explain.add(
        'Hydration: ${hydrationActualMl.round()}/${hydrationGoalMl.round()} ml (+${hydrationBonus.toStringAsFixed(1)})',
      );
    }

    final confidence = (loggedDays / 7.0).clamp(0.0, 1.0);

    return SubScore(
      dimension: HealthDimension.nutrition,
      value: score.clamp(0, 100).toDouble(),
      confidence: confidence,
      explain: explain,
      sourcesUsed: sources,
      guidelineRef:
          'Target compliance scoring (calorie + macro + micro vs RDA)',
    );
  }

  static double _macroCompliance(
    double actual,
    double target,
    String label,
    double maxPoints,
    List<String> explain,
  ) {
    if (target <= 0) return 0;
    final ratio = actual / target;
    final deviation = (ratio - 1.0).abs();
    double points;
    if (deviation <= 0.10) {
      points = maxPoints;
    } else if (deviation <= 0.30) {
      points = maxPoints * (1 - (deviation - 0.10) / 0.20);
    } else {
      points = maxPoints * 0.1;
    }
    explain.add('$label: ${actual.round()}g / ${target.round()}g target');
    return points;
  }
}
