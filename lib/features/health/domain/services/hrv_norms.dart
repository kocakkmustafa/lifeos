/// HRV (Heart Rate Variability) normalization service based on age and gender.
///
/// This service implements RMSSD and SDNN norms based on ESC Task Force 1996
/// standards and Frontiers in Physiology 2018 meta-analysis data.
///
/// References:
/// - Task Force of the European Society of Cardiology and the North American
///   Society of Pacing and Electrophysiology. (1996). Heart rate variability:
///   standards of measurement, physiological interpretation, and clinical use.
/// - Shaffer, F., & Ginsberg, J. P. (2018). An Overview of Heart Rate Variability
///   Metrics and Norms. Frontiers in Public Health, 5, 258.
library;


enum Gender { male, female }

/// Represents normative HRV values for a specific age range and gender.
class HrvNormGroup {
  final int ageMin;
  final int ageMax;
  final Gender gender;

  /// RMSSD (Root Mean Square of Successive Differences) norms in milliseconds
  /// Lower percentiles
  final double rmssd5th;
  final double rmssd25th;
  final double rmssd50th;
  final double rmssd75th;
  final double rmssd95th;

  /// SDNN (Standard Deviation of NN intervals) norms in milliseconds
  /// Lower percentiles
  final double sdnn5th;
  final double sdnn25th;
  final double sdnn50th;
  final double sdnn75th;
  final double sdnn95th;

  const HrvNormGroup({
    required this.ageMin,
    required this.ageMax,
    required this.gender,
    required this.rmssd5th,
    required this.rmssd25th,
    required this.rmssd50th,
    required this.rmssd75th,
    required this.rmssd95th,
    required this.sdnn5th,
    required this.sdnn25th,
    required this.sdnn50th,
    required this.sdnn75th,
    required this.sdnn95th,
  });

  /// Check if an age falls within this norm group's range.
  bool matchesAge(int age) => age >= ageMin && age <= ageMax;
}

