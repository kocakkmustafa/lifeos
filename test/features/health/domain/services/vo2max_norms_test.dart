import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/services/vo2max_norms.dart'
    as vo2max;

void main() {
  group('VO2maxNormGroup', () {
    test('matchesAge returns true when age is within range', () {
      const normGroup = vo2max.VO2maxNormGroup(
        ageMin: 18,
        ageMax: 25,
        gender: vo2max.Gender.male,
        vo2max5th: 28,
        vo2max25th: 38,
        vo2max50th: 46,
        vo2max75th: 54,
        vo2max95th: 65,
        poorThreshold: 35,
        fairThreshold: 42,
        goodThreshold: 51,
        excellentThreshold: 60,
      );

      expect(normGroup.matchesAge(18), isTrue);
      expect(normGroup.matchesAge(22), isTrue);
      expect(normGroup.matchesAge(25), isTrue);
    });

    test('matchesAge returns false when age is outside range', () {
      const normGroup = vo2max.VO2maxNormGroup(
        ageMin: 18,
        ageMax: 25,
        gender: vo2max.Gender.male,
        vo2max5th: 28,
        vo2max25th: 38,
        vo2max50th: 46,
        vo2max75th: 54,
        vo2max95th: 65,
        poorThreshold: 35,
        fairThreshold: 42,
        goodThreshold: 51,
        excellentThreshold: 60,
      );

      expect(normGroup.matchesAge(17), isFalse);
      expect(normGroup.matchesAge(26), isFalse);
    });
  });

  group('VO2maxNormalizationService - Get Norm Group', () {
    test('getNormGroup returns correct male norm group for age 22', () {
      final norm = vo2max.VO2maxNormalizationService.getNormGroup(
        22,
        vo2max.Gender.male,
      );

      expect(norm, isNotNull);
      expect(norm!.ageMin, equals(18));
      expect(norm.ageMax, equals(25));
      expect(norm.gender, equals(vo2max.Gender.male));
    });

    test('getNormGroup returns correct female norm group for age 35', () {
      final norm = vo2max.VO2maxNormalizationService.getNormGroup(
        35,
        vo2max.Gender.female,
      );

      expect(norm, isNotNull);
      expect(norm!.ageMin, equals(26));
      expect(norm.ageMax, equals(35));
      expect(norm.gender, equals(vo2max.Gender.female));
    });

    test('getNormGroup returns null for invalid age', () {
      final norm = vo2max.VO2maxNormalizationService.getNormGroup(
        150,
        vo2max.Gender.male,
      );

      expect(norm, isNull);
    });

    test('getNormGroup distinguishes between male and female norms', () {
      final maleNorm = vo2max.VO2maxNormalizationService.getNormGroup(
        30,
        vo2max.Gender.male,
      );
      final femaleNorm = vo2max.VO2maxNormalizationService.getNormGroup(
        30,
        vo2max.Gender.female,
      );

      expect(maleNorm!.vo2max50th, greaterThan(femaleNorm!.vo2max50th));
    });
  });

  group('VO2maxNormalizationService - VO2max Percentile Calculation', () {
    test('calculateVO2maxPercentile returns ~5 for very low VO2max value', () {
      final percentile =
          vo2max.VO2maxNormalizationService.calculateVO2maxPercentile(
            20.0,
            22,
            vo2max.Gender.male,
          );

      expect(percentile, isNotNull);
      expect(percentile!, lessThanOrEqualTo(10));
    });

    test('calculateVO2maxPercentile returns ~50 for median VO2max value', () {
      final percentile =
          vo2max.VO2maxNormalizationService.calculateVO2maxPercentile(
            46.0,
            22,
            vo2max.Gender.male,
          );

      expect(percentile, isNotNull);
      expect(percentile!, greaterThanOrEqualTo(40));
      expect(percentile, lessThanOrEqualTo(60));
    });

    test(
      'calculateVO2maxPercentile returns ~95 for very high VO2max value',
      () {
        final percentile =
            vo2max.VO2maxNormalizationService.calculateVO2maxPercentile(
              70.0,
              22,
              vo2max.Gender.male,
            );

        expect(percentile, isNotNull);
        expect(percentile!, greaterThanOrEqualTo(90));
      },
    );

    test(
      'calculateVO2maxPercentile performs linear interpolation correctly',
      () {
        // Test between 5th and 25th percentile
        final p5 = vo2max.VO2maxNormalizationService.calculateVO2maxPercentile(
          28.0,
          22,
          vo2max.Gender.male,
        ); // At 5th percentile
        final p15 = vo2max.VO2maxNormalizationService.calculateVO2maxPercentile(
          33.0,
          22,
          vo2max.Gender.male,
        ); // Between 5th and 25th
        final p25 = vo2max.VO2maxNormalizationService.calculateVO2maxPercentile(
          38.0,
          22,
          vo2max.Gender.male,
        ); // At 25th percentile

        expect(p5!, lessThanOrEqualTo(10));
        expect(p15, greaterThan(p5));
        expect(p25, greaterThan(p15!));
        expect(p25!, lessThanOrEqualTo(30));
      },
    );

    test('calculateVO2maxPercentile returns null for invalid age', () {
      final percentile =
          vo2max.VO2maxNormalizationService.calculateVO2maxPercentile(
            45.0,
            150,
            vo2max.Gender.male,
          );

      expect(percentile, isNull);
    });

    test('calculateVO2maxPercentile handles edge case of zero VO2max', () {
      final percentile =
          vo2max.VO2maxNormalizationService.calculateVO2maxPercentile(
            0.0,
            22,
            vo2max.Gender.male,
          );

      expect(percentile, isNotNull);
      expect(percentile!, lessThanOrEqualTo(5));
    });

    test(
      'calculateVO2maxPercentile returns same percentile for exact boundary values',
      () {
        final percentile5 =
            vo2max.VO2maxNormalizationService.calculateVO2maxPercentile(
              28.0,
              22,
              vo2max.Gender.male,
            );
        final percentile25 =
            vo2max.VO2maxNormalizationService.calculateVO2maxPercentile(
              38.0,
              22,
              vo2max.Gender.male,
            );
        final percentile50 =
            vo2max.VO2maxNormalizationService.calculateVO2maxPercentile(
              46.0,
              22,
              vo2max.Gender.male,
            );

        expect(percentile5!, closeTo(5.0, 2));
        expect(percentile25!, closeTo(25.0, 2));
        expect(percentile50!, closeTo(50.0, 2));
      },
    );
  });

  group('VO2maxNormalizationService - VO2max Classification', () {
    test('classifyVO2max returns poor for low VO2max value', () {
      final classification = vo2max.VO2maxNormalizationService.classifyVO2max(
        30.0,
        22,
        vo2max.Gender.male,
      );

      expect(classification, equals(vo2max.VO2maxClassification.poor));
    });

    test('classifyVO2max returns fair for moderate VO2max value', () {
      final classification = vo2max.VO2maxNormalizationService.classifyVO2max(
        40.0,
        22,
        vo2max.Gender.male,
      );

      expect(classification, equals(vo2max.VO2maxClassification.fair));
    });

    test('classifyVO2max returns good for above-average VO2max value', () {
      final classification = vo2max.VO2maxNormalizationService.classifyVO2max(
        48.0,
        22,
        vo2max.Gender.male,
      );

      expect(classification, equals(vo2max.VO2maxClassification.good));
    });

    test('classifyVO2max returns excellent for high VO2max value', () {
      final classification = vo2max.VO2maxNormalizationService.classifyVO2max(
        55.0,
        22,
        vo2max.Gender.male,
      );

      expect(classification, equals(vo2max.VO2maxClassification.excellent));
    });

    test('classifyVO2max returns superior for very high VO2max value', () {
      final classification = vo2max.VO2maxNormalizationService.classifyVO2max(
        65.0,
        22,
        vo2max.Gender.male,
      );

      expect(classification, equals(vo2max.VO2maxClassification.superior));
    });

    test('classifyVO2max returns null for invalid age', () {
      final classification = vo2max.VO2maxNormalizationService.classifyVO2max(
        45.0,
        150,
        vo2max.Gender.male,
      );

      expect(classification, isNull);
    });

    test('classifyVO2max respects gender-specific thresholds', () {
      final maleClassification =
          vo2max.VO2maxNormalizationService.classifyVO2max(
            45.0,
            22,
            vo2max.Gender.male,
          );
      final femaleClassification =
          vo2max.VO2maxNormalizationService.classifyVO2max(
            45.0,
            22,
            vo2max.Gender.female,
          );

      // Same VO2max (45 ml/kg/min) at age 22 lands in different categories by
      // sex. Per Cooper Institute / ACSM norms for the 20-29 bracket, 45 is
      // "Good" for men (male excellent threshold = 60) and "Excellent" for
      // women — Superior/Elite for women 20-29 only begins at ~47-48 ml/kg/min.
      expect(maleClassification, equals(vo2max.VO2maxClassification.good));
      expect(
        femaleClassification,
        equals(vo2max.VO2maxClassification.excellent),
      );
    });
  });

  group('VO2maxNormalizationService - Classification String Conversion', () {
    test('classificationToString converts poor correctly', () {
      expect(
        vo2max.VO2maxNormalizationService.classificationToString(
          vo2max.VO2maxClassification.poor,
        ),
        equals('Poor'),
      );
    });

    test('classificationToString converts fair correctly', () {
      expect(
        vo2max.VO2maxNormalizationService.classificationToString(
          vo2max.VO2maxClassification.fair,
        ),
        equals('Fair'),
      );
    });

    test('classificationToString converts good correctly', () {
      expect(
        vo2max.VO2maxNormalizationService.classificationToString(
          vo2max.VO2maxClassification.good,
        ),
        equals('Good'),
      );
    });

    test('classificationToString converts excellent correctly', () {
      expect(
        vo2max.VO2maxNormalizationService.classificationToString(
          vo2max.VO2maxClassification.excellent,
        ),
        equals('Excellent'),
      );
    });

    test('classificationToString converts superior correctly', () {
      expect(
        vo2max.VO2maxNormalizationService.classificationToString(
          vo2max.VO2maxClassification.superior,
        ),
        equals('Superior'),
      );
    });
  });

  group('VO2maxNormalizationService - Score Normalization', () {
    test(
      'normalizeVO2maxToScore returns valid score for healthy individual',
      () {
        final score = vo2max.VO2maxNormalizationService.normalizeVO2maxToScore(
          46.0,
          22,
          vo2max.Gender.male,
        );

        expect(score, isNotNull);
        expect(score!, greaterThanOrEqualTo(0));
        expect(score, lessThanOrEqualTo(100));
      },
    );

    test('normalizeVO2maxToScore returns null for invalid age', () {
      final score = vo2max.VO2maxNormalizationService.normalizeVO2maxToScore(
        45.0,
        150,
        vo2max.Gender.male,
      );

      expect(score, isNull);
    });

    test('normalizeVO2maxToScore equals calculateVO2maxPercentile', () {
      final normalized =
          vo2max.VO2maxNormalizationService.normalizeVO2maxToScore(
            46.0,
            22,
            vo2max.Gender.male,
          );
      final percentile =
          vo2max.VO2maxNormalizationService.calculateVO2maxPercentile(
            46.0,
            22,
            vo2max.Gender.male,
          );

      expect(normalized, equals(percentile));
    });

    test('normalizeVO2maxToScore maintains monotonic increase with VO2max', () {
      final score1 = vo2max.VO2maxNormalizationService.normalizeVO2maxToScore(
        35.0,
        30,
        vo2max.Gender.male,
      );
      final score2 = vo2max.VO2maxNormalizationService.normalizeVO2maxToScore(
        45.0,
        30,
        vo2max.Gender.male,
      );
      final score3 = vo2max.VO2maxNormalizationService.normalizeVO2maxToScore(
        55.0,
        30,
        vo2max.Gender.male,
      );

      expect(score1, lessThanOrEqualTo(score2!));
      expect(score2, lessThanOrEqualTo(score3!));
    });
  });

  group('VO2maxNormalizationService - Fitness Recommendations', () {
    test(
      'getFitnessRecommendation provides guidance for poor classification',
      () {
        final recommendation =
            vo2max.VO2maxNormalizationService.getFitnessRecommendation(
              vo2max.VO2maxClassification.poor,
            );

        expect(recommendation, contains('low-intensity'));
        expect(recommendation, contains('150 minutes'));
      },
    );

    test(
      'getFitnessRecommendation provides guidance for fair classification',
      () {
        final recommendation =
            vo2max.VO2maxNormalizationService.getFitnessRecommendation(
              vo2max.VO2maxClassification.fair,
            );

        expect(recommendation, contains('moderate intensity'));
      },
    );

    test(
      'getFitnessRecommendation provides guidance for good classification',
      () {
        final recommendation =
            vo2max.VO2maxNormalizationService.getFitnessRecommendation(
              vo2max.VO2maxClassification.good,
            );

        expect(recommendation, contains('HIIT'));
      },
    );

    test(
      'getFitnessRecommendation provides guidance for excellent classification',
      () {
        final recommendation =
            vo2max.VO2maxNormalizationService.getFitnessRecommendation(
              vo2max.VO2maxClassification.excellent,
            );

        expect(recommendation, contains('Excellent'));
      },
    );

    test(
      'getFitnessRecommendation provides guidance for superior classification',
      () {
        final recommendation =
            vo2max.VO2maxNormalizationService.getFitnessRecommendation(
              vo2max.VO2maxClassification.superior,
            );

        expect(recommendation, contains('Superior'));
        expect(recommendation, contains('endurance'));
      },
    );
  });

  group('VO2maxNormalizationService - VO2max Interpretation', () {
    test(
      'getVO2maxInterpretation returns poor interpretation for low score',
      () {
        final interpretation =
            vo2max.VO2maxNormalizationService.getVO2maxInterpretation(20.0);

        expect(interpretation, contains('Below average'));
      },
    );

    test(
      'getVO2maxInterpretation returns average interpretation for moderate score',
      () {
        final interpretation =
            vo2max.VO2maxNormalizationService.getVO2maxInterpretation(40.0);

        expect(interpretation, contains('Average'));
      },
    );

    test(
      'getVO2maxInterpretation returns above average interpretation for good score',
      () {
        final interpretation =
            vo2max.VO2maxNormalizationService.getVO2maxInterpretation(60.0);

        expect(interpretation, contains('Above average'));
      },
    );

    test(
      'getVO2maxInterpretation returns excellent interpretation for high score',
      () {
        final interpretation =
            vo2max.VO2maxNormalizationService.getVO2maxInterpretation(85.0);

        expect(interpretation, contains('Excellent'));
      },
    );
  });

  group('VO2maxNormalizationService - Cardiorespiratory Age Estimation', () {
    test(
      'estimateCardiorespiratoryAge returns age for typical VO2max value',
      () {
        final age =
            vo2max.VO2maxNormalizationService.estimateCardiorespiratoryAge(
              40.0,
              vo2max.Gender.male,
            );

        expect(age, isNotNull);
        expect(age!, greaterThanOrEqualTo(18));
        expect(age, lessThanOrEqualTo(65));
      },
    );

    test(
      'estimateCardiorespiratoryAge returns lower age for higher VO2max',
      () {
        final youngAge =
            vo2max.VO2maxNormalizationService.estimateCardiorespiratoryAge(
              50.0,
              vo2max.Gender.male,
            );
        final oldAge =
            vo2max.VO2maxNormalizationService.estimateCardiorespiratoryAge(
              30.0,
              vo2max.Gender.male,
            );

        expect(youngAge!, lessThan(oldAge!));
      },
    );

    test('estimateCardiorespiratoryAge handles very low VO2max', () {
      final age =
          vo2max.VO2maxNormalizationService.estimateCardiorespiratoryAge(
            15.0,
            vo2max.Gender.female,
          );

      expect(age, isNotNull);
      expect(age!, greaterThanOrEqualTo(18));
    });

    test('estimateCardiorespiratoryAge returns null for very high VO2max', () {
      final age =
          vo2max.VO2maxNormalizationService.estimateCardiorespiratoryAge(
            80.0,
            vo2max.Gender.male,
          );

      expect(age, isNull);
    });

    test('estimateCardiorespiratoryAge respects gender in estimation', () {
      const vo2maxVal = 40.0;
      final maleAge =
          vo2max.VO2maxNormalizationService.estimateCardiorespiratoryAge(
            vo2maxVal,
            vo2max.Gender.male,
          );
      final femaleAge =
          vo2max.VO2maxNormalizationService.estimateCardiorespiratoryAge(
            vo2maxVal,
            vo2max.Gender.female,
          );

      expect(maleAge, isNotNull);
      expect(femaleAge, isNotNull);
    });
  });

  group('VO2maxNormalizationService - Gender Differences', () {
    test(
      'Male VO2max norms are generally higher than female norms for same age',
      () {
        final maleVO2 = vo2max.VO2maxNormalizationService.getNormGroup(
          30,
          vo2max.Gender.male,
        )!.vo2max50th;
        final femaleVO2 = vo2max.VO2maxNormalizationService.getNormGroup(
          30,
          vo2max.Gender.female,
        )!.vo2max50th;

        expect(maleVO2, greaterThan(femaleVO2));
      },
    );

    test('Male VO2max norms are higher across all age groups', () {
      const ages = [20, 30, 40, 50, 60];

      for (final age in ages) {
        final maleNorm = vo2max.VO2maxNormalizationService.getNormGroup(
          age,
          vo2max.Gender.male,
        );
        final femaleNorm = vo2max.VO2maxNormalizationService.getNormGroup(
          age,
          vo2max.Gender.female,
        );

        expect(maleNorm!.vo2max50th, greaterThan(femaleNorm!.vo2max50th));
      }
    });

    test('Gender differences in classification thresholds are appropriate', () {
      const age = 30;
      final maleNorm = vo2max.VO2maxNormalizationService.getNormGroup(
        age,
        vo2max.Gender.male,
      )!;
      final femaleNorm = vo2max.VO2maxNormalizationService.getNormGroup(
        age,
        vo2max.Gender.female,
      )!;

      expect(maleNorm.goodThreshold, greaterThan(femaleNorm.goodThreshold));
    });
  });

  group('VO2maxNormalizationService - Age Effects', () {
    test('VO2max norms decrease with increasing age for males', () {
      final age20 = vo2max.VO2maxNormalizationService.getNormGroup(
        20,
        vo2max.Gender.male,
      )!;
      final age40 = vo2max.VO2maxNormalizationService.getNormGroup(
        40,
        vo2max.Gender.male,
      )!;
      final age60 = vo2max.VO2maxNormalizationService.getNormGroup(
        60,
        vo2max.Gender.male,
      )!;

      expect(age20.vo2max50th, greaterThan(age40.vo2max50th));
      expect(age40.vo2max50th, greaterThan(age60.vo2max50th));
    });

    test('VO2max norms decrease with increasing age for females', () {
      final age20 = vo2max.VO2maxNormalizationService.getNormGroup(
        20,
        vo2max.Gender.female,
      )!;
      final age40 = vo2max.VO2maxNormalizationService.getNormGroup(
        40,
        vo2max.Gender.female,
      )!;
      final age60 = vo2max.VO2maxNormalizationService.getNormGroup(
        60,
        vo2max.Gender.female,
      )!;

      expect(age20.vo2max50th, greaterThan(age40.vo2max50th));
      expect(age40.vo2max50th, greaterThan(age60.vo2max50th));
    });
  });

  group('VO2maxNormalizationService - Age Boundary Cases', () {
    test('getNormGroup handles age 18 (minimum age)', () {
      final norm = vo2max.VO2maxNormalizationService.getNormGroup(
        18,
        vo2max.Gender.male,
      );

      expect(norm, isNotNull);
      expect(norm!.ageMin, equals(18));
    });

    test('getNormGroup handles age 120 (maximum age in 65+ bracket)', () {
      final norm = vo2max.VO2maxNormalizationService.getNormGroup(
        120,
        vo2max.Gender.female,
      );

      expect(norm, isNotNull);
      expect(norm!.ageMin, equals(65));
    });

    test('getNormGroup returns null for age 17 (below minimum)', () {
      final norm = vo2max.VO2maxNormalizationService.getNormGroup(
        17,
        vo2max.Gender.male,
      );

      expect(norm, isNull);
    });

    test('getNormGroup returns null for age 121 (above maximum)', () {
      final norm = vo2max.VO2maxNormalizationService.getNormGroup(
        121,
        vo2max.Gender.male,
      );

      expect(norm, isNull);
    });
  });

  group('VO2maxNormalizationService - Edge Cases', () {
    test('calculateVO2maxPercentile handles very high VO2max gracefully', () {
      final percentile =
          vo2max.VO2maxNormalizationService.calculateVO2maxPercentile(
            100.0,
            22,
            vo2max.Gender.male,
          );

      expect(percentile, isNotNull);
      expect(percentile!, greaterThanOrEqualTo(95));
    });

    test('normalizeVO2maxToScore returns value in valid range 0-100', () {
      const testVO2maxValues = [15.0, 30.0, 45.0, 55.0, 70.0];

      for (final vo2maxVal in testVO2maxValues) {
        final score = vo2max.VO2maxNormalizationService.normalizeVO2maxToScore(
          vo2maxVal,
          30,
          vo2max.Gender.male,
        );

        if (score != null) {
          expect(score, greaterThanOrEqualTo(0));
          expect(score, lessThanOrEqualTo(100));
        }
      }
    });
  });
}
