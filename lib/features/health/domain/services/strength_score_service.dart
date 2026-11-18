import 'package:lifeos/features/health/domain/value_objects/computed_score.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';

/// Evidence-based Strength (Musculoskeletal) scoring using WHO guidelines.
///
/// WHO Physical Activity Guidelines (2020):
/// Adults should do muscle-strengthening activities at moderate or
/// greater intensity that involve all major muscle groups on 2 or more
/// days per week.
///
/// Scoring (weekly):
///   StrengthDays >= 3  → 100
///   StrengthDays == 2  → 85
///   StrengthDays == 1  → 50
///   StrengthDays == 0  → 0
///
/// Session-RPE internal load tracking:
///   srpeLoad = durationMin * RPE(0..10)
///   Used ONLY for trend/load-spike warnings, NOT for medical claims.
class StrengthScoreService {
  StrengthScoreService._();

  /// Compute weekly strength subscore.
  ///
  /// [strengthDaysThisWeek]: number of days with strength training sessions
  /// [sessionRPELoads]: list of (duration * RPE) for each session this week
  /// [previousWeekLoads]: list of session loads from the prior week (for spike detection)
  static SubScore compute({
    required int strengthDaysThisWeek,
    List<double> sessionRPELoads = const [],
    List<double> previousWeekLoads = const [],
    List<String> sources = const [],
    int measurementDays = 7,
  }) {
    final explain = <String>[];

    // WHO-based strength days scoring
    double score;
    if (strengthDaysThisWeek >= 3) {
      score = 100;
      explain.add(
        'Exceeds WHO strength guideline: $strengthDaysThisWeek days/week (target: 2+)',
      );
    } else if (strengthDaysThisWeek == 2) {
      score = 85;
      explain.add('Meets WHO strength guideline: 2 days/week');
    } else if (strengthDaysThisWeek == 1) {
      score = 50;
      explain.add('Below WHO strength guideline: 1 day/week (need 2+)');
    } else {
      score = 0;
      explain.add('No strength training this week (WHO recommends 2+ days)');
    }

    // Session-RPE load trend analysis (informational only)
    if (sessionRPELoads.isNotEmpty) {
      final currentWeekTotal = sessionRPELoads.fold(0.0, (a, b) => a + b);
      explain.add('Weekly sRPE load: ${currentWeekTotal.round()} AU');

      if (previousWeekLoads.isNotEmpty) {
        final prevWeekTotal = previousWeekLoads.fold(0.0, (a, b) => a + b);
        if (prevWeekTotal > 0) {
          final ratio = currentWeekTotal / prevWeekTotal;
          if (ratio > 1.5) {
            explain.add(
              'Load spike detected: ${(ratio * 100).round()}% of last week (>150% threshold)',
            );
          }
        }
      }
    }

    final confidence = (measurementDays / 7.0).clamp(0.0, 1.0);

    return SubScore(
      dimension: HealthDimension.strength,
      value: score.clamp(0, 100).toDouble(),
      confidence: confidence,
      explain: explain,
      sourcesUsed: sources,
      guidelineRef: 'WHO Physical Activity Guidelines 2020',
    );
  }

  /// Detect whether the acute:chronic workload ratio indicates a load spike.
  /// Returns a warning string if ratio > 1.5, null otherwise.
  ///
  /// This is informational trend analysis, not a medical assessment.
  static String? detectLoadSpike({
    required List<double> last7DaysLoads,
    required List<double> last28DaysLoads,
  }) {
    if (last7DaysLoads.isEmpty || last28DaysLoads.isEmpty) return null;
    final acute = last7DaysLoads.fold(0.0, (a, b) => a + b) / 7;
    final chronic = last28DaysLoads.fold(0.0, (a, b) => a + b) / 28;
    if (chronic <= 0) return null;
    final acwr = acute / chronic;
    if (acwr > 1.5) {
      return 'Acute:Chronic workload ratio = ${acwr.toStringAsFixed(2)} '
          '(above 1.5 threshold). Consider managing training load.';
    }
    return null;
  }
}
