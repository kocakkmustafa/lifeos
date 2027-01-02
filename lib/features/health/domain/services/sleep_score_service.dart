import 'dart:math';

import 'package:lifeos/features/health/domain/value_objects/computed_score.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';

/// Composite Sleep Score (0-100) inspired by Samsung Health & Garmin.
///
/// Four weighted components:
///   - Duration    (40 %): how close to the 7-9 h AASM target
///   - Efficiency  (20 %): time asleep / time in bed
///   - Consistency (20 %): bedtime/waketime variance over 7 days
///   - Depth       (20 %): deep + REM as % of total sleep (if available)
///
/// Falls back gracefully when optional data (efficiency, consistency, depth)
/// is missing by redistributing weight to the duration component.
///
/// PSQI and HRV/RHR modifiers are applied on top as in the original design.
class SleepScoreService {
  SleepScoreService._();

  // ─── Composite Sleep Score ──────────────────────────────────────────────────

  /// Full composite sleep score with breakdown.
  ///
  /// [sleepDurationsHours]: nightly sleep durations (hours), most recent last.
  /// [sleepEfficiency]: time asleep / time in bed (0.0-1.0). Null if unknown.
  /// [bedtimeMinutesFromMidnight]: list of bedtime offsets (minutes from 00:00)
  ///   over recent nights, used to compute consistency. Null if unavailable.
  /// [waketimeMinutesFromMidnight]: same for wake times.
  /// [deepSleepPercent]: deep sleep as fraction of total (0.0-1.0). Null if no stage data.
  /// [remSleepPercent]: REM sleep as fraction of total (0.0-1.0). Null if no stage data.
  /// [psqiResult]: optional PSQI questionnaire result.
  /// [recentHRVValues]: recent HRV values (ms) for baseline trend.
  /// [recentRestingHR]: recent resting HR values (bpm) for baseline trend.
  static CompositeSleepScore computeComposite({
    required List<double> sleepDurationsHours,
    double? sleepEfficiency,
    List<int>? bedtimeMinutesFromMidnight,
    List<int>? waketimeMinutesFromMidnight,
    double? deepSleepPercent,
    double? remSleepPercent,
    PSQIResult? psqiResult,
    List<double> recentHRVValues = const [],
    List<double> recentRestingHR = const [],
    List<String> sources = const [],
  }) {
    if (sleepDurationsHours.isEmpty) {
      return const CompositeSleepScore(
        score: 50,
        label: 'Veri Yok',
        level: SleepScoreLevel.fair,
        breakdown: {
          'duration': 50,
          'efficiency': 50,
          'consistency': 50,
          'depth': 50,
        },
        tips: ['Uyku verisi bulunamadi. Cihazinizi baglayin.'],
        subScore: SubScore(
          dimension: HealthDimension.sleep,
          value: 50,
          confidence: 0,
          explain: ['No sleep data available'],
          guidelineRef: 'AASM Sleep Duration Recommendations 2015',
        ),
      );
    }

    final explain = <String>[];

    // ── 1. Duration component (base weight 40 %) ──────────────────────────
    final durationScore = _scoreDuration(sleepDurationsHours);
    explain.add(
        'Sure: ${_recentAvg(sleepDurationsHours).toStringAsFixed(1)}h ortalama');

    // ── 2. Efficiency component (base weight 20 %) ────────────────────────
    double? efficiencyScore;
    if (sleepEfficiency != null) {
      efficiencyScore = _scoreEfficiency(sleepEfficiency);
      explain.add(
          'Verimlilik: ${(sleepEfficiency * 100).toStringAsFixed(0)}%');
    }

    // ── 3. Consistency component (base weight 20 %) ───────────────────────
    double? consistencyScore;
    if (bedtimeMinutesFromMidnight != null &&
        waketimeMinutesFromMidnight != null &&
        bedtimeMinutesFromMidnight.length >= 3 &&
        waketimeMinutesFromMidnight.length >= 3) {
      consistencyScore = _scoreConsistency(
        bedtimeMinutesFromMidnight,
        waketimeMinutesFromMidnight,
      );
      explain.add('Tutarlilik: hesaplandi');
    }

    // ── 4. Depth component (base weight 20 %) ────────────────────────────
    double? depthScore;
    if (deepSleepPercent != null && remSleepPercent != null) {
      depthScore = _scoreDepth(deepSleepPercent, remSleepPercent);
      final totalDeep = ((deepSleepPercent + remSleepPercent) * 100).round();
      explain.add('Derin+REM: $totalDeep%');
    }

    // ── Weight redistribution when components are missing ─────────────────
    final weights = _redistributeWeights(
      hasEfficiency: efficiencyScore != null,
      hasConsistency: consistencyScore != null,
      hasDepth: depthScore != null,
    );

    double raw = durationScore * weights['duration']! +
        (efficiencyScore ?? 0) * weights['efficiency']! +
        (consistencyScore ?? 0) * weights['consistency']! +
        (depthScore ?? 0) * weights['depth']!;

    // ── PSQI modifier ────────────────────────────────────────────────────
    if (psqiResult != null) {
      if (psqiResult.isGoodSleepQuality) {
        final bonus =
            ((5 - psqiResult.globalScore) / 5.0 * 5).clamp(0.0, 5.0);
        raw = (raw + bonus).clamp(0, 100);
        explain.add(
            'PSQI iyi kalite (${psqiResult.globalScore}/21): +${bonus.toStringAsFixed(1)}');
      } else {
        final penalty =
            ((psqiResult.globalScore - 5) / 16.0 * 10).clamp(0.0, 10.0);
        raw = (raw - penalty).clamp(0, 100);
        explain.add(
            'PSQI dusuk kalite (${psqiResult.globalScore}/21): -${penalty.toStringAsFixed(1)}');
      }
    }

    // ── HRV trend modifier ───────────────────────────────────────────────
    if (recentHRVValues.length >= 7) {
      final sorted = [...recentHRVValues]..sort();
      final baseline = _median(sorted);
      final recent = recentHRVValues.last;
      final deviationPct =
          baseline > 0 ? (recent - baseline) / baseline * 100 : 0.0;
      if (deviationPct < -15) {
        final penalty = (deviationPct.abs() / 30 * 10).clamp(0.0, 10.0);
        raw = (raw - penalty).clamp(0, 100);
        explain.add(
            'HRV bazal altinda: ${deviationPct.toStringAsFixed(0)}%');
      }
    }

    // ── Resting HR trend modifier ────────────────────────────────────────
    if (recentRestingHR.length >= 7) {
      final sorted = [...recentRestingHR]..sort();
      final baseline = _median(sorted);
      final recent = recentRestingHR.last;
      final deviationPct =
          baseline > 0 ? (recent - baseline) / baseline * 100 : 0.0;
      if (deviationPct > 10) {
        final penalty = (deviationPct / 20 * 5).clamp(0.0, 5.0);
        raw = (raw - penalty).clamp(0, 100);
        explain.add(
            'Dinlenik nabiz yukseldi: +${deviationPct.toStringAsFixed(0)}%');
      }
    }

    final finalScore = raw.round().clamp(0, 100);
    final level = _classifyLevel(finalScore);

    // Count available components for confidence
    int availableComponents = 1; // duration always available
    if (efficiencyScore != null) availableComponents++;
    if (consistencyScore != null) availableComponents++;
    if (depthScore != null) availableComponents++;
    final confidence = (availableComponents / 4.0).clamp(0.0, 1.0);

    return CompositeSleepScore(
      score: finalScore,
      label: _label(level),
      level: level,
      breakdown: {
        'duration': durationScore,
        'efficiency': efficiencyScore ?? 50,
        'consistency': consistencyScore ?? 50,
        'depth': depthScore ?? 50,
      },
      tips: _generateTips(
        durationScore: durationScore,
        efficiencyScore: efficiencyScore,
        consistencyScore: consistencyScore,
        depthScore: depthScore,
      ),
      subScore: SubScore(
        dimension: HealthDimension.sleep,
        value: finalScore.toDouble(),
        confidence: confidence,
        explain: explain,
        sourcesUsed: sources,
        guidelineRef: 'AASM Sleep Duration Recommendations 2015',
      ),
    );
  }

