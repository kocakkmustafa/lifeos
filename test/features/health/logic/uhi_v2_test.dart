import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/value_objects/computed_score.dart';
import 'package:lifeos/features/health/domain/services/system_strain_service.dart';
import 'package:lifeos/features/health/domain/services/autonomic_balance_service.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/uhi_v2.dart';

void main() {
  // ═══════════════════════════════════════════════════════════════════════════
  // 1. ConfidenceCalculator Tests
  // ═══════════════════════════════════════════════════════════════════════════
  group('ConfidenceCalculator', () {
    test('compute confidence from three components', () {
      final conf = ConfidenceCalculator.computeConfidence(
        dataCompleteness: 1.0,
        measurementDensity: 1.0,
        sourceQuality: 1.0,
      );
      expect(conf, closeTo(1.0, 0.01));
    });

    test('confidence is 0 when all inputs are 0', () {
      final conf = ConfidenceCalculator.computeConfidence(
        dataCompleteness: 0,
        measurementDensity: 0,
        sourceQuality: 0,
      );
      expect(conf, 0);
    });

    test('correct weighting: data=0.45, density=0.35, source=0.20', () {
      final dataOnly = ConfidenceCalculator.computeConfidence(
        dataCompleteness: 1.0,
        measurementDensity: 0,
        sourceQuality: 0,
      );
      expect(dataOnly, closeTo(0.45, 0.01));

      final densityOnly = ConfidenceCalculator.computeConfidence(
        dataCompleteness: 0,
        measurementDensity: 1.0,
        sourceQuality: 0,
      );
      expect(densityOnly, closeTo(0.35, 0.01));

      final sourceOnly = ConfidenceCalculator.computeConfidence(
        dataCompleteness: 0,
        measurementDensity: 0,
        sourceQuality: 1.0,
      );
      expect(sourceOnly, closeTo(0.20, 0.01));
    });

    test('confidence clamped to [0, 1]', () {
      final conf = ConfidenceCalculator.computeConfidence(
        dataCompleteness: 2.0,
        measurementDensity: 2.0,
        sourceQuality: 2.0,
      );
      expect(conf, 1.0);
    });

    group('Confidence shrinkage', () {
      test('full confidence preserves raw score', () {
        final adj = ConfidenceCalculator.applyShrinkage(90, 1.0);
        expect(adj, closeTo(90, 0.01));
      });

      test('zero confidence yields neutral anchor (70)', () {
        final adj = ConfidenceCalculator.applyShrinkage(90, 0.0);
        expect(adj, closeTo(70, 0.01));
      });

      test('half confidence moves score halfway to anchor', () {
        final adj = ConfidenceCalculator.applyShrinkage(90, 0.5);
        // 70 + 0.5 * (90 - 70) = 70 + 10 = 80
        expect(adj, closeTo(80, 0.01));
      });

      test('low raw score with low confidence moves toward 70 (upward)', () {
        final adj = ConfidenceCalculator.applyShrinkage(30, 0.3);
        // 70 + 0.3 * (30 - 70) = 70 - 12 = 58
        expect(adj, closeTo(58, 0.01));
      });

      test('shrinkage is symmetric around neutral', () {
        final high = ConfidenceCalculator.applyShrinkage(90, 0.5);
        final low = ConfidenceCalculator.applyShrinkage(50, 0.5);
        // high: 70 + 0.5 * 20 = 80
        // low:  70 + 0.5 * (-20) = 60
        expect(high, closeTo(80, 0.01));
        expect(low, closeTo(60, 0.01));
      });
    });

    test('dataCompleteness helper', () {
      expect(ConfidenceCalculator.dataCompleteness(3, 5), closeTo(0.6, 0.01));
      expect(ConfidenceCalculator.dataCompleteness(0, 5), 0);
      expect(ConfidenceCalculator.dataCompleteness(10, 5), 1.0);
    });

    test('measurementDensity helper', () {
      expect(
        ConfidenceCalculator.measurementDensity(5, 7),
        closeTo(0.714, 0.01),
      );
      expect(ConfidenceCalculator.measurementDensity(7, 7), 1.0);
      expect(ConfidenceCalculator.measurementDensity(0, 7), 0);
    });

    test('sourceQuality helper', () {
      final autoOnly = ConfidenceCalculator.sourceQuality(autoFraction: 1.0);
      expect(autoOnly, closeTo(0.85, 0.01));

      final manualConsistent = ConfidenceCalculator.sourceQuality(
        autoFraction: 0,
        isConsistent: true,
      );
      expect(manualConsistent, closeTo(0.80, 0.01));

      final manualInconsistent = ConfidenceCalculator.sourceQuality(
        autoFraction: 0,
        isConsistent: false,
      );
      expect(manualInconsistent, closeTo(0.70, 0.01));
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 2. ScoreNormalizer Tests
  // ═══════════════════════════════════════════════════════════════════════════
  group('ScoreNormalizer', () {
    final fitnessBands = [
      const ScoreBand(threshold: 0, scoreMin: 0, scoreMax: 49),
      const ScoreBand(threshold: 75, scoreMin: 50, scoreMax: 79),
      const ScoreBand(threshold: 150, scoreMin: 80, scoreMax: 99),
      const ScoreBand(threshold: 300, scoreMin: 100, scoreMax: 100),
    ];

    test('piecewise linear: below first band', () {
      final score = ScoreNormalizer.piecewiseLinear(0, fitnessBands);
      expect(score, 0);
    });

    test('piecewise linear: at band boundary', () {
      final score = ScoreNormalizer.piecewiseLinear(75, fitnessBands);
      // At 75, the value matches second band's threshold — its scoreMin is 50
      expect(score, greaterThanOrEqualTo(49));
      expect(score, lessThanOrEqualTo(80));
    });

    test('piecewise linear: above last band', () {
      final score = ScoreNormalizer.piecewiseLinear(400, fitnessBands);
      expect(score, 100);
    });

    test('piecewise linear: midpoint interpolation', () {
      // Midpoint of band [75, 150) maps between [49, 80)
      final score = ScoreNormalizer.piecewiseLinear(112.5, fitnessBands);
      expect(score, greaterThan(49));
      expect(score, lessThan(80));
    });

    group('Baseline deviation', () {
      test('no deviation returns 0', () {
        final mod = ScoreNormalizer.baselineDeviation(
          current: 60,
          baseline: 60,
        );
        expect(mod, 0);
      });

      test('positive deviation with higherIsBetter gives bonus', () {
        final mod = ScoreNormalizer.baselineDeviation(
          current: 72,
          baseline: 60,
          higherIsBetter: true,
          maxBonus: 5,
        );
        expect(mod, greaterThan(0));
        expect(mod, lessThanOrEqualTo(5));
      });

      test('negative deviation with higherIsBetter gives penalty', () {
        final mod = ScoreNormalizer.baselineDeviation(
          current: 40,
          baseline: 60,
          higherIsBetter: true,
          maxPenalty: 10,
        );
        expect(mod, lessThan(0));
        expect(mod, greaterThanOrEqualTo(-10));
      });

      test('higher resting HR (lower is better) gives penalty', () {
        final mod = ScoreNormalizer.baselineDeviation(
          current: 72,
          baseline: 60,
          higherIsBetter: false,
          maxPenalty: 10,
        );
        expect(mod, lessThan(0));
      });

      test('baseline of 0 returns 0 modifier', () {
        final mod = ScoreNormalizer.baselineDeviation(current: 50, baseline: 0);
        expect(mod, 0);
      });
    });

    test('computeBaseline returns median', () {
      expect(
        ScoreNormalizer.computeBaseline([3, 1, 4, 1, 5]),
        closeTo(3, 0.01),
      );
      expect(ScoreNormalizer.computeBaseline([2, 4, 6, 8]), closeTo(5, 0.01));
      expect(ScoreNormalizer.computeBaseline([]), 0);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 3. WeightRedistributor Tests
  // ═══════════════════════════════════════════════════════════════════════════
  group('WeightRedistributor', () {
    test('all dimensions active: weights sum to 1.0', () {
      final result = WeightRedistributor.redistribute(
        profile: HealthGoalProfile.balanced,
        componentConfidences: {for (final d in HealthDimension.values) d: 0.8},
      );
      final sum = result.activeWeights.values.fold(0.0, (a, b) => a + b);
      expect(sum, closeTo(1.0, 0.001));
      expect(result.excludedComponents, isEmpty);
    });

    test('missing one dimension: remaining weights sum to 1.0', () {
      final confs = {for (final d in HealthDimension.values) d: 0.8};
      confs[HealthDimension.cardiometabolic] = 0.0; // No data

      final result = WeightRedistributor.redistribute(
        profile: HealthGoalProfile.balanced,
        componentConfidences: confs,
      );

      final sum = result.activeWeights.values.fold(0.0, (a, b) => a + b);
      expect(sum, closeTo(1.0, 0.001));
      expect(
        result.activeWeights.containsKey(HealthDimension.cardiometabolic),
        false,
      );
      expect(
        result.excludedComponents.containsKey(HealthDimension.cardiometabolic),
        true,
      );
    });

    test('low confidence below threshold excludes component', () {
      final confs = {for (final d in HealthDimension.values) d: 0.8};
      confs[HealthDimension.stress] = 0.10; // Below 0.15 threshold

      final result = WeightRedistributor.redistribute(
        profile: HealthGoalProfile.balanced,
        componentConfidences: confs,
      );

      expect(result.activeWeights.containsKey(HealthDimension.stress), false);
      expect(
        result.excludedComponents.containsKey(HealthDimension.stress),
        true,
      );
    });

    test('goal profiles affect weight distribution', () {
      final confs = {for (final d in HealthDimension.values) d: 0.8};

      final balanced = WeightRedistributor.redistribute(
        profile: HealthGoalProfile.balanced,
        componentConfidences: confs,
      );
      final fatLoss = WeightRedistributor.redistribute(
        profile: HealthGoalProfile.fatLoss,
        componentConfidences: confs,
      );

      // Fat loss should have higher nutrition weight than balanced
      expect(
        fatLoss.activeWeights[HealthDimension.nutrition]!,
        greaterThan(balanced.activeWeights[HealthDimension.nutrition]!),
      );
    });

    test('empty confidences returns empty active weights', () {
      final result = WeightRedistributor.redistribute(
        profile: HealthGoalProfile.balanced,
        componentConfidences: {},
      );
      expect(result.activeWeights, isEmpty);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 4. UnifiedHealthIndexEngine Tests
  // ═══════════════════════════════════════════════════════════════════════════
  group('UnifiedHealthIndexEngine', () {
    List<SubScore> fullScores({double value = 80, double conf = 0.9}) {
      return HealthDimension.values
          .map(
            (d) => SubScore(
              dimension: d,
              value: value,
              confidence: conf,
              explain: ['Test: score is $value'],
              sourcesUsed: ['test_source'],
              guidelineRef: 'Test guideline',
            ),
          )
          .toList();
    }

    test('compute with full high-quality data', () {
      final result = UnifiedHealthIndexEngine.compute(
        profile: HealthGoalProfile.balanced,
        rawSubScores: fullScores(value: 85, conf: 0.95),
        rangeStart: DateTime(2026, 2, 1),
        rangeEnd: DateTime(2026, 2, 8),
      );

      expect(result.totalScore, greaterThan(80));
      expect(result.totalScore, lessThanOrEqualTo(100));
      expect(result.totalConfidence, greaterThan(0.8));
      expect(result.subScores.length, 6);
      expect(result.appliedWeights.length, 6);
      expect(result.explanation.positiveContributors, isNotEmpty);
    });

    test('compute with empty data returns zero', () {
      final result = UnifiedHealthIndexEngine.compute(
        profile: HealthGoalProfile.balanced,
        rawSubScores: [],
        rangeStart: DateTime(2026, 2, 1),
        rangeEnd: DateTime(2026, 2, 8),
      );

      expect(result.totalScore, 0);
      expect(result.totalConfidence, 0);
    });

    test('confidence shrinkage brings low-confidence scores toward 70', () {
      final highConf = UnifiedHealthIndexEngine.compute(
        profile: HealthGoalProfile.balanced,
        rawSubScores: fullScores(value: 40, conf: 0.95),
        rangeStart: DateTime(2026, 2, 1),
        rangeEnd: DateTime(2026, 2, 8),
      );
      final lowConf = UnifiedHealthIndexEngine.compute(
        profile: HealthGoalProfile.balanced,
        rawSubScores: fullScores(value: 40, conf: 0.3),
        rangeStart: DateTime(2026, 2, 1),
        rangeEnd: DateTime(2026, 2, 8),
      );

      // Low confidence should be closer to 70 than high confidence
      expect(
        (lowConf.totalScore - 70).abs(),
        lessThan((highConf.totalScore - 70).abs()),
      );
    });

    test('system strain modifier reduces score when elevated', () {
      final strain = SystemStrainService.compute(
        restingHRCurrent: 75,
        restingHRBaseline: 60,
        hrvCurrent: 30,
        hrvBaseline: 60,
        sleepDebtHours: 10,
        stressScoreInverse: 15,
        currentWeekLoad: 6000,
        previousWeekLoad: 3000,
      );

      final withoutStrain = UnifiedHealthIndexEngine.compute(
        profile: HealthGoalProfile.balanced,
        rawSubScores: fullScores(value: 80, conf: 0.9),
        rangeStart: DateTime(2026, 2, 1),
        rangeEnd: DateTime(2026, 2, 8),
      );
      final withStrain = UnifiedHealthIndexEngine.compute(
        profile: HealthGoalProfile.balanced,
        rawSubScores: fullScores(value: 80, conf: 0.9),
        rangeStart: DateTime(2026, 2, 1),
        rangeEnd: DateTime(2026, 2, 8),
        systemStrain: strain,
      );

      expect(withStrain.totalScore, lessThan(withoutStrain.totalScore));
      expect(withStrain.strainModifier, lessThan(0));
    });

    test('strain modifier is bounded: max -6 pts', () {
      final extremeStrain = SystemStrainService.compute(
        restingHRCurrent: 80,
        restingHRBaseline: 60,
        hrvCurrent: 20,
        hrvBaseline: 60,
        sleepDebtHours: 15,
        stressScoreInverse: 5,
        currentWeekLoad: 10000,
        previousWeekLoad: 3000,
      );

      final result = UnifiedHealthIndexEngine.compute(
        profile: HealthGoalProfile.balanced,
        rawSubScores: fullScores(value: 80, conf: 0.9),
        rangeStart: DateTime(2026, 2, 1),
        rangeEnd: DateTime(2026, 2, 8),
        systemStrain: extremeStrain,
      );

      // Modifier should be in [-6, 0] range (confidence-gated)
      expect(result.strainModifier, greaterThanOrEqualTo(-6));
      expect(result.strainModifier, lessThanOrEqualTo(0));
    });

    test('autonomic modifier: recovery dominant adds small bonus', () {
      final balance = AutonomicBalanceService.detect(
        hrvValues: [40, 42, 44, 46, 48, 50, 52, 55, 58, 60, 62, 65, 68, 70],
        stressScore: 80,
        sleepAvgHours: 8.0,
      );

      final result = UnifiedHealthIndexEngine.compute(
        profile: HealthGoalProfile.balanced,
        rawSubScores: fullScores(value: 75, conf: 0.9),
        rangeStart: DateTime(2026, 2, 1),
        rangeEnd: DateTime(2026, 2, 8),
        autonomicBalance: balance,
      );

      expect(result.autonomicModifier, greaterThan(0));
      expect(result.autonomicModifier, lessThanOrEqualTo(2));
    });

    test('autonomic modifier: sympathetic elevated reduces score slightly', () {
      final balance = AutonomicBalanceService.detect(
        hrvValues: [65, 63, 60, 58, 55, 52, 48, 45, 42, 40, 38, 36, 34, 32],
        stressScore: 25,
        sleepAvgHours: 5.5,
      );

      final result = UnifiedHealthIndexEngine.compute(
        profile: HealthGoalProfile.balanced,
        rawSubScores: fullScores(value: 75, conf: 0.9),
        rangeStart: DateTime(2026, 2, 1),
        rangeEnd: DateTime(2026, 2, 8),
        autonomicBalance: balance,
      );

      expect(result.autonomicModifier, lessThan(0));
      expect(result.autonomicModifier, greaterThanOrEqualTo(-2));
    });

    test('backward compatibility: toComputedHealthScore', () {
      final result = UnifiedHealthIndexEngine.compute(
        profile: HealthGoalProfile.balanced,
        rawSubScores: fullScores(value: 75, conf: 0.85),
        rangeStart: DateTime(2026, 2, 1),
        rangeEnd: DateTime(2026, 2, 8),
      );

      final compat = result.toComputedHealthScore();
      expect(compat.totalScore, result.totalScore);
      expect(compat.totalConfidence, result.totalConfidence);
      expect(compat.profile, result.profile);
      expect(compat.subScores.length, result.subScores.length);
      expect(compat.explain, isNotEmpty);
    });
  });

  // ═══════════════════════════════════════════════════════════════════════════
  // 5. ExplanationBuilder Tests
  // ═══════════════════════════════════════════════════════════════════════════
  group('ExplanationBuilder', () {
    test('generates positive and negative contributors', () {
      final result = UnifiedHealthIndexEngine.compute(
        profile: HealthGoalProfile.balanced,
        rawSubScores: [
          const SubScore(
            dimension: HealthDimension.fitness,
            value: 95,
            confidence: 0.9,
            explain: ['EqMin 280 — exceeds WHO target'],
            guidelineRef: 'WHO Physical Activity Guidelines',
          ),
          const SubScore(
            dimension: HealthDimension.sleep,
            value: 40,
            confidence: 0.8,
            explain: ['7-day avg 5.5h — below 7h AASM guideline'],
            guidelineRef: 'AASM Sleep Duration',
          ),
          const SubScore(
            dimension: HealthDimension.nutrition,
            value: 75,
            confidence: 0.7,
            explain: ['Calorie compliance 92%'],
          ),
          const SubScore(
            dimension: HealthDimension.stress,
            value: 60,
            confidence: 0.65,
            explain: ['PSS-10 moderate'],
          ),
          const SubScore(
            dimension: HealthDimension.strength,
            value: 85,
            confidence: 0.9,
            explain: ['3 training days this week'],
            guidelineRef: 'WHO Strength Guideline',
          ),
        ],
        rangeStart: DateTime(2026, 2, 1),
        rangeEnd: DateTime(2026, 2, 8),
      );

      final explain = result.explanation;
      expect(explain.positiveContributors, isNotEmpty);
      expect(explain.negativeContributors, isNotEmpty);

      // Fitness (95) should be a positive contributor
      expect(
        explain.positiveContributors.any(
          (c) => c.dimension == HealthDimension.fitness,
        ),
        true,
      );

      // Sleep (40) should be a negative contributor
      expect(
        explain.negativeContributors.any(
          (c) => c.dimension == HealthDimension.sleep,
        ),
        true,
      );
    });

    test('action suggestions reference weakest areas', () {
      final result = UnifiedHealthIndexEngine.compute(
        profile: HealthGoalProfile.balanced,
        rawSubScores: [
          const SubScore(
            dimension: HealthDimension.fitness,
            value: 30,
            confidence: 0.9,
            explain: ['Low activity'],
          ),
          const SubScore(
            dimension: HealthDimension.sleep,
            value: 90,
            confidence: 0.9,
            explain: ['Great sleep'],
          ),
        ],
        rangeStart: DateTime(2026, 2, 1),
        rangeEnd: DateTime(2026, 2, 8),
      );

      expect(result.explanation.actionSuggestions, isNotEmpty);
      expect(
        result.explanation.actionSuggestions.any(
          (a) => a.contains('150') || a.contains('WHO'),
        ),
        true,
      );
    });

    test('toFlatExplain produces backward-compatible text', () {
      final result = UnifiedHealthIndexEngine.compute(
        profile: HealthGoalProfile.longevity,
        rawSubScores: [
          const SubScore(
            dimension: HealthDimension.fitness,
            value: 80,
            confidence: 0.9,
          ),
        ],
        rangeStart: DateTime(2026, 2, 1),
        rangeEnd: DateTime(2026, 2, 8),
      );

      final flat = result.explanation.toFlatExplain();
      expect(flat.first, contains('Longevity'));
      expect(flat.any((l) => l.contains('Overall')), true);
    });

    test('data quality summary reflects missing components', () {
      final result = UnifiedHealthIndexEngine.compute(
        profile: HealthGoalProfile.balanced,
        rawSubScores: [
          const SubScore(
            dimension: HealthDimension.fitness,
            value: 80,
            confidence: 0.9,
          ),
        ],
        rangeStart: DateTime(2026, 2, 1),
        rangeEnd: DateTime(2026, 2, 8),
      );

      expect(result.explanation.dataQuality.activeDimensions, 1);
      expect(result.explanation.dataQuality.missingComponents.length, 5);
    });

    test('trend notes include strain modifier when significant', () {
      final strain = SystemStrainService.compute(
        restingHRCurrent: 72,
        restingHRBaseline: 60,
        hrvCurrent: 35,
        hrvBaseline: 60,
        sleepDebtHours: 8,
        stressScoreInverse: 20,
        currentWeekLoad: 5000,
        previousWeekLoad: 3000,
      );

      final result = UnifiedHealthIndexEngine.compute(
        profile: HealthGoalProfile.balanced,
        rawSubScores: [
          const SubScore(
            dimension: HealthDimension.fitness,
            value: 80,
            confidence: 0.9,
          ),
        ],
        rangeStart: DateTime(2026, 2, 1),
        rangeEnd: DateTime(2026, 2, 8),
        systemStrain: strain,
      );

      expect(result.explanation.trendNotes, isNotEmpty);
      expect(result.explanation.trendNotes.first, contains('strain'));
    });
  });
}
