/// VO2max normalization and classification service based on ACSM guidelines.
///
/// This service implements age and gender-specific VO2max percentile tables
/// derived from ACSM (American College of Sports Medicine) 2026 fitness
/// standards and large population studies.
///
/// VO2max (maximal oxygen uptake) is measured in milliliters of oxygen per
/// kilogram of body weight per minute (ml/kg/min) and is a primary indicator
/// of aerobic fitness and cardiovascular health.
///
/// References:
/// - American College of Sports Medicine. (2026). ACSM's Guidelines for
///   Exercise Testing and Prescription (11th ed.).
/// - Pescatello, L. S., et al. (2013). ACSM's Guidelines for Exercise Testing
///   and Prescription (9th ed.). Lippincott Williams & Wilkins.
library;

enum Gender { male, female }

/// Represents VO2max percentile norms for a specific age range and gender.
class VO2maxNormGroup {
  final int ageMin;
  final int ageMax;
  final Gender gender;

  /// VO2max value at each percentile (ml/kg/min)
  /// These values allow interpolation for any VO2max value
  final double vo2max5th;
  final double vo2max25th;
  final double vo2max50th;
  final double vo2max75th;
  final double vo2max95th;

  /// Classification boundaries (ml/kg/min)
  final double poorThreshold;
  final double fairThreshold;
  final double goodThreshold;
  final double excellentThreshold;

  const VO2maxNormGroup({
    required this.ageMin,
    required this.ageMax,
    required this.gender,
    required this.vo2max5th,
    required this.vo2max25th,
    required this.vo2max50th,
    required this.vo2max75th,
    required this.vo2max95th,
    required this.poorThreshold,
    required this.fairThreshold,
    required this.goodThreshold,
    required this.excellentThreshold,
  });

  /// Check if an age falls within this norm group's range.
  bool matchesAge(int age) => age >= ageMin && age <= ageMax;
}

/// Classification categories for VO2max fitness levels.
enum VO2maxClassification {
  poor,
  fair,
  good,
  excellent,
  superior,
}

