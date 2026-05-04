import 'dart:math';

/// Input data for longevity calculations.
class LongevityInput {
  final int chronologicalAge;
  final int sexAtBirth; // 1=male, 0=female
  final double? vo2max;
  final double? hrvRmssd;
  final double? bodyFatPercent;
  final double? bmi;
  final double? waistCircumCm;
  final int? restingHR;
  final double? systolicBP;
  final double? diastolicBP;
  final double? totalCholesterol;
  final double? hdlCholesterol;
  final double? ldlCholesterol;
  final double? fastingGlucose;
  final double? hba1c;
  final double? crp;
  final double? gripStrengthKg;
  final int weeklyActiveMinutes;
  final int weeklyZone2Minutes;
  final double dailyFiberG;
  final bool isSmoker;
  final int alcoholDrinksPerWeek;

  const LongevityInput({
    required this.chronologicalAge,
    this.sexAtBirth = 1,
    this.vo2max,
    this.hrvRmssd,
    this.bodyFatPercent,
    this.bmi,
    this.waistCircumCm,
    this.restingHR,
    this.systolicBP,
    this.diastolicBP,
    this.totalCholesterol,
    this.hdlCholesterol,
    this.ldlCholesterol,
    this.fastingGlucose,
    this.hba1c,
    this.crp,
    this.gripStrengthKg,
    this.weeklyActiveMinutes = 0,
    this.weeklyZone2Minutes = 0,
    this.dailyFiberG = 0,
    this.isSmoker = false,
    this.alcoholDrinksPerWeek = 0,
  });

  /// Build an input by overlaying the latest values from a lab-results map
  /// (markerId → value) onto a base set of non-lab inputs.
  ///
  /// Recognised marker ids: `total_cholesterol`, `hdl_cholesterol`,
  /// `ldl_cholesterol`, `fasting_glucose`, `hba1c`, `crp_hs`. Unrecognised
  /// keys are ignored. Pass a fresh map for every compute call so the input
  /// reflects the most recent draw.
  static LongevityInput fromLabValuesMap({
    required int chronologicalAge,
    int sexAtBirth = 1,
    Map<String, double> labValues = const {},
    double? vo2max,
    double? hrvRmssd,
    double? bodyFatPercent,
    double? bmi,
    double? waistCircumCm,
    int? restingHR,
    double? systolicBP,
    double? diastolicBP,
    double? gripStrengthKg,
    int weeklyActiveMinutes = 0,
    int weeklyZone2Minutes = 0,
    double dailyFiberG = 0,
    bool isSmoker = false,
    int alcoholDrinksPerWeek = 0,
  }) {
    return LongevityInput(
      chronologicalAge: chronologicalAge,
      sexAtBirth: sexAtBirth,
      vo2max: vo2max,
      hrvRmssd: hrvRmssd,
      bodyFatPercent: bodyFatPercent,
      bmi: bmi,
      waistCircumCm: waistCircumCm,
      restingHR: restingHR,
      systolicBP: systolicBP,
      diastolicBP: diastolicBP,
      totalCholesterol: labValues['total_cholesterol'],
      hdlCholesterol: labValues['hdl_cholesterol'],
      ldlCholesterol: labValues['ldl_cholesterol'],
      fastingGlucose: labValues['fasting_glucose'],
      hba1c: labValues['hba1c'],
      crp: labValues['crp_hs'],
      gripStrengthKg: gripStrengthKg,
      weeklyActiveMinutes: weeklyActiveMinutes,
      weeklyZone2Minutes: weeklyZone2Minutes,
      dailyFiberG: dailyFiberG,
      isSmoker: isSmoker,
      alcoholDrinksPerWeek: alcoholDrinksPerWeek,
    );
  }
}

/// Longevity analysis result.
class LongevityResult {
  final double biologicalAge;
  final double ageDelta;
  final double healthspanScore; // 0-100
  final double cardiometabolicRisk; // 0-100 (lower is better)
  final double? vo2maxPercentile;
  final double? gripStrengthPercentile;
  final String longevitySummary;
  final List<String> improvements;

  const LongevityResult({
    required this.biologicalAge,
    required this.ageDelta,
    required this.healthspanScore,
    required this.cardiometabolicRisk,
    this.vo2maxPercentile,
    this.gripStrengthPercentile,
    required this.longevitySummary,
    required this.improvements,
  });
}

/// Estimates biological age and longevity metrics.
class LongevityService {
  LongevityService._();

