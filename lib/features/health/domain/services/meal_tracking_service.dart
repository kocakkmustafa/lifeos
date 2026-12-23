import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/core/storage/owned_archive_stores.dart';
import 'package:lifeos/features/health/domain/models/food_item.dart';
import 'package:lifeos/features/health/domain/services/nutrition_database.dart';

/// Service for tracking meals and calculating nutrition summaries
class MealTrackingService {
  // ignore: unused_field
  static const String _mealsBoxName = OwnedArchiveStores.mealsBox;
  // ignore: unused_field
  static const String _goalsBoxName = OwnedArchiveStores.nutritionGoalsBox;

  /// Stores all meal entries in memory cache
  /// In production, this would be persisted via HiveService
  static final Map<DateTime, List<MealEntry>> _mealCache = {};

  /// Canonical daily nutrition goal defaults. Immutable — user overrides go
  /// into [_customGoals], preventing cross-instance / cross-test state leakage.
  static const Map<String, double> _canonicalDefaults = {
    'calories': 2000,
    'protein': 150,
    'carbs': 250,
    'fat': 65,
    'fiber': 30,
  };

  Map<String, double>? _customGoals;

  Map<String, double> get _activeGoals =>
      _customGoals ?? Map<String, double>.from(_canonicalDefaults);

  /// Log a meal entry
  ///
  /// Example:
  /// ```dart
  /// final service = MealTrackingService();
  /// final food = NutritionDatabase.getFoodById('protein_chicken_breast')!;
  /// final entry = service.logMeal(
  ///   foodItem: food,
  ///   mealType: MealType.lunch,
  ///   portionGrams: 150,
  /// );
  /// ```
  MealEntry logMeal({
    required FoodItem foodItem,
    required MealType mealType,
    required double portionGrams,
    DateTime? date,
  }) {
    final mealDate = date ?? DateTime.now();
    final normalizedDate = DateTime(mealDate.year, mealDate.month, mealDate.day);

    final nutrition = foodItem.forPortion(portionGrams);
    final entry = MealEntry(
      id: const Uuid().v4(),
      // Preserve the full timestamp so eating-window analytics work; the
      // map key (`normalizedDate`) still buckets entries by calendar day.
      date: mealDate,
      mealType: mealType,
      foodItemId: foodItem.id,
      foodName: foodItem.name,
      portionGrams: portionGrams,
      nutrition: nutrition,
    );

    _mealCache.putIfAbsent(normalizedDate, () => []).add(entry);
    return entry;
  }