/// Service for VO2max normalization, percentile calculation, and classification.
///
/// Uses ACSM reference data to:
/// - Classify absolute VO2max values into fitness categories
/// - Calculate percentile rank relative to age/gender population
/// - Normalize to 0-100 health score
/// - Provide fitness recommendations
class VO2maxNormalizationService {
  /// VO2max norm reference data by age group and gender (ml/kg/min).
  /// Data from ACSM 2026 guidelines and population studies.
  static const List<VO2maxNormGroup> _normGroups = [
    // =====================================================================
    // MALE NORMS (by age bracket)
    // =====================================================================

    // Males 18-25
    VO2maxNormGroup(
      ageMin: 18,
      ageMax: 25,
      gender: Gender.male,
      vo2max5th: 28,
      vo2max25th: 38,
      vo2max50th: 46,
      vo2max75th: 54,
      vo2max95th: 65,
      poorThreshold: 35,
      fairThreshold: 42,
      goodThreshold: 51,
      excellentThreshold: 60,
    ),

    // Males 26-35
    VO2maxNormGroup(
      ageMin: 26,
      ageMax: 35,
      gender: Gender.male,
      vo2max5th: 27,
      vo2max25th: 37,
      vo2max50th: 45,
      vo2max75th: 52,
      vo2max95th: 62,
      poorThreshold: 34,
      fairThreshold: 40,
      goodThreshold: 49,
      excellentThreshold: 57,
    ),

    // Males 36-45
    VO2maxNormGroup(
      ageMin: 36,
      ageMax: 45,
      gender: Gender.male,
      vo2max5th: 25,
      vo2max25th: 35,
      vo2max50th: 43,
      vo2max75th: 50,
      vo2max95th: 59,
      poorThreshold: 31,
      fairThreshold: 38,
      goodThreshold: 46,
      excellentThreshold: 54,
    ),

    // Males 46-55
    VO2maxNormGroup(
      ageMin: 46,
      ageMax: 55,
      gender: Gender.male,
      vo2max5th: 23,
      vo2max25th: 32,
      vo2max50th: 40,
      vo2max75th: 47,
      vo2max95th: 56,
      poorThreshold: 28,
      fairThreshold: 35,
      goodThreshold: 43,
      excellentThreshold: 51,
    ),

    // Males 56-65
    VO2maxNormGroup(
      ageMin: 56,
      ageMax: 65,
      gender: Gender.male,
      vo2max5th: 20,
      vo2max25th: 29,
      vo2max50th: 37,
      vo2max75th: 44,
      vo2max95th: 53,
      poorThreshold: 25,
      fairThreshold: 32,
      goodThreshold: 40,
      excellentThreshold: 48,
    ),

    // Males 65+
    VO2maxNormGroup(
      ageMin: 65,
      ageMax: 120,
      gender: Gender.male,
      vo2max5th: 18,
      vo2max25th: 26,
      vo2max50th: 33,
      vo2max75th: 40,
      vo2max95th: 49,
      poorThreshold: 22,
      fairThreshold: 28,
      goodThreshold: 36,
      excellentThreshold: 44,
    ),

    // =====================================================================
    // FEMALE NORMS (by age bracket)
    // =====================================================================

    // Females 18-25
    VO2maxNormGroup(
      ageMin: 18,
      ageMax: 25,
      gender: Gender.female,
      vo2max5th: 22,
      vo2max25th: 30,
      vo2max50th: 37,
      vo2max75th: 44,
      vo2max95th: 52,
      poorThreshold: 28,
      fairThreshold: 34,
      goodThreshold: 41,
      excellentThreshold: 48,
    ),

    // Females 26-35
    VO2maxNormGroup(
      ageMin: 26,
      ageMax: 35,
      gender: Gender.female,
      vo2max5th: 21,
      vo2max25th: 29,
      vo2max50th: 36,
      vo2max75th: 42,
      vo2max95th: 50,
      poorThreshold: 27,
      fairThreshold: 32,
      goodThreshold: 39,
      excellentThreshold: 46,
    ),

    // Females 36-45
    VO2maxNormGroup(
      ageMin: 36,
      ageMax: 45,
      gender: Gender.female,
      vo2max5th: 20,
      vo2max25th: 27,
      vo2max50th: 34,
      vo2max75th: 40,
      vo2max95th: 48,
      poorThreshold: 25,
      fairThreshold: 30,
      goodThreshold: 37,
      excellentThreshold: 44,
    ),

    // Females 46-55
    VO2maxNormGroup(
      ageMin: 46,
      ageMax: 55,
      gender: Gender.female,
      vo2max5th: 18,
      vo2max25th: 25,
      vo2max50th: 31,
      vo2max75th: 37,
      vo2max95th: 45,
      poorThreshold: 22,
      fairThreshold: 28,
      goodThreshold: 34,
      excellentThreshold: 41,
    ),

    // Females 56-65
    VO2maxNormGroup(
      ageMin: 56,
      ageMax: 65,
      gender: Gender.female,
      vo2max5th: 16,
      vo2max25th: 23,
      vo2max50th: 28,
      vo2max75th: 33,
      vo2max95th: 41,
      poorThreshold: 20,
      fairThreshold: 25,
      goodThreshold: 31,
      excellentThreshold: 38,
    ),

    // Females 65+
    VO2maxNormGroup(
      ageMin: 65,
      ageMax: 120,
      gender: Gender.female,
      vo2max5th: 14,
      vo2max25th: 20,
      vo2max50th: 25,
      vo2max75th: 30,
      vo2max95th: 37,
      poorThreshold: 18,
      fairThreshold: 22,
      goodThreshold: 28,
      excellentThreshold: 35,
    ),
  ];

  /// Get the appropriate norm group for age and gender.
  static VO2maxNormGroup? getNormGroup(int age, Gender gender) {
    try {
      return _normGroups.firstWhere(
        (group) => group.matchesAge(age) && group.gender == gender,
      );
    } catch (e) {
      return null;
    }
  }

  /// Classify VO2max value based on absolute fitness level.
  ///
  /// Returns a classification category (Poor, Fair, Good, Excellent, Superior)
  /// based on the provided VO2max value and age/gender norms.
  static VO2maxClassification? classifyVO2max(
    double vo2max,
    int age,
    Gender gender,
  ) {
    final norm = getNormGroup(age, gender);
    if (norm == null) return null;

    if (vo2max < norm.poorThreshold) return VO2maxClassification.poor;
    if (vo2max < norm.fairThreshold) return VO2maxClassification.fair;
    if (vo2max < norm.goodThreshold) return VO2maxClassification.good;
    if (vo2max < norm.excellentThreshold) return VO2maxClassification.excellent;
    return VO2maxClassification.superior;
  }

  /// Get human-readable classification string.
  static String classificationToString(VO2maxClassification classification) {
    switch (classification) {
      case VO2maxClassification.poor:
        return 'Poor';
      case VO2maxClassification.fair:
        return 'Fair';
      case VO2maxClassification.good:
        return 'Good';
      case VO2maxClassification.excellent:
        return 'Excellent';
      case VO2maxClassification.superior:
        return 'Superior';
    }
  }

