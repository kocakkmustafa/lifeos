import 'dart:math';

import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/value_objects/computed_score.dart';
import 'package:lifeos/features/health/domain/services/system_strain_service.dart';
import 'package:lifeos/features/health/domain/services/autonomic_balance_service.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/confidence_calculator.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/weight_redistributor.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/explanation_builder.dart';

/// Unified Health Index v2 (UHIv2) Engine.
///
/// A single mathematically consistent model that:
/// - Uses evidence-based thresholds (WHO/AASM/ADA/CDC) where available
/// - Uses baseline trend only where no universal thresholds exist (HRV, etc.)
/// - Gracefully handles missing data and low measurement frequency
/// - Applies confidence-aware shrinkage toward neutral (70)
/// - Uses SystemStrain and AutonomicBalance as safe modifiers
/// - Outputs: total score 0-100 + subscore vector + confidence + explanation tree
///
/// No speculative medicine. No biological age. Trend-only modules remain separate.
class UnifiedHealthIndexEngine {
  UnifiedHealthIndexEngine._();

  /// Compute the Unified Health Index v2.
  ///
  /// [rawSubScores]: raw subscores from individual evidence-based services.
  ///   Each SubScore carries: dimension, value (0-100), confidence (0-1),
  ///   explain, sourcesUsed, guidelineRef.
  ///
  /// [profile]: selected health goal profile for weight distribution.
  ///
  /// [systemStrain]: optional System Strain result for modifier.
  /// [autonomicBalance]: optional Autonomic Balance state for modifier.
  ///
  /// Returns [UHIv2Result] with complete scoring, confidence, and explanation.
  static UHIv2Result compute({
    required HealthGoalProfile profile,
    required List<SubScore> rawSubScores,
    required DateTime rangeStart,
    required DateTime rangeEnd,
    SystemStrainScore? systemStrain,
    AutonomicBalanceState? autonomicBalance,
  }) {
    if (rawSubScores.isEmpty) {
      return UHIv2Result(
        computedAt: DateTime.now(),
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
        profile: profile,
        totalScore: 0,
        totalConfidence: 0,
        subScores: {},
        adjustedSubScores: {},
        appliedWeights: {},
        strainModifier: 0,
        autonomicModifier: 0,
        explanation: UHIv2Explanation(
          totalScore: 0,
          totalConfidence: 0,
          profile: profile,
          positiveContributors: [],
          negativeContributors: [],
          dataQuality: const DataQualitySummary(
            activeDimensions: 0,
            totalDimensions: 6,
            averageConfidence: 0,
            missingComponents: {},
          ),
          trendNotes: [],
          actionSuggestions: [
            'Start tracking health data to build your index.',
          ],
        ),
      );
    }

    // ── Step 1: Build raw score + confidence map ──
    final rawMap = <HealthDimension, SubScore>{};
    final confidenceMap = <HealthDimension, double>{};

    for (final sub in rawSubScores) {
      rawMap[sub.dimension] = sub;
      confidenceMap[sub.dimension] = sub.confidence;
    }

    // ── Step 2: Weight redistribution ──
    final redistribution = WeightRedistributor.redistribute(
      profile: profile,
      componentConfidences: confidenceMap,
    );

    // ── Step 3: Confidence shrinkage ──
    final adjustedScores = <HealthDimension, double>{};
    final componentResults = <HealthDimension, ComponentResult>{};

    for (final dim in redistribution.activeWeights.keys) {
      final sub = rawMap[dim]!;
      final adjusted = ConfidenceCalculator.applyShrinkage(
        sub.value,
        sub.confidence,
      );
      adjustedScores[dim] = adjusted;

      componentResults[dim] = ComponentResult(
        rawScore: sub.value,
        adjustedScore: adjusted,
        confidence: sub.confidence,
        reasons: sub.explain,
        guidelineRef: sub.guidelineRef,
      );
    }

    // ── Step 4: Compute weighted total ──
    double weightedSum = 0;
    for (final entry in redistribution.activeWeights.entries) {
      final dim = entry.key;
      final weight = entry.value;
      weightedSum += weight * (adjustedScores[dim] ?? 70);
    }
    double uhiTotal = weightedSum.clamp(0, 100);

    // ── Step 5: System Strain modifier ──
    double strainMod = 0;
    double strainConf = 0;
    if (systemStrain != null) {
      strainConf = _strainConfidence(systemStrain);
      strainMod = _computeStrainModifier(systemStrain.finalScore);
      uhiTotal = (uhiTotal + strainConf * strainMod).clamp(0, 100);
    }

    // ── Step 6: Autonomic Balance modifier ──
    double autoMod = 0;
    double autoConf = 0;
    if (autonomicBalance != null) {
      autoConf = _autonomicConfidence(autonomicBalance);
      autoMod = _computeAutonomicModifier(autonomicBalance.state);
      uhiTotal = (uhiTotal + autoConf * autoMod).clamp(0, 100);
    }

    // ── Step 7: Total confidence ──
    final totalConfidence = _computeTotalConfidence(
      componentResults,
      redistribution,
    );

    // ── Step 8: Explanation tree ──
    final explanation = ExplanationBuilder.build(
      totalScore: uhiTotal,
      totalConfidence: totalConfidence,
      componentResults: componentResults,
      redistribution: redistribution,
      strainModifier: strainConf * strainMod,
      strainConfidence: strainConf,
      autonomicModifier: autoConf * autoMod,
      autonomicConfidence: autoConf,
      profile: profile,
    );

    // ── Build backward-compatible maps ──
    final subScoreMap = <HealthDimension, SubScore>{};
    final adjustedSubScoreMap = <HealthDimension, double>{};
    for (final dim in redistribution.activeWeights.keys) {
      subScoreMap[dim] = rawMap[dim]!;
      adjustedSubScoreMap[dim] = adjustedScores[dim]!;
    }

    return UHIv2Result(
      computedAt: DateTime.now(),
      rangeStart: rangeStart,
      rangeEnd: rangeEnd,
      profile: profile,
      totalScore: uhiTotal,
      totalConfidence: totalConfidence,
      subScores: subScoreMap,
      adjustedSubScores: adjustedSubScoreMap,
      appliedWeights: redistribution.activeWeights,
      strainModifier: strainConf * strainMod,
      autonomicModifier: autoConf * autoMod,
      explanation: explanation,
    );
  }