  /// Get all meals for a specific date
  List<MealEntry> getMealsForDate(DateTime date) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    return _mealCache[normalizedDate] ?? [];
  }

  /// Get meals by type for a specific date
  List<MealEntry> getMealsByType(DateTime date, MealType mealType) {
    return getMealsForDate(date)
        .where((meal) => meal.mealType == mealType)
        .toList();
  }

  /// Remove a meal entry
  bool removeMeal(DateTime date, String mealId) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final meals = _mealCache[normalizedDate];
    if (meals == null) return false;

    final initialLength = meals.length;
    meals.removeWhere((meal) => meal.id == mealId);
    return meals.length < initialLength;
  }

  /// Get daily nutrition totals
  DailyNutritionTotals getDailyTotals(DateTime date) {
    final meals = getMealsForDate(date);

    double calories = 0;
    double protein = 0;
    double carbs = 0;
    double fat = 0;
    double fiber = 0;

    for (final meal in meals) {
      calories += meal.nutrition.calories;
      protein += meal.nutrition.protein;
      carbs += meal.nutrition.carbs;
      fat += meal.nutrition.fat;
      fiber += meal.nutrition.fiber;
    }

    return DailyNutritionTotals(
      date: date,
      calories: calories.round(),
      protein: protein,
      carbs: carbs,
      fat: fat,
      fiber: fiber,
      mealCount: meals.length,
    );
  }

  /// Get nutrition summary with goal comparison
  NutritionSummary getNutritionSummary(
    DateTime date, {
    Map<String, double>? goals,
  }) {
    final goals_ = goals ?? _activeGoals;
    final totals = getDailyTotals(date);

    return NutritionSummary(
      date: date,
      totals: totals,
      goals: goals_,
      calorieProgress: totals.calories / goals_['calories']!,
      proteinProgress: totals.protein / goals_['protein']!,
      carbsProgress: totals.carbs / goals_['carbs']!,
      fatProgress: totals.fat / goals_['fat']!,
      fiberProgress: totals.fiber / goals_['fiber']!,
    );
  }

  /// Get weekly nutrition summary
  List<NutritionSummary> getWeeklySummary({
    required DateTime endDate,
    Map<String, double>? goals,
  }) {
    final summaries = <NutritionSummary>[];
    for (int i = 6; i >= 0; i--) {
      final date = endDate.subtract(Duration(days: i));
      summaries.add(getNutritionSummary(date, goals: goals));
    }
    return summaries;
  }

  /// Set daily nutrition goals on this instance. Pass `null` (via
  /// [resetDailyGoals]) to revert to canonical defaults.
  void setDailyGoals(Map<String, double> goals) {
    _customGoals = Map<String, double>.from(goals);
  }

  /// Revert to the canonical default goals.
  void resetDailyGoals() {
    _customGoals = null;
  }

  /// Get current daily goals (custom override, or canonical defaults).
  Map<String, double> getDailyGoals() => Map<String, double>.from(_activeGoals);

  /// Calculate the macronutrient energy distribution as percentages.
  ///
  /// Each macro's share is computed from the energy it contributes via the
  /// Atwater factors (protein 4, carbs 4, fat 9 kcal/g) and normalized against
  /// the macro-derived energy total. By construction the three percentages sum
  /// to 100%, which is the definition of "macronutrient distribution". We do
  /// not divide by the stored `calories` field because rounding / labelling
  /// can make it disagree with the Atwater sum, which would push the total
  /// above or below 100%.
  MacroPercentages calculateMacroPercentages(NutritionInfo nutrition) {
    final proteinCals = nutrition.protein * 4;
    final carbsCals = nutrition.carbs * 4;
    final fatCals = nutrition.fat * 9;
    final macroCals = proteinCals + carbsCals + fatCals;

    if (macroCals <= 0) {
      return const MacroPercentages(protein: 0, carbs: 0, fat: 0);
    }

    return MacroPercentages(
      protein: (proteinCals / macroCals) * 100,
      carbs: (carbsCals / macroCals) * 100,
      fat: (fatCals / macroCals) * 100,
    );
  }

  /// Clear all meal data (for testing)
  void clearAllMeals() {
    _mealCache.clear();
  }

  /// Get meal average duration (for meal timing)
  /// Returns approximate hours between first and last meal of the day
  double getEatingWindowHours(DateTime date) {
    final meals = getMealsForDate(date);
    if (meals.isEmpty) return 0;

    final timestamps = meals.map((m) => m.date).toList();
    final earliest = timestamps.reduce((a, b) => a.isBefore(b) ? a : b);
    final latest = timestamps.reduce((a, b) => a.isAfter(b) ? a : b);

    return latest.difference(earliest).inMinutes / 60;
  }
}

/// Daily nutrition totals
class DailyNutritionTotals {
  final DateTime date;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final int mealCount;

  const DailyNutritionTotals({
    required this.date,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.mealCount,
  });

  Map<String, dynamic> toMap() => {
    'date': date.toIso8601String(),
    'calories': calories,
    'protein': protein,
    'carbs': carbs,
    'fat': fat,
    'fiber': fiber,
    'mealCount': mealCount,
  };

  factory DailyNutritionTotals.fromMap(Map<String, dynamic> map) =>
      DailyNutritionTotals(
        date: DateTime.parse(map['date'] as String),
        calories: map['calories'] as int,
        protein: (map['protein'] as num).toDouble(),
        carbs: (map['carbs'] as num).toDouble(),
        fat: (map['fat'] as num).toDouble(),
        fiber: (map['fiber'] as num).toDouble(),
        mealCount: map['mealCount'] as int,
      );
}

/// Nutrition summary with goal comparison
class NutritionSummary {
  final DateTime date;
  final DailyNutritionTotals totals;
  final Map<String, double> goals;
  final double calorieProgress;
  final double proteinProgress;
  final double carbsProgress;
  final double fatProgress;
  final double fiberProgress;

  const NutritionSummary({
    required this.date,
    required this.totals,
    required this.goals,
    required this.calorieProgress,
    required this.proteinProgress,
    required this.carbsProgress,
    required this.fatProgress,
    required this.fiberProgress,
  });

  /// Check if daily goals are met
  bool isGoalMet(String macroKey) {
    return switch (macroKey) {
      'calories' => calorieProgress >= 0.9,
      'protein' => proteinProgress >= 0.9,
      'carbs' => carbsProgress >= 0.9,
      'fat' => fatProgress <= 1.1,
      'fiber' => fiberProgress >= 0.9,
      _ => false,
    };
  }

