import 'package:lifeos/features/health/domain/value_objects/computed_score.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';

/// Evidence-based Sleep/Recovery scoring using AASM guidelines.
///
/// AASM (American Academy of Sleep Medicine) recommendation:
/// Adults should sleep 7 or more hours per night on a regular basis.
///
/// Scoring (7-day rolling average of sleep duration):
///   avgHours >= 8.0  → 95..100
///   7.0..7.9         → 80..94
///   6.0..6.9         → 50..79
///   < 6.0            → 0..49
///
/// PSQI modifier (monthly, if available):
///   Good (<=5) → +0..+5
///   Poor (>5)  → -0..-10
///
/// HRV/Resting HR: baseline trend only (no universal thresholds).
///   Uses 21-day median as personal baseline.
///   Negative deviation reduces Recovery by up to -10.
class SleepScoreService {
  SleepScoreService._();

  /// Compute sleep/recovery subscore.
  ///
  /// [sleepDurationsHours]: list of nightly sleep durations (hours) over recent period
  /// [psqiResult]: optional PSQI questionnaire result
  /// [recentHRVValues]: recent HRV values (ms) for baseline trend
  /// [recentRestingHR]: recent resting HR values (bpm) for baseline trend
  static SubScore compute({
    required List<double> sleepDurationsHours,
    PSQIResult? psqiResult,
    List<double> recentHRVValues = const [],
    List<double> recentRestingHR = const [],
    List<String> sources = const [],
  }) {
    final explain = <String>[];

    if (sleepDurationsHours.isEmpty) {
      return const SubScore(
        dimension: HealthDimension.sleep,
        value: 50,
        confidence: 0,
        explain: ['No sleep data available'],
        guidelineRef: 'AASM Sleep Duration Recommendations 2015',
      );
    }

    // Use 7-day rolling average (or fewer if less data)
    final recentDurations = sleepDurationsHours.length > 7
        ? sleepDurationsHours.sublist(sleepDurationsHours.length - 7)
        : sleepDurationsHours;
    final avgHours =
        recentDurations.fold(0.0, (a, b) => a + b) / recentDurations.length;

    // AASM-based scoring
    double score;
    if (avgHours >= 8.0) {
      // Map 8.0..9.0 → 95..100 (cap at 9h for scoring purposes)
      score = 95 + ((avgHours - 8.0).clamp(0, 1) * 5);
      explain.add(
          'Exceeds AASM recommendation: ${avgHours.toStringAsFixed(1)}h avg (target: 7+)');
    } else if (avgHours >= 7.0) {
      // Map 7.0..7.9 → 80..94
      score = 80 + (avgHours - 7.0) / 1.0 * 14;
      explain.add(
          'Meets AASM recommendation: ${avgHours.toStringAsFixed(1)}h avg');
    } else if (avgHours >= 6.0) {
      // Map 6.0..6.9 → 50..79
      score = 50 + (avgHours - 6.0) / 1.0 * 29;
      explain.add(
          'Below AASM minimum: ${avgHours.toStringAsFixed(1)}h avg (need 7+)');
    } else {
      // Map 0..5.9 → 0..49
      score = (avgHours / 6.0 * 49).clamp(0, 49).toDouble();
      explain.add(
          'Well below AASM minimum: ${avgHours.toStringAsFixed(1)}h avg (need 7+)');
    }

    // PSQI modifier (optional validated scale)
    if (psqiResult != null) {
      if (psqiResult.isGoodSleepQuality) {
        final bonus = ((5 - psqiResult.globalScore) / 5.0 * 5).clamp(0.0, 5.0);
        score = (score + bonus).clamp(0, 100).toDouble();
        explain.add(
            'PSQI good quality (score: ${psqiResult.globalScore}/21): +${bonus.toStringAsFixed(1)}');
      } else {
        final penalty =
            ((psqiResult.globalScore - 5) / 16.0 * 10).clamp(0.0, 10.0);
        score = (score - penalty).clamp(0, 100).toDouble();
        explain.add(
            'PSQI poor quality (score: ${psqiResult.globalScore}/21): -${penalty.toStringAsFixed(1)}');
      }
    }

    // HRV baseline trend (personal baseline, no universal thresholds)
    if (recentHRVValues.length >= 7) {
      final sorted = [...recentHRVValues]..sort();
      final baseline = _median(sorted);
      final recent = recentHRVValues.last;
      final deviationPct =
          baseline > 0 ? (recent - baseline) / baseline * 100 : 0.0;

      if (deviationPct < -15) {
        final penalty = (deviationPct.abs() / 30 * 10).clamp(0.0, 10.0);
        score = (score - penalty).clamp(0, 100).toDouble();
        explain.add(
            'HRV below personal baseline: ${deviationPct.toStringAsFixed(0)}% (trend-based)');
      } else if (deviationPct > 10) {
        explain.add(
            'HRV above personal baseline: +${deviationPct.toStringAsFixed(0)}% (positive trend)');
      }
    }

    // Resting HR baseline trend
    if (recentRestingHR.length >= 7) {
      final sorted = [...recentRestingHR]..sort();
      final baseline = _median(sorted);
      final recent = recentRestingHR.last;
      final deviationPct =
          baseline > 0 ? (recent - baseline) / baseline * 100 : 0.0;

      if (deviationPct > 10) {
        // Elevated resting HR is a negative signal
        final penalty = (deviationPct / 20 * 5).clamp(0.0, 5.0);
        score = (score - penalty).clamp(0, 100).toDouble();
        explain.add(
            'Resting HR elevated vs baseline: +${deviationPct.toStringAsFixed(0)}% (trend-based)');
      }
    }

    final confidence = (recentDurations.length / 7.0).clamp(0.0, 1.0);

    return SubScore(
      dimension: HealthDimension.sleep,
      value: score.clamp(0, 100).toDouble(),
      confidence: confidence,
      explain: explain,
      sourcesUsed: sources,
      guidelineRef: 'AASM Sleep Duration Recommendations 2015',
    );
  }

  /// Compute sleep debt in hours over the recent period.
  /// Debt = Σ max(0, 7.0 - actualHours) for each night.
  static double computeSleepDebt(List<double> nightlyHours) {
    return nightlyHours.fold(0.0, (debt, h) => debt + (7.0 - h).clamp(0, 7));
  }

  static double _median(List<double> sorted) {
    if (sorted.isEmpty) return 0;
    final mid = sorted.length ~/ 2;
    if (sorted.length.isOdd) return sorted[mid];
    return (sorted[mid - 1] + sorted[mid]) / 2;
  }
}
