import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/weight_redistributor.dart';

/// Professional explanation tree for UHIv2 "Why?" feature.
///
/// Generates a structured breakdown of:
/// - Total score with confidence
/// - Top 3 positive contributors
/// - Top 3 negative contributors
/// - Data quality summary
/// - Trend notes (strain/autonomic modifiers)
/// - Safe behavioral action suggestions
class ExplanationBuilder {
  ExplanationBuilder._();

  /// Build a complete explanation tree from UHIv2 computation results.
  static UHIv2Explanation build({
    required double totalScore,
    required double totalConfidence,
    required Map<HealthDimension, ComponentResult> componentResults,
    required RedistributionResult redistribution,
    required double strainModifier,
    required double strainConfidence,
    required double autonomicModifier,
    required double autonomicConfidence,
    required HealthGoalProfile profile,
  }) {
    // Sort components by contribution (weight * adjusted score)
    final sorted = componentResults.entries.toList()
      ..sort((a, b) {
        final contribA =
            (redistribution.activeWeights[a.key] ?? 0) * a.value.adjustedScore;
        final contribB =
            (redistribution.activeWeights[b.key] ?? 0) * b.value.adjustedScore;
        return contribB.compareTo(contribA);
      });

    // Top positive contributors (score >= 70)
    final positives = sorted
        .where((e) => e.value.adjustedScore >= 70)
        .take(3)
        .map(
          (e) => ContributorNote(
            dimension: e.key,
            score: e.value.adjustedScore,
            rawScore: e.value.rawScore,
            confidence: e.value.confidence,
            weight: redistribution.activeWeights[e.key] ?? 0,
            reasons: e.value.reasons,
            isPositive: true,
          ),
        )
        .toList();

    // Top negative contributors (score < 60)
    final negatives = sorted.reversed
        .where((e) => e.value.adjustedScore < 60)
        .take(3)
        .map(
          (e) => ContributorNote(
            dimension: e.key,
            score: e.value.adjustedScore,
            rawScore: e.value.rawScore,
            confidence: e.value.confidence,
            weight: redistribution.activeWeights[e.key] ?? 0,
            reasons: e.value.reasons,
            isPositive: false,
          ),
        )
        .toList();

    // Data quality summary
    final activeCount = redistribution.activeWeights.length;
    final totalCount = HealthDimension.values.length;
    final avgConfidence = componentResults.values.isEmpty
        ? 0.0
        : componentResults.values.fold(0.0, (sum, cr) => sum + cr.confidence) /
              componentResults.values.length;

    final dataQuality = DataQualitySummary(
      activeDimensions: activeCount,
      totalDimensions: totalCount,
      averageConfidence: avgConfidence,
      missingComponents: redistribution.excludedComponents,
    );

    // Trend notes
    final trendNotes = <String>[];
    if (strainModifier.abs() > 0.5) {
      trendNotes.add(
        'System strain modifier: ${strainModifier > 0 ? "+" : ""}${strainModifier.toStringAsFixed(1)} pts '
        '(confidence: ${(strainConfidence * 100).toStringAsFixed(0)}%)',
      );
    }
    if (autonomicModifier.abs() > 0.5) {
      trendNotes.add(
        'Autonomic balance modifier: ${autonomicModifier > 0 ? "+" : ""}${autonomicModifier.toStringAsFixed(1)} pts '
        '(confidence: ${(autonomicConfidence * 100).toStringAsFixed(0)}%)',
      );
    }

    // Safe action suggestions based on weakest areas
    final actions = _generateActions(negatives, dataQuality);

    return UHIv2Explanation(
      totalScore: totalScore,
      totalConfidence: totalConfidence,
      profile: profile,
      positiveContributors: positives,
      negativeContributors: negatives,
      dataQuality: dataQuality,
      trendNotes: trendNotes,
      actionSuggestions: actions,
    );
  }

