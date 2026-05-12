/// Cross-domain composite "Life Energy" score (0–100) — the single legible
/// daily number the user reads at the top of the Home dashboard, inspired by
/// Bevel's "Energy Bank" and Whoop's recovery composite.
///
/// Fuses the user's existing module scores into one weighted average so the
/// user instantly knows whether to push, hold or rest today. The weights are
/// tuned for a stress-down / recovery-up emphasis (sleep + recovery > activity)
/// and **all components are optional** — when a signal is missing, its weight
/// is redistributed proportionally across the remaining inputs (no penalty for
/// not logging a domain that day).
///
/// Result is **never persisted from this service** — callers cache themselves
/// (Hive `daily_summaries` + `weekly_insights`).
library;

/// Each input is a normalised 0–100 score from the upstream module. Pass
/// `null` to opt-out of that component for the day.
class LifeEnergyInput {
  /// PSQI-derived 0–100 sleep score (higher = better, well-rested).
  final double? sleepScore;

  /// Composite 0–100 activity score (steps, training load).
  final double? activityScore;

  /// Mood / stress 0–100 (higher = calmer / better mood).
  final double? moodScore;

  /// Recovery 0–100 (HRV + RHR composite).
  final double? recoveryScore;

  /// Nutrition adherence 0–100 (macro target hit rate, eating window).
  final double? nutritionScore;

  /// Financial calm 0–100 (budget adherence + emergency fund coverage).
  final double? financeScore;

  /// Cognitive / education focus 0–100 (deep-work minutes + study).
  final double? focusScore;

  const LifeEnergyInput({
    this.sleepScore,
    this.activityScore,
    this.moodScore,
    this.recoveryScore,
    this.nutritionScore,
    this.financeScore,
    this.focusScore,
  });
}

class LifeEnergyResult {
  /// Final 0–100 composite, rounded to .1.
  final double score;

  /// Plain-language band — UI / l10n maps to a description.
  final LifeEnergyBand band;

  /// Per-component effective contributions (post-normalisation), kept for
  /// "Explain my score" tooltip. Values sum to [score] for finite inputs.
  final Map<String, double> contributions;

  const LifeEnergyResult({
    required this.score,
    required this.band,
    required this.contributions,
  });
}

enum LifeEnergyBand {
  /// 0–24 → "Rest day strongly recommended."
  drained,

  /// 25–49 → "Low energy. Light activity, hydrate, sleep early."
  low,

  /// 50–74 → "Steady. Hold your routines."
  steady,

  /// 75–89 → "Charged. Good day for harder work."
  charged,

  /// 90–100 → "Peak. Push if the calendar allows."
  peak,
}

class LifeEnergyService {
  const LifeEnergyService();

  /// Canonical weights (sum = 1.0). Sleep + Recovery dominate because they
  /// are the strongest next-day-performance predictors per Whoop / Oura
  /// validation studies.
  static const _weights = <String, double>{
    'sleep': 0.25,
    'recovery': 0.20,
    'activity': 0.15,
    'mood': 0.15,
    'nutrition': 0.10,
    'finance': 0.08,
    'focus': 0.07,
  };

  /// Minimum number of components required to produce a usable score.
  static const _minComponents = 2;

  LifeEnergyResult? compute(LifeEnergyInput input) {
    final raw = <String, double>{
      if (input.sleepScore != null) 'sleep': input.sleepScore!,
      if (input.recoveryScore != null) 'recovery': input.recoveryScore!,
      if (input.activityScore != null) 'activity': input.activityScore!,
      if (input.moodScore != null) 'mood': input.moodScore!,
      if (input.nutritionScore != null) 'nutrition': input.nutritionScore!,
      if (input.financeScore != null) 'finance': input.financeScore!,
      if (input.focusScore != null) 'focus': input.focusScore!,
    };

    // Filter to canonical [0, 100] only — anything else is data noise.
    raw.removeWhere((_, v) => v.isNaN || v < 0 || v > 100);
    if (raw.length < _minComponents) return null;

    // Re-normalise weights across the components actually present.
    final activeWeights = <String, double>{
      for (final key in raw.keys) key: _weights[key]!,
    };
    final weightSum = activeWeights.values.fold<double>(0, (a, b) => a + b);
    if (weightSum <= 0) return null;

    var score = 0.0;
    final contributions = <String, double>{};
    raw.forEach((key, value) {
      final w = activeWeights[key]! / weightSum;
      final contribution = value * w;
      contributions[key] = _round1(contribution);
      score += contribution;
    });

    final clamped = score.clamp(0.0, 100.0);
    return LifeEnergyResult(
      score: _round1(clamped.toDouble()),
      band: _bandFor(clamped.toDouble()),
      contributions: contributions,
    );
  }

  LifeEnergyBand _bandFor(double s) {
    if (s < 25) return LifeEnergyBand.drained;
    if (s < 50) return LifeEnergyBand.low;
    if (s < 75) return LifeEnergyBand.steady;
    if (s < 90) return LifeEnergyBand.charged;
    return LifeEnergyBand.peak;
  }

  double _round1(double v) => (v * 10).round() / 10;
}