/// Service for HRV normalization and percentile calculation.
///
/// Uses reference data from large population studies to normalize individual
/// HRV measurements to percentile scores (0-100), allowing for meaningful
/// comparison regardless of age and gender.
class HrvNormalizationService {
  /// HRV norm reference data by age group and gender.
  /// Data derived from ESC 1996 and Frontiers in Physiology 2018.
  static const List<HrvNormGroup> _normGroups = [
    // =====================================================================
    // MALE NORMS (by age bracket)
    // =====================================================================

    // Males 18-25
    HrvNormGroup(
      ageMin: 18,
      ageMax: 25,
      gender: Gender.male,
      rmssd5th: 15,
      rmssd25th: 27,
      rmssd50th: 43,
      rmssd75th: 68,
      rmssd95th: 105,
      sdnn5th: 35,
      sdnn25th: 63,
      sdnn50th: 97,
      sdnn75th: 142,
      sdnn95th: 205,
    ),

    // Males 26-35
    HrvNormGroup(
      ageMin: 26,
      ageMax: 35,
      gender: Gender.male,
      rmssd5th: 12,
      rmssd25th: 23,
      rmssd50th: 38,
      rmssd75th: 60,
      rmssd95th: 95,
      sdnn5th: 30,
      sdnn25th: 56,
      sdnn50th: 87,
      sdnn75th: 130,
      sdnn95th: 190,
    ),

    // Males 36-45
    HrvNormGroup(
      ageMin: 36,
      ageMax: 45,
      gender: Gender.male,
      rmssd5th: 10,
      rmssd25th: 20,
      rmssd50th: 33,
      rmssd75th: 52,
      rmssd95th: 85,
      sdnn5th: 26,
      sdnn25th: 50,
      sdnn50th: 77,
      sdnn75th: 115,
      sdnn95th: 170,
    ),

    // Males 46-55
    HrvNormGroup(
      ageMin: 46,
      ageMax: 55,
      gender: Gender.male,
      rmssd5th: 8,
      rmssd25th: 17,
      rmssd50th: 28,
      rmssd75th: 44,
      rmssd95th: 72,
      sdnn5th: 22,
      sdnn25th: 43,
      sdnn50th: 67,
      sdnn75th: 100,
      sdnn95th: 150,
    ),

    // Males 56-65
    HrvNormGroup(
      ageMin: 56,
      ageMax: 65,
      gender: Gender.male,
      rmssd5th: 6,
      rmssd25th: 14,
      rmssd50th: 23,
      rmssd75th: 37,
      rmssd95th: 60,
      sdnn5th: 18,
      sdnn25th: 36,
      sdnn50th: 57,
      sdnn75th: 85,
      sdnn95th: 130,
    ),

    // Males 65+
    HrvNormGroup(
      ageMin: 65,
      ageMax: 120,
      gender: Gender.male,
      rmssd5th: 5,
      rmssd25th: 11,
      rmssd50th: 18,
      rmssd75th: 28,
      rmssd95th: 45,
      sdnn5th: 14,
      sdnn25th: 28,
      sdnn50th: 44,
      sdnn75th: 67,
      sdnn95th: 105,
    ),

    // =====================================================================
    // FEMALE NORMS (by age bracket)
    // =====================================================================

    // Females 18-25
    HrvNormGroup(
      ageMin: 18,
      ageMax: 25,
      gender: Gender.female,
      rmssd5th: 18,
      rmssd25th: 32,
      rmssd50th: 50,
      rmssd75th: 78,
      rmssd95th: 120,
      sdnn5th: 40,
      sdnn25th: 70,
      sdnn50th: 108,
      sdnn75th: 157,
      sdnn95th: 230,
    ),

    // Females 26-35
    HrvNormGroup(
      ageMin: 26,
      ageMax: 35,
      gender: Gender.female,
      rmssd5th: 16,
      rmssd25th: 29,
      rmssd50th: 45,
      rmssd75th: 70,
      rmssd95th: 110,
      sdnn5th: 37,
      sdnn25th: 65,
      sdnn50th: 100,
      sdnn75th: 145,
      sdnn95th: 215,
    ),

    // Females 36-45
    HrvNormGroup(
      ageMin: 36,
      ageMax: 45,
      gender: Gender.female,
      rmssd5th: 14,
      rmssd25th: 26,
      rmssd50th: 40,
      rmssd75th: 62,
      rmssd95th: 98,
      sdnn5th: 33,
      sdnn25th: 60,
      sdnn50th: 92,
      sdnn75th: 133,
      sdnn95th: 195,
    ),

    // Females 46-55
    HrvNormGroup(
      ageMin: 46,
      ageMax: 55,
      gender: Gender.female,
      rmssd5th: 11,
      rmssd25th: 21,
      rmssd50th: 33,
      rmssd75th: 52,
      rmssd95th: 83,
      sdnn5th: 28,
      sdnn25th: 52,
      sdnn50th: 80,
      sdnn75th: 118,
      sdnn95th: 175,
    ),

    // Females 56-65
    HrvNormGroup(
      ageMin: 56,
      ageMax: 65,
      gender: Gender.female,
      rmssd5th: 9,
      rmssd25th: 17,
      rmssd50th: 27,
      rmssd75th: 42,
      rmssd95th: 68,
      sdnn5th: 23,
      sdnn25th: 43,
      sdnn50th: 67,
      sdnn75th: 100,
      sdnn95th: 150,
    ),

    // Females 65+
    HrvNormGroup(
      ageMin: 65,
      ageMax: 120,
      gender: Gender.female,
      rmssd5th: 7,
      rmssd25th: 14,
      rmssd50th: 22,
      rmssd75th: 34,
      rmssd95th: 55,
      sdnn5th: 19,
      sdnn25th: 36,
      sdnn50th: 56,
      sdnn75th: 84,
      sdnn95th: 130,
    ),
  ];

  /// Get the appropriate norm group for age and gender.
  static HrvNormGroup? getNormGroup(int age, Gender gender) {
    try {
      return _normGroups.firstWhere(
        (group) => group.matchesAge(age) && group.gender == gender,
      );
    } catch (e) {
      return null;
    }
  }