  /// Compute full longevity analysis.
  static LongevityResult analyze(LongevityInput input) {
    final bioAge = estimateBiologicalAge(input);
    final ageDelta = bioAge - input.chronologicalAge;
    final healthspan = computeHealthspanScore(input);
    final cardioRisk = computeCardiometabolicRisk(input);
    final vo2Pct = input.vo2max != null
        ? getVO2maxPercentile(
            input.vo2max!, input.chronologicalAge, input.sexAtBirth)
        : null;
    final gripPct = input.gripStrengthKg != null
        ? getGripStrengthPercentile(
            input.gripStrengthKg!, input.chronologicalAge, input.sexAtBirth)
        : null;

    final improvements = _generateImprovements(input, cardioRisk, vo2Pct);
    final summary = _buildSummary(healthspan, ageDelta, improvements);

    return LongevityResult(
      biologicalAge: bioAge,
      ageDelta: ageDelta,
      healthspanScore: healthspan,
      cardiometabolicRisk: cardioRisk,
      vo2maxPercentile: vo2Pct,
      gripStrengthPercentile: gripPct,
      longevitySummary: summary,
      improvements: improvements,
    );
  }

  /// Simplified biological age estimation using key biomarkers.
  /// Uses deviation from age-expected values to adjust chronological age.
  static double estimateBiologicalAge(LongevityInput input) {
    double adjustment = 0;

    // VO2max: higher = younger biological age
    if (input.vo2max != null) {
      final expected = 50.0 - (input.chronologicalAge - 20) * 0.5;
      adjustment -= (input.vo2max! - expected) * 0.15;
    }

    // Resting HR: lower = younger
    if (input.restingHR != null) {
      adjustment += (input.restingHR! - 65) * 0.08;
    }

    // HRV: higher = younger
    if (input.hrvRmssd != null) {
      final expected = 60.0 - (input.chronologicalAge - 20) * 0.6;
      adjustment -= (input.hrvRmssd! - expected) * 0.05;
    }

    // Body composition
    if (input.bodyFatPercent != null) {
      final ideal = input.sexAtBirth == 1 ? 15.0 : 22.0;
      adjustment += (input.bodyFatPercent! - ideal).abs() * 0.1;
    }

    // Blood markers
    if (input.hba1c != null) {
      adjustment += (input.hba1c! - 5.0) * 2.0;
    }
    if (input.crp != null) {
      adjustment += (input.crp! - 1.0) * 1.5;
    }

    // Lifestyle
    if (input.isSmoker) adjustment += 5;
    if (input.alcoholDrinksPerWeek > 14) adjustment += 2;
    if (input.weeklyActiveMinutes >= 300) adjustment -= 2;
    if (input.weeklyZone2Minutes >= 150) adjustment -= 1;
    if (input.dailyFiberG >= 30) adjustment -= 1;

    return (input.chronologicalAge + adjustment).clamp(18, 120).toDouble();
  }

  /// Compute a composite healthspan score (0-100).
  static double computeHealthspanScore(LongevityInput input) {
    double score = 60; // baseline

    // Fitness components
    if (input.vo2max != null) {
      final pct = getVO2maxPercentile(
          input.vo2max!, input.chronologicalAge, input.sexAtBirth);
      score += (pct - 50) * 0.15;
    }
    if (input.weeklyActiveMinutes >= 150) score += 5;
    if (input.weeklyActiveMinutes >= 300) score += 3;
    if (input.weeklyZone2Minutes >= 90) score += 3;

    // Metabolic
    if (input.bmi != null) {
      if (input.bmi! >= 18.5 && input.bmi! <= 25) {
        score += 5;
      } else if (input.bmi! > 30) {
        score -= 5;
      }
    }
    if (input.hba1c != null && input.hba1c! < 5.7) score += 3;
    if (input.fastingGlucose != null && input.fastingGlucose! < 100) score += 2;

    // Cardiovascular
    if (input.restingHR != null && input.restingHR! < 60) score += 3;
    if (input.systolicBP != null && input.systolicBP! < 120) score += 3;
    if (input.hdlCholesterol != null && input.hdlCholesterol! > 60) score += 2;

    // Inflammation
    if (input.crp != null && input.crp! < 1.0) score += 3;

    // Lifestyle penalties
    if (input.isSmoker) score -= 15;
    if (input.alcoholDrinksPerWeek > 14) score -= 5;

    return score.clamp(0, 100).toDouble();
  }

