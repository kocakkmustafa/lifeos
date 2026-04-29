/// Composite Energy Score (0-100) inspired by Samsung Health & Garmin Body Battery.
///
/// Four weighted components:
///   - Sleep quality  (35 %): from composite sleep score
///   - Activity level (25 %): workout minutes + steps vs target
///   - Stress inverse (20 %): lower stress = more energy
///   - HRV trend      (20 %): positive HRV trend = better recovery/energy
///
/// Generates Turkish tips based on the weakest component.
class EnergyScoreService {
  const EnergyScoreService._();

  /// Compute the daily Energy Score.
  ///
  /// [sleepScore]: composite sleep score 0-100.
  /// [activityMinutes]: total activity minutes today (workout + active).
  /// [activityTarget]: daily activity target in minutes (default: 30).
  /// [dailySteps]: actual daily steps (null if unavailable).
  /// [stepsTarget]: daily steps target (null if not configured).
  /// [stressScore]: stress level 0-100 where 100 = maximum stress.
  /// [currentHrv]: today's HRV RMSSD (ms). Null when unavailable.
  /// [baselineHrv]: 30-day baseline HRV RMSSD (ms). Null when unavailable.
  static EnergyScore compute({
    required double sleepScore,
    double activityMinutes = 0,
    double activityTarget = 30,
    double? dailySteps,
    double? stepsTarget,
    double stressScore = 50,
    double? currentHrv,
    double? baselineHrv,
  }) {
    final explain = <String>[];

    // ── 1. Sleep component (35 %) ─────────────────────────────────────────
    final sleepComponent = sleepScore.clamp(0, 100).toDouble();
    explain.add('Uyku: ${sleepComponent.toStringAsFixed(0)}/100');

    // ── 2. Activity component (25 %) ──────────────────────────────────────
    double activityComponent = _scoreActivity(
      activityMinutes: activityMinutes,
      activityTarget: activityTarget,
      dailySteps: dailySteps,
      stepsTarget: stepsTarget,
    );
    explain.add(
        'Aktivite: ${activityMinutes.toStringAsFixed(0)} dk / ${activityTarget.toStringAsFixed(0)} dk hedef');

    // ── 3. Stress inverse component (20 %) ────────────────────────────────
    // Invert: 100 stress → 0 energy, 0 stress → 100 energy
    final stressInverse = (100 - stressScore).clamp(0, 100).toDouble();
    explain.add('Stres (ters): ${stressInverse.toStringAsFixed(0)}/100');

    // ── 4. HRV trend component (20 %) ────────────────────────────────────
    double hrvComponent = 50; // neutral default
    if (currentHrv != null && baselineHrv != null && baselineHrv > 0) {
      final baseline = baselineHrv;
      final deviation = (currentHrv - baseline) / baseline;
      // Map deviation [-0.5..+0.5] -> [0..100]
      hrvComponent = (50 + deviation * 100).clamp(0, 100);
      explain.add(
          'HRV: ${currentHrv.toStringAsFixed(0)} ms (bazal: ${baseline.toStringAsFixed(0)} ms)');
    } else {
      explain.add('HRV: veri yok (notr deger kullanildi)');
    }

    // ── Weighted sum ──────────────────────────────────────────────────────
    final raw = sleepComponent * 0.35 +
        activityComponent * 0.25 +
        stressInverse * 0.20 +
        hrvComponent * 0.20;

    final finalScore = raw.round().clamp(0, 100);
    final level = _classify(finalScore);

    return EnergyScore(
      score: finalScore,
      label: _label(level),
      level: level,
      breakdown: {
        'sleep': sleepComponent,
        'activity': activityComponent,
        'stress': stressInverse,
        'hrv': hrvComponent,
      },
      tips: _generateTips(
        sleepComponent: sleepComponent,
        activityComponent: activityComponent,
        stressInverse: stressInverse,
        hrvComponent: hrvComponent,
      ),
    );
  }

  // ─── Activity scoring ───────────────────────────────────────────────────────