  // ─── One night ──────────────────────────────────────────────────────────────

  /// The score (0-100) of ONE night by itself: how long it was and, when the
  /// night has it, the share of the time in bed that was slept. No other night
  /// is needed and none counts in. Null when the night has no usable length.
  ///
  /// [efficiencyPercent] (0-100) wins over [inBedMinutes]; a value that cannot
  /// be (time in bed shorter than the sleep, a share outside 0-100) is left
  /// out instead of guessed.
  static int? scoreNight({
    required double asleepMinutes,
    double? inBedMinutes,
    double? efficiencyPercent,
  }) {
    if (!asleepMinutes.isFinite ||
        asleepMinutes <= 0 ||
        asleepMinutes > 24 * 60) {
      return null;
    }
    double? efficiency;
    if (efficiencyPercent != null &&
        efficiencyPercent > 0 &&
        efficiencyPercent <= 100) {
      efficiency = efficiencyPercent / 100;
    } else if (inBedMinutes != null &&
        inBedMinutes.isFinite &&
        inBedMinutes >= asleepMinutes) {
      efficiency = asleepMinutes / inBedMinutes;
    }
    return computeComposite(
      sleepDurationsHours: [asleepMinutes / 60],
      sleepEfficiency: efficiency,
    ).score;
  }

  // ─── Legacy API (backward-compatible) ───────────────────────────────────────

