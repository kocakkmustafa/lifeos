import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/today/domain/services/today_compute_service.dart';
import 'package:lifeos/features/life/domain/services/life_compute_service.dart';
import 'package:lifeos/features/finance/domain/services/finance_compute_service.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/models/plan_models.dart';
import 'package:lifeos/features/life/models/life_models.dart';

void main() {
  group('TodayComputeService Tests', () {
    test('computeCardio calculates progress correctly', () {
      const plan = CardioPlanToday(
        programName: 'Test Cardio',
        sessions: [
          CardioSession(id: 's1', name: 'Session 1', targetMinutes: 30),
        ],
      );
      final entries = [
        DailyEntry(
          date: DateTime.now(),
          trackerType: TrackerTypes.cardioMinutes,
          value: 15,
          meta: {'sessionId': 's1'},
        ),
      ];

      final result = TodayComputeService.computeCardio(
        plan: plan,
        entries: entries,
      );
      expect(result.totalLogged, 15.0);
      expect(result.progress, 0.5);
      expect(result.sessionLogs['s1'], 15.0);
    });

    test('computeDiet handles calories, eaten items, and macros', () {
      const plan = DietPlanToday(
        targetKcal: 2000,
        targetProtein: 150,
        targetCarbs: 200,
        targetFat: 70,
        items: [
          DietPlanItem(
            id: 'i1',
            foodName: 'Apple',
            kcal: 100,
            mealName: 'Breakfast',
          ),
        ],
      );
      final entries = [
        DailyEntry(
          date: DateTime.now(),
          trackerType: TrackerTypes.dietKcal,
          value: 100,
          meta: {'itemId': 'i1', 'protein': 0.5, 'carbs': 25.0, 'fat': 0.3},
        ),
      ];

      final result = TodayComputeService.computeDiet(
        plan: plan,
        entries: entries,
      );
      expect(result.consumed, 100);
      expect(result.remaining, 1900);
      expect(result.eatenIds.contains('i1'), isTrue);
      expect(result.protein, 0); // floor of 0.5
      expect(result.carbs, 25);
      expect(result.fat, 0);
    });

    test('computeHydration aggregates water intake', () {
      final entries = [
        DailyEntry(
          date: DateTime.now(),
          trackerType: TrackerTypes.hydrationMl,
          value: 500,
        ),
        DailyEntry(
          date: DateTime.now(),
          trackerType: TrackerTypes.hydrationMl,
          value: 500,
        ),
      ];

      final result = TodayComputeService.computeHydration(
        entries: entries,
        targetMl: 2000,
      );
      expect(result.totalMl, 1000);
      expect(result.progress, 0.5);
    });
  });

  group('LifeComputeService Tests', () {
    test(
      'computeDashboard generates correct life score and strategic message',
      () {
        final result = LifeComputeService.computeDashboard(
          satisfaction: LifeMetric(label: 'S', value: 8),
          discipline: LifeMetric(label: 'D', value: 7),
          growth: LifeMetric(label: 'G', value: 9.5),
          energy: LifeMetric(label: 'E', value: 6),
          alignment: LifeMetric(label: 'A', value: 8.5),
          netWorth: 400000, // Freedom Score 4.0 (Weakest)
        );

        expect(
          result.strategicMessage,
          contains('Finance progress lags behind Growth'),
        );
      },
    );
  });

  group('FinanceComputeService Tests', () {
    test('formatCurrencyMillions scales correctly', () {
      expect(FinanceComputeService.formatCurrencyMillions(1250000), '₺1.25M');
      expect(FinanceComputeService.formatCurrencyMillions(0), '₺0.00M');
    });

    test('formatPercentage adds sign correctly', () {
      expect(FinanceComputeService.formatPercentage(5.2), '+5.2%');
      expect(FinanceComputeService.formatPercentage(-3.1), '-3.1%');
    });
  });
}