  static double _scoreActivity({
    required double activityMinutes,
    required double activityTarget,
    double? dailySteps,
    double? stepsTarget,
  }) {
    // Minutes component (0-100)
    double minuteScore;
    if (activityTarget <= 0) {
      minuteScore = 50;
    } else {
      final ratio = activityMinutes / activityTarget;
      if (ratio >= 1.5) {
        minuteScore = 100;
      } else if (ratio >= 1.0) {
        minuteScore = 80 + (ratio - 1.0) / 0.5 * 20;
      } else if (ratio >= 0.5) {
        minuteScore = 40 + (ratio - 0.5) / 0.5 * 40;
      } else {
        minuteScore = ratio / 0.5 * 40;
      }
    }

    // Steps bonus (up to +15 if steps target is met)
    if (dailySteps != null && stepsTarget != null && stepsTarget > 0) {
      final target = stepsTarget;
      final stepsRatio = (dailySteps / target).clamp(0.0, 1.5);
      final stepsBonus = stepsRatio * 15;
      // Blend: 70 % minutes, 30 % steps
      return (minuteScore * 0.70 + (minuteScore + stepsBonus) * 0.30)
          .clamp(0, 100);
    }

    return minuteScore.clamp(0, 100);
  }

  // ─── Classification ─────────────────────────────────────────────────────────

  static EnergyLevel _classify(int score) {
    if (score >= 70) return EnergyLevel.high;
    if (score >= 40) return EnergyLevel.moderate;
    return EnergyLevel.low;
  }

  static String _label(EnergyLevel level) {
    switch (level) {
      case EnergyLevel.high:
        return 'Yuksek Enerji';
      case EnergyLevel.moderate:
        return 'Normal';
      case EnergyLevel.low:
        return 'Dusuk Enerji';
    }
  }

  // ─── Turkish tips based on weakest component ────────────────────────────────

  static List<String> _generateTips({
    required double sleepComponent,
    required double activityComponent,
    required double stressInverse,
    required double hrvComponent,
  }) {
    final tips = <String>[];

    final components = <String, double>{
      'sleep': sleepComponent,
      'activity': activityComponent,
      'stress': stressInverse,
      'hrv': hrvComponent,
    };

    final sorted = components.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    for (final entry in sorted) {
      if (entry.value >= 75) continue;
      switch (entry.key) {
        case 'sleep':
          if (entry.value < 40) {
            tips.add(
                'Uyku kaliteniz enerji seviyenizi dusurdu. Bu gece erken yatmayi deneyin.');
          } else {
            tips.add(
                'Uyku kalitenizi artirmak enerji seviyenizi yukseltecektir.');
          }
        case 'activity':
          if (entry.value < 40) {
            tips.add(
                'Bugun hareketsiz kaldiniz. Kisa bir yuruyus bile enerji verir.');
          } else {
            tips.add(
                'Gunluk aktivite hedefinize yaklasmayi deneyin.');
          }
        case 'stress':
          if (entry.value < 40) {
            tips.add(
                'Stres seviyeniz yuksek. Nefes egzersizi veya meditasyon deneyin.');
          } else {
            tips.add(
                'Stres yonetimi enerji dengenizi iyilestirir. Kisa molalar verin.');
          }
        case 'hrv':
          tips.add(
              'Toparlanma surecine dikkat edin. Yeterli su icin ve dinlenin.');
      }
      if (tips.length >= 3) break;
    }

    if (tips.isEmpty) {
      tips.add('Enerji seviyeniz yuksek! Bugunun tadini cikarin.');
    }

    return tips;
  }
}

// ─── Result types ────────────────────────────────────────────────────────────

/// Energy level classification.
enum EnergyLevel { high, moderate, low }

/// Composite Energy Score result.
class EnergyScore {
  /// Overall score 0-100.
  final int score;

  /// Turkish label: 'Yuksek Enerji', 'Normal', 'Dusuk Enerji'.
  final String label;

  /// Categorical level.
  final EnergyLevel level;

  /// Per-component scores (0-100 each).
  /// Keys: 'sleep', 'activity', 'stress', 'hrv'.
  final Map<String, double> breakdown;

  /// Turkish tips based on weakest component.
  final List<String> tips;

  const EnergyScore({
    required this.score,
    required this.label,
    required this.level,
    required this.breakdown,
    required this.tips,
  });

  @override
  String toString() => 'EnergyScore(score=$score, level=$level, label=$label)';
}
