// Pure product-domain test candidates. UNRUN; no clinical validation inferred.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/services/stress_score_service.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/explanation_builder.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/weight_redistributor.dart';

void main() {
  test(
    'daily-only explanation directs to available daily entries with unchanged score',
    () {
      final score = StressScoreService.compute(
        dailyQuickStressValues: const [2, 4],
      );
      expect(score.value, 70);
      expect(score.confidence, 0.5);
      expect(score.explain, [
        'Daily stress avg: 3.0/10 (no PSS-10 available)',
        'Track self-reported stress with daily quick entries',
      ]);
      expect(score.explain.join(' '), isNot(contains('PSS-10 can be used')));
    },
  );

  test(
    'empty explanation does not invite collection and retains the neutral heuristic',
    () {
      final score = StressScoreService.compute();
      expect(score.value, 50);
      expect(score.confidence, 0);
      expect(score.explain, [
        'No stress data available. Log daily stress when you want to track it.',
      ]);
      expect(score.explain.join(' '), isNot(contains('Complete PSS-10')));
    },
  );

  test('stress action suggestion no longer invites a paused questionnaire', () {
    final explanation = ExplanationBuilder.build(
      totalScore: 40,
      totalConfidence: 0.5,
      componentResults: const {
        HealthDimension.stress: ComponentResult(
          rawScore: 40,
          adjustedScore: 40,
          confidence: 0.5,
          reasons: ['synthetic existing daily record'],
        ),
      },
      redistribution: const RedistributionResult(
        activeWeights: {HealthDimension.stress: 1},
        excludedComponents: {},
      ),
      strainModifier: 0,
      strainConfidence: 0,
      autonomicModifier: 0,
      autonomicConfidence: 0,
      profile: HealthGoalProfile.balanced,
    );
    expect(explanation.actionSuggestions, [
      'Consider breathwork or meditation; review your daily stress records',
    ]);
    expect(
      explanation.negativeContributors.single.dimension,
      HealthDimension.stress,
    );
    expect(explanation.negativeContributors.single.rawScore, 40);
    expect(explanation.totalScore, 40);
    expect(explanation.totalConfidence, 0.5);
    expect(explanation.actionSuggestions.join(' '), isNot(contains('PSS-10')));
  });
}
