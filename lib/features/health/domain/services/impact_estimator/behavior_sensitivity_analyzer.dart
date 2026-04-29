import 'dart:math';

import 'package:lifeos/features/health/domain/entities/impact_estimation.dart';
import 'package:lifeos/features/health/domain/services/impact_estimator/correlation_engine.dart';

/// Sensitivity of a component to a behavior change (from historical data).
class LeverSensitivity {
  final ActionableLever lever;
  final String componentName;
  final double sensitivity; // ΔComponentScore per ΔBehavior unit
  final double correlation;
  final int dataPointCount;
  final bool isValid;

  const LeverSensitivity({
    required this.lever,
    required this.componentName,
    required this.sensitivity,
    required this.correlation,
    required this.dataPointCount,
    required this.isValid,
  });
}

/// Input data for sensitivity analysis.
class SensitivityInput {
  final Map<ActionableLever, List<double>> behaviorSeries;
  final Map<String, List<double>> componentSeries;
  final int windowDays;

  const SensitivityInput({
    required this.behaviorSeries,
    required this.componentSeries,
    this.windowDays = 30,
  });
}

/// Analyzes behavioral sensitivity for Impact Estimator.
///
/// Detects actionable levers, computes historical slope responsiveness,
/// and filters by correlation + data sufficiency.
class BehaviorSensitivityAnalyzer {
  BehaviorSensitivityAnalyzer._();

  static const double minCorrelation = 0.25;
  static const int minDataPoints = 20;

  /// Map levers to UHIv2 component names (HealthDimension).
  static const Map<ActionableLever, List<String>> leverToComponents = {
    ActionableLever.increaseSleepDuration: ['sleep', 'stress'],
    ActionableLever.reduceSleepDebt: ['sleep', 'stress'],
    ActionableLever.reduceTrainingLoadSpike: ['fitness', 'strength'],
    ActionableLever.increaseProteinIntake: ['nutrition'],
    ActionableLever.increaseWeeklyActivityMinutes: ['fitness'],
    ActionableLever.reduceStressScore: ['stress'],
    ActionableLever.reduceScreenTimeAtNight: ['sleep'],
    ActionableLever.improveRoutineAdherence: ['fitness', 'sleep', 'stress'],
  };

  /// Default target changes per lever (for estimation).
  static const Map<ActionableLever, String> defaultTargetChanges = {
    ActionableLever.increaseSleepDuration: '+45 min average',
    ActionableLever.reduceSleepDebt: '-2 hours',
    ActionableLever.reduceTrainingLoadSpike: '-15% load',
    ActionableLever.increaseProteinIntake: '+20g daily',
    ActionableLever.increaseWeeklyActivityMinutes: '+60 min',
    ActionableLever.reduceStressScore: '-1.5 points',
    ActionableLever.reduceScreenTimeAtNight: '-30 min before bed',
    ActionableLever.improveRoutineAdherence: '+20% adherence',
  };

  /// Compute historical slope: ΔComponentScore per ΔBehavior unit.
  ///
  /// Uses linear regression slope over aligned series.
  static double? computeSlopeResponsiveness(
    List<double> behaviorValues,
    List<double> componentValues,
  ) {
    final n = min(behaviorValues.length, componentValues.length);
    if (n < 7) return null;

    double sumX = 0, sumY = 0, sumXY = 0, sumX2 = 0;
    for (int i = 0; i < n; i++) {
      sumX += behaviorValues[i];
      sumY += componentValues[i];
      sumXY += behaviorValues[i] * componentValues[i];
      sumX2 += behaviorValues[i] * behaviorValues[i];
    }

    final den = n * sumX2 - sumX * sumX;
    if (den == 0) return null;
    return (n * sumXY - sumX * sumY) / den;
  }

  /// Get valid levers from correlation and data checks.
  static List<ActionableLever> getValidLevers(
    Map<ActionableLever, CorrelationResult?> correlations,
  ) {
    return ActionableLever.values.where((lever) {
      final r = correlations[lever];
      if (r == null) return false;
      return r.pearsonR.abs() >= minCorrelation &&
          r.dataPointCount >= minDataPoints;
    }).toList();
  }
}
