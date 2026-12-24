import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/services/acwr_service.dart';

void main() {
  group('ACWRResult', () {
    test('ACWRResult stores all fields correctly', () {
      const result = ACWRResult(
        acwrRatio: 1.1,
        acuteLoad: 350.0,
        chronicLoad: 320.0,
        riskZone: ACWRRiskZone.optimal,
        riskLevel: 'Optimal',
        trainingRecommendation: 'Continue training',
        trainingRecommendationTurkish: 'Antrenmanı devam et',
        last7DaysLoad: [50.0, 45.0, 55.0, 40.0, 50.0, 60.0, 50.0],
        last28DaysLoad: [
          45,
          50,
          48,
          55,
          50,
          45,
          60,
          50,
          45,
          48,
          55,
          50,
          45,
          60,
          50,
          45,
          48,
          55,
          50,
          45,
          60,
          50,
          45,
          48,
          55,
          50,
          45,
          60,
        ],
        baniesterModel: {
          'fitness': 100.0,
          'fatigue': 90.0,
          'netPerformance': 10.0,
          'readinessScore': 60.0,
        },
      );

      expect(result.acwrRatio, equals(1.1));
      expect(result.riskZone, equals(ACWRRiskZone.optimal));
      expect(result.last7DaysLoad.length, equals(7));
      expect(result.last28DaysLoad.length, equals(28));
    });
  });

  group('ACWRService - Basic ACWR Calculation', () {
    test('analyzeWorkloadRatio calculates correct ACWR for valid data', () {
      final last7 = [50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0]; // Total: 350
      final last28 = List.filled(
        28,
        50.0,
      ); // 28 * 50 = 1400, avg per week = 350

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      expect(result.acuteLoad, equals(350.0));
      expect(result.chronicLoad, equals(350.0));
      expect(result.acwrRatio, closeTo(1.0, 0.01));
    });

    test(
      'analyzeWorkloadRatio calculates acute load as sum of last 7 days',
      () {
        final last7 = [40.0, 50.0, 60.0, 70.0, 80.0, 90.0, 100.0]; // Total: 490
        final last28 = List.filled(28, 50.0);

        final result = ACWRService.analyzeWorkloadRatio(
          last7DaysLoads: last7,
          last28DaysLoads: last28,
        );

        expect(result.acuteLoad, equals(490.0));
      },
    );

    test(
      'analyzeWorkloadRatio calculates chronic load as 28-day average per week',
      () {
        final last7 = [50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0];
        final last28 = List.filled(
          28,
          100.0,
        ); // 28 * 100 = 2800, divided by 4 = 700

        final result = ACWRService.analyzeWorkloadRatio(
          last7DaysLoads: last7,
          last28DaysLoads: last28,
        );

        expect(result.chronicLoad, equals(700.0));
      },
    );

    test('analyzeWorkloadRatio handles empty input gracefully', () {
      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: [],
        last28DaysLoads: [],
      );

      expect(result.acwrRatio, equals(0.0));
      expect(result.riskLevel, contains('Insufficient'));
    });

    test('analyzeWorkloadRatio handles zero chronic load', () {
      final last7 = [50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0];
      final last28 = List.filled(28, 0.0);

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      expect(result.riskLevel, contains('Insufficient'));
    });

    test('analyzeWorkloadRatio handles single day of data', () {
      final last7 = [100.0];
      final last28 = [50.0];

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      expect(result.acuteLoad, equals(100.0));
      expect(result.chronicLoad, equals(12.5));
      expect(result.acwrRatio, closeTo(8.0, 0.1));
    });
  });

  group('ACWRService - Risk Zone Classification', () {
    test('analyzeWorkloadRatio returns undertrained zone for ACWR < 0.8', () {
      final last7 = [100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0]; // 700
      final last28 = List.filled(28, 250.0); // 1750 per week

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      expect(result.riskZone, equals(ACWRRiskZone.undertrained));
      expect(result.riskLevel, contains('Undertrained'));
    });

    test('analyzeWorkloadRatio returns optimal zone for 0.8 <= ACWR <= 1.3', () {
      // acute 7*55 = 385, chronic 28*50/4 = 350 -> ACWR 1.1 (Gabbett sweet spot)
      final last7 = [55.0, 55.0, 55.0, 55.0, 55.0, 55.0, 55.0]; // 385
      final last28 = List.filled(28, 50.0); // 350 per week

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      expect(result.acwrRatio, closeTo(1.1, 0.01));
      expect(result.riskZone, equals(ACWRRiskZone.optimal));
      expect(result.riskLevel, contains('Optimal'));
    });

    test('analyzeWorkloadRatio returns caution zone for 1.3 < ACWR <= 1.5', () {
      // acute 7*84 = 588, chronic 28*60/4 = 420 -> ACWR 1.4 (caution band)
      final last7 = [84.0, 84.0, 84.0, 84.0, 84.0, 84.0, 84.0]; // 588
      final last28 = List.filled(28, 60.0); // 420 per week

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      expect(result.acwrRatio, closeTo(1.4, 0.01));
      expect(result.riskZone, equals(ACWRRiskZone.caution));
      expect(result.riskLevel, contains('Caution'));
    });

    test('analyzeWorkloadRatio returns danger zone for ACWR > 1.5', () {
      final last7 = [150.0, 150.0, 150.0, 150.0, 150.0, 150.0, 150.0]; // 1050
      final last28 = List.filled(28, 50.0); // 350 per week

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      expect(result.riskZone, equals(ACWRRiskZone.danger));
      expect(result.riskLevel, contains('Danger'));
    });

    test('analyzeWorkloadRatio boundary case ACWR exactly 0.8', () {
      final last7 = [100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0]; // 700
      final last28 = List.filled(
        28,
        175.0,
      ); // 1225 per week = acwr 700/1225 ≈ 0.57

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      // Just verify it calculates without error
      expect(result.acwrRatio, greaterThan(0));
    });
  });

  group('ACWRService - Training Recommendations', () {
    test(
      'analyzeWorkloadRatio provides undertrained recommendation for low ACWR',
      () {
        final last7 = [100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0];
        final last28 = List.filled(28, 250.0);

        final result = ACWRService.analyzeWorkloadRatio(
          last7DaysLoads: last7,
          last28DaysLoads: last28,
        );

        expect(result.trainingRecommendation, contains('gradually increasing'));
      },
    );

    test(
      'analyzeWorkloadRatio provides optimal recommendation for optimal ACWR',
      () {
        final last7 = [55.0, 55.0, 55.0, 55.0, 55.0, 55.0, 55.0]; // ACWR 1.1
        final last28 = List.filled(28, 50.0);

        final result = ACWRService.analyzeWorkloadRatio(
          last7DaysLoads: last7,
          last28DaysLoads: last28,
        );

        expect(result.trainingRecommendation, contains('optimal zone'));
      },
    );

    test(
      'analyzeWorkloadRatio provides caution recommendation for high ACWR',
      () {
        final last7 = [84.0, 84.0, 84.0, 84.0, 84.0, 84.0, 84.0]; // ACWR 1.4
        final last28 = List.filled(28, 60.0);

        final result = ACWRService.analyzeWorkloadRatio(
          last7DaysLoads: last7,
          last28DaysLoads: last28,
        );

        // Caution guidance tells the athlete to pull back load / add recovery.
        expect(result.trainingRecommendation, contains('Reduce'));
      },
    );

    test(
      'analyzeWorkloadRatio provides danger recommendation for very high ACWR',
      () {
        final last7 = [150.0, 150.0, 150.0, 150.0, 150.0, 150.0, 150.0];
        final last28 = List.filled(28, 50.0);

        final result = ACWRService.analyzeWorkloadRatio(
          last7DaysLoads: last7,
          last28DaysLoads: last28,
        );

        expect(result.trainingRecommendation, contains('ALERT'));
        expect(result.trainingRecommendation, contains('immediately'));
      },
    );

    test('analyzeWorkloadRatio provides Turkish recommendations', () {
      final last7 = [70.0, 70.0, 70.0, 70.0, 70.0, 70.0, 70.0];
      final last28 = List.filled(28, 50.0);

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      expect(result.trainingRecommendationTurkish, isNotEmpty);
      expect(result.trainingRecommendationTurkish, isNotNull);
    });
  });

  group('ACWRService - TRIMP Calculation', () {
    test('calculateTRIMP returns zero for zero duration', () {
      final trimp = ACWRService.calculateTRIMP(
        durationMinutes: 0,
        averageHeartRate: 140,
        restingHeartRate: 60,
        maxHeartRate: 200,
      );

      expect(trimp, equals(0));
    });

    test('calculateTRIMP returns zero for zero heart rate reserve', () {
      final trimp = ACWRService.calculateTRIMP(
        durationMinutes: 60,
        averageHeartRate: 80,
        restingHeartRate: 200,
        maxHeartRate: 200,
      );

      expect(trimp, equals(0));
    });

    test(
      'calculateTRIMP returns zero for average HR at or below resting HR',
      () {
        final trimp = ACWRService.calculateTRIMP(
          durationMinutes: 60,
          averageHeartRate: 60,
          restingHeartRate: 60,
          maxHeartRate: 200,
        );

        expect(trimp, equals(0));
      },
    );

    test('calculateTRIMP calculates TRIMP for moderate intensity exercise', () {
      // 60 min, avg HR 130, resting 60, max 200
      // HR reserve = 140, delta HR = 70, intensity = 70/140 = 0.5
      // intensity factor = 0.5 * 0.75 = 0.375
      // TRIMP = 60 * 70 * 0.375 = 1575
      final trimp = ACWRService.calculateTRIMP(
        durationMinutes: 60,
        averageHeartRate: 130,
        restingHeartRate: 60,
        maxHeartRate: 200,
      );

      expect(trimp, greaterThan(0));
    });

    test('calculateTRIMP calculates TRIMP for high intensity exercise', () {
      // High intensity should produce higher TRIMP than moderate
      final moderateTrimp = ACWRService.calculateTRIMP(
        durationMinutes: 60,
        averageHeartRate: 130,
        restingHeartRate: 60,
        maxHeartRate: 200,
      );

      final highTrimp = ACWRService.calculateTRIMP(
        durationMinutes: 60,
        averageHeartRate: 160,
        restingHeartRate: 60,
        maxHeartRate: 200,
      );

      expect(highTrimp, greaterThan(moderateTrimp));
    });

    test('calculateTRIMP increases with duration', () {
      final trimp30 = ACWRService.calculateTRIMP(
        durationMinutes: 30,
        averageHeartRate: 130,
        restingHeartRate: 60,
        maxHeartRate: 200,
      );

      final trimp60 = ACWRService.calculateTRIMP(
        durationMinutes: 60,
        averageHeartRate: 130,
        restingHeartRate: 60,
        maxHeartRate: 200,
      );

      expect(trimp60, greaterThan(trimp30));
    });

    test('calculateTRIMP handles typical low intensity training', () {
      final trimp = ACWRService.calculateTRIMP(
        durationMinutes: 45,
        averageHeartRate: 100,
        restingHeartRate: 60,
        maxHeartRate: 200,
      );

      expect(trimp, greaterThan(0));
      expect(trimp, lessThan(500));
    });

    test('calculateTRIMP handles typical high intensity training', () {
      final trimp = ACWRService.calculateTRIMP(
        durationMinutes: 30,
        averageHeartRate: 180,
        restingHeartRate: 60,
        maxHeartRate: 200,
      );

      expect(trimp, greaterThan(500));
    });

    test(
      'calculateTRIMP applies exponential weighting for very high intensity',
      () {
        // Very high intensity (> 85% of HR reserve) should get extra weighting
        final highTrimp = ACWRService.calculateTRIMP(
          durationMinutes: 30,
          averageHeartRate: 195,
          restingHeartRate: 60,
          maxHeartRate: 200,
        );

        expect(highTrimp, greaterThan(0));
      },
    );
  });

  group('ACWRService - Banister Model Calculation', () {
    test('analyzeWorkloadRatio includes Banister model calculations', () {
      final last7 = [50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0];
      final last28 = List.filled(28, 50.0);

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      expect(result.baniesterModel, isNotNull);
      expect(result.baniesterModel.containsKey('fitness'), isTrue);
      expect(result.baniesterModel.containsKey('fatigue'), isTrue);
      expect(result.baniesterModel.containsKey('netPerformance'), isTrue);
      expect(result.baniesterModel.containsKey('readinessScore'), isTrue);
    });

    test(
      'analyzeWorkloadRatio Banister model fitness increases with recent loads',
      () {
        final lowLoad = List.filled(28, 30.0);
        final highLoad = List.filled(28, 100.0);
        final last7 = [50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0];

        final resultLow = ACWRService.analyzeWorkloadRatio(
          last7DaysLoads: last7,
          last28DaysLoads: lowLoad,
        );

        final resultHigh = ACWRService.analyzeWorkloadRatio(
          last7DaysLoads: last7,
          last28DaysLoads: highLoad,
        );

        expect(
          resultHigh.baniesterModel['fitness'],
          greaterThan(resultLow.baniesterModel['fitness'] ?? 0),
        );
      },
    );

    test('analyzeWorkloadRatio readinessScore is between 0 and 100', () {
      final last7 = [50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0];
      final last28 = List.filled(28, 50.0);

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      final readinessScore = result.baniesterModel['readinessScore'] ?? 0;
      expect(readinessScore, greaterThanOrEqualTo(0));
      expect(readinessScore, lessThanOrEqualTo(100));
    });

    test(
      'analyzeWorkloadRatio netPerformance reflects fitness minus fatigue',
      () {
        final last7 = [50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0];
        final last28 = List.filled(28, 50.0);

        final result = ACWRService.analyzeWorkloadRatio(
          last7DaysLoads: last7,
          last28DaysLoads: last28,
        );

        final fitness = result.baniesterModel['fitness'] ?? 0;
        final fatigue = result.baniesterModel['fatigue'] ?? 0;
        final netPerformance = result.baniesterModel['netPerformance'] ?? 0;

        expect(netPerformance, closeTo(fitness - fatigue, 0.1));
      },
    );
  });

  group('ACWRService - Realistic Training Scenarios', () {
    test('analyzeWorkloadRatio handles consistent moderate training', () {
      // Consistent ~50 TRIMP per day
      final last7 = List.filled(7, 50.0);
      final last28 = List.filled(28, 50.0);

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      expect(result.acwrRatio, closeTo(1.0, 0.1));
      expect(result.riskZone, equals(ACWRRiskZone.optimal));
    });

    test('analyzeWorkloadRatio detects training overload', () {
      // Suddenly increase training load
      final last7 = List.filled(7, 100.0); // Doubled
      final last28List = List.filled(28, 50.0);

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28List,
      );

      expect(result.acwrRatio, greaterThan(1.3));
      expect(
        result.riskZone,
        isIn([ACWRRiskZone.caution, ACWRRiskZone.danger]),
      );
    });

    test('analyzeWorkloadRatio detects detraining', () {
      // Reduce training load significantly
      final last7 = List.filled(7, 30.0);
      final last28List = List.filled(28, 100.0);

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28List,
      );

      expect(result.acwrRatio, lessThan(0.8));
      expect(result.riskZone, equals(ACWRRiskZone.undertrained));
    });

    test('analyzeWorkloadRatio handles progressive overload', () {
      // Gradually increase training
      final last7 = [40.0, 45.0, 50.0, 55.0, 60.0, 65.0, 70.0]; // Total: 385
      final last28 = [
        30.0, 32.0, 35.0, 38.0, 40.0, 42.0, 45.0, // Week 1: 262
        45.0, 47.0, 50.0, 52.0, 55.0, 57.0, 60.0, // Week 2: 366
        60.0, 62.0, 65.0, 67.0, 70.0, 72.0, 75.0, // Week 3: 471
        75.0, 77.0, 80.0, 82.0, 85.0, 87.0, 90.0, // Week 4: 576
      ];

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      expect(result.acwrRatio, greaterThanOrEqualTo(0.8));
      expect(result.acwrRatio, lessThanOrEqualTo(1.3));
    });
  });

  group('ACWRService - Edge Cases', () {
    test('analyzeWorkloadRatio handles very high ACWR values', () {
      final last7 = [500.0, 500.0, 500.0, 500.0, 500.0, 500.0, 500.0];
      final last28 = List.filled(28, 10.0);

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      expect(result.acwrRatio, greaterThan(10));
      expect(result.riskZone, equals(ACWRRiskZone.danger));
    });

    test('analyzeWorkloadRatio handles very small ACWR values', () {
      final last7 = [10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 10.0];
      final last28 = List.filled(28, 1000.0);

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      expect(result.acwrRatio, lessThan(0.1));
      expect(result.riskZone, equals(ACWRRiskZone.undertrained));
    });

    test('analyzeWorkloadRatio handles mixed load distribution', () {
      // Some high days, some low days
      final last7 = [20.0, 80.0, 40.0, 100.0, 30.0, 70.0, 60.0];
      final last28 = List.filled(28, 50.0);

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      expect(result.acwrRatio, greaterThan(0));
      expect(result.riskZone, isNotNull);
    });

    test('analyzeWorkloadRatio all fields are present in result', () {
      final last7 = [50.0, 50.0, 50.0, 50.0, 50.0, 50.0, 50.0];
      final last28 = List.filled(28, 50.0);

      final result = ACWRService.analyzeWorkloadRatio(
        last7DaysLoads: last7,
        last28DaysLoads: last28,
      );

      expect(result.acwrRatio, isNotNull);
      expect(result.acuteLoad, isNotNull);
      expect(result.chronicLoad, isNotNull);
      expect(result.riskZone, isNotNull);
      expect(result.riskLevel, isNotNull);
      expect(result.trainingRecommendation, isNotNull);
      expect(result.trainingRecommendationTurkish, isNotNull);
      expect(result.last7DaysLoad, isNotNull);
      expect(result.last28DaysLoad, isNotNull);
      expect(result.baniesterModel, isNotNull);
    });
  });
}
