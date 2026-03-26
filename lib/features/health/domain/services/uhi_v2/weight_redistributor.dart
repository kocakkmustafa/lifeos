import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';

/// Formal weight redistribution for UHIv2.
///
/// Extends the existing WeightResolverService with:
/// - Minimum confidence threshold for inclusion
/// - Tracking of missing/excluded components
/// - Formal normalization guarantee
class WeightRedistributor {
  WeightRedistributor._();

  /// Minimum confidence for a component to be included in scoring.
  static const double minConfidenceThreshold = 0.15;

  /// Redistribute goal-based weights, excluding components with
  /// insufficient data.
  ///
  /// [profile]: selected goal profile
  /// [componentConfidences]: confidence per dimension from ConfidenceCalculator
  ///
  /// Returns [RedistributionResult] with active weights summing to 1.0
  /// and a list of excluded components.
  static RedistributionResult redistribute({
    required HealthGoalProfile profile,
    required Map<HealthDimension, double> componentConfidences,
  }) {
    final baseWeights = GoalWeightTable.weights[profile]!;

    final active = <HealthDimension>{};
    final excluded = <HealthDimension, String>{};

    for (final dim in HealthDimension.values) {
      final conf = componentConfidences[dim] ?? 0;
      if (conf >= minConfidenceThreshold) {
        active.add(dim);
      } else {
        excluded[dim] = conf == 0
            ? 'No data available'
            : 'Insufficient data (confidence: ${(conf * 100).toStringAsFixed(0)}%)';
      }
    }

    if (active.isEmpty) {
      return RedistributionResult(
        activeWeights: {},
        excludedComponents: excluded,
      );
    }

    // Sum of active base weights
    double activeSum = 0;
    for (final dim in active) {
      activeSum += baseWeights[dim]!;
    }

    // Redistribute proportionally so active weights sum to 1.0
    final result = <HealthDimension, double>{};
    for (final dim in active) {
      result[dim] = baseWeights[dim]! / activeSum;
    }

    return RedistributionResult(
      activeWeights: result,
      excludedComponents: excluded,
    );
  }
}

/// Result of weight redistribution.
class RedistributionResult {
  /// Active dimension weights, guaranteed to sum to 1.0.
  final Map<HealthDimension, double> activeWeights;

  /// Components excluded from scoring, with reason.
  final Map<HealthDimension, String> excludedComponents;

  const RedistributionResult({
    required this.activeWeights,
    required this.excludedComponents,
  });

  /// Whether all core dimensions are active.
  bool get isComplete => excludedComponents.isEmpty;
}
