/// Defines user goal profiles that dynamically adjust Health Index weights.
///
/// Each profile provides a weight distribution across the 6 core subscores.
/// Weights always sum to 1.0. If a subscore is unavailable (e.g., no
/// cardiometabolic data), [WeightResolverService] redistributes proportionally.
enum HealthGoalProfile {
  balanced,
  longevity,
  fatLoss,
  muscleGain,
  performance,
  stressReduction,
}

/// Human-readable metadata for each profile.
extension HealthGoalProfileMeta on HealthGoalProfile {
  String get label {
    switch (this) {
      case HealthGoalProfile.balanced:
        return 'Balanced';
      case HealthGoalProfile.longevity:
        return 'Longevity';
      case HealthGoalProfile.fatLoss:
        return 'Fat Loss';
      case HealthGoalProfile.muscleGain:
        return 'Muscle Gain';
      case HealthGoalProfile.performance:
        return 'Performance';
      case HealthGoalProfile.stressReduction:
        return 'Stress Reduction';
    }
  }

  String get description {
    switch (this) {
      case HealthGoalProfile.balanced:
        return 'Equal emphasis across all health dimensions';
      case HealthGoalProfile.longevity:
        return 'Optimized for long-term health and healthspan';
      case HealthGoalProfile.fatLoss:
        return 'Prioritizes nutrition compliance and activity';
      case HealthGoalProfile.muscleGain:
        return 'Emphasizes strength training and protein intake';
      case HealthGoalProfile.performance:
        return 'Maximizes athletic output and fitness metrics';
      case HealthGoalProfile.stressReduction:
        return 'Focuses on sleep, stress management, and recovery';
    }
  }
}

/// The 6 core subscore dimensions.
enum HealthDimension {
  fitness,
  strength,
  sleep,
  nutrition,
  stress,
  cardiometabolic,
}

/// Default weight tables per goal profile.
///
/// Source rationale:
/// - WHO guidelines emphasize 150+ min moderate activity + 2 days strength.
/// - AASM recommends 7+ hours sleep for adults.
/// - Balanced profile assigns roughly equal weights.
/// - Specialized profiles shift emphasis toward the target goal.
class GoalWeightTable {
  GoalWeightTable._();

  static const Map<HealthGoalProfile, Map<HealthDimension, double>> weights = {
    HealthGoalProfile.balanced: {
      HealthDimension.fitness: 0.20,
      HealthDimension.strength: 0.15,
      HealthDimension.sleep: 0.20,
      HealthDimension.nutrition: 0.20,
      HealthDimension.stress: 0.15,
      HealthDimension.cardiometabolic: 0.10,
    },
    HealthGoalProfile.longevity: {
      HealthDimension.fitness: 0.18,
      HealthDimension.strength: 0.14,
      HealthDimension.sleep: 0.20,
      HealthDimension.nutrition: 0.20,
      HealthDimension.stress: 0.16,
      HealthDimension.cardiometabolic: 0.12,
    },
    HealthGoalProfile.fatLoss: {
      HealthDimension.fitness: 0.22,
      HealthDimension.strength: 0.12,
      HealthDimension.sleep: 0.18,
      HealthDimension.nutrition: 0.28,
      HealthDimension.stress: 0.12,
      HealthDimension.cardiometabolic: 0.08,
    },
    HealthGoalProfile.muscleGain: {
      HealthDimension.fitness: 0.16,
      HealthDimension.strength: 0.24,
      HealthDimension.sleep: 0.18,
      HealthDimension.nutrition: 0.24,
      HealthDimension.stress: 0.10,
      HealthDimension.cardiometabolic: 0.08,
    },
    HealthGoalProfile.performance: {
      HealthDimension.fitness: 0.24,
      HealthDimension.strength: 0.20,
      HealthDimension.sleep: 0.20,
      HealthDimension.nutrition: 0.16,
      HealthDimension.stress: 0.12,
      HealthDimension.cardiometabolic: 0.08,
    },
    HealthGoalProfile.stressReduction: {
      HealthDimension.fitness: 0.16,
      HealthDimension.strength: 0.10,
      HealthDimension.sleep: 0.24,
      HealthDimension.nutrition: 0.14,
      HealthDimension.stress: 0.28,
      HealthDimension.cardiometabolic: 0.08,
    },
  };
}