  /// Cardiometabolic risk score (0-100, lower is better).
  static double computeCardiometabolicRisk(LongevityInput input) {
    double risk = 20; // baseline

    if (input.systolicBP != null && input.systolicBP! > 130) risk += 10;
    if (input.diastolicBP != null && input.diastolicBP! > 85) risk += 5;
    if (input.ldlCholesterol != null && input.ldlCholesterol! > 130) risk += 8;
    if (input.hdlCholesterol != null && input.hdlCholesterol! < 40) risk += 8;
    if (input.fastingGlucose != null && input.fastingGlucose! > 100) risk += 8;
    if (input.hba1c != null && input.hba1c! > 5.7) risk += 10;
    if (input.crp != null && input.crp! > 3.0) risk += 8;
    if (input.bmi != null && input.bmi! > 30) risk += 8;
    if (input.waistCircumCm != null) {
      final threshold = input.sexAtBirth == 1 ? 102.0 : 88.0;
      if (input.waistCircumCm! > threshold) risk += 7;
    }
    if (input.isSmoker) risk += 12;

    // Protective factors
    if (input.weeklyActiveMinutes >= 150) risk -= 5;
    if (input.vo2max != null && input.vo2max! > 40) risk -= 5;
    if (input.dailyFiberG >= 25) risk -= 3;

    return risk.clamp(0, 100).toDouble();
  }

  /// VO2max percentile by age and sex (simplified lookup).
  static double getVO2maxPercentile(double vo2max, int age, int sex) {
    // Simplified age-sex tables (male/female means for age brackets)
    final maleMedians = {
      20: 43.0,
      30: 40.0,
      40: 38.0,
      50: 35.0,
      60: 31.0,
      70: 27.0
    };
    final femaleMedians = {
      20: 36.0,
      30: 33.0,
      40: 31.0,
      50: 28.0,
      60: 25.0,
      70: 22.0
    };

    final medians = sex == 1 ? maleMedians : femaleMedians;
    final bracket = (age ~/ 10) * 10;
    final bracketClamped = bracket.clamp(20, 70);
    final median = medians[bracketClamped] ?? 35.0;

    // Assume SD ~7 for rough percentile
    const sd = 7.0;
    final zScore = (vo2max - median) / sd;
    return _normalCDF(zScore) * 100;
  }

  /// Grip strength percentile by age and sex (simplified).
  static double getGripStrengthPercentile(double gripKg, int age, int sex) {
    final maleMedians = {
      20: 50.0,
      30: 52.0,
      40: 50.0,
      50: 46.0,
      60: 40.0,
      70: 35.0
    };
    final femaleMedians = {
      20: 30.0,
      30: 31.0,
      40: 30.0,
      50: 27.0,
      60: 24.0,
      70: 20.0
    };

    final medians = sex == 1 ? maleMedians : femaleMedians;
    final bracket = (age ~/ 10) * 10;
    final bracketClamped = bracket.clamp(20, 70);
    final median = medians[bracketClamped] ?? 40.0;

    const sd = 8.0;
    final zScore = (gripKg - median) / sd;
    return (_normalCDF(zScore) * 100).clamp(1, 99).toDouble();
  }

  /// Approximation of the standard normal CDF using logistic function.
  static double _normalCDF(double z) {
    return 1.0 / (1.0 + exp(-1.7 * z));
  }

  static List<String> _generateImprovements(
    LongevityInput input,
    double cardioRisk,
    double? vo2Pct,
  ) {
    final list = <String>[];
    if (input.weeklyZone2Minutes < 90) {
      list.add('Increase Zone 2 cardio to 90+ min/week');
    }
    if (input.dailyFiberG < 25) list.add('Increase daily fiber to 25g+');
    if (vo2Pct != null && vo2Pct < 50) {
      list.add('Improve VO2max through aerobic training');
    }
    if (input.restingHR != null && input.restingHR! > 70) {
      list.add('Lower resting HR with cardio');
    }
    if (cardioRisk > 50) list.add('Address cardiometabolic risk factors');
    if (input.isSmoker) list.add('Quit smoking for +5-10 healthspan years');
    if (input.hba1c != null && input.hba1c! > 5.7) {
      list.add('Reduce HbA1c with diet and exercise');
    }
    return list;
  }

  static String _buildSummary(
      double healthspan, double ageDelta, List<String> improvements) {
    final direction = ageDelta < 0 ? 'younger' : 'older';
    final delta = ageDelta.abs().toStringAsFixed(1);
    final base = 'Bio-age is $delta years $direction than chronological age.';
    if (improvements.isNotEmpty) {
      return '$base ${improvements.first}.';
    }
    return base;
  }
}
