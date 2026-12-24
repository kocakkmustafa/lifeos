import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/services/hrv_norms.dart' as hrv;

void main() {
  group('HrvNormGroup', () {
    test('matchesAge returns true when age is within range', () {
      const normGroup = hrv.HrvNormGroup(
        ageMin: 18,
        ageMax: 25,
        gender: hrv.Gender.male,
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
      );

      expect(normGroup.matchesAge(18), isTrue);
      expect(normGroup.matchesAge(22), isTrue);
      expect(normGroup.matchesAge(25), isTrue);
    });

    test('matchesAge returns false when age is outside range', () {
      const normGroup = hrv.HrvNormGroup(
        ageMin: 18,
        ageMax: 25,
        gender: hrv.Gender.male,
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
      );

      expect(normGroup.matchesAge(17), isFalse);
      expect(normGroup.matchesAge(26), isFalse);
    });
  });

  group('HrvNormalizationService - Get Norm Group', () {
    test('getNormGroup returns correct male norm group for age 22', () {
      final norm = hrv.HrvNormalizationService.getNormGroup(
        22,
        hrv.Gender.male,
      );

      expect(norm, isNotNull);
      expect(norm!.ageMin, equals(18));
      expect(norm.ageMax, equals(25));
      expect(norm.gender, equals(hrv.Gender.male));
    });

    test('getNormGroup returns correct female norm group for age 35', () {
      final norm = hrv.HrvNormalizationService.getNormGroup(
        35,
        hrv.Gender.female,
      );

      expect(norm, isNotNull);
      expect(norm!.ageMin, equals(26));
      expect(norm.ageMax, equals(35));
      expect(norm.gender, equals(hrv.Gender.female));
    });

    test('getNormGroup returns null for invalid age', () {
      final norm = hrv.HrvNormalizationService.getNormGroup(
        150,
        hrv.Gender.male,
      );

      expect(norm, isNull);
    });

    test('getNormGroup distinguishes between male and female norms', () {
      final maleNorm = hrv.HrvNormalizationService.getNormGroup(
        30,
        hrv.Gender.male,
      );
      final femaleNorm = hrv.HrvNormalizationService.getNormGroup(
        30,
        hrv.Gender.female,
      );

      expect(maleNorm!.rmssd50th, lessThan(femaleNorm!.rmssd50th));
    });
  });

  group('HrvNormalizationService - RMSSD Percentile Calculation', () {
    test('calculateRmssdPercentile returns ~5 for very low RMSSD value', () {
      final percentile = hrv.HrvNormalizationService.calculateRmssdPercentile(
        5.0,
        22,
        hrv.Gender.male,
      );

      expect(percentile, isNotNull);
      expect(percentile!, lessThanOrEqualTo(10));
    });

    test('calculateRmssdPercentile returns ~50 for median RMSSD value', () {
      final percentile = hrv.HrvNormalizationService.calculateRmssdPercentile(
        43.0,
        22,
        hrv.Gender.male,
      );

      expect(percentile, isNotNull);
      expect(percentile!, greaterThanOrEqualTo(40));
      expect(percentile, lessThanOrEqualTo(60));
    });

    test('calculateRmssdPercentile returns ~95 for very high RMSSD value', () {
      final percentile = hrv.HrvNormalizationService.calculateRmssdPercentile(
        120.0,
        22,
        hrv.Gender.male,
      );

      expect(percentile, isNotNull);
      expect(percentile!, greaterThanOrEqualTo(90));
    });

    test(
      'calculateRmssdPercentile performs linear interpolation correctly',
      () {
        // Test between 5th and 25th percentile
        final p5 = hrv.HrvNormalizationService.calculateRmssdPercentile(
          15.0,
          22,
          hrv.Gender.male,
        ); // At 5th percentile
        final p15 = hrv.HrvNormalizationService.calculateRmssdPercentile(
          21.0,
          22,
          hrv.Gender.male,
        ); // Somewhere between 5th and 25th
        final p25 = hrv.HrvNormalizationService.calculateRmssdPercentile(
          27.0,
          22,
          hrv.Gender.male,
        ); // At 25th percentile

        expect(p5!, lessThanOrEqualTo(10));
        expect(p15, greaterThan(p5));
        expect(p25, greaterThan(p15!));
        expect(p25!, lessThanOrEqualTo(30));
      },
    );

    test('calculateRmssdPercentile returns null for invalid age', () {
      final percentile = hrv.HrvNormalizationService.calculateRmssdPercentile(
        30.0,
        150,
        hrv.Gender.male,
      );

      expect(percentile, isNull);
    });

    test('calculateRmssdPercentile handles edge case of zero RMSSD', () {
      final percentile = hrv.HrvNormalizationService.calculateRmssdPercentile(
        0.0,
        22,
        hrv.Gender.male,
      );

      expect(percentile, isNotNull);
      expect(percentile!, lessThanOrEqualTo(5));
    });

    test(
      'calculateRmssdPercentile returns same percentile for exact boundary values',
      () {
        final percentile5 =
            hrv.HrvNormalizationService.calculateRmssdPercentile(
              15.0,
              22,
              hrv.Gender.male,
            );
        final percentile25 =
            hrv.HrvNormalizationService.calculateRmssdPercentile(
              27.0,
              22,
              hrv.Gender.male,
            );
        final percentile50 =
            hrv.HrvNormalizationService.calculateRmssdPercentile(
              43.0,
              22,
              hrv.Gender.male,
            );

        expect(percentile5!, closeTo(5.0, 2));
        expect(percentile25!, closeTo(25.0, 2));
        expect(percentile50!, closeTo(50.0, 2));
      },
    );
  });

  group('HrvNormalizationService - SDNN Percentile Calculation', () {
    test('calculateSdnnPercentile returns ~5 for very low SDNN value', () {
      final percentile = hrv.HrvNormalizationService.calculateSdnnPercentile(
        20.0,
        22,
        hrv.Gender.male,
      );

      expect(percentile, isNotNull);
      expect(percentile!, lessThanOrEqualTo(10));
    });

    test('calculateSdnnPercentile returns ~50 for median SDNN value', () {
      final percentile = hrv.HrvNormalizationService.calculateSdnnPercentile(
        97.0,
        22,
        hrv.Gender.male,
      );

      expect(percentile, isNotNull);
      expect(percentile!, greaterThanOrEqualTo(40));
      expect(percentile, lessThanOrEqualTo(60));
    });

    test('calculateSdnnPercentile returns ~95 for very high SDNN value', () {
      final percentile = hrv.HrvNormalizationService.calculateSdnnPercentile(
        250.0,
        22,
        hrv.Gender.male,
      );

      expect(percentile, isNotNull);
      expect(percentile!, greaterThanOrEqualTo(90));
    });

    test('calculateSdnnPercentile returns null for invalid age', () {
      final percentile = hrv.HrvNormalizationService.calculateSdnnPercentile(
        80.0,
        150,
        hrv.Gender.male,
      );

      expect(percentile, isNull);
    });
  });

  group('HrvNormalizationService - Score Normalization', () {
    test(
      'normalizeRmssdToScore returns valid score for healthy individual',
      () {
        final score = hrv.HrvNormalizationService.normalizeRmssdToScore(
          43.0,
          22,
          hrv.Gender.male,
        );

        expect(score, isNotNull);
        expect(score!, greaterThanOrEqualTo(0));
        expect(score, lessThanOrEqualTo(100));
      },
    );

    test('normalizeRmssdToScore returns null for invalid age', () {
      final score = hrv.HrvNormalizationService.normalizeRmssdToScore(
        43.0,
        150,
        hrv.Gender.male,
      );

      expect(score, isNull);
    });

    test('normalizeSdnnToScore returns valid score for healthy individual', () {
      final score = hrv.HrvNormalizationService.normalizeSdnnToScore(
        97.0,
        22,
        hrv.Gender.male,
      );

      expect(score, isNotNull);
      expect(score!, greaterThanOrEqualTo(0));
      expect(score, lessThanOrEqualTo(100));
    });

    test('normalizeSdnnToScore returns null for invalid age', () {
      final score = hrv.HrvNormalizationService.normalizeSdnnToScore(
        97.0,
        150,
        hrv.Gender.male,
      );

      expect(score, isNull);
    });

    test(
      'normalizeRmssdToScore and calculateRmssdPercentile return same value',
      () {
        final normalized = hrv.HrvNormalizationService.normalizeRmssdToScore(
          43.0,
          22,
          hrv.Gender.male,
        );
        final percentile = hrv.HrvNormalizationService.calculateRmssdPercentile(
          43.0,
          22,
          hrv.Gender.male,
        );

        expect(normalized, equals(percentile));
      },
    );
  });

  group('HrvNormalizationService - Status Classification', () {
    test('classifyHrvStatus returns Poor for score < 25', () {
      expect(
        hrv.HrvNormalizationService.classifyHrvStatus(20.0),
        equals('Poor'),
      );
      expect(
        hrv.HrvNormalizationService.classifyHrvStatus(0.0),
        equals('Poor'),
      );
      expect(
        hrv.HrvNormalizationService.classifyHrvStatus(24.9),
        equals('Poor'),
      );
    });

    test('classifyHrvStatus returns Below Average for 25 <= score < 50', () {
      expect(
        hrv.HrvNormalizationService.classifyHrvStatus(25.0),
        equals('Below Average'),
      );
      expect(
        hrv.HrvNormalizationService.classifyHrvStatus(37.5),
        equals('Below Average'),
      );
      expect(
        hrv.HrvNormalizationService.classifyHrvStatus(49.9),
        equals('Below Average'),
      );
    });

    test('classifyHrvStatus returns Above Average for 50 <= score < 75', () {
      expect(
        hrv.HrvNormalizationService.classifyHrvStatus(50.0),
        equals('Above Average'),
      );
      expect(
        hrv.HrvNormalizationService.classifyHrvStatus(62.5),
        equals('Above Average'),
      );
      expect(
        hrv.HrvNormalizationService.classifyHrvStatus(74.9),
        equals('Above Average'),
      );
    });

    test('classifyHrvStatus returns Excellent for score >= 75', () {
      expect(
        hrv.HrvNormalizationService.classifyHrvStatus(75.0),
        equals('Excellent'),
      );
      expect(
        hrv.HrvNormalizationService.classifyHrvStatus(85.0),
        equals('Excellent'),
      );
      expect(
        hrv.HrvNormalizationService.classifyHrvStatus(100.0),
        equals('Excellent'),
      );
    });
  });

  group('HrvNormalizationService - HRV Interpretation', () {
    test('getHrvInterpretation returns poor interpretation for low score', () {
      final interpretation = hrv.HrvNormalizationService.getHrvInterpretation(
        20.0,
      );

      expect(interpretation, contains('Stressed'));
      expect(interpretation, contains('rest'));
    });

    test(
      'getHrvInterpretation returns below average interpretation for moderate score',
      () {
        final interpretation = hrv.HrvNormalizationService.getHrvInterpretation(
          40.0,
        );

        expect(interpretation, contains('Moderately stressed'));
      },
    );

    test(
      'getHrvInterpretation returns above average interpretation for good score',
      () {
        final interpretation = hrv.HrvNormalizationService.getHrvInterpretation(
          60.0,
        );

        expect(interpretation, contains('Good recovery'));
      },
    );

    test(
      'getHrvInterpretation returns excellent interpretation for high score',
      () {
        final interpretation = hrv.HrvNormalizationService.getHrvInterpretation(
          85.0,
        );

        expect(interpretation, contains('Excellent'));
      },
    );
  });

  group('HrvNormalizationService - Gender Differences', () {
    test(
      'Female HRV norms are generally higher than male norms for same age',
      () {
        final maleSd50 = hrv.HrvNormalizationService.getNormGroup(
          30,
          hrv.Gender.male,
        )!.sdnn50th;
        final femaleSd50 = hrv.HrvNormalizationService.getNormGroup(
          30,
          hrv.Gender.female,
        )!.sdnn50th;

        expect(femaleSd50, greaterThan(maleSd50));
      },
    );

    test('Female RMSSD norms are higher than male norms across age groups', () {
      const ages = [20, 30, 40, 50, 60];

      for (final age in ages) {
        final maleNorm = hrv.HrvNormalizationService.getNormGroup(
          age,
          hrv.Gender.male,
        );
        final femaleNorm = hrv.HrvNormalizationService.getNormGroup(
          age,
          hrv.Gender.female,
        );

        expect(femaleNorm!.rmssd50th, greaterThan(maleNorm!.rmssd50th));
      }
    });
  });

  group('HrvNormalizationService - Age Effects', () {
    test('HRV values decrease with increasing age for males', () {
      final age20 = hrv.HrvNormalizationService.getNormGroup(
        20,
        hrv.Gender.male,
      )!;
      final age40 = hrv.HrvNormalizationService.getNormGroup(
        40,
        hrv.Gender.male,
      )!;
      final age60 = hrv.HrvNormalizationService.getNormGroup(
        60,
        hrv.Gender.male,
      )!;

      expect(age20.rmssd50th, greaterThan(age40.rmssd50th));
      expect(age40.rmssd50th, greaterThan(age60.rmssd50th));
    });

    test('HRV values decrease with increasing age for females', () {
      final age20 = hrv.HrvNormalizationService.getNormGroup(
        20,
        hrv.Gender.female,
      )!;
      final age40 = hrv.HrvNormalizationService.getNormGroup(
        40,
        hrv.Gender.female,
      )!;
      final age60 = hrv.HrvNormalizationService.getNormGroup(
        60,
        hrv.Gender.female,
      )!;

      expect(age20.rmssd50th, greaterThan(age40.rmssd50th));
      expect(age40.rmssd50th, greaterThan(age60.rmssd50th));
    });
  });

  group('HrvNormalizationService - Age Boundary Cases', () {
    test('getNormGroup handles age 18 (minimum age)', () {
      final norm = hrv.HrvNormalizationService.getNormGroup(
        18,
        hrv.Gender.male,
      );

      expect(norm, isNotNull);
      expect(norm!.ageMin, equals(18));
    });

    test('getNormGroup handles age 120 (maximum age in 65+ bracket)', () {
      final norm = hrv.HrvNormalizationService.getNormGroup(
        120,
        hrv.Gender.female,
      );

      expect(norm, isNotNull);
      expect(norm!.ageMin, equals(65));
      expect(norm.ageMax, equals(120));
    });

    test('getNormGroup returns null for age 17 (below minimum)', () {
      final norm = hrv.HrvNormalizationService.getNormGroup(
        17,
        hrv.Gender.male,
      );

      expect(norm, isNull);
    });

    test('getNormGroup returns null for age 121 (above maximum)', () {
      final norm = hrv.HrvNormalizationService.getNormGroup(
        121,
        hrv.Gender.male,
      );

      expect(norm, isNull);
    });
  });

  group('HrvNormalizationService - Edge Cases', () {
    test('calculateRmssdPercentile handles very high RMSSD gracefully', () {
      final percentile = hrv.HrvNormalizationService.calculateRmssdPercentile(
        500.0,
        22,
        hrv.Gender.male,
      );

      expect(percentile, isNotNull);
      expect(percentile!, greaterThanOrEqualTo(95));
      expect(percentile, lessThanOrEqualTo(100));
    });

    test('normalizeRmssdToScore returns value in valid range 0-100', () {
      const testRmssdValues = [5.0, 20.0, 43.0, 70.0, 150.0];

      for (final rmssd in testRmssdValues) {
        final score = hrv.HrvNormalizationService.normalizeRmssdToScore(
          rmssd,
          30,
          hrv.Gender.male,
        );

        if (score != null) {
          expect(score, greaterThanOrEqualTo(0));
          expect(score, lessThanOrEqualTo(100));
        }
      }
    });

    test('normalizeRmssdToScore maintains monotonic increase with RMSSD', () {
      final score1 = hrv.HrvNormalizationService.normalizeRmssdToScore(
        30.0,
        30,
        hrv.Gender.male,
      );
      final score2 = hrv.HrvNormalizationService.normalizeRmssdToScore(
        50.0,
        30,
        hrv.Gender.male,
      );
      final score3 = hrv.HrvNormalizationService.normalizeRmssdToScore(
        80.0,
        30,
        hrv.Gender.male,
      );

      expect(score1, lessThanOrEqualTo(score2!));
      expect(score2, lessThanOrEqualTo(score3!));
    });
  });
}
