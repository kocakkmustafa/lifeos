import 'package:lifeos/features/health/domain/value_objects/computed_score.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';

/// App-specific stress tracking heuristic using self-reported inputs.
///
/// Primary metric: PSS-10 (Perceived Stress Scale).
///   PSS total range: 0-40; no clinical score categories are assigned.
///   Inverse normalization to 0..100 health score:
///     PSS 0   → app score 100
///     PSS 40  → app score 0
///   This normalization and its weights are not clinical validation.
///
/// Secondary: daily quick stress input (0..10).
///   Used only if PSS is unavailable or to refine weekly trend.
///
/// Behavioral modifier: breathwork/meditation sessions.
///   Up to +5 cap (behavioral indicator, not medical).
///
/// Reference: Cohen, S., Kamarck, T., & Mermelstein, R. (1983).
class StressScoreService {
  StressScoreService._();

  /// Compute stress subscore.
  ///
  /// [latestPSS]: most recent PSS-10 result (preferred primary metric)
  /// [dailyQuickStressValues]: list of daily 0..10 self-reported stress levels
  /// [breathworkSessionsThisWeek]: count of breathwork/meditation sessions
  static SubScore compute({
    PSS10Result? latestPSS,
    List<double> dailyQuickStressValues = const [],
    int breathworkSessionsThisWeek = 0,
    List<String> sources = const [],
  }) {
    final explain = <String>[];
    final usedSources = <String>[...sources];
    double score;
    double confidence;

    if (latestPSS != null) {
      // Preserve the existing app heuristic; it is not a clinical assessment.
      // Invert: PSS 0 → 100, PSS 40 → 0
      score = ((40 - latestPSS.totalScore) / 40.0 * 100)
          .clamp(0, 100)
          .toDouble();
      confidence = 0.9; // Existing heuristic weight, not measured accuracy.

      explain.add('PSS-10 total: ${latestPSS.totalScore}/40 (self-report)');

      // If daily quick values also exist, use them to refine
      if (dailyQuickStressValues.isNotEmpty) {
        final dailyAvg =
            dailyQuickStressValues.fold(0.0, (a, b) => a + b) /
            dailyQuickStressValues.length;
        // Convert 0-10 scale to 0-100 (inverted)
        final dailyScore = ((10 - dailyAvg) / 10.0 * 100)
            .clamp(0, 100)
            .toDouble();
        // Blend: 70% PSS, 30% daily for recent context
        score = score * 0.7 + dailyScore * 0.3;
        explain.add(
          'Daily stress avg: ${dailyAvg.toStringAsFixed(1)}/10 (blended with PSS)',
        );
      }
    } else if (dailyQuickStressValues.isNotEmpty) {
      // No PSS available; use daily quick input as fallback
      final dailyAvg =
          dailyQuickStressValues.fold(0.0, (a, b) => a + b) /
          dailyQuickStressValues.length;
      score = ((10 - dailyAvg) / 10.0 * 100).clamp(0, 100).toDouble();
      confidence = 0.5; // Single-item self-report, lower confidence

      explain.add(
        'Daily stress avg: ${dailyAvg.toStringAsFixed(1)}/10 (no PSS-10 available)',
      );
      explain.add('Track self-reported stress with daily quick entries');
    } else {
      return const SubScore(
        dimension: HealthDimension.stress,
        value: 50,
        confidence: 0,
        explain: [
          'No stress data available. Log daily stress when you want to track it.',
        ],
        guidelineRef: 'PSS-10 (Cohen, Kamarck & Mermelstein, 1983)',
      );
    }

    // Breathwork/meditation behavioral modifier (+5 cap)
    if (breathworkSessionsThisWeek > 0) {
      final bonus = (breathworkSessionsThisWeek / 5.0 * 5).clamp(0.0, 5.0);
      score = (score + bonus).clamp(0, 100).toDouble();
      explain.add(
        'Breathwork/meditation: $breathworkSessionsThisWeek sessions (+${bonus.toStringAsFixed(1)} behavioral bonus)',
      );
    }

    return SubScore(
      dimension: HealthDimension.stress,
      value: score.clamp(0, 100).toDouble(),
      confidence: confidence,
      explain: explain,
      sourcesUsed: usedSources,
      guidelineRef: 'PSS-10 (Cohen, Kamarck & Mermelstein, 1983)',
    );
  }
}