  /// Get summary status: 'under' / 'met' / 'over'
  String getStatus(String macroKey) {
    final progress = switch (macroKey) {
      'calories' => calorieProgress,
      'protein' => proteinProgress,
      'carbs' => carbsProgress,
      'fat' => fatProgress,
      'fiber' => fiberProgress,
      _ => 0.0,
    };

    if (progress < 0.9) return 'under';
    if (progress > 1.1) return 'over';
    return 'met';
  }

  Map<String, dynamic> toMap() => {
    'date': date.toIso8601String(),
    'totals': totals.toMap(),
    'calorieProgress': calorieProgress,
    'proteinProgress': proteinProgress,
    'carbsProgress': carbsProgress,
    'fatProgress': fatProgress,
    'fiberProgress': fiberProgress,
  };
}

/// Macro nutrient percentages
class MacroPercentages {
  final double protein;
  final double carbs;
  final double fat;

  const MacroPercentages({
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  /// Get the dominant macro
  String getDominantMacro() {
    if (protein > carbs && protein > fat) return 'protein';
    if (carbs > protein && carbs > fat) return 'carbs';
    return 'fat';
  }
}

// ─── RIVERPOD PROVIDERS ──────────────────────────────────────────────────────

/// Provider for meal tracking service
final mealTrackingServiceProvider = Provider((ref) {
  return MealTrackingService();
});

/// Selected date for meal tracking
final selectedMealDateProvider = StateProvider<DateTime>((ref) {
  return DateTime.now();
});

/// Today's nutrition summary
final todayNutritionSummaryProvider =
    Provider.family<NutritionSummary, DateTime>((ref, date) {
  final service = ref.watch(mealTrackingServiceProvider);
  return service.getNutritionSummary(date);
});

/// Weekly nutrition summary
final weeklyNutritionSummaryProvider =
    Provider.family<List<NutritionSummary>, DateTime>((ref, endDate) {
  final service = ref.watch(mealTrackingServiceProvider);
  return service.getWeeklySummary(endDate: endDate);
});

/// Daily meals for selected date
final dailyMealsProvider = Provider.family<List<MealEntry>, DateTime>((ref, date) {
  final service = ref.watch(mealTrackingServiceProvider);
  return service.getMealsForDate(date);
});

/// Meals by type for selected date
final mealsByTypeProvider =
    Provider.family<List<MealEntry>, (DateTime, MealType)>((ref, params) {
  final service = ref.watch(mealTrackingServiceProvider);
  return service.getMealsByType(params.$1, params.$2);
});

/// Daily nutrition totals
final dailyNutritionTotalsProvider =
    Provider.family<DailyNutritionTotals, DateTime>((ref, date) {
  final service = ref.watch(mealTrackingServiceProvider);
  return service.getDailyTotals(date);
});

/// Daily nutrition goals
final dailyGoalsProvider = StateProvider<Map<String, double>>((ref) {
  final service = ref.watch(mealTrackingServiceProvider);
  return service.getDailyGoals();
});

/// Search results for food database
final foodSearchProvider = StateProvider<List<FoodItem>>((ref) {
  return NutritionDatabase.getAllFoods();
});

/// Search food by query
final foodSearchQueryProvider = StateNotifierProvider<
    FoodSearchNotifier,
    List<FoodItem>>((ref) {
  return FoodSearchNotifier();
});

class FoodSearchNotifier extends StateNotifier<List<FoodItem>> {
  FoodSearchNotifier() : super(NutritionDatabase.getAllFoods());

  void search(String query) {
    if (query.isEmpty) {
      state = NutritionDatabase.getAllFoods();
    } else {
      state = NutritionDatabase.searchFoods(query);
    }
  }

  void filterByCategory(String category) {
    state = NutritionDatabase.getFoodsByCategory(category);
  }

  void showPopular() {
    state = NutritionDatabase.getPopularFoods();
  }

  void reset() {
    state = NutritionDatabase.getAllFoods();
  }
}

/// All food categories
final foodCategoriesProvider = Provider((ref) {
  return NutritionDatabase.getCategories();
});

/// Popular foods
final popularFoodsProvider = Provider((ref) {
  return NutritionDatabase.getPopularFoods();
});

/// Get food item by ID
final foodItemProvider = Provider.family<FoodItem?, String>((ref, id) {
  return NutritionDatabase.getFoodById(id);
});
