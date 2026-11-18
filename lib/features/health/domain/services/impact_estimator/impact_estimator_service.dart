import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/entities/impact_estimation.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/unified_health_index_engine.dart';
import 'package:lifeos/features/health/domain/services/impact_estimator/behavior_sensitivity_analyzer.dart';
import 'package:lifeos/features/health/domain/services/impact_estimator/impact_confidence_calculator.dart';
import 'package:lifeos/features/health/domain/services/impact_estimator/index_delta_simulator.dart';

/// Per-lever analysis result from correlation + sensitivity.
class LeverAnalysis {
  final ActionableLever lever;
  final double correlation;
  final int dataPointCount;
  final Map<String, double>
  componentSensitivities; // componentName -> sensitivity
  final double targetChangeMagnitude;

  const LeverAnalysis({
    required this.lever,
    required this.correlation,
    required this.dataPointCount,
    required this.componentSensitivities,
    required this.targetChangeMagnitude,
  });
}

/// Input for Impact Estimator — pre-computed from repository/analytics.
class ImpactEstimatorInput {
  final UHIv2Result uhiResult;
  final List<LeverAnalysis> leverAnalyses;
  final int timeframeDays;

  const ImpactEstimatorInput({
    required this.uhiResult,
    required this.leverAnalyses,
    this.timeframeDays = 30,
  });
}

/// Impact Estimator Service — orchestrates sensitivity, delta simulation, confidence.
///
/// STRICT: No medical claims. No diagnosis. No deterministic prediction.
/// All outputs labeled "Estimated impact based on historical trends."
class ImpactEstimatorService {
  ImpactEstimatorService._();

  static const double _minCorrelation = 0.25;
  static const int _minDataPoints = 20;

  /// Estimate impact for each valid lever.
  ///
  /// Memoization should be applied at the provider layer.
  static List<ImpactEstimation> estimate(ImpactEstimatorInput input) {
    final estimations = <ImpactEstimation>[];
    final weights = input.uhiResult.appliedWeights;
    final profile = input.uhiResult.profile;

    for (final analysis in input.leverAnalyses) {
      if (analysis.correlation.abs() < _minCorrelation) continue;
      if (analysis.dataPointCount < _minDataPoints) continue;

      double totalDelta = 0;
      final affectedComponents = <String>[];

      for (final entry in analysis.componentSensitivities.entries) {
        final componentName = entry.key;
        final sensitivity = entry.value;
        final weight = _getWeightForComponent(componentName, weights, profile);
        if (weight == 0) continue;

        final componentDelta = IndexDeltaSimulator.simulateComponentDelta(
          targetChange: analysis.targetChangeMagnitude,
          historicalSensitivity: sensitivity,
          weight: weight,
        );
        totalDelta += componentDelta;
        affectedComponents.add(componentName);
      }

      totalDelta = IndexDeltaSimulator.clampDelta(
        totalDelta,
        input.timeframeDays,
      );

      final confidence = ImpactConfidenceCalculator.compute(
        absCorrelation: analysis.correlation.abs(),
        dataDensity: ImpactConfidenceCalculator.dataDensityFromPointCount(
          analysis.dataPointCount,
        ),
        slopeConsistency: 0.6,
        lowVarianceFactor: 0.5,
      );

      final meta = _leverMeta(analysis.lever);
      final reasoning = _buildReasoning(
        analysis: analysis,
        totalDelta: totalDelta,
        weights: weights,
        profile: profile,
        affectedComponents: affectedComponents,
      );

      estimations.add(
        ImpactEstimation(
          actionType: analysis.lever,
          actionTitle: meta.title,
          targetChangeDescription: meta.targetChange,
          expectedDeltaIndex: totalDelta,
          confidence: confidence,
          reasoning: reasoning,
          timeframeDays: input.timeframeDays,
          affectedComponents: affectedComponents,
        ),
      );
    }

    return estimations;
  }

  static double _getWeightForComponent(
    String componentName,
    Map<HealthDimension, double> weights,
    HealthGoalProfile profile,
  ) {
    final dim = _componentNameToDimension(componentName);
    return weights[dim] ?? GoalWeightTable.weights[profile]![dim] ?? 0;
  }

  static HealthDimension _componentNameToDimension(String name) {
    return HealthDimension.values.firstWhere(
      (d) => d.name.toLowerCase() == name.toLowerCase(),
      orElse: () => HealthDimension.fitness,
    );
  }

  static ({String title, String targetChange}) _leverMeta(
    ActionableLever lever,
  ) {
    return (
      title: _leverTitles[lever] ?? lever.name,
      targetChange:
          BehaviorSensitivityAnalyzer.defaultTargetChanges[lever] ?? '',
    );
  }

  static const Map<ActionableLever, String> _leverTitles = {
    ActionableLever.increaseSleepDuration: 'Sleep 45 minutes longer on average',
    ActionableLever.reduceSleepDebt: 'Reduce sleep debt by 2 hours',
    ActionableLever.reduceTrainingLoadSpike: 'Reduce training load spike',
    ActionableLever.increaseProteinIntake: 'Increase protein intake',
    ActionableLever.increaseWeeklyActivityMinutes: 'Add 60 min activity/week',
    ActionableLever.reduceStressScore: 'Reduce stress score',
    ActionableLever.reduceScreenTimeAtNight: 'Reduce screen time before bed',
    ActionableLever.improveRoutineAdherence: 'Improve routine adherence',
  };

  static String _buildReasoning({
    required LeverAnalysis analysis,
    required double totalDelta,
    required Map<HealthDimension, double> weights,
    required HealthGoalProfile profile,
    required List<String> affectedComponents,
  }) {
    final parts = <String>[];
    final primaryComponent = affectedComponents.isNotEmpty
        ? affectedComponents.first
        : 'health';
    final primaryWeight = _getWeightForComponent(
      primaryComponent,
      weights,
      profile,
    );
    parts.add(
      '${primaryComponent[0].toUpperCase()}${primaryComponent.substring(1)} '
      'strongly correlated (r = ${analysis.correlation.toStringAsFixed(2)})',
    );
    parts.add(
      'Weight in current goal profile = ${(primaryWeight * 100).toStringAsFixed(0)}%',
    );
    if (analysis.componentSensitivities.isNotEmpty) {
      final sens = analysis.componentSensitivities.values.first;
      parts.add(
        'Past improvements increased component score by avg +${sens.toStringAsFixed(1)} per unit change',
      );
    }
    return parts.join('. ');
  }
}
