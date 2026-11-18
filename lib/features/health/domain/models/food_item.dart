/// Represents a food item with nutritional information.
/// Based on USDA FoodData Central and Turkish food composition databases.
class FoodItem {
  final String id;
  final String name;
  final String nameEn;
  final String category;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final double fiberPer100g;
  final double? sugarPer100g;
  final double? sodiumMgPer100g;
  final double? potassiumMgPer100g;
  final double? calciumMgPer100g;
  final double? ironMgPer100g;
  final double? vitaminCMgPer100g;

  const FoodItem({
    required this.id,
    required this.name,
    required this.nameEn,
    required this.category,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    required this.fiberPer100g,
    this.sugarPer100g,
    this.sodiumMgPer100g,
    this.potassiumMgPer100g,
    this.calciumMgPer100g,
    this.ironMgPer100g,
    this.vitaminCMgPer100g,
  });

  /// Calculate nutritional values for a given portion (grams).
  ///
  /// Calories are rounded to the nearest whole number (round-half-up), matching
  /// the convention on nutrition labels where energy is shown as an integer.
  /// Macronutrient grams keep their decimal precision.
  NutritionInfo forPortion(double grams) {
    final factor = grams / 100.0;
    return NutritionInfo(
      calories: (caloriesPer100g * factor).roundToDouble(),
      protein: (proteinPer100g * factor),
      carbs: (carbsPer100g * factor),
      fat: (fatPer100g * factor),
      fiber: (fiberPer100g * factor),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'nameEn': nameEn,
    'category': category,
    'caloriesPer100g': caloriesPer100g,
    'proteinPer100g': proteinPer100g,
    'carbsPer100g': carbsPer100g,
    'fatPer100g': fatPer100g,
    'fiberPer100g': fiberPer100g,
    'sugarPer100g': sugarPer100g,
    'sodiumMgPer100g': sodiumMgPer100g,
    'potassiumMgPer100g': potassiumMgPer100g,
    'calciumMgPer100g': calciumMgPer100g,
    'ironMgPer100g': ironMgPer100g,
    'vitaminCMgPer100g': vitaminCMgPer100g,
  };

  factory FoodItem.fromMap(Map<String, dynamic> map) => FoodItem(
    id: map['id'] as String,
    name: map['name'] as String,
    nameEn: map['nameEn'] as String? ?? '',
    category: map['category'] as String,
    caloriesPer100g: (map['caloriesPer100g'] as num).toDouble(),
    proteinPer100g: (map['proteinPer100g'] as num).toDouble(),
    carbsPer100g: (map['carbsPer100g'] as num).toDouble(),
    fatPer100g: (map['fatPer100g'] as num).toDouble(),
    fiberPer100g: (map['fiberPer100g'] as num).toDouble(),
    sugarPer100g: (map['sugarPer100g'] as num?)?.toDouble(),
    sodiumMgPer100g: (map['sodiumMgPer100g'] as num?)?.toDouble(),
    potassiumMgPer100g: (map['potassiumMgPer100g'] as num?)?.toDouble(),
    calciumMgPer100g: (map['calciumMgPer100g'] as num?)?.toDouble(),
    ironMgPer100g: (map['ironMgPer100g'] as num?)?.toDouble(),
    vitaminCMgPer100g: (map['vitaminCMgPer100g'] as num?)?.toDouble(),
  );
}

/// Nutritional values for a specific portion
class NutritionInfo {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;

  const NutritionInfo({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
  });

  NutritionInfo operator +(NutritionInfo other) => NutritionInfo(
    calories: calories + other.calories,
    protein: protein + other.protein,
    carbs: carbs + other.carbs,
    fat: fat + other.fat,
    fiber: fiber + other.fiber,
  );

  static const empty = NutritionInfo(
    calories: 0,
    protein: 0,
    carbs: 0,
    fat: 0,
    fiber: 0,
  );
}

/// A logged meal entry
class MealEntry {
  final String id;
  final DateTime date;
  final MealType mealType;
  final String foodItemId;
  final String foodName;
  final double portionGrams;
  final NutritionInfo nutrition;

  const MealEntry({
    required this.id,
    required this.date,
    required this.mealType,
    required this.foodItemId,
    required this.foodName,
    required this.portionGrams,
    required this.nutrition,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'date': date.toIso8601String(),
    'mealType': mealType.name,
    'foodItemId': foodItemId,
    'foodName': foodName,
    'portionGrams': portionGrams,
    'calories': nutrition.calories,
    'protein': nutrition.protein,
    'carbs': nutrition.carbs,
    'fat': nutrition.fat,
    'fiber': nutrition.fiber,
  };

  factory MealEntry.fromMap(Map<String, dynamic> map) => MealEntry(
    id: map['id'] as String,
    date: DateTime.parse(map['date'] as String),
    mealType: MealType.values.firstWhere(
      (m) => m.name == map['mealType'],
      orElse: () => MealType.snack,
    ),
    foodItemId: map['foodItemId'] as String,
    foodName: map['foodName'] as String,
    portionGrams: (map['portionGrams'] as num).toDouble(),
    nutrition: NutritionInfo(
      calories: (map['calories'] as num).toDouble(),
      protein: (map['protein'] as num).toDouble(),
      carbs: (map['carbs'] as num).toDouble(),
      fat: (map['fat'] as num).toDouble(),
      fiber: (map['fiber'] as num).toDouble(),
    ),
  );
}

enum MealType {
  breakfast, // Kahvaltı
  lunch, // Öğle Yemeği
  dinner, // Akşam Yemeği
  snack, // Atıştırmalık
}