  /// Compute sleep/recovery subscore (legacy API).
  ///
  /// Delegates to [computeComposite] using duration-only data and returns
  /// the [SubScore] for backward compatibility with existing callers.
  static SubScore compute({
    required List<double> sleepDurationsHours,
    PSQIResult? psqiResult,
    List<double> recentHRVValues = const [],
    List<double> recentRestingHR = const [],
    List<String> sources = const [],
  }) {
    return computeComposite(
      sleepDurationsHours: sleepDurationsHours,
      psqiResult: psqiResult,
      recentHRVValues: recentHRVValues,
      recentRestingHR: recentRestingHR,
      sources: sources,
    ).subScore;
  }

  /// Compute sleep debt in hours over the recent period.
  /// Debt = sum of max(0, 7.0 - actualHours) for each night.
  static double computeSleepDebt(List<double> nightlyHours) {
    return nightlyHours.fold(0.0, (debt, h) => debt + (7.0 - h).clamp(0, 7));
  }

  // ─── Duration scoring (40 % weight) ─────────────────────────────────────────

  static double _scoreDuration(List<double> durations) {
    final avg = _recentAvg(durations);
    if (avg >= 9.0) {
      // Oversleeping penalty: gently reduce from 100 down
      return (100 - (avg - 9.0) * 10).clamp(70, 100);
    }
    if (avg >= 8.0) return 95 + ((avg - 8.0).clamp(0, 1) * 5);
    if (avg >= 7.0) return 80 + (avg - 7.0) / 1.0 * 14;
    if (avg >= 6.0) return 50 + (avg - 6.0) / 1.0 * 29;
    return (avg / 6.0 * 49).clamp(0, 49);
  }

  // ─── Efficiency scoring (20 % weight) ───────────────────────────────────────

  /// Sleep efficiency: time asleep / time in bed.
  /// 85 %+ is considered good by AASM.
  static double _scoreEfficiency(double efficiency) {
    final pct = efficiency.clamp(0.0, 1.0);
    if (pct >= 0.90) return 90 + (pct - 0.90) / 0.10 * 10; // 90-100
    if (pct >= 0.85) return 75 + (pct - 0.85) / 0.05 * 15; // 75-90
    if (pct >= 0.75) return 50 + (pct - 0.75) / 0.10 * 25; // 50-75
    return (pct / 0.75 * 50).clamp(0, 50);
  }

  // ─── Consistency scoring (20 % weight) ──────────────────────────────────────

  /// Lower variance in bed/wake times = higher score.
  /// Uses standard deviation of minutes; <30 min SD = excellent.
  static double _scoreConsistency(
    List<int> bedtimeMinutes,
    List<int> waketimeMinutes,
  ) {
    final bedSD = _stdDevCircular(bedtimeMinutes);
    final wakeSD = _stdDevCircular(waketimeMinutes);
    final avgSD = (bedSD + wakeSD) / 2;

    // Map avgSD: 0 min -> 100, 30 min -> 80, 60 min -> 50, 120+ min -> 0
    if (avgSD <= 30) return 80 + (30 - avgSD) / 30 * 20; // 80-100
    if (avgSD <= 60) return 50 + (60 - avgSD) / 30 * 30; // 50-80
    if (avgSD <= 120) return (120 - avgSD) / 60 * 50; // 0-50
    return 0;
  }

  // ─── Depth scoring (20 % weight) ────────────────────────────────────────────

  /// Deep + REM should ideally be 40-50 % of total sleep.
  /// Deep alone ~13-23 %, REM ~20-25 % in healthy adults.
  static double _scoreDepth(double deepPct, double remPct) {
    final total = (deepPct + remPct).clamp(0.0, 1.0);
    // Ideal range: 0.35 - 0.55
    if (total >= 0.35 && total <= 0.55) {
      return 85 + ((total - 0.35) / 0.20 * 15).clamp(0, 15);
    }
    if (total >= 0.25 && total < 0.35) {
      return 60 + (total - 0.25) / 0.10 * 25;
    }
    if (total > 0.55 && total <= 0.65) {
      return 70 + (0.65 - total) / 0.10 * 15;
    }
    if (total < 0.25) {
      return (total / 0.25 * 60).clamp(0, 60);
    }
    // > 0.65
    return (40 - (total - 0.65) * 100).clamp(0, 40);
  }

  // ─── Weight redistribution ──────────────────────────────────────────────────

  static Map<String, double> _redistributeWeights({
    required bool hasEfficiency,
    required bool hasConsistency,
    required bool hasDepth,
  }) {
    // Base weights
    double dW = 0.40;
    double eW = hasEfficiency ? 0.20 : 0;
    double cW = hasConsistency ? 0.20 : 0;
    double dpW = hasDepth ? 0.20 : 0;

    final used = eW + cW + dpW;
    final missing = 0.60 - used;
    dW += missing; // redistribute missing weight to duration

    return {
      'duration': dW,
      'efficiency': eW,
      'consistency': cW,
      'depth': dpW,
    };
  }

