import 'package:lifeos/features/today/domain/models/daily_models.dart';

class AlignmentCalculator {
  static DailyLifeData calculate(DailySummary summary) {
    // 1. Health Score (40%)
    // Components: Workout (22%), Cardio (12%), Diet (22%), Sleep (18%), Meds (12%), Low Stress (14%)
    final h = summary.health;
    double healthScore = 0.0;

    if (h.isFitnessCompleted) healthScore += 0.22;
    if (h.isCardioCompleted || h.cardioDurationMinutes > 20) {
      healthScore += 0.12;
    }
    healthScore += (h.dietProgress.clamp(0.0, 1.0) * 0.22);

    // Sleep: >7h => full points
    double sleepDur = h.sleepDuration.effective(0.0);
    double sleepScore = (sleepDur / 7.0).clamp(0.0, 1.0);
    healthScore += (sleepScore * 0.18);

    // Meds
    if (h.medsTotal > 0) {
      healthScore += ((h.medsTaken / h.medsTotal) * 0.12);
    } else {
      healthScore += 0.12; // Bonus if no meds needed? Or just full.
    }

    // Stress (Lower is better)
    double stressFactor = (100 - h.stress.score) / 100.0;
    healthScore += (stressFactor.clamp(0.0, 1.0) * 0.14);

    healthScore = healthScore.clamp(0.0, 1.0);

    // 2. Education Score (25%)
    final e = summary.education;
    double eduScore = 0.0;

    double focusRatio =
        e.goalMinutes > 0 ? (e.focusedMinutes / e.goalMinutes) : 0.0;
    eduScore += (focusRatio.clamp(0.0, 1.0) * 0.45);

    int totalTasks = e.activeTasks.length + e.completedTasks.length;
    double taskRatio =
        totalTasks > 0 ? (e.completedTasks.length / totalTasks) : 0.0;
    eduScore += (taskRatio * 0.55);

    eduScore = eduScore.clamp(0.0, 1.0);

    // 3. Finance Score (20%)
    final f = summary.finance;
    double finScore = 0.0;
    // Simple logic for now: handled in Aggregator or via manual check
    // If savings > 0 => +0.35, If expense < limit => +0.45 (Need limits, mocking for now)
    if (f.todaySavings > 0) finScore += 0.35;
    // Assume budget adherence if net change is positive or small negative
    if (f.todayNetChange >= -50.0) finScore += 0.45;
    // Logging done (implicit if we have data)
    finScore += 0.20;

    finScore = finScore.clamp(0.0, 1.0);

    // 4. Life Score (15%)
    // Habits + Reflection
    double lifeScore = 0.0;
    // Mocking habit completion from LifeData until we have a real habit module link
    lifeScore = 0.75; // Assume 75% for now

    // 5. Total Alignment
    double alignmentRaw = (healthScore * 0.40) +
        (eduScore * 0.25) +
        (finScore * 0.20) +
        (lifeScore * 0.15);
    int alignment = (alignmentRaw * 100).toInt().clamp(0, 100);

    return DailyLifeData(
      alignmentScore: alignment,
      aiComment: _generateComment(alignment),
    );
  }

  static String _generateComment(int score) {
    if (score > 85) return "You are perfectly aligned using LifeOS.";
    if (score > 60) return "Good flow, but watch your diet.";
    return "Focus on one small win to get back on track.";
  }
}
