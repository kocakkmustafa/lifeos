import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/services/bmr_calculator.dart'
    as bmr;

void main() {
  group('BmrResult', () {
    test('BmrResult stores all fields correctly', () {
      const result = bmr.BmrResult(
        bmrCalories: 1600.0,
        method: 'Mifflin-St Jeor',
        description: 'Test method',
        tdeeCalories: 2400.0,
        activityFactor: 1.5,
      );

      expect(result.bmrCalories, equals(1600.0));
      expect(result.method, equals('Mifflin-St Jeor'));
      expect(result.description, contains('Test method'));
      expect(result.tdeeCalories, equals(2400.0));
      expect(result.activityFactor, equals(1.5));
    });
  });

  group('BmrCalculator - Mifflin-St Jeor Equation', () {
    test('calculateMifflinStJeor returns correct BMR for male example', () {
      final bmrValue = bmr.BmrCalculator.calculateMifflinStJeor(
        weightKg: 80,
        heightCm: 180,
        ageYears: 30,
        sex: bmr.BiologicalSex.male,
      );

      // Formula: (10 × 80) + (6.25 × 180) - (5 × 30) + 5 = 1780
      expect(bmrValue, closeTo(1780, 10));
    });

    test('calculateMifflinStJeor returns correct BMR for female example', () {
      final bmrValue = bmr.BmrCalculator.calculateMifflinStJeor(
        weightKg: 65,
        heightCm: 165,
        ageYears: 30,
        sex: bmr.BiologicalSex.female,
      );

      // Formula: (10 × 65) + (6.25 × 165) - (5 × 30) - 161 = 1370.25
      expect(bmrValue, closeTo(1370, 10));
    });

    test(
      'calculateMifflinStJeor male BMR is higher than female for similar parameters',
      () {
        final maleBmrVal = bmr.BmrCalculator.calculateMifflinStJeor(
          weightKg: 75,
          heightCm: 175,
          ageYears: 30,
          sex: bmr.BiologicalSex.male,
        );

        final femaleBmrVal = bmr.BmrCalculator.calculateMifflinStJeor(
          weightKg: 75,
          heightCm: 175,
          ageYears: 30,
          sex: bmr.BiologicalSex.female,
        );

        expect(maleBmrVal, greaterThan(femaleBmrVal));
      },
    );

    test('calculateMifflinStJeor increases with weight', () {
      final bmr70 = bmr.BmrCalculator.calculateMifflinStJeor(
        weightKg: 70,
        heightCm: 180,
        ageYears: 30,
        sex: bmr.BiologicalSex.male,
      );

      final bmr90 = bmr.BmrCalculator.calculateMifflinStJeor(
        weightKg: 90,
        heightCm: 180,
        ageYears: 30,
        sex: bmr.BiologicalSex.male,
      );

      expect(bmr90, greaterThan(bmr70));
    });

    test('calculateMifflinStJeor increases with height', () {
      final bmr170 = bmr.BmrCalculator.calculateMifflinStJeor(
        weightKg: 80,
        heightCm: 170,
        ageYears: 30,
        sex: bmr.BiologicalSex.male,
      );

      final bmr190 = bmr.BmrCalculator.calculateMifflinStJeor(
        weightKg: 80,
        heightCm: 190,
        ageYears: 30,
        sex: bmr.BiologicalSex.male,
      );

      expect(bmr190, greaterThan(bmr170));
    });

    test('calculateMifflinStJeor decreases with age', () {
      final bmr20 = bmr.BmrCalculator.calculateMifflinStJeor(
        weightKg: 80,
        heightCm: 180,
        ageYears: 20,
        sex: bmr.BiologicalSex.male,
      );

      final bmr60 = bmr.BmrCalculator.calculateMifflinStJeor(
        weightKg: 80,
        heightCm: 180,
        ageYears: 60,
        sex: bmr.BiologicalSex.male,
      );

      expect(bmr20, greaterThan(bmr60));
    });

    test('calculateMifflinStJeor handles extreme weight values', () {
      final bmrLight = bmr.BmrCalculator.calculateMifflinStJeor(
        weightKg: 40,
        heightCm: 160,
        ageYears: 30,
        sex: bmr.BiologicalSex.female,
      );

      final bmrHeavy = bmr.BmrCalculator.calculateMifflinStJeor(
        weightKg: 150,
        heightCm: 180,
        ageYears: 30,
        sex: bmr.BiologicalSex.male,
      );

      expect(bmrLight, greaterThan(0));
      expect(bmrHeavy, greaterThan(bmrLight));
    });

    test('calculateMifflinStJeor handles minimum and maximum age values', () {
      final bmrYoung = bmr.BmrCalculator.calculateMifflinStJeor(
        weightKg: 80,
        heightCm: 180,
        ageYears: 18,
        sex: bmr.BiologicalSex.male,
      );

      final bmrOld = bmr.BmrCalculator.calculateMifflinStJeor(
        weightKg: 80,
        heightCm: 180,
        ageYears: 100,
        sex: bmr.BiologicalSex.male,
      );

      expect(bmrYoung, greaterThan(bmrOld));
    });
  });

  group('BmrCalculator - Katch-McArdle Equation', () {
    test('calculateKatchMcArdle returns correct BMR for example', () {
      final bmrKatch = bmr.BmrCalculator.calculateKatchMcArdle(
        weightKg: 80,
        bodyFatPercent: 15,
      );

      // LBM = 80 * (1 - 0.15) = 68
      // BMR = 370 + (21.6 * 68) = 370 + 1468.8 = 1838.8
      expect(bmrKatch, closeTo(1838.8, 10));
    });

    test(
      'calculateKatchMcArdle increases with weight at same body fat percentage',
      () {
        final bmr70 = bmr.BmrCalculator.calculateKatchMcArdle(
          weightKg: 70,
          bodyFatPercent: 15,
        );

        final bmr90 = bmr.BmrCalculator.calculateKatchMcArdle(
          weightKg: 90,
          bodyFatPercent: 15,
        );

        expect(bmr90, greaterThan(bmr70));
      },
    );

    test('calculateKatchMcArdle decreases with higher body fat percentage', () {
      final bmr10percent = bmr.BmrCalculator.calculateKatchMcArdle(
        weightKg: 80,
        bodyFatPercent: 10,
      );

      final bmr25percent = bmr.BmrCalculator.calculateKatchMcArdle(
        weightKg: 80,
        bodyFatPercent: 25,
      );

      expect(bmr10percent, greaterThan(bmr25percent));
    });

    test(
      'calculateKatchMcArdle throws error for negative body fat percentage',
      () {
        expect(
          () => bmr.BmrCalculator.calculateKatchMcArdle(
            weightKg: 80,
            bodyFatPercent: -5,
          ),
          throwsArgumentError,
        );
      },
    );

    test(
      'calculateKatchMcArdle throws error for body fat percentage > 100',
      () {
        expect(
          () => bmr.BmrCalculator.calculateKatchMcArdle(
            weightKg: 80,
            bodyFatPercent: 105,
          ),
          throwsArgumentError,
        );
      },
    );

    test('calculateKatchMcArdle handles boundary body fat percentages', () {
      final bmr0 = bmr.BmrCalculator.calculateKatchMcArdle(
        weightKg: 80,
        bodyFatPercent: 0,
      );

      final bmr100 = bmr.BmrCalculator.calculateKatchMcArdle(
        weightKg: 80,
        bodyFatPercent: 100,
      );

      expect(bmr0, greaterThan(0));
      expect(bmr100, greaterThan(0));
      expect(bmr0, greaterThan(bmr100));
    });

    test('calculateKatchMcArdle handles very lean individuals', () {
      final bmrKatch = bmr.BmrCalculator.calculateKatchMcArdle(
        weightKg: 85,
        bodyFatPercent: 5,
      );

      expect(bmrKatch, greaterThan(1700));
    });

    test('calculateKatchMcArdle handles high body fat individuals', () {
      final bmrKatch = bmr.BmrCalculator.calculateKatchMcArdle(
        weightKg: 100,
        bodyFatPercent: 40,
      );

      expect(bmrKatch, greaterThan(1000));
    });
  });

  group('BmrCalculator - Harris-Benedict Equation', () {
    test('calculateHarrisBenedict returns correct BMR for male example', () {
      final bmrHB = bmr.BmrCalculator.calculateHarrisBenedict(
        weightKg: 80,
        heightCm: 180,
        ageYears: 30,
        sex: bmr.BiologicalSex.male,
      );

      // Formula: 88.362 + (13.397 × 80) + (4.799 × 180) - (5.677 × 30)
      // = 88.362 + 1071.76 + 863.82 - 170.31 = 1853.632
      expect(bmrHB, closeTo(1854, 10));
    });

    test('calculateHarrisBenedict returns correct BMR for female example', () {
      final bmrHBFem = bmr.BmrCalculator.calculateHarrisBenedict(
        weightKg: 65,
        heightCm: 165,
        ageYears: 30,
        sex: bmr.BiologicalSex.female,
      );

      // Formula: 447.593 + (9.247 × 65) + (3.098 × 165) - (4.330 × 30)
      expect(bmrHBFem, closeTo(1420, 10));
    });

    test(
      'calculateHarrisBenedict male BMR is higher than female for similar parameters',
      () {
        final maleBmrHB = bmr.BmrCalculator.calculateHarrisBenedict(
          weightKg: 75,
          heightCm: 175,
          ageYears: 30,
          sex: bmr.BiologicalSex.male,
        );

        final femaleBmrHB = bmr.BmrCalculator.calculateHarrisBenedict(
          weightKg: 75,
          heightCm: 175,
          ageYears: 30,
          sex: bmr.BiologicalSex.female,
        );

        expect(maleBmrHB, greaterThan(femaleBmrHB));
      },
    );

    test('calculateHarrisBenedict increases with weight', () {
      final bmr70 = bmr.BmrCalculator.calculateHarrisBenedict(
        weightKg: 70,
        heightCm: 180,
        ageYears: 30,
        sex: bmr.BiologicalSex.male,
      );

      final bmr90 = bmr.BmrCalculator.calculateHarrisBenedict(
        weightKg: 90,
        heightCm: 180,
        ageYears: 30,
        sex: bmr.BiologicalSex.male,
      );

      expect(bmr90, greaterThan(bmr70));
    });
  });

  group('BmrCalculator - TDEE Calculation', () {
    test('calculateTdee multiplies BMR by activity factor correctly', () {
      final tdee = bmr.BmrCalculator.calculateTdee(
        bmr: 1700,
        activityFactor: 1.5,
      );

      expect(tdee, closeTo(2550, 10));
    });

    test('calculateTdee with sedentary activity factor', () {
      final tdee = bmr.BmrCalculator.calculateTdee(
        bmr: 1700,
        activityFactor: 1.2,
      );

      expect(tdee, closeTo(2040, 10));
    });

    test('calculateTdee with very active activity factor', () {
      final tdee = bmr.BmrCalculator.calculateTdee(
        bmr: 1700,
        activityFactor: 1.9,
      );

      expect(tdee, closeTo(3230, 10));
    });

    test('calculateTdee throws error for activity factor below 1.0', () {
      expect(
        () => bmr.BmrCalculator.calculateTdee(bmr: 1700, activityFactor: 0.9),
        throwsArgumentError,
      );
    });

    test('calculateTdee throws error for activity factor above 2.5', () {
      expect(
        () => bmr.BmrCalculator.calculateTdee(bmr: 1700, activityFactor: 2.6),
        throwsArgumentError,
      );
    });

    test('calculateTdee accepts boundary activity factor values', () {
      final tdee1 = bmr.BmrCalculator.calculateTdee(
        bmr: 1700,
        activityFactor: 1.0,
      );

      final tdee2 = bmr.BmrCalculator.calculateTdee(
        bmr: 1700,
        activityFactor: 2.5,
      );

      expect(tdee1, closeTo(1700, 10));
      expect(tdee2, closeTo(4250, 10));
    });
  });

  group('BmrCalculator - Activity Factor Methods', () {
    test('getActivityFactor returns correct value for sedentary', () {
      expect(
        bmr.BmrCalculator.getActivityFactor(bmr.ActivityLevel.sedentary),
        equals(1.2),
      );
    });

    test('getActivityFactor returns correct value for light exercise', () {
      expect(
        bmr.BmrCalculator.getActivityFactor(bmr.ActivityLevel.lightExercise),
        closeTo(1.375, 0.001),
      );
    });

    test('getActivityFactor returns correct value for moderate exercise', () {
      expect(
        bmr.BmrCalculator.getActivityFactor(bmr.ActivityLevel.moderateExercise),
        equals(1.55),
      );
    });

    test('getActivityFactor returns correct value for heavy exercise', () {
      expect(
        bmr.BmrCalculator.getActivityFactor(bmr.ActivityLevel.heavyExercise),
        closeTo(1.725, 0.001),
      );
    });

    test('getActivityFactor returns correct value for very heavy exercise', () {
      expect(
        bmr.BmrCalculator.getActivityFactor(
          bmr.ActivityLevel.veryHeavyExercise,
        ),
        equals(1.9),
      );
    });

    test('getActivityFactorDescription returns appropriate descriptions', () {
      expect(
        bmr.BmrCalculator.getActivityLevelDescription(
          bmr.ActivityLevel.sedentary,
        ),
        contains('Sedentary'),
      );

      expect(
        bmr.BmrCalculator.getActivityLevelDescription(
          bmr.ActivityLevel.veryHeavyExercise,
        ),
        contains('Very heavy'),
      );
    });
  });

  group('BmrCalculator - Convenience Methods', () {
    test('calculateWithMifflinStJeor returns complete BmrResult', () {
      final result = bmr.BmrCalculator.calculateWithMifflinStJeor(
        weightKg: 80,
        heightCm: 180,
        ageYears: 30,
        sex: bmr.BiologicalSex.male,
        activityLevel: bmr.ActivityLevel.moderateExercise,
      );

      expect(result.bmrCalories, greaterThan(0));
      expect(result.tdeeCalories, greaterThan(result.bmrCalories));
      expect(result.method, equals('Mifflin-St Jeor'));
      expect(result.activityFactor, equals(1.55));
    });

    test('calculateWithMifflinStJeor TDEE is BMR times activity factor', () {
      final result = bmr.BmrCalculator.calculateWithMifflinStJeor(
        weightKg: 80,
        heightCm: 180,
        ageYears: 30,
        sex: bmr.BiologicalSex.male,
        activityLevel: bmr.ActivityLevel.moderateExercise,
      );

      expect(
        result.tdeeCalories,
        closeTo(result.bmrCalories * result.activityFactor, 1),
      );
    });

    test('calculateWithKatchMcArdle returns complete BmrResult', () {
      final result = bmr.BmrCalculator.calculateWithKatchMcArdle(
        weightKg: 80,
        bodyFatPercent: 15,
        activityLevel: bmr.ActivityLevel.heavyExercise,
      );

      expect(result.bmrCalories, greaterThan(0));
      expect(result.tdeeCalories, greaterThan(result.bmrCalories));
      expect(result.method, equals('Katch-McArdle'));
      expect(result.activityFactor, equals(1.725));
    });

    test(
      'calculateWithMifflinStJeor different activity levels produce different TDEE',
      () {
        final sedentary = bmr.BmrCalculator.calculateWithMifflinStJeor(
          weightKg: 80,
          heightCm: 180,
          ageYears: 30,
          sex: bmr.BiologicalSex.male,
          activityLevel: bmr.ActivityLevel.sedentary,
        );

        final veryHeavy = bmr.BmrCalculator.calculateWithMifflinStJeor(
          weightKg: 80,
          heightCm: 180,
          ageYears: 30,
          sex: bmr.BiologicalSex.male,
          activityLevel: bmr.ActivityLevel.veryHeavyExercise,
        );

        expect(veryHeavy.tdeeCalories, greaterThan(sedentary.tdeeCalories));
      },
    );
  });

  group('BmrCalculator - Weight Management Goals', () {
    test('getTargetCalories returns TDEE for maintain weight goal', () {
      const tdee = 2500.0;
      final targetCalories = bmr.BmrCalculator.getTargetCalories(
        tdee: tdee,
        goal: bmr.WeightGoal.maintainWeight,
      );

      expect(targetCalories, equals(tdee));
    });

    test('getTargetCalories returns lower calories for mild weight loss', () {
      const tdee = 2500.0;
      final targetCalories = bmr.BmrCalculator.getTargetCalories(
        tdee: tdee,
        goal: bmr.WeightGoal.mildWeightLoss,
      );

      expect(targetCalories, equals(2250.0));
    });

    test(
      'getTargetCalories returns lower calories for moderate weight loss',
      () {
        const tdee = 2500.0;
        final targetCalories = bmr.BmrCalculator.getTargetCalories(
          tdee: tdee,
          goal: bmr.WeightGoal.moderateWeightLoss,
        );

        expect(targetCalories, equals(2000.0));
      },
    );

    test(
      'getTargetCalories returns lower calories for aggressive weight loss',
      () {
        const tdee = 2500.0;
        final targetCalories = bmr.BmrCalculator.getTargetCalories(
          tdee: tdee,
          goal: bmr.WeightGoal.aggressiveWeightLoss,
        );

        expect(targetCalories, equals(1750.0));
      },
    );

    test('getTargetCalories returns higher calories for mild weight gain', () {
      const tdee = 2500.0;
      final targetCalories = bmr.BmrCalculator.getTargetCalories(
        tdee: tdee,
        goal: bmr.WeightGoal.mildWeightGain,
      );

      expect(targetCalories, equals(2750.0));
    });

    test(
      'getTargetCalories returns higher calories for moderate weight gain',
      () {
        const tdee = 2500.0;
        final targetCalories = bmr.BmrCalculator.getTargetCalories(
          tdee: tdee,
          goal: bmr.WeightGoal.moderateWeightGain,
        );

        expect(targetCalories, equals(3000.0));
      },
    );

    test('getWeightGoalDescription returns appropriate descriptions', () {
      expect(
        bmr.BmrCalculator.getWeightGoalDescription(
          bmr.WeightGoal.maintainWeight,
        ),
        contains('Maintain'),
      );

      expect(
        bmr.BmrCalculator.getWeightGoalDescription(
          bmr.WeightGoal.moderateWeightLoss,
        ),
        contains('Moderate weight loss'),
      );

      expect(
        bmr.BmrCalculator.getWeightGoalDescription(
          bmr.WeightGoal.mildWeightGain,
        ),
        contains('Mild weight gain'),
      );
    });
  });

  group('BmrCalculator - Equation Comparison', () {
    test(
      'Mifflin-St Jeor and Harris-Benedict produce similar but different results',
      () {
        final mifflin = bmr.BmrCalculator.calculateMifflinStJeor(
          weightKg: 80,
          heightCm: 180,
          ageYears: 30,
          sex: bmr.BiologicalSex.male,
        );

        final harris = bmr.BmrCalculator.calculateHarrisBenedict(
          weightKg: 80,
          heightCm: 180,
          ageYears: 30,
          sex: bmr.BiologicalSex.male,
        );

        expect((mifflin - harris).abs(), lessThan(100));
      },
    );

    test('Katch-McArdle produces different result than Mifflin-St Jeor', () {
      final mifflin = bmr.BmrCalculator.calculateMifflinStJeor(
        weightKg: 80,
        heightCm: 180,
        ageYears: 30,
        sex: bmr.BiologicalSex.male,
      );

      final katchMcArdle = bmr.BmrCalculator.calculateKatchMcArdle(
        weightKg: 80,
        bodyFatPercent: 15,
      );

      expect(mifflin, isNotNull);
      expect(katchMcArdle, isNotNull);
      expect((mifflin - katchMcArdle).abs(), greaterThan(0));
    });
  });

  group('BmrCalculator - Edge Cases', () {
    test('calculateMifflinStJeor handles low body weight', () {
      final bmrValue = bmr.BmrCalculator.calculateMifflinStJeor(
        weightKg: 35,
        heightCm: 150,
        ageYears: 25,
        sex: bmr.BiologicalSex.female,
      );

      expect(bmrValue, greaterThan(700));
      expect(bmrValue, lessThan(1200));
    });

    test('calculateMifflinStJeor handles high body weight', () {
      final bmrValue = bmr.BmrCalculator.calculateMifflinStJeor(
        weightKg: 150,
        heightCm: 200,
        ageYears: 35,
        sex: bmr.BiologicalSex.male,
      );

      expect(bmrValue, greaterThan(2000));
    });

    test('calculateWithMifflinStJeor result TDEE is always positive', () {
      final testCases = [
        (weight: 50.0, height: 150.0, age: 25, sex: bmr.BiologicalSex.female),
        (weight: 100.0, height: 185.0, age: 60, sex: bmr.BiologicalSex.male),
        (weight: 70.0, height: 175.0, age: 18, sex: bmr.BiologicalSex.male),
      ];

      for (final testCase in testCases) {
        final result = bmr.BmrCalculator.calculateWithMifflinStJeor(
          weightKg: testCase.weight,
          heightCm: testCase.height,
          ageYears: testCase.age,
          sex: testCase.sex,
          activityLevel: bmr.ActivityLevel.moderateExercise,
        );

        expect(result.tdeeCalories, greaterThan(0));
      }
    });
  });
}
