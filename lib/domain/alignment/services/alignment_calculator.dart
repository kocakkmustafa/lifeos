import 'package:lifeos/domain/alignment/entities/alignment_reason.dart';

/// Raw inputs provided by the orchestrator for a single date.
class AlignmentDayInput {
  final String dateKey;
  final int expectedRoutinesCount;
  final int plannedDone;
  final int plannedPartial;
  final int plannedMissed;
  final int adHocDone;
  final int? selfRatingRaw; // 1 to 5
  final List<String> completedNames;
  final List<String> missedNames;

  const AlignmentDayInput({
    required this.dateKey,
    required this.expectedRoutinesCount,
    required this.plannedDone,
    required this.plannedPartial,
    required this.plannedMissed,
    required this.adHocDone,
    this.selfRatingRaw,
    required this.completedNames,
    required this.missedNames,
  });
}

/// A strictly pure, deterministic calculator for the AŞAMA 8.2 Hybrid Engine.
/// Contains ZERO database or time-based dependencies.
class AlignmentCalculator {
  static const double wRoutine = 0.8;
  static const double wSelf = 0.2;
  static const double partialWeight = 0.5;
  static const double adHocBonus = 0.05;
  static const double maxAdHocBonus = 0.10; // Cap bonus to 10%

  ComputedAlignmentDay compute(AlignmentDayInput input) {
    // 1. Routine Component
    double routineNumerator = 0.0;

    // Core planned
    routineNumerator += input.plannedDone * 1.0;
    routineNumerator += input.plannedPartial * partialWeight;

    // Ad-Hoc Bonus
    final bonus = (input.adHocDone * adHocBonus).clamp(0.0, maxAdHocBonus);
    routineNumerator += bonus;

    int routineScore = 0;
    if (input.expectedRoutinesCount > 0) {
      final floatScore =
          (routineNumerator / input.expectedRoutinesCount) * 100.0;
      routineScore = floatScore.clamp(0.0, 100.0).round();
    } else {
      // If 0 routines were expected, default pure routine score to 0 mathematically
      // (Unless ad-hoc routines were done)
      if (input.adHocDone > 0) {
        routineScore = 100; // Found extreme ad-hoc proactivity on an empty day
      }
    }

    // 2. Self Rating Component
    int? selfScore;
    if (input.selfRatingRaw != null) {
      // Maps 1-5 to 0-100: (rating - 1) * 25
      selfScore = ((input.selfRatingRaw!.clamp(1, 5) - 1) * 25).round();
    }

    // 3. Overall Combine
    int overallScore = 0;
    if (selfScore != null && input.expectedRoutinesCount > 0) {
      overallScore = ((routineScore * wRoutine) + (selfScore * wSelf)).round();
    } else if (selfScore != null && input.expectedRoutinesCount == 0) {
      // Hybrid day but user had NO routines scheduled at all. Rating takes 100%.
      overallScore = selfScore;
    } else {
      // Missing self rating -> Renormalize routine to 100% weight.
      overallScore = routineScore;
    }

    overallScore = overallScore.clamp(0, 100);

    // 4. Completeness & Confidence
    final logsPresent =
        input.plannedDone + input.plannedPartial + input.plannedMissed;
    // In the hybrid spec, a rating is always expected. If missing, the denominator is still +1.
    final ratingCount = input.selfRatingRaw != null ? 1 : 0;

    final expectedTotal = input.expectedRoutinesCount > 0
        ? input.expectedRoutinesCount + 1
        : 1;
    final actualTotal = logsPresent + ratingCount;

    // If there were NO expected routines, completeness is basically just "did they rate it (1/1)" vs 0.0
    // But empty days usually get 1.0 free pass if nothing scheduled.
    final completenessRatio =
        input.expectedRoutinesCount == 0 && input.selfRatingRaw == null
        ? 1.0
        : (actualTotal / expectedTotal).clamp(0.0, 1.0);

    String confidence;
    if (completenessRatio >= 0.80) {
      confidence = 'high';
    } else if (completenessRatio >= 0.50) {
      confidence = 'medium';
    } else {
      confidence = 'low';
    }

    // 5. Build Explainability Reasons
    final reasons = AlignmentReason(
      plannedCount: input.expectedRoutinesCount,
      doneCount: input.plannedDone,
      partialCount: input.plannedPartial,
      missedCount: input.plannedMissed,
      adHocBonusCount: input.adHocDone,
      selfRatingRaw: input.selfRatingRaw,
      confidence: confidence,
      topPositive: input.completedNames
          .take(3)
          .map((n) => 'Completed: $n')
          .toList(),
      topNegative: input.missedNames.take(3).map((n) => 'Missed: $n').toList(),
      notes: input.selfRatingRaw == null
          ? 'Objective scoring used. Self-rating omitted.'
          : 'Hybrid score: Routine (\$routineScore) & Self Rating (\$selfScore).',
    );

    return ComputedAlignmentDay(
      dateKey: input.dateKey,
      overallScore: overallScore,
      routineScore: routineScore,
      selfScore: selfScore,
      completenessRatio: completenessRatio,
      reasons: reasons,
    );
  }
}