  static List<String> _generateActions(
    List<ContributorNote> negatives,
    DataQualitySummary quality,
  ) {
    final actions = <String>[];

    for (final neg in negatives.take(2)) {
      switch (neg.dimension) {
        case HealthDimension.fitness:
          actions.add(
            'Aim for 150+ min moderate activity per week (WHO guideline)',
          );
          break;
        case HealthDimension.strength:
          actions.add(
            'Target 2+ strength training days per week (WHO guideline)',
          );
          break;
        case HealthDimension.sleep:
          actions.add('Prioritize 7+ hours sleep per night (AASM guideline)');
          break;
        case HealthDimension.nutrition:
          actions.add('Review calorie and macro targets for better compliance');
          break;
        case HealthDimension.stress:
          actions.add(
            'Consider breathwork or meditation; review your daily stress records',
          );
          break;
        case HealthDimension.cardiometabolic:
          actions.add(
            'Continue regular monitoring; discuss trends with provider',
          );
          break;
      }
    }

    if (quality.averageConfidence < 0.5) {
      actions.add(
        'Log data more consistently to improve score accuracy and confidence',
      );
    }

    if (quality.missingComponents.isNotEmpty) {
      actions.add(
        '${quality.missingComponents.length} dimension(s) excluded — '
        'add data to unlock full Health Index',
      );
    }

    return actions;
  }
}

/// Complete UHIv2 explanation tree.
class UHIv2Explanation {
  final double totalScore;
  final double totalConfidence;
  final HealthGoalProfile profile;
  final List<ContributorNote> positiveContributors;
  final List<ContributorNote> negativeContributors;
  final DataQualitySummary dataQuality;
  final List<String> trendNotes;
  final List<String> actionSuggestions;

  const UHIv2Explanation({
    required this.totalScore,
    required this.totalConfidence,
    required this.profile,
    required this.positiveContributors,
    required this.negativeContributors,
    required this.dataQuality,
    required this.trendNotes,
    required this.actionSuggestions,
  });

  /// Flat list of all explanation lines for backward compatibility.
  List<String> toFlatExplain() {
    final lines = <String>[];
    lines.add('Profile: ${profile.label}');
    lines.add(
      'Overall: ${totalScore.toStringAsFixed(0)}/100 '
      '(confidence: ${(totalConfidence * 100).toStringAsFixed(0)}%)',
    );

    if (positiveContributors.isNotEmpty) {
      lines.add('— Strengths:');
      for (final c in positiveContributors) {
        lines.add(
          '  ${c.dimension.name}: ${c.score.toStringAsFixed(0)}/100'
          '${c.reasons.isNotEmpty ? " — ${c.reasons.first}" : ""}',
        );
      }
    }

    if (negativeContributors.isNotEmpty) {
      lines.add('— Needs attention:');
      for (final c in negativeContributors) {
        lines.add(
          '  ${c.dimension.name}: ${c.score.toStringAsFixed(0)}/100'
          '${c.reasons.isNotEmpty ? " — ${c.reasons.first}" : ""}',
        );
      }
    }

    if (trendNotes.isNotEmpty) {
      lines.add('— Trend modifiers:');
      lines.addAll(trendNotes.map((n) => '  $n'));
    }

    lines.add(
      'Data: ${dataQuality.activeDimensions}/${dataQuality.totalDimensions} dimensions active, '
      'avg confidence ${(dataQuality.averageConfidence * 100).toStringAsFixed(0)}%',
    );

    return lines;
  }
}

/// A single contributor note (positive or negative).
class ContributorNote {
  final HealthDimension dimension;
  final double score;
  final double rawScore;
  final double confidence;
  final double weight;
  final List<String> reasons;
  final bool isPositive;

  const ContributorNote({
    required this.dimension,
    required this.score,
    required this.rawScore,
    required this.confidence,
    required this.weight,
    required this.reasons,
    required this.isPositive,
  });
}

/// Data quality summary for the explanation tree.
class DataQualitySummary {
  final int activeDimensions;
  final int totalDimensions;
  final double averageConfidence;
  final Map<HealthDimension, String> missingComponents;

  const DataQualitySummary({
    required this.activeDimensions,
    required this.totalDimensions,
    required this.averageConfidence,
    required this.missingComponents,
  });
}

/// Per-component result used by the explanation builder.
class ComponentResult {
  final double rawScore;
  final double adjustedScore;
  final double confidence;
  final List<String> reasons;
  final String guidelineRef;

  const ComponentResult({
    required this.rawScore,
    required this.adjustedScore,
    required this.confidence,
    required this.reasons,
    this.guidelineRef = '',
  });
}