  /// Calculate percentile for VO2max value.
  ///
  /// Returns a value between 0 and 100 representing the percentile rank
  /// of the given VO2max value relative to the population of the same
  /// age and gender.
  static double? calculateVO2maxPercentile(
    double vo2max,
    int age,
    Gender gender,
  ) {
    final norm = getNormGroup(age, gender);
    if (norm == null) return null;

    // Linear interpolation between percentile boundaries
    if (vo2max <= norm.vo2max5th) return 5.0;
    if (vo2max <= norm.vo2max25th) {
      return 5.0 +
          (vo2max - norm.vo2max5th) /
              (norm.vo2max25th - norm.vo2max5th) *
              20.0;
    }
    if (vo2max <= norm.vo2max50th) {
      return 25.0 +
          (vo2max - norm.vo2max25th) /
              (norm.vo2max50th - norm.vo2max25th) *
              25.0;
    }
    if (vo2max <= norm.vo2max75th) {
      return 50.0 +
          (vo2max - norm.vo2max50th) /
              (norm.vo2max75th - norm.vo2max50th) *
              25.0;
    }
    if (vo2max <= norm.vo2max95th) {
      return 75.0 +
          (vo2max - norm.vo2max75th) /
              (norm.vo2max95th - norm.vo2max75th) *
              20.0;
    }
    return 95.0;
  }

  /// Normalize VO2max to 0-100 health score.
  ///
  /// Converts the calculated percentile to a 0-100 health score representing
  /// aerobic fitness level relative to age/gender population:
  /// - 0-25: Poor (lowest 25% of population)
  /// - 25-50: Fair (lower-middle quartile)
  /// - 50-75: Good (upper-middle quartile)
  /// - 75-100: Excellent/Superior (top 25% of population)
  ///
  /// Returns null if normalization is not possible due to missing age/gender data.
  static double? normalizeVO2maxToScore(
    double vo2max,
    int age,
    Gender gender,
  ) {
    return calculateVO2maxPercentile(vo2max, age, gender);
  }

  /// Get fitness recommendation based on VO2max classification.
  static String getFitnessRecommendation(VO2maxClassification classification) {
    switch (classification) {
      case VO2maxClassification.poor:
        return 'Begin with low-intensity aerobic training (walking, cycling). Aim for 150 minutes per week.';
      case VO2maxClassification.fair:
        return 'Increase aerobic training intensity and duration. Add 1-2 days of moderate intensity work.';
      case VO2maxClassification.good:
        return 'Maintain current fitness. Consider adding high-intensity interval training (HIIT) 1-2 days per week.';
      case VO2maxClassification.excellent:
        return 'Excellent fitness level. Maintain with regular training and consider competitive activities.';
      case VO2maxClassification.superior:
        return 'Superior aerobic fitness. Well-suited for endurance sports and high-performance activities.';
    }
  }

  /// Get interpretation text for VO2max score.
  static String getVO2maxInterpretation(double score) {
    if (score < 25) {
      return 'Below average cardiovascular fitness. Regular aerobic exercise recommended.';
    } else if (score < 50) {
      return 'Average cardiovascular fitness. Building aerobic capacity will improve health.';
    } else if (score < 75) {
      return 'Above average cardiovascular fitness. Good foundation for athletic activities.';
    } else {
      return 'Excellent cardiovascular fitness. Well-trained aerobic system.';
    }
  }

  /// Estimate cardiorespiratory age based on VO2max.
  ///
  /// Returns an estimated "fitness age" — the lower bound of the age bracket
  /// in which the given VO2max sits at (or above) the median for that age and
  /// gender. As people age the median VO2max falls, so a higher VO2max maps to
  /// a younger fitness age. This gives intuitive feedback about fitness level.
  ///
  /// Walks brackets youngest → oldest and returns the first bracket whose
  /// median the value reaches:
  /// - A value at/above the youngest bracket's median ⇒ youngest age (most fit).
  /// - A value below every bracket's median ⇒ the oldest bracket's age (floor).
  ///
  /// Returns null only when the value is implausibly high — above the youngest
  /// bracket's 95th-percentile norm — i.e. effectively off the reference chart.
  static int? estimateCardiorespiratoryAge(
    double vo2max,
    Gender gender,
  ) {
    // Norm groups for this gender, sorted from youngest to oldest bracket.
    final groups = _normGroups.where((g) => g.gender == gender).toList()
      ..sort((a, b) => a.ageMin.compareTo(b.ageMin));
    if (groups.isEmpty) return null;

    // Implausibly high values (beyond the fittest, youngest 95th percentile)
    // are treated as off-chart rather than mapped to age 18.
    if (vo2max > groups.first.vo2max95th) return null;

    // First (youngest) bracket whose median the value reaches.
    for (final norm in groups) {
      if (vo2max >= norm.vo2max50th) {
        return norm.ageMin;
      }
    }

    // Below every median: use the oldest bracket as the realistic floor.
    return groups.last.ageMin;
  }
}
