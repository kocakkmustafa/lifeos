import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/value_objects/computed_score.dart';
import 'package:lifeos/features/health/domain/services/weight_resolver_service.dart';

/// The central Health Index Engine.
///
/// Combines all evidence-based subscores into a single composite Health Index
/// using goal-profile-specific weights with dynamic redistribution for
/// missing dimensions.
///
/// Each subscore is produced by its respective evidence-based service
/// (FitnessScoreService, StrengthScoreService, etc.) and passed to this engine.
///
/// Total Health Index = Σ (wi * Si)
/// where wi are resolved weights and Si are subscore values.
class HealthIndexEngine {
  HealthIndexEngine._();

  /// Compute the composite Health Index from a set of subscores.
  ///
  /// Subscores should be produced by their respective evidence-based services.
  /// Missing dimensions are automatically handled by weight redistribution.
  static ComputedHealthScore compute({
    required HealthGoalProfile profile,
    required List<SubScore> subScores,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) {
    if (subScores.isEmpty) {
      return ComputedHealthScore(
        computedAt: DateTime.now(),
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
        profile: profile,
        subScores: {},
        appliedWeights: {},
        totalScore: 0,
        totalConfidence: 0,
        explain: ['No health data available for scoring.'],
      );
    }

    // Determine which dimensions have data
    final availableDimensions = subScores.map((s) => s.dimension).toSet();

    // Resolve weights with redistribution
    final resolvedWeights = WeightResolverService.resolve(
      profile: profile,
      availableDimensions: availableDimensions,
    );

    // Build subscore map
    final scoreMap = <HealthDimension, SubScore>{};
    for (final s in subScores) {
      scoreMap[s.dimension] = s;
    }

    // Compute weighted total
    double weightedSum = 0;
    double confidenceSum = 0;
    double totalWeight = 0;
    final explain = <String>[];

    for (final entry in resolvedWeights.entries) {
      final dim = entry.key;
      final weight = entry.value;
      final subscore = scoreMap[dim];

      if (subscore != null) {
        weightedSum += weight * subscore.value;
        confidenceSum += weight * subscore.confidence;
        totalWeight += weight;

        explain.add(
          '${dim.name}: ${subscore.value.toStringAsFixed(0)}/100 '
          '(weight: ${(weight * 100).toStringAsFixed(0)}%, '
          'confidence: ${(subscore.confidence * 100).toStringAsFixed(0)}%)',
        );
      }
    }

    final totalScore = totalWeight > 0
        ? (weightedSum / totalWeight).clamp(0, 100).toDouble()
        : 0.0;
    final totalConfidence = totalWeight > 0
        ? (confidenceSum / totalWeight).clamp(0, 1).toDouble()
        : 0.0;

    // Add profile context
    explain.insert(0, 'Profile: ${profile.label}');
    explain.add(
      'Overall: ${totalScore.toStringAsFixed(0)}/100 '
      '(confidence: ${(totalConfidence * 100).toStringAsFixed(0)}%)',
    );

    return ComputedHealthScore(
      computedAt: DateTime.now(),
      rangeStart: rangeStart,
      rangeEnd: rangeEnd,
      profile: profile,
      subScores: scoreMap,
      appliedWeights: resolvedWeights,
      totalScore: totalScore,
      totalConfidence: totalConfidence,
      explain: explain,
    );
  }
}