  /// Calculate percentile for RMSSD value.
  ///
  /// Returns a value between 0 and 100 representing the percentile rank
  /// of the given RMSSD value relative to the population of the same
  /// age and gender.
  static double? calculateRmssdPercentile(
    double rmssd,
    int age,
    Gender gender,
  ) {
    final norm = getNormGroup(age, gender);
    if (norm == null) return null;

    // Linear interpolation between percentile boundaries
    if (rmssd <= norm.rmssd5th) return 5.0;
    if (rmssd <= norm.rmssd25th) {
      return 5.0 +
          (rmssd - norm.rmssd5th) /
              (norm.rmssd25th - norm.rmssd5th) *
              20.0;
    }
    if (rmssd <= norm.rmssd50th) {
      return 25.0 +
          (rmssd - norm.rmssd25th) /
              (norm.rmssd50th - norm.rmssd25th) *
              25.0;
    }
    if (rmssd <= norm.rmssd75th) {
      return 50.0 +
          (rmssd - norm.rmssd50th) /
              (norm.rmssd75th - norm.rmssd50th) *
              25.0;
    }
    if (rmssd <= norm.rmssd95th) {
      return 75.0 +
          (rmssd - norm.rmssd75th) /
              (norm.rmssd95th - norm.rmssd75th) *
              20.0;
    }
    return 95.0;
  }

  /// Calculate percentile for SDNN value.
  ///
  /// Returns a value between 0 and 100 representing the percentile rank
  /// of the given SDNN value relative to the population of the same
  /// age and gender.
  static double? calculateSdnnPercentile(
    double sdnn,
    int age,
    Gender gender,
  ) {
    final norm = getNormGroup(age, gender);
    if (norm == null) return null;

    // Linear interpolation between percentile boundaries
    if (sdnn <= norm.sdnn5th) return 5.0;
    if (sdnn <= norm.sdnn25th) {
      return 5.0 +
          (sdnn - norm.sdnn5th) /
              (norm.sdnn25th - norm.sdnn5th) *
              20.0;
    }
    if (sdnn <= norm.sdnn50th) {
      return 25.0 +
          (sdnn - norm.sdnn25th) /
              (norm.sdnn50th - norm.sdnn25th) *
              25.0;
    }
    if (sdnn <= norm.sdnn75th) {
      return 50.0 +
          (sdnn - norm.sdnn50th) /
              (norm.sdnn75th - norm.sdnn50th) *
              25.0;
    }
    if (sdnn <= norm.sdnn95th) {
      return 75.0 +
          (sdnn - norm.sdnn75th) /
              (norm.sdnn95th - norm.sdnn75th) *
              20.0;
    }
    return 95.0;
  }

  /// Normalize HRV to 0-100 score based on RMSSD percentile.
  ///
  /// Converts the calculated percentile to a 0-100 health score where:
  /// - 0-25: Poor (stressed, recovery recommended)
  /// - 25-50: Below Average (moderately stressed)
  /// - 50-75: Above Average (healthy)
  /// - 75-100: Excellent (optimal recovery state)
  ///
  /// Returns null if normalization is not possible due to missing age/gender data.
  static double? normalizeRmssdToScore(
    double rmssd,
    int age,
    Gender gender,
  ) {
    final percentile = calculateRmssdPercentile(rmssd, age, gender);
    return percentile;
  }

  /// Normalize HRV to 0-100 score based on SDNN percentile.
  ///
  /// Similar to normalizeRmssdToScore but uses SDNN metric instead.
  /// SDNN provides information about overall variability and is less
  /// sensitive to short-term vagal tone than RMSSD.
  static double? normalizeSdnnToScore(
    double sdnn,
    int age,
    Gender gender,
  ) {
    final percentile = calculateSdnnPercentile(sdnn, age, gender);
    return percentile;
  }

  /// Classify HRV health status based on score.
  static String classifyHrvStatus(double score) {
    if (score < 25) return 'Poor';
    if (score < 50) return 'Below Average';
    if (score < 75) return 'Above Average';
    return 'Excellent';
  }

  /// Get interpretation text for HRV score.
  static String getHrvInterpretation(double score) {
    if (score < 25) {
      return 'Stressed or fatigued. Consider rest and recovery.';
    } else if (score < 50) {
      return 'Moderately stressed. Adequate sleep and stress management recommended.';
    } else if (score < 75) {
      return 'Good recovery and parasympathetic tone. Optimal for training.';
    } else {
      return 'Excellent recovery state. Well-rested and ready for high intensity work.';
    }
  }
}
