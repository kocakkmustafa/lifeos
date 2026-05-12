/// Derived "biological age" estimator that fuses LifeOS' existing VO2max
/// normalisation (Bruce 1973 / Shvartz & Reibold 1990 norms) with HRV
/// percentile (Nunan 2010 RMSSD age norms).
///
/// This is a **wellness-only** index — never a diagnostic claim. It exists
/// to give users a single legible "are my cardio + ANS recovery markers
/// ahead or behind my calendar age?" number, mirroring the Oura
/// "Cardiovascular Age" and Whoop "Pace of Aging" surfaces.
///
/// Method:
///   `bio_age = chrono_age + cardio_delta + ans_delta`
///   * `cardio_delta` is a linear interpolation from VO2max → years
///     younger/older versus the age-/sex-matched median (15 ml/kg/min
///     deviation ≈ 8 calendar years per ACSM nomogram tables).
///   * `ans_delta` is the same idea on HRV RMSSD ms, capped at ±4 years
///     to reflect lower per-year sensitivity of the marker.
/// Caps the absolute delta at ±15 years to avoid extreme outliers.
///
/// Returns `null` when fewer than 2 markers are usable — refusing to fabricate
/// from a single signal is intentional.
library;

class BiologicalAgeInput {
  final int chronologicalAge;
  final String gender; // 'male' | 'female' | other → treated as 'male'
  final double? vo2max; // ml/kg/min
  final double? hrvRmssdMs; // 24h or morning rolling RMSSD

  const BiologicalAgeInput({
    required this.chronologicalAge,
    required this.gender,
    this.vo2max,
    this.hrvRmssdMs,
  });
}

class BiologicalAgeResult {
  /// Estimated biological age in calendar years (rounded to .1).
  final double biologicalAge;

  /// Signed delta versus [chronologicalAge]. Negative = younger.
  final double delta;

  /// Plain-language summary key — UI / l10n maps to a sentence.
  final BiologicalAgeBand band;

  /// Component contributions, kept for "Explain my score" tooltip.
  final double cardioContribution;
  final double ansContribution;

  const BiologicalAgeResult({
    required this.biologicalAge,
    required this.delta,
    required this.band,
    required this.cardioContribution,
    required this.ansContribution,
  });
}

enum BiologicalAgeBand {
  /// 5+ years younger than calendar age.
  significantlyYounger,

  /// 1.5 – 5 years younger.
  younger,

  /// Within ±1.5 years of calendar age.
  onPar,

  /// 1.5 – 5 years older.
  older,

  /// 5+ years older.
  significantlyOlder,
}

class BiologicalAgeService {
  const BiologicalAgeService();

  static const double _vo2maxYearsPerUnit = 8.0 / 15.0; // 8y per 15 ml/kg/min
  static const double _hrvYearsPerUnit = 4.0 / 25.0; // 4y per 25 ms RMSSD
  static const double _cardioCapYears = 12.0;
  static const double _ansCapYears = 4.0;
  static const double _totalCapYears = 15.0;

  BiologicalAgeResult? estimate(BiologicalAgeInput input) {
    final usableSignals = <String>[
      if (input.vo2max != null && input.vo2max! > 0) 'vo2max',
      if (input.hrvRmssdMs != null && input.hrvRmssdMs! > 0) 'hrv',
    ];
    if (usableSignals.length < 2) return null;

    final cardioMedian = _vo2maxMedianFor(input.chronologicalAge, input.gender);
    final cardioRaw =
        (input.vo2max! - cardioMedian) * _vo2maxYearsPerUnit;
    // Better VO2max → lower bio age → negative delta.
    final cardioDelta = (-cardioRaw).clamp(-_cardioCapYears, _cardioCapYears);

    final hrvMedian = _rmssdMedianFor(input.chronologicalAge);
    final ansRaw =
        (input.hrvRmssdMs! - hrvMedian) * _hrvYearsPerUnit;
    final ansDelta = (-ansRaw).clamp(-_ansCapYears, _ansCapYears);

    final totalDelta = (cardioDelta + ansDelta).clamp(
      -_totalCapYears,
      _totalCapYears,
    );

    final bioAge = (input.chronologicalAge + totalDelta).clamp(15.0, 120.0);

    return BiologicalAgeResult(
      biologicalAge: _round1(bioAge.toDouble()),
      delta: _round1(totalDelta.toDouble()),
      band: _bandFor(totalDelta.toDouble()),
      cardioContribution: _round1(cardioDelta.toDouble()),
      ansContribution: _round1(ansDelta.toDouble()),
    );
  }

  // ── Norms ──────────────────────────────────────────────────────────

  /// Approximate VO2max medians, Cooper Institute population norms
  /// (ml/kg/min). Coarse 10-year buckets — fine enough for a wellness
  /// derived metric, not a clinical assessment.
  double _vo2maxMedianFor(int age, String gender) {
    final isFemale = gender.toLowerCase().startsWith('f');
    if (age < 20) return isFemale ? 38 : 47;
    if (age < 30) return isFemale ? 35 : 44;
    if (age < 40) return isFemale ? 32 : 40;
    if (age < 50) return isFemale ? 28 : 36;
    if (age < 60) return isFemale ? 24 : 31;
    if (age < 70) return isFemale ? 20 : 26;
    return isFemale ? 17 : 22;
  }

  /// Approximate 24-hour RMSSD medians (ms), Nunan et al. 2010 healthy
  /// population averages. Gender effect on RMSSD is small; we ignore it.
  double _rmssdMedianFor(int age) {
    if (age < 25) return 60;
    if (age < 35) return 50;
    if (age < 45) return 42;
    if (age < 55) return 35;
    if (age < 65) return 28;
    return 22;
  }

  // ── Helpers ───────────────────────────────────────────────────────

  BiologicalAgeBand _bandFor(double delta) {
    if (delta <= -5.0) return BiologicalAgeBand.significantlyYounger;
    if (delta <= -1.5) return BiologicalAgeBand.younger;
    if (delta < 1.5) return BiologicalAgeBand.onPar;
    if (delta < 5.0) return BiologicalAgeBand.older;
    return BiologicalAgeBand.significantlyOlder;
  }

  double _round1(double v) => (v * 10).round() / 10;
}
