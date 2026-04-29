import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';

/// Weekly training volume summary.
class WeeklyVolumeSummary {
  final DateTime weekStart;
  final double totalVolume;
  final int totalSets;
  final int sessionCount;
  final Map<MovementPattern, int> patternSets;
  final Map<CardioZone, int> cardioZoneMinutes;
  final int totalCardioMinutes;

  const WeeklyVolumeSummary({
    required this.weekStart,
    required this.totalVolume,
    required this.totalSets,
    required this.sessionCount,
    required this.patternSets,
    required this.cardioZoneMinutes,
    required this.totalCardioMinutes,
  });
}

/// Personal record for an exercise.
class PersonalRecord {
  final String exerciseName;
  final double weight;
  final int reps;
  final DateTime date;
  final double estimatedOneRM;

  const PersonalRecord({
    required this.exerciseName,
    required this.weight,
    required this.reps,
    required this.date,
    required this.estimatedOneRM,
  });
}

/// Overtraining risk assessment.
class OvertrainingRisk {
  final double riskScore; // 0-100
  final String level; // Low / Moderate / High
  final List<String> signals;
  final List<String> recommendations;

  const OvertrainingRisk({
    required this.riskScore,
    required this.level,
    required this.signals,
    required this.recommendations,
  });
}

/// Movement pattern coverage analysis.
class MovementCoverage {
  final Map<MovementPattern, double> coveragePercent;
  final List<String> gaps;

  const MovementCoverage({
    required this.coveragePercent,
    required this.gaps,
  });
}

/// Service for training performance analysis.
class TrainingAnalyticsService {
  TrainingAnalyticsService._();

  /// Compute weekly volume summary from workout records.
  static WeeklyVolumeSummary computeWeeklyVolume({
    required List<WorkoutRecord> workouts,
    required List<CardioRecord> cardioSessions,
    required DateTime weekStart,
  }) {
    final weekEnd = weekStart.add(const Duration(days: 7));
    final weekWorkouts = workouts.where(
      (w) => !w.date.isBefore(weekStart) && w.date.isBefore(weekEnd),
    );
    final weekCardio = cardioSessions.where(
      (c) => !c.date.isBefore(weekStart) && c.date.isBefore(weekEnd),
    );

    double totalVol = 0;
    int totalSets = 0;
    final patternSets = <MovementPattern, int>{};

    for (final w in weekWorkouts) {
      for (final s in w.sets) {
        if (!s.isWarmup) {
          totalVol += s.reps * s.weight;
          totalSets++;
          patternSets[s.pattern] = (patternSets[s.pattern] ?? 0) + 1;
        }
      }
    }

    final zoneMinutes = <CardioZone, int>{};
    int totalCardio = 0;
    for (final c in weekCardio) {
      totalCardio += c.durationMinutes;
      c.zoneMinutes.forEach((zone, mins) {
        zoneMinutes[zone] = (zoneMinutes[zone] ?? 0) + mins;
      });
    }

    return WeeklyVolumeSummary(
      weekStart: weekStart,
      totalVolume: totalVol,
      totalSets: totalSets,
      sessionCount: weekWorkouts.length,
      patternSets: patternSets,
      cardioZoneMinutes: zoneMinutes,
      totalCardioMinutes: totalCardio,
    );
  }

  /// Detect personal records from workout history.
  static List<PersonalRecord> detectPRs(List<WorkoutRecord> history) {
    final bestByExercise = <String, PersonalRecord>{};

    for (final workout in history) {
      for (final set in workout.sets) {
        if (set.isWarmup) continue;
        final oneRM = _estimateOneRM(set.weight, set.reps);
        final existing = bestByExercise[set.exerciseName];
        if (existing == null || oneRM > existing.estimatedOneRM) {
          bestByExercise[set.exerciseName] = PersonalRecord(
            exerciseName: set.exerciseName,
            weight: set.weight,
            reps: set.reps,
            date: workout.date,
            estimatedOneRM: oneRM,
          );
        }
      }
    }
    return bestByExercise.values.toList();
  }

  /// Check if a set is a new PR compared to history.
  static bool isNewPR(ExerciseSet set, List<PersonalRecord> currentPRs) {
    final oneRM = _estimateOneRM(set.weight, set.reps);
    final existing =
        currentPRs.where((pr) => pr.exerciseName == set.exerciseName);
    if (existing.isEmpty) return true;
    return oneRM > existing.first.estimatedOneRM;
  }

  /// Detect progressive overload by comparing recent weeks.
  static Map<String, double> detectProgressiveOverload({
    required List<WorkoutRecord> recentWorkouts,
    required List<WorkoutRecord> previousWorkouts,
  }) {
    final recentVolByExercise = _volumeByExercise(recentWorkouts);
    final prevVolByExercise = _volumeByExercise(previousWorkouts);
    final result = <String, double>{};

    for (final exercise in recentVolByExercise.keys) {
      final prev = prevVolByExercise[exercise] ?? 0;
      final current = recentVolByExercise[exercise]!;
      if (prev > 0) {
        result[exercise] = ((current - prev) / prev) * 100;
      }
    }
    return result;
  }

