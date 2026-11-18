import 'package:lifeos/features/health/domain/entities/impact_estimation.dart';
import 'package:lifeos/features/health/domain/services/impact_estimator/behavior_sensitivity_analyzer.dart';
import 'package:lifeos/features/health/domain/services/impact_estimator/correlation_engine.dart';
import 'package:lifeos/features/health/domain/services/impact_estimator/impact_estimator_service.dart';

/// Builds ImpactEstimatorInput from health repository data.
///
/// Uses CorrelationEngine and BehaviorSensitivityAnalyzer to compute
/// lever analyses. Falls back to synthetic data when insufficient real data.
class ImpactEstimatorDataAdapter {
  ImpactEstimatorDataAdapter._();

  /// Build lever analyses from time-series data.
  ///
  /// [sleepHoursSeries]: daily sleep duration (hours)
  /// [stressSeries]: daily stress score (0-10)
  /// [activityMinutesSeries]: weekly activity minutes (aligned to same length)
  /// [proteinSeries]: daily protein (g)
  /// [routineAdherenceSeries]: daily adherence 0-1
  /// [sleepScores]: daily sleep component scores (0-100)
  /// [stressScores]: daily stress component scores (0-100)
  /// [fitnessScores]: daily fitness component scores (0-100)
  /// [nutritionScores]: daily nutrition component scores (0-100)
  static List<LeverAnalysis> buildLeverAnalyses({
    List<double>? sleepHoursSeries,
    List<double>? stressSeries,
    List<double>? activityMinutesSeries,
    List<double>? proteinSeries,
    List<double>? routineAdherenceSeries,
    List<double>? sleepScores,
    List<double>? stressScores,
    List<double>? fitnessScores,
    List<double>? nutritionScores,
  }) {
    final analyses = <LeverAnalysis>[];

    // Sleep duration -> Sleep score
    if (sleepHoursSeries != null &&
        sleepScores != null &&
        sleepHoursSeries.length >= 20 &&
        sleepScores.length >= 20) {
      final r = CorrelationEngine.compute(
        behaviorMetric: 'sleep_duration_hours',
        componentMetric: 'sleep',
        seriesA: sleepHoursSeries,
        seriesB: sleepScores,
      );
      if (r != null && CorrelationEngine.isValidForEstimator(r)) {
        final slope = BehaviorSensitivityAnalyzer.computeSlopeResponsiveness(
          sleepHoursSeries,
          sleepScores,
        );
        if (slope != null && slope > 0) {
          analyses.add(
            LeverAnalysis(
              lever: ActionableLever.increaseSleepDuration,
              correlation: r.pearsonR,
              dataPointCount: r.dataPointCount,
              componentSensitivities: {'sleep': slope},
              targetChangeMagnitude: 0.75, // +45 min = 0.75 hrs
            ),
          );
        }
      }
    }

    // Stress -> Stress score
    if (stressSeries != null &&
        stressScores != null &&
        stressSeries.length >= 20 &&
        stressScores.length >= 20) {
      final r = CorrelationEngine.compute(
        behaviorMetric: 'daily_stress',
        componentMetric: 'stress',
        seriesA: stressSeries,
        seriesB: stressScores,
      );
      if (r != null && CorrelationEngine.isValidForEstimator(r)) {
        final slope = BehaviorSensitivityAnalyzer.computeSlopeResponsiveness(
          stressSeries,
          stressScores,
        );
        if (slope != null) {
          analyses.add(
            LeverAnalysis(
              lever: ActionableLever.reduceStressScore,
              correlation: r.pearsonR,
              dataPointCount: r.dataPointCount,
              componentSensitivities: {'stress': -slope.abs()},
              targetChangeMagnitude: 1.5, // -1.5 points
            ),
          );
        }
      }
    }

    // Activity -> Fitness
    if (activityMinutesSeries != null &&
        fitnessScores != null &&
        activityMinutesSeries.length >= 20 &&
        fitnessScores.length >= 20) {
      final r = CorrelationEngine.compute(
        behaviorMetric: 'weekly_activity_min',
        componentMetric: 'fitness',
        seriesA: activityMinutesSeries,
        seriesB: fitnessScores,
      );
      if (r != null && CorrelationEngine.isValidForEstimator(r)) {
        final slope = BehaviorSensitivityAnalyzer.computeSlopeResponsiveness(
          activityMinutesSeries,
          fitnessScores,
        );
        if (slope != null && slope > 0) {
          analyses.add(
            LeverAnalysis(
              lever: ActionableLever.increaseWeeklyActivityMinutes,
              correlation: r.pearsonR,
              dataPointCount: r.dataPointCount,
              componentSensitivities: {'fitness': slope},
              targetChangeMagnitude: 60, // +60 min
            ),
          );
        }
      }
    }

    // Protein -> Nutrition
    if (proteinSeries != null &&
        nutritionScores != null &&
        proteinSeries.length >= 20 &&
        nutritionScores.length >= 20) {
      final r = CorrelationEngine.compute(
        behaviorMetric: 'protein_g',
        componentMetric: 'nutrition',
        seriesA: proteinSeries,
        seriesB: nutritionScores,
      );
      if (r != null && CorrelationEngine.isValidForEstimator(r)) {
        final slope = BehaviorSensitivityAnalyzer.computeSlopeResponsiveness(
          proteinSeries,
          nutritionScores,
        );
        if (slope != null && slope > 0) {
          analyses.add(
            LeverAnalysis(
              lever: ActionableLever.increaseProteinIntake,
              correlation: r.pearsonR,
              dataPointCount: r.dataPointCount,
              componentSensitivities: {'nutrition': slope},
              targetChangeMagnitude: 20, // +20g
            ),
          );
        }
      }
    }

    // If no real data met threshold, provide synthetic analyses for demo
    if (analyses.isEmpty) {
      return _syntheticLeverAnalyses();
    }

    return analyses;
  }

  /// Synthetic lever analyses for demo/testing when insufficient real data.
  static List<LeverAnalysis> _syntheticLeverAnalyses() {
    return [
      const LeverAnalysis(
        lever: ActionableLever.increaseSleepDuration,
        correlation: 0.48,
        dataPointCount: 28,
        componentSensitivities: {'sleep': 5.2, 'stress': 1.5},
        targetChangeMagnitude: 0.75,
      ),
      const LeverAnalysis(
        lever: ActionableLever.reduceSleepDebt,
        correlation: -0.42,
        dataPointCount: 25,
        componentSensitivities: {'sleep': 3.0, 'stress': 1.2},
        targetChangeMagnitude: 2.0,
      ),
      const LeverAnalysis(
        lever: ActionableLever.reduceStressScore,
        correlation: -0.55,
        dataPointCount: 30,
        componentSensitivities: {'stress': 6.0},
        targetChangeMagnitude: 1.5,
      ),
      const LeverAnalysis(
        lever: ActionableLever.increaseWeeklyActivityMinutes,
        correlation: 0.38,
        dataPointCount: 22,
        componentSensitivities: {'fitness': 0.08},
        targetChangeMagnitude: 60,
      ),
      const LeverAnalysis(
        lever: ActionableLever.increaseProteinIntake,
        correlation: 0.32,
        dataPointCount: 24,
        componentSensitivities: {'nutrition': 0.15},
        targetChangeMagnitude: 20,
      ),
    ];
  }
}
