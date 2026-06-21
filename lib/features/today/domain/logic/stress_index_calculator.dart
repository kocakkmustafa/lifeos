import 'dart:math';

/// Explainable, open-source Stress Index calculator.
///
/// Inputs are normalised to 0‥1 then weighted. Higher score = more stress.
///
/// Scientific references:
///   - HRV RMSSD: Task Force of ESC/NASPE, Circulation 1996
///   - TRIMP: Banister EW, "Modeling elite athletic performance", 1991
///   - NASA-TLX: Hart SG & Staveland LE, 1988
class StressIndexCalculator {
  StressIndexCalculator._();

  // ── Default weights (sum ≈ 1.0) ─────────────────────────────────
  static const defaultWeights = StressWeights(
    hrv: 0.35,
    rhr: 0.20,
    sleep: 0.20,
    trainingLoad: 0.15,
    nasaTlx: 0.10,
  );

  // ── RMSSD from RR intervals ─────────────────────────────────────
  static double computeRMSSD(List<double> rrIntervalsMs) {
    if (rrIntervalsMs.length < 2) return 0;
    double sumSqDiffs = 0;
    for (int i = 1; i < rrIntervalsMs.length; i++) {
      final d = rrIntervalsMs[i] - rrIntervalsMs[i - 1];
      sumSqDiffs += d * d;
    }
    return sqrt(sumSqDiffs / (rrIntervalsMs.length - 1));
  }

  // ── TRIMP (Banister simplified) ─────────────────────────────────
  static double computeTRIMP({
    required double durationMinutes,
    double? avgHR,
    double? restingHR,
    double? maxHR,
    bool isMale = true,
  }) {
    if (avgHR != null &&
        restingHR != null &&
        maxHR != null &&
        maxHR > restingHR) {
      final hrr = ((avgHR - restingHR) / (maxHR - restingHR)).clamp(0.0, 1.0);
      final b = isMale ? 1.92 : 1.67;
      return durationMinutes * hrr * exp(b * hrr);
    }
    // Fallback: duration-based proxy
    return durationMinutes * 0.8;
  }

  // ── Main calculation ────────────────────────────────────────────
  static StressResult calculate({
    double? rmssd,
    double? restingHR,
    double? sleepEfficiencyPct,
    double? sleepDebtHours,
    double trimpToday = 0,
    double trimp7DayMedian = 100,
    double? nasaTlxScore,
    double rmssdLow = 20,
    double rmssdHigh = 80,
    double rhrBaseline = 60,
    double rhrRange = 30,
    StressWeights weights = const StressWeights(
      hrv: 0.35,
      rhr: 0.20,
      sleep: 0.20,
      trainingLoad: 0.15,
      nasaTlx: 0.10,
    ),
  }) {
    final factors = <StressFactorResult>[];

    // 1. HRV — inverse (higher RMSSD → less stress)
    double hrvNorm = 0.5;
    if (rmssd != null) {
      hrvNorm =
          1.0 - ((rmssd - rmssdLow) / (rmssdHigh - rmssdLow)).clamp(0.0, 1.0);
    }
    factors.add(StressFactorResult(
      id: StressFactorId.hrv,
      name: 'HRV (RMSSD)',
      rawValue: rmssd,
      normalizedValue: hrvNorm,
      weight: weights.hrv,
      contribution: hrvNorm * weights.hrv,
      formula:
          'norm = 1 − clamp((RMSSD − $rmssdLow) / (${rmssdHigh - rmssdLow}))',
      available: rmssd != null,
    ));

    // 2. Resting HR — direct (higher → more stress)
    double rhrNorm = 0.3;
    if (restingHR != null) {
      rhrNorm = ((restingHR - rhrBaseline) / rhrRange).clamp(0.0, 1.0);
    }
    factors.add(StressFactorResult(
      id: StressFactorId.rhr,
      name: 'Resting HR',
      rawValue: restingHR,
      normalizedValue: rhrNorm,
      weight: weights.rhr,
      contribution: rhrNorm * weights.rhr,
      formula: 'norm = clamp((RHR − $rhrBaseline) / $rhrRange)',
      available: restingHR != null,
    ));

    // 3. Sleep debt / low efficiency
    double sleepNorm = 0.3;
    if (sleepDebtHours != null) {
      sleepNorm = (sleepDebtHours / 4.0).clamp(0.0, 1.0);
    } else if (sleepEfficiencyPct != null) {
      sleepNorm = (1.0 - sleepEfficiencyPct / 100.0).clamp(0.0, 1.0);
    }
    factors.add(StressFactorResult(
      id: StressFactorId.sleep,
      name: 'Sleep Debt',
      rawValue: sleepDebtHours ??
          (sleepEfficiencyPct != null ? (100 - sleepEfficiencyPct) : null),
      normalizedValue: sleepNorm,
      weight: weights.sleep,
      contribution: sleepNorm * weights.sleep,
      formula: sleepDebtHours != null
          ? 'norm = clamp(debt / 4.0h)'
          : 'norm = 1 − (SE% / 100)',
      available: sleepDebtHours != null || sleepEfficiencyPct != null,
    ));

    // 4. Training load (TRIMP normalised by 7-day rolling median)
    double loadNorm = 0.0;
    if (trimp7DayMedian > 0) {
      loadNorm = ((trimpToday / trimp7DayMedian) / 2.0).clamp(0.0, 1.0);
    }
    factors.add(StressFactorResult(
      id: StressFactorId.trainingLoad,
      name: 'Training Load',
      rawValue: trimpToday,
      normalizedValue: loadNorm,
      weight: weights.trainingLoad,
      contribution: loadNorm * weights.trainingLoad,
      formula: 'norm = clamp(TRIMP_today / TRIMP_7d_median) / 2',
      available: trimpToday > 0,
    ));

    // 5. NASA-TLX subjective
    double tlxNorm = 0.2;
    if (nasaTlxScore != null) {
      tlxNorm = (nasaTlxScore / 100.0).clamp(0.0, 1.0);
    }
    factors.add(StressFactorResult(
      id: StressFactorId.nasaTlx,
      name: 'Subjective (NASA-TLX)',
      rawValue: nasaTlxScore,
      normalizedValue: tlxNorm,
      weight: weights.nasaTlx,
      contribution: tlxNorm * weights.nasaTlx,
      formula: 'norm = TLX / 100',
      available: nasaTlxScore != null,
    ));

    // Aggregate
    final total = factors.fold(0.0, (s, f) => s + f.contribution);
    final score = (total * 100).round().clamp(0, 100);

    return StressResult(
      score: score,
      level: levelFor(score),
      factors: factors,
      totalContribution: total,
    );
  }

