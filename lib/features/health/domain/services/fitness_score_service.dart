import 'package:lifeos/features/health/domain/value_objects/computed_score.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';

/// Evidence-based Fitness (Activity) scoring using WHO guidelines.
///
/// WHO Physical Activity Guidelines (2020):
/// Adults (18-64) should do at least 150 min moderate-intensity
/// OR 75 min vigorous-intensity aerobic activity per week,
/// or an equivalent combination. Additional benefits up to 300+ min.
///
/// Equivalent minutes: EqMin = ModerateMin + 2 * VigorousMin
///
/// Scoring map (weekly):
///   EqMin >= 300  → 100
///   150..299      → linear 80..99
///   75..149       → linear 50..79
///   0..74         → linear 0..49
///
/// Optional daily steps: user-configurable target, adds up to +10 cap.
class FitnessScoreService {
  FitnessScoreService._();

  /// Compute weekly fitness subscore.
  ///
  /// [moderateMinutes]: total moderate-intensity minutes this week
  /// [vigorousMinutes]: total vigorous-intensity minutes this week
  /// [actualSteps]: average daily steps this period
  /// [stepsGoal]: user-configured daily steps target (null = not used)
  /// [sources]: list of data source labels feeding this score
  static SubScore compute({
    required double moderateMinutes,
    required double vigorousMinutes,
    double? actualSteps,
    double? stepsGoal,
    List<String> sources = const [],
    int measurementDays = 7,
  }) {
    final eqMin = moderateMinutes + 2.0 * vigorousMinutes;
    final explain = <String>[];
    final usedSources = <String>[...sources];

    // WHO-based scoring
    double score;
    if (eqMin >= 300) {
      score = 100;
      explain.add(
        'Exceeds WHO guideline: ${eqMin.round()} eq.min/week (target: 150+)',
      );
    } else if (eqMin >= 150) {
      score = 80 + (eqMin - 150) / 150 * 19; // 80..99
      explain.add('Meets WHO guideline: ${eqMin.round()} eq.min/week');
    } else if (eqMin >= 75) {
      score = 50 + (eqMin - 75) / 75 * 29; // 50..79
      explain.add(
        'Below WHO minimum: ${eqMin.round()} eq.min/week (need 150+)',
      );
    } else {
      score = eqMin / 75 * 49; // 0..49
      explain.add(
        'Well below WHO minimum: ${eqMin.round()} eq.min/week (need 150+)',
      );
    }

    // Optional steps bonus (up to +10, capped at 100 total)
    if (actualSteps != null && stepsGoal != null && stepsGoal > 0) {
      final stepsRatio = (actualSteps / stepsGoal).clamp(0.0, 1.0);
      final stepsBonus = stepsRatio * 10;
      score = (score + stepsBonus).clamp(0, 100).toDouble();
      explain.add(
        'Steps: ${actualSteps.round()}/${stepsGoal.round()} (+${stepsBonus.toStringAsFixed(1)} bonus)',
      );
    }

    // Confidence: based on how many days we have data for
    final confidence = (measurementDays / 7.0).clamp(0.0, 1.0);

    return SubScore(
      dimension: HealthDimension.fitness,
      value: score.clamp(0, 100).toDouble(),
      confidence: confidence,
      explain: explain,
      sourcesUsed: usedSources,
      guidelineRef: 'WHO Physical Activity Guidelines 2020',
    );
  }
}
