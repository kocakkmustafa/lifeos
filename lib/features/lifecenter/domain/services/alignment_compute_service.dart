import 'package:lifeos/domain/compute/education/education_compute_service.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';

class AlignmentResult {
  final int score;
  final double educationScore;
  final double healthScore;
  final double financeScore;
  final double lifeCenterScore;
  final double sleepScore;
  final String suggestion;

  const AlignmentResult({
    required this.score,
    required this.educationScore,
    required this.healthScore,
    required this.financeScore,
    required this.lifeCenterScore,
    required this.sleepScore,
    required this.suggestion,
  });
}

class AlignmentComputeService {
  AlignmentComputeService._();

  static AlignmentResult computeAlignment({
    required DateTime date,
    required EducationSummary eduSummary,
    required HealthAggregates health,
    required FinanceSummary finSummary,
    required int lifeCenterEntriesCount,
  }) {
    // ── Education score (0–1)
    final educationScore = eduSummary.totalTasks > 0
        ? (eduSummary.completedTasks / eduSummary.totalTasks).clamp(0.0, 1.0)
        : 0.0;

    // ── Health adherence (0–1)
    final dietRatio = health.dietTargetKcal > 0
        ? (health.dietKcal / health.dietTargetKcal).clamp(0.0, 1.0)
        : 0.0;
    final hydrationRatio = health.hydrationTargetMl > 0
        ? (health.hydrationMl / health.hydrationTargetMl).clamp(0.0, 1.0)
        : 0.0;
    final medsRatio = health.totalMedsDosesScheduled > 0
        ? (health.totalMedsDosesTaken / health.totalMedsDosesScheduled)
            .clamp(0.0, 1.0)
        : 0.0;
    final workoutRatio = health.workoutProgress.total > 0
        ? (health.workoutProgress.completed / health.workoutProgress.total)
            .clamp(0.0, 1.0)
        : 0.0;
    final healthScore = (dietRatio * 0.3 +
            hydrationRatio * 0.2 +
            medsRatio * 0.2 +
            workoutRatio * 0.3)
        .clamp(0.0, 1.0);

    // ── Finance discipline (0–1)
    double financeScore;
    if (finSummary.dailyNet > 0) {
      financeScore = 1.0;
    } else if (finSummary.dailyNet == 0) {
      financeScore = 0.6;
    } else {
      financeScore = 0.3;
    }
    if (finSummary.dailySavings > 0) {
      financeScore = (financeScore + 0.1).clamp(0.0, 1.0);
    }

    // ── LifeCenter entries (0–1)
    double lifeCenterScore;
    if (lifeCenterEntriesCount == 0) {
      lifeCenterScore = 0.0;
    } else if (lifeCenterEntriesCount == 1) {
      lifeCenterScore = 0.6;
    } else {
      lifeCenterScore = 1.0;
    }

    // ── Sleep score (0–1)
    final sleepScore = (health.sleepSePct / 100).clamp(0.0, 1.0);

    // ── Weighted sum
    final raw = educationScore * 0.25 +
        healthScore * 0.25 +
        financeScore * 0.20 +
        lifeCenterScore * 0.20 +
        sleepScore * 0.10;

    final score = (raw * 100).round().clamp(0, 100);

    // ── Suggestions — stable key; localized at the display site via
    // alignmentSuggestionText() (domain layer stays context-free).
    String suggestion;
    if (educationScore < 0.5) {
      suggestion = 'pushTask';
    } else if (healthScore < 0.5) {
      suggestion = 'fixPhysical';
    } else if (financeScore < 0.5) {
      suggestion = 'controlSpending';
    } else if (lifeCenterScore < 0.5) {
      suggestion = 'logGoals';
    } else if (sleepScore < 0.5) {
      suggestion = 'improveSleep';
    } else {
      suggestion = 'solidDiscipline';
    }

    return AlignmentResult(
      score: score,
      educationScore: educationScore,
      healthScore: healthScore,
      financeScore: financeScore,
      lifeCenterScore: lifeCenterScore,
      sleepScore: sleepScore,
      suggestion: suggestion,
    );
  }
}
