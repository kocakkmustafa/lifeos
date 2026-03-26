import 'package:lifeos/features/today/domain/models/daily_models.dart';

class StressCalculator {
  static ComputedStress calculate(DailyHealthData health) {
    // 1. Sleep Debt (Target 8h)
    // Priority: Manual > Auto > AI (implied by .effective)
    final sleepDuration = health.sleepDuration.effective(0.0);
    const targetSleep = 8.0;

    // Calculate raw debt ratio (e.g. 6h -> 2h debt -> 0.25)
    double sleepDebtRatio =
        ((targetSleep - sleepDuration) / targetSleep).clamp(0.0, 1.0);

    // Penalize low efficiency if present (default 1.0 if missing)
    final sleepEfficiency = health.sleepEfficiency.effective(1.0);
    if (sleepEfficiency < 0.85) {
      // Add 20% penalty
      sleepDebtRatio += 0.2;
    }
    double sleepImpact = sleepDebtRatio.clamp(0.0, 1.0);

    // 2. Diet (Deficit Stress)
    // If consumed < 80% of goal, body is stressed
    final consumed = health.caloriesConsumed.effective(0);
    final goal = health.caloriesGoal;
    double dietImpact = 0.0;
    if (goal > 0 && consumed < (goal * 0.8)) {
      dietImpact = 0.3; // Flat penalty for severe deficit
    }

    // 3. Physical Load (Workout + Cardio)
    // Workout is acute stress.
    double physImpact = 0.0;
    if (health.isFitnessCompleted) physImpact += 0.3;
    if (health.cardioDurationMinutes > 20) physImpact += 0.1;
    physImpact = physImpact.clamp(0.0, 1.0);

    // 4. Hydration (Dehydration stress)
    final water = health.waterIntakeMl.effective(0);
    final waterGoal = health.waterGoalMl;
    double hydrationImpact = 0.0;
    if (waterGoal > 0 && water < (waterGoal * 0.5)) {
      hydrationImpact = 0.2;
    }

    // Weights (V3)
    // Sleep: 0.35, Diet: 0.15, Phys: 0.30, Hydra: 0.20
    double rawScore = (sleepImpact * 35) +
        (dietImpact * 15) +
        (physImpact * 30) +
        (hydrationImpact * 20);

    // Baseline stress
    rawScore += 10;

    int finalScore = rawScore.clamp(0, 100).toInt();

    // Confidence Calculation
    // Avg of confidences of inputs
    double confidenceSum = 0;
    int inputs = 0;

    confidenceSum += health.sleepDuration.confidence;
    inputs++;
    confidenceSum += health.sleepEfficiency.confidence;
    inputs++;
    confidenceSum += health.caloriesConsumed.confidence;
    inputs++;
    confidenceSum += health.waterIntakeMl.confidence;
    inputs++;

    double confidence = inputs > 0 ? (confidenceSum / inputs) : 0.0;

    return ComputedStress(
      score: finalScore,
      label: _getLabel(finalScore),
      breakdown: [
        StressFactor(
            name: 'Sleep Debt',
            impact: sleepImpact,
            status: sleepImpact > 0.3 ? 'High' : 'Optimal'),
        StressFactor(
            name: 'Physical Load',
            impact: physImpact,
            status: physImpact > 0.3 ? 'Heavy' : 'Normal'),
        StressFactor(
            name: 'Nutrition',
            impact: dietImpact,
            status: dietImpact > 0 ? 'Deficit' : 'Optimal'),
        StressFactor(
            name: 'Hydration',
            impact: hydrationImpact,
            status: hydrationImpact > 0 ? 'Low' : 'Good'),
      ],
      confidence: confidence,
    );
  }

  static String _getLabel(int score) {
    if (score < 30) return 'Optimal - Ready';
    if (score < 50) return 'Low Stress';
    if (score < 70) return 'Moderate Load';
    if (score < 85) return 'High Strain';
    return 'Overreached';
  }
}
