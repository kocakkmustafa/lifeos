import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';

/// Resolves final weights for Health Index computation.
///
/// If a dimension has no data (e.g., cardiometabolic has no BP or HbA1c),
/// its weight is redistributed proportionally across the remaining
/// active dimensions so weights always sum to 1.0.
class WeightResolverService {
  WeightResolverService._();

  /// Compute final weights given a [profile] and a set of [availableDimensions].
  ///
  /// Returns a map where keys are only the available dimensions and values
  /// sum to 1.0.
  static Map<HealthDimension, double> resolve({
    required HealthGoalProfile profile,
    required Set<HealthDimension> availableDimensions,
  }) {
    final baseWeights = GoalWeightTable.weights[profile]!;

    if (availableDimensions.containsAll(HealthDimension.values)) {
      return Map.from(baseWeights);
    }

    // Compute total weight of missing dimensions
    double missingWeight = 0;
    double activeWeight = 0;

    for (final dim in HealthDimension.values) {
      if (availableDimensions.contains(dim)) {
        activeWeight += baseWeights[dim]!;
      } else {
        missingWeight += baseWeights[dim]!;
      }
    }

    if (activeWeight <= 0) {
      // Edge case: no data at all, equal distribution
      final equal = 1.0 / availableDimensions.length;
      return {for (final d in availableDimensions) d: equal};
    }

    // Redistribute missing weight proportionally
    final result = <HealthDimension, double>{};
    for (final dim in availableDimensions) {
      final base = baseWeights[dim]!;
      // Each active dimension gets its base share plus proportional redistribution
      result[dim] = base + (base / activeWeight) * missingWeight;
    }

    return result;
  }

  /// Verify that weights sum to ~1.0 (within floating point tolerance).
  static bool validateWeights(Map<HealthDimension, double> weights) {
    final sum = weights.values.fold(0.0, (a, b) => a + b);
    return (sum - 1.0).abs() < 0.001;
  }
}
