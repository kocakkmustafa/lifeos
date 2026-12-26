import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/models/food_item.dart';
import 'package:lifeos/features/health/domain/services/meal_tracking_service.dart';
import 'package:lifeos/features/health/domain/services/nutrition_database.dart';

void main() {
  late ProviderContainer container;
  final day = DateTime(2026, 1, 15);

  setUp(() {
    MealTrackingService().clearAllMeals();
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
    MealTrackingService().clearAllMeals();
  });

  test('the day providers read the meal that was logged', () {
    container
        .read(mealTrackingServiceProvider)
        .logMeal(
          foodItem: NutritionDatabase.getFoodById('fruit_apple')!,
          mealType: MealType.lunch,
          portionGrams: 100,
          date: day,
        );

    expect(container.read(dailyMealsProvider(day)), hasLength(1));
    expect(
      container.read(mealsByTypeProvider((day, MealType.lunch))),
      hasLength(1),
    );
    expect(
      container.read(mealsByTypeProvider((day, MealType.dinner))),
      isEmpty,
    );
    expect(container.read(todayNutritionSummaryProvider(day)), isNotNull);
    expect(container.read(weeklyNutritionSummaryProvider(day)), isNotEmpty);
    expect(container.read(dailyNutritionTotalsProvider(day)), isNotNull);
  });

  test('the food search starts with the whole database', () {
    expect(
      container.read(foodSearchQueryProvider),
      hasLength(NutritionDatabase.getAllFoods().length),
    );
  });
}