  /// Strain modifier: sigmoid-based, in [-6, 0].
  ///
  /// mod_strain = -6 * sigmoid((Strain - 60) / 10)
  /// Near 0 when strain is low, approaches -6 when strain is high.
  static double _computeStrainModifier(double strainScore) {
    final x = (strainScore - 60) / 10;
    final sig = 1 / (1 + exp(-x));
    return -6 * sig;
  }

  /// Autonomic modifier: small discrete effects.
  ///
  /// RecoveryDominant: +2, Balanced: 0, SympatheticElevated: -2
  static double _computeAutonomicModifier(AutonomicState state) {
    switch (state) {
      case AutonomicState.recoveryDominant:
        return 2.0;
      case AutonomicState.balanced:
        return 0.0;
      case AutonomicState.sympatheticElevated:
        return -2.0;
    }
  }

  /// Estimate confidence for system strain data.
  static double _strainConfidence(SystemStrainScore strain) {
    if (strain.contributingFactors.isEmpty && strain.finalScore < 10) {
      return 0.3;
    }
    return 0.7;
  }

  /// Estimate confidence for autonomic balance data.
  static double _autonomicConfidence(AutonomicBalanceState balance) {
    if (balance.hrvTrend.abs() < 1 &&
        balance.state == AutonomicState.balanced) {
      return 0.4;
    }
    return 0.65;
  }

  /// Compute weighted mean total confidence.
  static double _computeTotalConfidence(
    Map<HealthDimension, ComponentResult> components,
    RedistributionResult redistribution,
  ) {
    if (components.isEmpty) return 0;
    double sumWeightedConf = 0;
    double sumWeights = 0;
    for (final entry in components.entries) {
      final weight = redistribution.activeWeights[entry.key] ?? 0;
      sumWeightedConf += weight * entry.value.confidence;
      sumWeights += weight;
    }
    return sumWeights > 0 ? (sumWeightedConf / sumWeights).clamp(0.0, 1.0) : 0;
  }
}

/// Complete UHIv2 result.
class UHIv2Result {
  final DateTime computedAt;
  final DateTime rangeStart;
  final DateTime rangeEnd;
  final HealthGoalProfile profile;

  /// Final total score in [0, 100] after all adjustments.
  final double totalScore;

  /// Weighted mean confidence across active components.
  final double totalConfidence;

  /// Raw subscores by dimension.
  final Map<HealthDimension, SubScore> subScores;

  /// Confidence-adjusted subscores by dimension.
  final Map<HealthDimension, double> adjustedSubScores;

  /// Active weights after redistribution (sum to 1.0).
  final Map<HealthDimension, double> appliedWeights;

  /// System Strain modifier applied (negative or zero).
  final double strainModifier;

  /// Autonomic Balance modifier applied.
  final double autonomicModifier;

  /// Full explanation tree.
  final UHIv2Explanation explanation;

  const UHIv2Result({
    required this.computedAt,
    required this.rangeStart,
    required this.rangeEnd,
    required this.profile,
    required this.totalScore,
    required this.totalConfidence,
    required this.subScores,
    required this.adjustedSubScores,
    required this.appliedWeights,
    required this.strainModifier,
    required this.autonomicModifier,
    required this.explanation,
  });

  /// The score of [dim] as every screen shows it, or null when none may be
  /// shown: the confidence limit of [WeightRedistributor] left it out.
  int? scoreOf(HealthDimension dim) => adjustedSubScores[dim]?.toInt();

  /// Convert to backward-compatible ComputedHealthScore.
  ComputedHealthScore toComputedHealthScore() {
    return ComputedHealthScore(
      computedAt: computedAt,
      rangeStart: rangeStart,
      rangeEnd: rangeEnd,
      profile: profile,
      subScores: subScores,
      appliedWeights: appliedWeights,
      totalScore: totalScore,
      totalConfidence: totalConfidence,
      explain: explanation.toFlatExplain(),
    );
  }
}
