import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/entities/impact_estimation.dart';
import 'package:lifeos/features/health/domain/services/impact_estimator/correlation_engine.dart';
import 'package:lifeos/features/health/domain/services/impact_estimator/impact_confidence_calculator.dart';
import 'package:lifeos/features/health/domain/services/impact_estimator/impact_estimator_data_adapter.dart';
import 'package:lifeos/features/health/domain/services/impact_estimator/impact_estimator_service.dart';
import 'package:lifeos/features/health/domain/services/impact_estimator/index_delta_simulator.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/unified_health_index_engine.dart';
import 'package:lifeos/features/health/domain/value_objects/computed_score.dart';

void main() {
  // ═══════════════════════════════════════════════════════════════════════════
  // 1. CorrelationEngine
  // ═══════════════════════════════════════════════════════════════════════════
  group('CorrelationEngine', () {
    test('returns null when insufficient data (< 7 points)', () {
      final result = CorrelationEngine.compute(
        behaviorMetric: 'sleep',
        componentMetric: 'sleep_score',
        seriesA: [1.0, 2.0, 3.0],
        seriesB: [10.0, 20.0, 30.0],
      );
      expect(result, isNull);
    });

    test('computes Pearson correlation for valid series', () {
      final a = List.generate(30, (i) => i.toDouble());
      final b = List.generate(30, (i) => (i * 2 + 5).toDouble());
      final result = CorrelationEngine.compute(
        behaviorMetric: 'x',
        componentMetric: 'y',
        seriesA: a,
        seriesB: b,
      );
      expect(result, isNotNull);
      expect(result!.pearsonR, closeTo(1.0, 0.01));
      expect(result.dataPointCount, 30);
      expect(result.meetsThreshold, isTrue);
      expect(result.hasSufficientData, isTrue);
    });

    test('isValidForEstimator requires |r| >= 0.25 and >= 20 points', () {
      const weak = CorrelationResult(
        behaviorMetric: 'a',
        componentMetric: 'b',
        pearsonR: 0.2,
        dataPointCount: 25,
      );
      expect(CorrelationEngine.isValidForEstimator(weak), isFalse);

      const strong = CorrelationResult(
        behaviorMetric: 'a',
        componentMetric: 'b',
        pearsonR: 0.5,
        dataPointCount: 25,
      );
      expect(CorrelationEngine.isValidForEstimator(strong), isTrue);

      const fewPoints = CorrelationResult(
        behaviorMetric: 'a',
        componentMetric: 'b',
        pearsonR: 0.5,
        dataPointCount: 15,
      );
      expect(CorrelationEngine.isValidForEstimator(fewPoints), isFalse);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 2. IndexDeltaSimulator — Delta Clamping
  // ═══════════════════════════════════════════════════════════════════════════
  group('IndexDeltaSimulator', () {
    test('clamps 30-day delta to ±8', () {
      expect(IndexDeltaSimulator.clampDelta(10, 30), 8);
      expect(IndexDeltaSimulator.clampDelta(-10, 30), -8);
      expect(IndexDeltaSimulator.clampDelta(5, 30), 5);
    });

    test('clamps 7-day delta to ±3', () {
      expect(IndexDeltaSimulator.clampDelta(5, 7), 3);
      expect(IndexDeltaSimulator.clampDelta(-5, 7), -3);
      expect(IndexDeltaSimulator.clampDelta(2, 7), 2);
    });

    test('simulateComponentDelta = targetChange * sensitivity * weight', () {
      final delta = IndexDeltaSimulator.simulateComponentDelta(
        targetChange: 0.75,
        historicalSensitivity: 5.0,
        weight: 0.2,
      );
      expect(delta, closeTo(0.75, 0.001));
    });

    test('combineDeltas sums weighted component deltas', () {
      final deltas = [
        const ComponentDelta(
          componentName: 'sleep',
          deltaScore: 5,
          weight: 0.2,
        ),
        const ComponentDelta(
          componentName: 'stress',
          deltaScore: 2,
          weight: 0.15,
        ),
      ];
      final total = IndexDeltaSimulator.combineDeltas(deltas);
      expect(total, closeTo(1.3, 0.01));
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 3. ImpactConfidenceCalculator
  // ═══════════════════════════════════════════════════════════════════════════
  group('ImpactConfidenceCalculator', () {
    test('never returns >= 1.0', () {
      final c = ImpactConfidenceCalculator.compute(
        absCorrelation: 1.0,
        dataDensity: 1.0,
        slopeConsistency: 1.0,
        lowVarianceFactor: 1.0,
      );
      expect(c, lessThan(1.0));
      expect(c, lessThanOrEqualTo(0.99));
    });

    test('dataDensityFromPointCount scales with count', () {
      expect(ImpactConfidenceCalculator.dataDensityFromPointCount(7), 0);
      expect(ImpactConfidenceCalculator.dataDensityFromPointCount(60), 1.0);
      expect(
        ImpactConfidenceCalculator.dataDensityFromPointCount(30),
        inInclusiveRange(0.4, 0.5),
      );
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 4. ImpactEstimatorService — Weight interaction & Output
  // ═══════════════════════════════════════════════════════════════════════════
  group('ImpactEstimatorService', () {
    UHIv2Result mockUhiResult() {
      final subScores = [
        const SubScore(
          dimension: HealthDimension.fitness,
          value: 70,
          confidence: 0.8,
          sourcesUsed: ['workouts'],
        ),
        const SubScore(
          dimension: HealthDimension.sleep,
          value: 65,
          confidence: 0.7,
          sourcesUsed: ['biometrics'],
        ),
        const SubScore(
          dimension: HealthDimension.stress,
          value: 60,
          confidence: 0.6,
          sourcesUsed: ['daily_stress'],
        ),
        const SubScore(
          dimension: HealthDimension.nutrition,
          value: 75,
          confidence: 0.8,
          sourcesUsed: ['nutrition_log'],
        ),
        const SubScore(
          dimension: HealthDimension.strength,
          value: 70,
          confidence: 0.7,
          sourcesUsed: ['workouts'],
        ),
      ];
      return UnifiedHealthIndexEngine.compute(
        profile: HealthGoalProfile.balanced,
        rawSubScores: subScores,
        rangeStart: DateTime.now().subtract(const Duration(days: 7)),
        rangeEnd: DateTime.now(),
      );
    }

    test('filters levers below correlation threshold', () {
      final uhi = mockUhiResult();
      final input = ImpactEstimatorInput(
        uhiResult: uhi,
        leverAnalyses: [
          const LeverAnalysis(
            lever: ActionableLever.increaseSleepDuration,
            correlation: 0.1,
            dataPointCount: 25,
            componentSensitivities: {'sleep': 5},
            targetChangeMagnitude: 0.75,
          ),
        ],
        timeframeDays: 30,
      );
      final results = ImpactEstimatorService.estimate(input);
      expect(results, isEmpty);
    });

    test('filters levers with insufficient data points', () {
      final uhi = mockUhiResult();
      final input = ImpactEstimatorInput(
        uhiResult: uhi,
        leverAnalyses: [
          const LeverAnalysis(
            lever: ActionableLever.increaseSleepDuration,
            correlation: 0.48,
            dataPointCount: 15,
            componentSensitivities: {'sleep': 5},
            targetChangeMagnitude: 0.75,
          ),
        ],
        timeframeDays: 30,
      );
      final results = ImpactEstimatorService.estimate(input);
      expect(results, isEmpty);
    });

    test('returns estimations for valid levers with correct structure', () {
      final uhi = mockUhiResult();
      final input = ImpactEstimatorInput(
        uhiResult: uhi,
        leverAnalyses: [
          const LeverAnalysis(
            lever: ActionableLever.increaseSleepDuration,
            correlation: 0.48,
            dataPointCount: 28,
            componentSensitivities: {'sleep': 5.2, 'stress': 1.5},
            targetChangeMagnitude: 0.75,
          ),
        ],
        timeframeDays: 30,
      );
      final results = ImpactEstimatorService.estimate(input);
      expect(results, hasLength(1));
      expect(results.first.actionType, ActionableLever.increaseSleepDuration);
      expect(results.first.confidence, lessThan(1.0));
      expect(results.first.expectedDeltaIndex.abs(), lessThanOrEqualTo(8));
      expect(results.first.reasoning, isNotEmpty);
      expect(results.first.timeframeDays, 30);
    });

    test('7-day estimates clamped to ±3', () {
      final uhi = mockUhiResult();
      final input = ImpactEstimatorInput(
        uhiResult: uhi,
        leverAnalyses: [
          const LeverAnalysis(
            lever: ActionableLever.increaseSleepDuration,
            correlation: 0.8,
            dataPointCount: 60,
            componentSensitivities: {'sleep': 20, 'stress': 10},
            targetChangeMagnitude: 2.0,
          ),
        ],
        timeframeDays: 7,
      );
      final results = ImpactEstimatorService.estimate(input);
      expect(results.first.expectedDeltaIndex, lessThanOrEqualTo(3));
      expect(results.first.expectedDeltaIndex, greaterThanOrEqualTo(-3));
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 5. ImpactEstimatorDataAdapter — Synthetic fallback
  // ═══════════════════════════════════════════════════════════════════════════
  group('ImpactEstimatorDataAdapter', () {
    test('returns synthetic analyses when no real data provided', () {
      final analyses = ImpactEstimatorDataAdapter.buildLeverAnalyses();
      expect(analyses, isNotEmpty);
      expect(
        analyses.any((a) => a.lever == ActionableLever.increaseSleepDuration),
        isTrue,
      );
      expect(analyses.every((a) => a.correlation.abs() >= 0.25), isTrue);
      expect(analyses.every((a) => a.dataPointCount >= 20), isTrue);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 6. ImpactEstimation — Disclaimer & JSON
  // ═══════════════════════════════════════════════════════════════════════════
  group('ImpactEstimation', () {
    test('disclaimerLabel contains expected text', () {
      expect(ImpactEstimation.disclaimerLabel, contains('historical'));
      expect(ImpactEstimation.disclaimerLabel, contains('Not medical advice'));
    });

    test('confidenceTier categorizes correctly', () {
      const low = ImpactEstimation(
        actionType: ActionableLever.increaseSleepDuration,
        actionTitle: 'Test',
        targetChangeDescription: 'Test',
        expectedDeltaIndex: 2,
        confidence: 0.3,
        reasoning: 'Test',
        timeframeDays: 30,
      );
      expect(low.confidenceTier, 'Low');

      const mod = ImpactEstimation(
        actionType: ActionableLever.increaseSleepDuration,
        actionTitle: 'Test',
        targetChangeDescription: 'Test',
        expectedDeltaIndex: 2,
        confidence: 0.5,
        reasoning: 'Test',
        timeframeDays: 30,
      );
      expect(mod.confidenceTier, 'Moderate');

      const high = ImpactEstimation(
        actionType: ActionableLever.increaseSleepDuration,
        actionTitle: 'Test',
        targetChangeDescription: 'Test',
        expectedDeltaIndex: 2,
        confidence: 0.8,
        reasoning: 'Test',
        timeframeDays: 30,
      );
      expect(high.confidenceTier, 'Moderate-High');
    });
  });
}
