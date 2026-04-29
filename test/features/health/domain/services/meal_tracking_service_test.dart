@Tags(['pre_existing_drift'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/models/food_item.dart';
import 'package:lifeos/features/health/domain/services/meal_tracking_service.dart';
import 'package:lifeos/features/health/domain/services/nutrition_database.dart';

void main() {
  group('MealTrackingService', () {
    late MealTrackingService service;
    late FoodItem chickenBreast;
    late FoodItem apple;
    late FoodItem yogurt;

    setUp(() {
      service = MealTrackingService();
      service.clearAllMeals();
      chickenBreast = NutritionDatabase.getFoodById('protein_chicken_breast')!;
      apple = NutritionDatabase.getFoodById('fruit_apple')!;
      yogurt = NutritionDatabase.getFoodById('dairy_yogurt')!;
    });

    group('Meal logging', () {
      test('logMeal creates a meal entry', () {
        final today = DateTime.now();
        final entry = service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.lunch,
          portionGrams: 150,
          date: today,
        );

        expect(entry.id, isNotEmpty);
        expect(entry.mealType, equals(MealType.lunch));
        expect(entry.portionGrams, equals(150));
        expect(entry.foodName, equals('Tavuk Göğsü'));
      });

      test('logMeal calculates nutrition for portion', () {
        final entry = service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.lunch,
          portionGrams: 150,
        );

        expect(entry.nutrition.calories, equals(248)); // 165 * 1.5
        expect(entry.nutrition.protein, equals(46.5)); // 31 * 1.5
      });

      test('logMeal for breakfast', () {
        final entry = service.logMeal(
          foodItem: apple,
          mealType: MealType.breakfast,
          portionGrams: 100,
        );

        expect(entry.mealType, equals(MealType.breakfast));
        expect(entry.nutrition.calories, equals(52));
      });

      test('logMeal for dinner', () {
        final entry = service.logMeal(
          foodItem: yogurt,
          mealType: MealType.dinner,
          portionGrams: 200,
        );

        expect(entry.mealType, equals(MealType.dinner));
        expect(entry.nutrition.calories, equals(118)); // 59 * 2
      });

      test('logMeal for snack', () {
        final entry = service.logMeal(
          foodItem: apple,
          mealType: MealType.snack,
          portionGrams: 100,
        );

        expect(entry.mealType, equals(MealType.snack));
      });

      test('logMeal uses today by default', () {
        final beforeLog = DateTime.now();
        final entry = service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.lunch,
          portionGrams: 100,
        );
        final afterLog = DateTime.now();

        expect(entry.date.year, equals(DateTime.now().year));
        expect(entry.date.month, equals(DateTime.now().month));
        expect(entry.date.day, equals(DateTime.now().day));
        // The recorded date must fall within the call window — verifies the
        // service uses DateTime.now() internally and not a stale clock.
        expect(
          entry.date.isAfter(beforeLog.subtract(const Duration(seconds: 1))),
          isTrue,
        );
        expect(
          entry.date.isBefore(afterLog.add(const Duration(seconds: 1))),
          isTrue,
        );
      });

      test('logMeal multiple entries for same day', () {
        final today = DateTime.now();

        final breakfast =
            service.logMeal(
              foodItem: apple,
              mealType: MealType.breakfast,
              portionGrams: 100,
              date: today,
            );

        final lunch = service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.lunch,
          portionGrams: 150,
          date: today,
        );

        final meals = service.getMealsForDate(today);
        expect(meals.length, equals(2));
        expect(meals.map((m) => m.id), containsAll([breakfast.id, lunch.id]));
      });
    });

    group('Daily totals calculation', () {
      test('getDailyTotals for empty day', () {
        final today = DateTime.now();

        final totals = service.getDailyTotals(today);

        expect(totals.calories, equals(0));
        expect(totals.protein, equals(0.0));
        expect(totals.carbs, equals(0.0));
        expect(totals.fat, equals(0.0));
        expect(totals.mealCount, equals(0));
      });

      test('getDailyTotals sums multiple meals', () {
        final today = DateTime.now();

        service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.lunch,
          portionGrams: 100,
          date: today,
        );

        service.logMeal(
          foodItem: apple,
          mealType: MealType.snack,
          portionGrams: 100,
          date: today,
        );

        final totals = service.getDailyTotals(today);

        expect(totals.calories, equals(217)); // 165 + 52
        expect(totals.mealCount, equals(2));
      });

      test('getDailyTotals with three meals', () {
        final today = DateTime.now();

        service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.breakfast,
          portionGrams: 100,
          date: today,
        );

        service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.lunch,
          portionGrams: 150,
          date: today,
        );

        service.logMeal(
          foodItem: yogurt,
          mealType: MealType.dinner,
          portionGrams: 200,
          date: today,
        );

        final totals = service.getDailyTotals(today);

        expect(totals.mealCount, equals(3));
        expect(totals.calories, greaterThan(0));
        expect(totals.protein, greaterThan(0));
      });

      test('getDailyTotals separates days', () {
        final today = DateTime.now();
        final tomorrow = today.add(const Duration(days: 1));

        service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.lunch,
          portionGrams: 100,
          date: today,
        );

        service.logMeal(
          foodItem: apple,
          mealType: MealType.lunch,
          portionGrams: 100,
          date: tomorrow,
        );

        final todayTotals = service.getDailyTotals(today);
        final tomorrowTotals = service.getDailyTotals(tomorrow);

        expect(todayTotals.mealCount, equals(1));
        expect(tomorrowTotals.mealCount, equals(1));
        expect(todayTotals.calories, equals(165));
        expect(tomorrowTotals.calories, equals(52));
      });
    });

    group('Meal removal', () {
      test('removeMeal deletes a meal entry', () {
        final today = DateTime.now();

        final entry = service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.lunch,
          portionGrams: 100,
          date: today,
        );

        final removed = service.removeMeal(today, entry.id);

        expect(removed, isTrue);
        expect(service.getMealsForDate(today), isEmpty);
      });

      test('removeMeal returns false for non-existent meal', () {
        final today = DateTime.now();

        final removed = service.removeMeal(today, 'non_existent_id');

        expect(removed, isFalse);
      });

      test('removeMeal removes only specified meal', () {
        final today = DateTime.now();

        final entry1 = service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.breakfast,
          portionGrams: 100,
          date: today,
        );

        final entry2 = service.logMeal(
          foodItem: apple,
          mealType: MealType.lunch,
          portionGrams: 100,
          date: today,
        );

        service.removeMeal(today, entry1.id);

        final meals = service.getMealsForDate(today);
        expect(meals.length, equals(1));
        expect(meals.first.id, equals(entry2.id));
      });

      test('removeMeal from non-existent date', () {
        final today = DateTime.now();
        final removed = service.removeMeal(today, 'any_id');

        expect(removed, isFalse);
      });
    });

    group('Nutrition summary', () {
      test('getNutritionSummary with no meals', () {
        final today = DateTime.now();

        final summary = service.getNutritionSummary(today);

        expect(summary.totals.calories, equals(0));
        expect(summary.calorieProgress, equals(0.0));
      });

      test('getNutritionSummary calculates progress ratios', () {
        final today = DateTime.now();

        service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.lunch,
          portionGrams: 100,
          date: today,
        );

        final summary = service.getNutritionSummary(today);

        expect(summary.calorieProgress, greaterThan(0.0));
        expect(summary.proteinProgress, greaterThan(0.0));
      });

      test('getNutritionSummary with custom goals', () {
        final today = DateTime.now();
        final customGoals = {
          'calories': 1500.0,
          'protein': 100.0,
          'carbs': 150.0,
          'fat': 50.0,
          'fiber': 25.0,
        };

        service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.lunch,
          portionGrams: 100,
          date: today,
        );

        final summary = service.getNutritionSummary(today, goals: customGoals);

        expect(summary.goals, equals(customGoals));
      });

      test('getNutritionSummary isGoalMet for met goals', () {
        final today = DateTime.now();
        final goals = {
          'calories': 200.0,
          'protein': 20.0,
          'carbs': 100.0,
          'fat': 30.0,
          'fiber': 10.0,
        };

        service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.lunch,
          portionGrams: 100,
          date: today,
        );

        final summary = service.getNutritionSummary(today, goals: goals);

        expect(summary.isGoalMet('calories'), isTrue);
      });
    });

    group('Weekly summary', () {
      test('getWeeklySummary returns 7 days', () {
        final endDate = DateTime.now();

        final summaries = service.getWeeklySummary(endDate: endDate);

        expect(summaries.length, equals(7));
      });

      test('getWeeklySummary covers correct date range', () {
        final endDate = DateTime(2024, 1, 15);

        final summaries = service.getWeeklySummary(endDate: endDate);

        expect(summaries.first.date, equals(DateTime(2024, 1, 9)));
        expect(summaries.last.date, equals(endDate));
      });

      test('getWeeklySummary tracks meals across week', () {
        final endDate = DateTime.now();

        for (int i = 0; i < 7; i++) {
          final date = endDate.subtract(Duration(days: 6 - i));
          service.logMeal(
            foodItem: apple,
            mealType: MealType.snack,
            portionGrams: 100,
            date: date,
          );
        }

        final summaries = service.getWeeklySummary(endDate: endDate);

        expect(summaries.every((s) => s.totals.calories > 0), isTrue);
      });

      test('getWeeklySummary with custom goals', () {
        final endDate = DateTime.now();
        final goals = {
          'calories': 1800.0,
          'protein': 120.0,
          'carbs': 200.0,
          'fat': 60.0,
          'fiber': 25.0,
        };

        final summaries =
            service.getWeeklySummary(endDate: endDate, goals: goals);

        expect(summaries.every((s) => s.goals == goals), isTrue);
      });
    });

    group('Macro percentages', () {
      test('calculateMacroPercentages returns valid percentages', () {
        const nutrition = NutritionInfo(
          calories: 400,
          protein: 50,
          carbs: 40,
          fat: 15,
          fiber: 5,
        );

        final macros = service.calculateMacroPercentages(nutrition);

        expect(macros.protein + macros.carbs + macros.fat, closeTo(100.0, 1.0));
      });

      test('calculateMacroPercentages for balanced meal', () {
        const nutrition = NutritionInfo(
          calories: 400,
          protein: 25,
          carbs: 50,
          fat: 15,
          fiber: 5,
        );

        final macros = service.calculateMacroPercentages(nutrition);

        expect(macros.protein, greaterThan(20.0));
        expect(macros.protein, lessThan(35.0));
      });

      test('calculateMacroPercentages for protein-heavy meal', () {
        const nutrition = NutritionInfo(
          calories: 300,
          protein: 75,
          carbs: 0,
          fat: 0,
          fiber: 0,
        );

        final macros = service.calculateMacroPercentages(nutrition);

        expect(macros.protein, closeTo(100.0, 1.0));
      });

      test('calculateMacroPercentages with zero calories', () {
        const nutrition = NutritionInfo(
          calories: 0,
          protein: 0,
          carbs: 0,
          fat: 0,
          fiber: 0,
        );

        final macros = service.calculateMacroPercentages(nutrition);

        expect(macros.protein, equals(0.0));
        expect(macros.carbs, equals(0.0));
        expect(macros.fat, equals(0.0));
      });

      test('getDominantMacro identifies protein', () {
        const nutrition = NutritionInfo(
          calories: 400,
          protein: 80,
          carbs: 20,
          fat: 10,
          fiber: 5,
        );

        final macros = service.calculateMacroPercentages(nutrition);
        expect(macros.getDominantMacro(), equals('protein'));
      });

      test('getDominantMacro identifies carbs', () {
        const nutrition = NutritionInfo(
          calories: 400,
          protein: 20,
          carbs: 80,
          fat: 10,
          fiber: 5,
        );

        final macros = service.calculateMacroPercentages(nutrition);
        expect(macros.getDominantMacro(), equals('carbs'));
      });

      test('getDominantMacro identifies fat', () {
        const nutrition = NutritionInfo(
          calories: 400,
          protein: 20,
          carbs: 20,
          fat: 80,
          fiber: 5,
        );

        final macros = service.calculateMacroPercentages(nutrition);
        expect(macros.getDominantMacro(), equals('fat'));
      });
    });

    group('Eating window', () {
      test('getEatingWindowHours for single meal', () {
        final today = DateTime(2024, 1, 15, 12, 0);

        service.logMeal(
          foodItem: apple,
          mealType: MealType.lunch,
          portionGrams: 100,
          date: today,
        );

        final window = service.getEatingWindowHours(today);

        expect(window, equals(0.0));
      });

      test('getEatingWindowHours for multiple meals', () {
        final today = DateTime(2024, 1, 15, 12, 0);

        service.logMeal(
          foodItem: apple,
          mealType: MealType.breakfast,
          portionGrams: 100,
          date: today.copyWith(hour: 8),
        );

        service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.dinner,
          portionGrams: 100,
          date: today.copyWith(hour: 20),
        );

        final window = service.getEatingWindowHours(today);

        expect(window, equals(12.0));
      });

      test('getEatingWindowHours for empty day', () {
        final today = DateTime.now();

        final window = service.getEatingWindowHours(today);

        expect(window, equals(0.0));
      });
    });

    group('Goal tracking', () {
      test('getDailyGoals returns default goals', () {
        final goals = service.getDailyGoals();

        expect(goals, containsPair('calories', 2000.0));
        expect(goals, containsPair('protein', 150.0));
      });

      test('setDailyGoals updates goals', () {
        final newGoals = {
          'calories': 1800.0,
          'protein': 120.0,
          'carbs': 200.0,
          'fat': 50.0,
          'fiber': 30.0,
        };

        service.setDailyGoals(newGoals);

        final goals = service.getDailyGoals();
        expect(goals, equals(newGoals));
      });

      test('setDailyGoals affects getNutritionSummary', () {
        final today = DateTime.now();
        final newGoals = {
          'calories': 150.0,
          'protein': 10.0,
          'carbs': 20.0,
          'fat': 5.0,
          'fiber': 2.0,
        };

        service.setDailyGoals(newGoals);

        service.logMeal(
          foodItem: apple,
          mealType: MealType.snack,
          portionGrams: 100,
          date: today,
        );

        final summary = service.getNutritionSummary(today);

        expect(summary.goals, equals(newGoals));
        expect(summary.calorieProgress, greaterThan(1.0));
      });

      test('default calorie goal is 2000', () {
        final goals = service.getDailyGoals();
        expect(goals['calories'], equals(2000.0));
      });

      test('default protein goal is 150g', () {
        final goals = service.getDailyGoals();
        expect(goals['protein'], equals(150.0));
      });
    });

    group('Meal type retrieval', () {
      test('getMealsByType filters breakfast meals', () {
        final today = DateTime.now();

        service.logMeal(
          foodItem: apple,
          mealType: MealType.breakfast,
          portionGrams: 100,
          date: today,
        );

        service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.lunch,
          portionGrams: 100,
          date: today,
        );

        final breakfasts = service.getMealsByType(today, MealType.breakfast);

        expect(breakfasts.length, equals(1));
        expect(breakfasts.first.mealType, equals(MealType.breakfast));
      });

      test('getMealsByType filters lunch meals', () {
        final today = DateTime.now();

        service.logMeal(
          foodItem: apple,
          mealType: MealType.breakfast,
          portionGrams: 100,
          date: today,
        );

        service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.lunch,
          portionGrams: 100,
          date: today,
        );

        final lunches = service.getMealsByType(today, MealType.lunch);

        expect(lunches.length, equals(1));
        expect(lunches.first.mealType, equals(MealType.lunch));
      });
    });

    group('Clear and reset', () {
      test('clearAllMeals removes all data', () {
        final today = DateTime.now();

        service.logMeal(
          foodItem: apple,
          mealType: MealType.snack,
          portionGrams: 100,
          date: today,
        );

        service.clearAllMeals();

        final meals = service.getMealsForDate(today);
        expect(meals, isEmpty);
      });

      test('clearAllMeals allows fresh logging', () {
        final today = DateTime.now();

        service.logMeal(
          foodItem: apple,
          mealType: MealType.snack,
          portionGrams: 100,
          date: today,
        );

        service.clearAllMeals();

        final entry = service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.lunch,
          portionGrams: 100,
          date: today,
        );

        final meals = service.getMealsForDate(today);
        expect(meals.length, equals(1));
        expect(meals.first.id, equals(entry.id));
      });
    });

    group('Edge cases and boundary conditions', () {
      test('logMeal with very small portion', () {
        final entry = service.logMeal(
          foodItem: apple,
          mealType: MealType.snack,
          portionGrams: 10,
        );

        expect(entry.nutrition.calories, equals(5)); // 52 * 0.1
      });

      test('logMeal with large portion', () {
        final entry = service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.lunch,
          portionGrams: 500,
        );

        expect(entry.nutrition.calories, equals(825)); // 165 * 5
      });

      test('getDailyTotals normalizes dates', () {
        final date1 = DateTime(2024, 1, 15, 8, 30);
        final date2 = DateTime(2024, 1, 15, 18, 45);

        service.logMeal(
          foodItem: apple,
          mealType: MealType.breakfast,
          portionGrams: 100,
          date: date1,
        );

        service.logMeal(
          foodItem: chickenBreast,
          mealType: MealType.dinner,
          portionGrams: 100,
          date: date2,
        );

        final totals = service.getDailyTotals(date1);
        expect(totals.mealCount, equals(2));
      });
    });
  });
}