  /// Returns a stable [StressLevel] (not user-facing text) for a score.
  /// Localize at the render site via AppLocalizations.
  static StressLevel levelFor(int score) {
    if (score < 20) return StressLevel.optimal;
    if (score < 40) return StressLevel.low;
    if (score < 60) return StressLevel.moderate;
    if (score < 80) return StressLevel.high;
    return StressLevel.overreached;
  }

  /// Human-readable explanation.
  static String explainComputation(StressResult r) {
    final buf = StringBuffer();
    buf.writeln('STRESS INDEX — HOW COMPUTED');
    buf.writeln('');
    buf.writeln('Score = Σ (weight_i × normalized_i) × 100');
    buf.writeln('');
    for (final f in r.factors) {
      buf.writeln('▸ ${f.name}${f.available ? '' : '  (default – no data)'}');
      buf.writeln(
          '   Raw: ${f.rawValue != null ? f.rawValue!.toStringAsFixed(1) : 'N/A'}');
      buf.writeln('   ${f.formula}');
      buf.writeln('   Normalized: ${f.normalizedValue.toStringAsFixed(3)}');
      buf.writeln('   Weight: ${f.weight.toStringAsFixed(2)}');
      buf.writeln('   Contribution: ${f.contribution.toStringAsFixed(3)}');
      buf.writeln('');
    }
    buf.writeln('Total  = ${r.totalContribution.toStringAsFixed(3)}');
    buf.writeln('Score  = ${r.score}/100  (${r.level.name})');
    buf.writeln('');
    buf.writeln('References');
    buf.writeln('  HRV RMSSD — Task Force, Circulation 1996');
    buf.writeln('  TRIMP — Banister 1991');
    buf.writeln('  NASA-TLX — Hart & Staveland 1988');
    return buf.toString();
  }
}

// ─── Value Objects ───────────────────────────────────────────────

/// Stable, context-free stress level keys. Map to localized text at the
/// render site via AppLocalizations — never expose these names to the user.
enum StressLevel { optimal, low, moderate, high, overreached }

/// Stable, context-free identifiers for each stress factor. Map to localized
/// names at the render site via AppLocalizations.
enum StressFactorId { hrv, rhr, sleep, trainingLoad, nasaTlx }

class StressWeights {
  final double hrv;
  final double rhr;
  final double sleep;
  final double trainingLoad;
  final double nasaTlx;

  const StressWeights({
    required this.hrv,
    required this.rhr,
    required this.sleep,
    required this.trainingLoad,
    required this.nasaTlx,
  });
}

class StressFactorResult {
  /// Stable identifier — localize to a user-facing name at the render site.
  final StressFactorId id;

  /// English technical/scientific label, used only for the explainable
  /// "how computed" debug block — NOT for the primary user-facing name.
  final String name;
  final double? rawValue;
  final double normalizedValue;
  final double weight;
  final double contribution;
  final String formula;
  final bool available;

  const StressFactorResult({
    required this.id,
    required this.name,
    this.rawValue,
    required this.normalizedValue,
    required this.weight,
    required this.contribution,
    required this.formula,
    required this.available,
  });
}

class StressResult {
  final int score;

  /// Stable level — localize to user-facing text at the render site.
  final StressLevel level;
  final List<StressFactorResult> factors;
  final double totalContribution;

  const StressResult({
    required this.score,
    required this.level,
    required this.factors,
    required this.totalContribution,
  });
}