  // ─── Classification ─────────────────────────────────────────────────────────

  static SleepScoreLevel _classifyLevel(int score) {
    if (score >= 80) return SleepScoreLevel.excellent;
    if (score >= 60) return SleepScoreLevel.good;
    if (score >= 40) return SleepScoreLevel.fair;
    return SleepScoreLevel.poor;
  }

  static String _label(SleepScoreLevel level) {
    switch (level) {
      case SleepScoreLevel.excellent:
        return 'Muhtesem Uyku';
      case SleepScoreLevel.good:
        return 'Iyi Uyku';
      case SleepScoreLevel.fair:
        return 'Orta Uyku';
      case SleepScoreLevel.poor:
        return 'Dusuk Uyku';
    }
  }

  // ─── Tips ───────────────────────────────────────────────────────────────────

  static List<String> _generateTips({
    required double durationScore,
    double? efficiencyScore,
    double? consistencyScore,
    double? depthScore,
  }) {
    final tips = <String>[];

    // Find weakest component
    final components = <String, double>{
      'duration': durationScore,
      'efficiency': ?efficiencyScore,
      'consistency': ?consistencyScore,
      'depth': ?depthScore,
    };

    final sorted = components.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    for (final entry in sorted) {
      if (entry.value >= 80) continue;
      switch (entry.key) {
        case 'duration':
          if (entry.value < 50) {
            tips.add('Uyku sureniz cok kisa. Her gece 7-9 saat uyumayi hedefleyin.');
          } else {
            tips.add('Uyku surenizi biraz daha artirmayi deneyin (hedef: 7-9 saat).');
          }
        case 'efficiency':
          tips.add(
              'Yatakta uyanik gecirilen sure fazla. Uyku hijyeninizi gozden gecirin.');
        case 'consistency':
          tips.add(
              'Yatis ve kalkis saatleriniz tutarsiz. Sabit bir uyku programi olusturun.');
        case 'depth':
          tips.add(
              'Derin uyku orani dusuk. Yatak odasini serin ve karanlik tutun.');
      }
      if (tips.length >= 3) break;
    }

    if (tips.isEmpty) {
      tips.add('Uyku kaliteniz gayet iyi! Boyle devam edin.');
    }

    return tips;
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────

  static double _recentAvg(List<double> values) {
    final recent =
        values.length > 7 ? values.sublist(values.length - 7) : values;
    return recent.fold(0.0, (a, b) => a + b) / recent.length;
  }

  /// Circular standard deviation for time-of-day minutes (handles midnight wrap).
  static double _stdDevCircular(List<int> minuteValues) {
    if (minuteValues.length < 2) return 0;
    // Convert to radians (1440 min = 2*pi)
    final radians = minuteValues.map((m) => m / 1440.0 * 2 * pi).toList();
    final sinSum = radians.fold(0.0, (a, r) => a + sin(r));
    final cosSum = radians.fold(0.0, (a, r) => a + cos(r));
    final n = radians.length.toDouble();
    final meanR = sqrt((sinSum / n) * (sinSum / n) + (cosSum / n) * (cosSum / n));
    // Circular SD in minutes
    final circSD = sqrt(-2 * log(meanR.clamp(0.001, 1.0))) / (2 * pi) * 1440;
    return circSD;
  }

  static double _median(List<double> sorted) {
    if (sorted.isEmpty) return 0;
    final mid = sorted.length ~/ 2;
    if (sorted.length.isOdd) return sorted[mid];
    return (sorted[mid - 1] + sorted[mid]) / 2;
  }
}

// ─── Result types ────────────────────────────────────────────────────────────

/// Sleep quality level classification.
enum SleepScoreLevel { excellent, good, fair, poor }

/// Composite sleep score with full breakdown.
class CompositeSleepScore {
  /// Overall score 0-100.
  final int score;

  /// Turkish label: 'Muhtesem Uyku', 'Iyi Uyku', etc.
  final String label;

  /// Categorical level.
  final SleepScoreLevel level;

  /// Per-component scores (0-100 each).
  /// Keys: 'duration', 'efficiency', 'consistency', 'depth'.
  final Map<String, double> breakdown;

  /// Turkish tips based on weakest components.
  final List<String> tips;

  /// The underlying [SubScore] for integration with the Health Index engine.
  final SubScore subScore;

  const CompositeSleepScore({
    required this.score,
    required this.label,
    required this.level,
    required this.breakdown,
    required this.tips,
    required this.subScore,
  });

  @override
  String toString() =>
      'CompositeSleepScore(score=$score, level=$level, label=$label)';
}