  /// Assess overtraining risk from training + recovery data.
  static OvertrainingRisk assessOvertrainingRisk({
    required List<WeeklyVolumeSummary> recentWeeks,
    required double? currentHRV,
    required double? baselineHRV,
    required double? sleepDebt,
    required int? restingHR,
    required int? baselineRHR,
  }) {
    double risk = 0;
    final signals = <String>[];
    final recs = <String>[];

    // Volume spike detection
    if (recentWeeks.length >= 2) {
      final current = recentWeeks.last.totalVolume;
      final previous = recentWeeks[recentWeeks.length - 2].totalVolume;
      if (previous > 0) {
        final increase = (current - previous) / previous;
        if (increase > 0.20) {
          risk += 25;
          signals.add(
              'Volume spike: +${(increase * 100).toStringAsFixed(0)}% vs last week');
          recs.add('Consider a deload week');
        }
      }
    }

    // High frequency
    if (recentWeeks.isNotEmpty && recentWeeks.last.sessionCount >= 6) {
      risk += 15;
      signals.add('Training ${recentWeeks.last.sessionCount} days this week');
      recs.add('Include at least 1 full rest day');
    }

    // HRV decline
    if (currentHRV != null && baselineHRV != null && baselineHRV > 0) {
      final ratio = currentHRV / baselineHRV;
      if (ratio < 0.75) {
        risk += 25;
        signals.add('HRV ${(ratio * 100).toStringAsFixed(0)}% of baseline');
        recs.add('Prioritize recovery and sleep');
      } else if (ratio < 0.85) {
        risk += 10;
        signals.add('HRV slightly below baseline');
      }
    }

    // Sleep debt
    if (sleepDebt != null && sleepDebt > 5) {
      risk += 15;
      signals.add('Sleep debt: ${sleepDebt.toStringAsFixed(1)}h');
      recs.add('Address sleep deficit before intense training');
    }

    // Elevated RHR
    if (restingHR != null &&
        baselineRHR != null &&
        restingHR > baselineRHR + 5) {
      risk += 10;
      signals.add('Resting HR elevated by ${restingHR - baselineRHR} bpm');
    }

    risk = risk.clamp(0, 100);
    final level = risk >= 60
        ? 'High'
        : risk >= 30
            ? 'Moderate'
            : 'Low';

    if (recs.isEmpty) recs.add('Training load looks sustainable');

    return OvertrainingRisk(
      riskScore: risk,
      level: level,
      signals: signals,
      recommendations: recs,
    );
  }

  /// Analyze movement pattern coverage over recent workouts.
  static MovementCoverage analyzeMovementCoverage(
      List<WorkoutRecord> workouts) {
    final patterns = {for (final p in MovementPattern.values) p: 0};

    for (final w in workouts) {
      for (final s in w.sets) {
        if (!s.isWarmup) {
          patterns[s.pattern] = (patterns[s.pattern] ?? 0) + 1;
        }
      }
    }

    final totalSets = patterns.values.fold(0, (a, b) => a + b);
    final coverage = <MovementPattern, double>{};
    final gaps = <String>[];

    for (final p in MovementPattern.values) {
      if (p == MovementPattern.other) continue;
      final pct = totalSets > 0 ? patterns[p]! / totalSets * 100 : 0.0;
      coverage[p] = pct;
      if (pct < 5) {
        gaps.add('${p.name} pattern underrepresented');
      }
    }

    return MovementCoverage(coveragePercent: coverage, gaps: gaps);
  }

  /// HR zone distribution analysis.
  static Map<CardioZone, double> analyzeHRZones(List<CardioRecord> sessions) {
    final totalByZone = <CardioZone, int>{};
    int total = 0;

    for (final s in sessions) {
      s.zoneMinutes.forEach((zone, mins) {
        totalByZone[zone] = (totalByZone[zone] ?? 0) + mins;
        total += mins;
      });
    }

    if (total == 0) return {};
    return totalByZone.map((k, v) => MapEntry(k, v / total * 100));
  }

  // Epley formula for estimated 1RM
  static double _estimateOneRM(double weight, int reps) {
    if (reps <= 0) return weight;
    if (reps == 1) return weight;
    return weight * (1 + reps / 30.0);
  }

  static Map<String, double> _volumeByExercise(List<WorkoutRecord> workouts) {
    final result = <String, double>{};
    for (final w in workouts) {
      for (final s in w.sets) {
        if (!s.isWarmup) {
          result[s.exerciseName] =
              (result[s.exerciseName] ?? 0) + s.reps * s.weight;
        }
      }
    }
    return result;
  }
}
