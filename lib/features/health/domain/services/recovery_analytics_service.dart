import 'dart:math';

/// Sleep stage breakdown.
class SleepStages {
  final int deepMinutes;
  final int lightMinutes;
  final int remMinutes;
  final int awakeMinutes;
  final int totalMinutes;

  const SleepStages({
    this.deepMinutes = 0,
    this.lightMinutes = 0,
    this.remMinutes = 0,
    this.awakeMinutes = 0,
    this.totalMinutes = 0,
  });

  double get efficiency =>
      totalMinutes > 0 ? (totalMinutes - awakeMinutes) / totalMinutes : 0;

  double get deepPercent =>
      totalMinutes > 0 ? deepMinutes / totalMinutes * 100 : 0;
  double get remPercent =>
      totalMinutes > 0 ? remMinutes / totalMinutes * 100 : 0;
}

/// Recovery analysis result.
class RecoveryResult {
  final double readinessScore; // 0-100
  final double fatigueScore; // 0-100 (higher = more fatigued)
  final double sleepDebtHours;
  final double sleepQualityScore; // 0-100
  final String readinessLevel; // Ready / Moderate / Fatigued / Rest
  final List<String> recommendations;

  const RecoveryResult({
    required this.readinessScore,
    required this.fatigueScore,
    required this.sleepDebtHours,
    required this.sleepQualityScore,
    required this.readinessLevel,
    required this.recommendations,
  });
}

/// Service for recovery and readiness analytics.
class RecoveryAnalyticsService {
  RecoveryAnalyticsService._();

  /// Compute cumulative sleep debt from nightly sleep records.
  /// Optimal target: 8 hours (480 minutes).
  static double computeSleepDebt({
    required List<int> recentNightsSleepMinutes,
    double targetHours = 8.0,
  }) {
    if (recentNightsSleepMinutes.isEmpty) return 0;

    double debt = 0;
    for (final mins in recentNightsSleepMinutes) {
      final deficit = targetHours - mins / 60.0;
      if (deficit > 0) {
        debt += deficit;
      } else {
        // Partial payback: sleeping extra pays back 50% of surplus
        debt += deficit * 0.5;
      }
    }
    return max(0, debt);
  }

  /// Compute readiness score from multiple recovery signals.
  static RecoveryResult computeReadiness({
    required double? currentHRV,
    required double? baselineHRV,
    required int? restingHR,
    required int? baselineRHR,
    required SleepStages? lastNightSleep,
    required double sleepDebtHours,
    required double? trainingLoadScore, // 0-100 from recent training
  }) {
    double readiness = 70; // baseline
    double fatigue = 30;
    final recs = <String>[];

    // HRV component (most important)
    if (currentHRV != null && baselineHRV != null && baselineHRV > 0) {
      final ratio = currentHRV / baselineHRV;
      if (ratio >= 1.1) {
        readiness += 12;
        fatigue -= 10;
      } else if (ratio >= 0.9) {
        readiness += 5;
      } else if (ratio >= 0.75) {
        readiness -= 10;
        fatigue += 10;
        recs.add('HRV below baseline, consider light day');
      } else {
        readiness -= 20;
        fatigue += 20;
        recs.add('HRV significantly suppressed, prioritize rest');
      }
    }

    // Resting HR component
    if (restingHR != null && baselineRHR != null) {
      final delta = restingHR - baselineRHR;
      if (delta > 8) {
        readiness -= 15;
        fatigue += 12;
        recs.add('Resting HR elevated by $delta bpm');
      } else if (delta > 4) {
        readiness -= 7;
        fatigue += 5;
      } else if (delta < -3) {
        readiness += 5;
      }
    }

    // Sleep component
    double sleepQuality = 60;
    if (lastNightSleep != null) {
      final hours = lastNightSleep.totalMinutes / 60.0;
      if (hours >= 7 && hours <= 9) {
        readiness += 8;
        sleepQuality += 15;
      } else if (hours < 6) {
        readiness -= 12;
        fatigue += 10;
        sleepQuality -= 15;
        recs.add('Only ${hours.toStringAsFixed(1)}h sleep last night');
      }

      if (lastNightSleep.deepPercent >= 20) {
        sleepQuality += 10;
      }
      if (lastNightSleep.remPercent >= 20) {
        sleepQuality += 5;
      }
      if (lastNightSleep.efficiency >= 0.85) {
        sleepQuality += 10;
      }
    }

    // Sleep debt component
    if (sleepDebtHours > 5) {
      readiness -= 15;
      fatigue += 15;
      recs.add(
          'Accumulated sleep debt of ${sleepDebtHours.toStringAsFixed(1)}h');
    } else if (sleepDebtHours > 2) {
      readiness -= 7;
      fatigue += 7;
    }

    // Training load component
    if (trainingLoadScore != null && trainingLoadScore > 70) {
      fatigue += 10;
      readiness -= 5;
      recs.add('High training load recently, monitor recovery');
    }

    readiness = readiness.clamp(0, 100).toDouble();
    fatigue = fatigue.clamp(0, 100).toDouble();
    sleepQuality = sleepQuality.clamp(0, 100).toDouble();

    String level;
    if (readiness >= 80) {
      level = 'Ready';
    } else if (readiness >= 60) {
      level = 'Moderate';
    } else if (readiness >= 40) {
      level = 'Fatigued';
    } else {
      level = 'Rest';
    }

    if (recs.isEmpty) recs.add('Recovery looks good, ready to train');

    return RecoveryResult(
      readinessScore: readiness,
      fatigueScore: fatigue,
      sleepDebtHours: sleepDebtHours,
      sleepQualityScore: sleepQuality,
      readinessLevel: level,
      recommendations: recs,
    );
  }

  /// Compute a 7-day rolling HRV average.
  static double? computeRollingHRV(List<double> recentHRVValues) {
    if (recentHRVValues.isEmpty) return null;
    return recentHRVValues.reduce((a, b) => a + b) / recentHRVValues.length;
  }

  /// Compute fatigue score from training volume and recovery signals.
  static double computeFatigueScore({
    required double weeklyTrainingVolume,
    required double previousWeekVolume,
    required double sleepDebtHours,
    required double? hrvRatio, // current / baseline
  }) {
    double fatigue = 20; // baseline

    // Volume load factor
    if (previousWeekVolume > 0) {
      final increase =
          (weeklyTrainingVolume - previousWeekVolume) / previousWeekVolume;
      if (increase > 0.2) {
        fatigue += 20;
      } else if (increase > 0.1) {
        fatigue += 10;
      }
    }

    // Sleep debt factor
    fatigue += min(sleepDebtHours * 3, 20);

    // HRV factor
    if (hrvRatio != null) {
      if (hrvRatio < 0.75) {
        fatigue += 20;
      } else if (hrvRatio < 0.85) {
        fatigue += 10;
      } else if (hrvRatio > 1.1) {
        fatigue -= 10;
      }
    }

    return fatigue.clamp(0, 100).toDouble();
  }
}
