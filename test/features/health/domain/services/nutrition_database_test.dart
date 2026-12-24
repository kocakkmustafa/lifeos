import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/domain/services/nutrition_database.dart';

void main() {
  group('NutritionDatabase', () {
    group('Food search with Turkish names', () {
      test('searchFoods returns all foods on empty query', () {
        final foods = NutritionDatabase.searchFoods('');

        expect(foods, isNotEmpty);
        expect(foods.length, equals(NutritionDatabase.getAllFoods().length));
      });

      test('searchFoods finds foods by Turkish name', () {
        final foods = NutritionDatabase.searchFoods('Tavuk');

        expect(foods, isNotEmpty);
        expect(foods.any((f) => f.name.contains('Tavuk')), isTrue);
      });

      test('searchFoods finds foods by English name', () {
        final foods = NutritionDatabase.searchFoods('Chicken');

        expect(foods, isNotEmpty);
        expect(foods.any((f) => f.nameEn.contains('Chicken')), isTrue);
      });

      test('searchFoods is case-insensitive', () {
        final foodsLower = NutritionDatabase.searchFoods('tavuk');
        final foodsUpper = NutritionDatabase.searchFoods('TAVUK');
        final foodsMixed = NutritionDatabase.searchFoods('TaVuK');

        expect(foodsLower.length, equals(foodsUpper.length));
        expect(foodsUpper.length, equals(foodsMixed.length));
      });

      test('searchFoods finds foods with partial matches', () {
        final foods = NutritionDatabase.searchFoods('peynir');

        expect(foods, isNotEmpty);
        expect(
          foods.every(
            (f) =>
                f.name.toLowerCase().contains('peynir') ||
                f.nameEn.toLowerCase().contains('peynir'),
          ),
          isTrue,
        );
      });

      test('searchFoods returns empty list for no matches', () {
        final foods = NutritionDatabase.searchFoods('xyz123nonexistent');

        expect(foods, isEmpty);
      });

      test('searchFoods finds Ekmek (Turkish bread)', () {
        final foods = NutritionDatabase.searchFoods('Ekmek');

        expect(foods, isNotEmpty);
        expect(foods.any((f) => f.name.contains('Ekmek')), isTrue);
      });

      test('searchFoods finds Pilav (Turkish rice)', () {
        final foods = NutritionDatabase.searchFoods('Pilav');

        expect(foods, isNotEmpty);
        expect(foods.any((f) => f.name.contains('Pilav')), isTrue);
      });

      test('searchFoods finds Kıyma (Turkish ground beef)', () {
        final foods = NutritionDatabase.searchFoods('Kıyma');

        expect(foods, isNotEmpty);
        expect(foods.any((f) => f.name.contains('Kıyma')), isTrue);
      });

      test('searchFoods finds Yumurta (Turkish eggs)', () {
        final foods = NutritionDatabase.searchFoods('Yumurta');

        expect(foods, isNotEmpty);
        expect(foods.any((f) => f.name.contains('Yumurta')), isTrue);
      });
    });

    group('Category filtering', () {
      test('getFoodsByCategory returns correct category', () {
        final grainFoods = NutritionDatabase.getFoodsByCategory(
          NutritionDatabase.categoryGrains,
        );

        expect(grainFoods, isNotEmpty);
        expect(
          grainFoods.every(
            (f) => f.category == NutritionDatabase.categoryGrains,
          ),
          isTrue,
        );
      });

      test('getFoodsByCategory for Protein', () {
        final proteinFoods = NutritionDatabase.getFoodsByCategory(
          NutritionDatabase.categoryProtein,
        );

        expect(proteinFoods, isNotEmpty);
        expect(proteinFoods.any((f) => f.name.contains('Tavuk')), isTrue);
      });

      test('getFoodsByCategory for Dairy', () {
        final dairyFoods = NutritionDatabase.getFoodsByCategory(
          NutritionDatabase.categoryDairy,
        );

        expect(dairyFoods, isNotEmpty);
        expect(dairyFoods.any((f) => f.name.contains('Peynir')), isTrue);
      });

      test('getFoodsByCategory for Fruits', () {
        final fruitFoods = NutritionDatabase.getFoodsByCategory(
          NutritionDatabase.categoryFruits,
        );

        expect(fruitFoods, isNotEmpty);
        expect(fruitFoods.any((f) => f.name.contains('Elma')), isTrue);
      });

      test('getFoodsByCategory for Vegetables', () {
        final vegFoods = NutritionDatabase.getFoodsByCategory(
          NutritionDatabase.categoryVegetables,
        );

        expect(vegFoods, isNotEmpty);
        expect(vegFoods.any((f) => f.name.contains('Domates')), isTrue);
      });

      test('getFoodsByCategory for Fats', () {
        final fatFoods = NutritionDatabase.getFoodsByCategory(
          NutritionDatabase.categoryFats,
        );

        expect(fatFoods, isNotEmpty);
        expect(fatFoods.any((f) => f.name.contains('Zeytinyağı')), isTrue);
      });

      test('getFoodsByCategory for Beverages', () {
        final beverageFoods = NutritionDatabase.getFoodsByCategory(
          NutritionDatabase.categoryBeverages,
        );

        expect(beverageFoods, isNotEmpty);
        expect(beverageFoods.any((f) => f.name.contains('Çay')), isTrue);
      });

      test('getFoodsByCategory for Desserts', () {
        final dessertFoods = NutritionDatabase.getFoodsByCategory(
          NutritionDatabase.categoryDesserts,
        );

        expect(dessertFoods, isNotEmpty);
        expect(dessertFoods.any((f) => f.name.contains('Baklava')), isTrue);
      });

      test('getFoodsByCategory for Snacks', () {
        final snackFoods = NutritionDatabase.getFoodsByCategory(
          NutritionDatabase.categorySnacks,
        );

        expect(snackFoods, isNotEmpty);
        expect(snackFoods.any((f) => f.name.contains('Simit')), isTrue);
      });

      test('getFoodsByCategory for non-existent category returns empty', () {
        final foods = NutritionDatabase.getFoodsByCategory('NonExistent');

        expect(foods, isEmpty);
      });
    });

    group('Popular foods', () {
      test('getPopularFoods returns non-empty list', () {
        final popularFoods = NutritionDatabase.getPopularFoods();

        expect(popularFoods, isNotEmpty);
      });

      test('getPopularFoods returns valid food items', () {
        final popularFoods = NutritionDatabase.getPopularFoods();

        expect(
          popularFoods.every((f) => f.id.isNotEmpty && f.name.isNotEmpty),
          isTrue,
        );
      });

      test('getPopularFoods includes Tavuk Göğsü', () {
        final popularFoods = NutritionDatabase.getPopularFoods();

        expect(
          popularFoods.any((f) => f.id == 'protein_chicken_breast'),
          isTrue,
        );
      });

      test('getPopularFoods includes diverse categories', () {
        final popularFoods = NutritionDatabase.getPopularFoods();
        final categories = popularFoods.map((f) => f.category).toSet();

        expect(categories.length, greaterThan(2));
      });

      test('getPopularFoods includes daily staples', () {
        final popularFoods = NutritionDatabase.getPopularFoods();
        final foodIds = popularFoods.map((f) => f.id).toSet();

        expect(foodIds.contains('protein_chicken_breast'), isTrue);
        expect(foodIds.contains('dairy_yogurt'), isTrue);
        expect(foodIds.contains('veg_domates'), isTrue);
      });
    });

    group('Food by ID', () {
      test('getFoodById returns correct food', () {
        final food = NutritionDatabase.getFoodById('protein_chicken_breast');

        expect(food, isNotNull);
        expect(food!.id, equals('protein_chicken_breast'));
        expect(food.name, equals('Tavuk Göğsü'));
      });

      test('getFoodById returns null for non-existent ID', () {
        final food = NutritionDatabase.getFoodById('non_existent_id');

        expect(food, isNull);
      });

      test('getFoodById for Ekmek (bread)', () {
        final food = NutritionDatabase.getFoodById('grain_ekmek');

        expect(food, isNotNull);
        expect(food!.name, equals('Ekmek (Beyaz)'));
      });

      test('getFoodById for Yoğurt (yogurt)', () {
        final food = NutritionDatabase.getFoodById('dairy_yogurt');

        expect(food, isNotNull);
        expect(food!.name, equals('Yoğurt'));
      });

      test('getFoodById for Domates (tomato)', () {
        final food = NutritionDatabase.getFoodById('veg_domates');

        expect(food, isNotNull);
        expect(food!.category, equals(NutritionDatabase.categoryVegetables));
      });

      test('getFoodById for multiple items work independently', () {
        final food1 = NutritionDatabase.getFoodById('protein_chicken_breast');
        final food2 = NutritionDatabase.getFoodById('fruit_apple');

        expect(food1, isNotNull);
        expect(food2, isNotNull);
        expect(food1!.id, isNot(equals(food2!.id)));
      });
    });

    group('Nutritional values', () {
      test('all foods have valid calorie values', () {
        final allFoods = NutritionDatabase.getAllFoods();

        expect(allFoods.every((f) => f.caloriesPer100g >= 0), isTrue);
      });

      test('all foods have valid macronutrient values', () {
        final allFoods = NutritionDatabase.getAllFoods();

        expect(allFoods.every((f) => f.proteinPer100g >= 0), isTrue);
        expect(allFoods.every((f) => f.carbsPer100g >= 0), isTrue);
        expect(allFoods.every((f) => f.fatPer100g >= 0), isTrue);
      });

      test('Tavuk Göğsü has correct nutritional values', () {
        final food = NutritionDatabase.getFoodById('protein_chicken_breast')!;

        expect(food.caloriesPer100g, equals(165));
        expect(food.proteinPer100g, equals(31.0));
        expect(food.carbsPer100g, equals(0.0));
      });

      test('Zeytinyağı (olive oil) has high fat content', () {
        final food = NutritionDatabase.getFoodById('fat_zeytinyagi')!;

        expect(food.fatPer100g, equals(100.0));
        expect(food.caloriesPer100g, equals(884));
      });

      test('Domates (tomato) has low calories', () {
        final food = NutritionDatabase.getFoodById('veg_domates')!;

        expect(food.caloriesPer100g, equals(18));
      });

      test('Yumurta (egg) has balanced macros', () {
        final food = NutritionDatabase.getFoodById('protein_yumurta')!;

        expect(food.proteinPer100g, equals(13.0));
        expect(food.fatPer100g, equals(11.0));
        expect(food.carbsPer100g, equals(1.1));
      });

      test('fruits have appropriate fiber values', () {
        final apple = NutritionDatabase.getFoodById('fruit_apple')!;
        final banana = NutritionDatabase.getFoodById('fruit_banana')!;

        expect(apple.fiberPer100g, greaterThan(0));
        expect(banana.fiberPer100g, greaterThan(0));
      });

      test('Bulgur has high fiber content', () {
        final food = NutritionDatabase.getFoodById('grain_bulgur')!;

        expect(food.fiberPer100g, equals(18.3));
      });

      test('Mercimek (lentils) has iron', () {
        final food = NutritionDatabase.getFoodById('protein_mercimek')!;

        expect(food.ironMgPer100g, greaterThan(0));
      });

      test('dairy products have calcium', () {
        final yogurt = NutritionDatabase.getFoodById('dairy_yogurt')!;
        final cheese = NutritionDatabase.getFoodById('dairy_cheese_beyaz')!;

        expect(yogurt.calciumMgPer100g, greaterThan(0));
        expect(cheese.calciumMgPer100g, greaterThan(0));
      });
    });

    group('All categories present', () {
      test('getCategories returns non-empty list', () {
        final categories = NutritionDatabase.getCategories();

        expect(categories, isNotEmpty);
      });

      test('getCategories includes Tahıllar (Grains)', () {
        final categories = NutritionDatabase.getCategories();

        expect(categories.contains(NutritionDatabase.categoryGrains), isTrue);
      });

      test('getCategories includes Protein', () {
        final categories = NutritionDatabase.getCategories();

        expect(categories.contains(NutritionDatabase.categoryProtein), isTrue);
      });

      test('getCategories includes Süt Ürünleri (Dairy)', () {
        final categories = NutritionDatabase.getCategories();

        expect(categories.contains(NutritionDatabase.categoryDairy), isTrue);
      });

      test('getCategories includes Meyve (Fruits)', () {
        final categories = NutritionDatabase.getCategories();

        expect(categories.contains(NutritionDatabase.categoryFruits), isTrue);
      });

      test('getCategories includes Sebze (Vegetables)', () {
        final categories = NutritionDatabase.getCategories();

        expect(
          categories.contains(NutritionDatabase.categoryVegetables),
          isTrue,
        );
      });

      test('getCategories includes Yağlar (Fats)', () {
        final categories = NutritionDatabase.getCategories();

        expect(categories.contains(NutritionDatabase.categoryFats), isTrue);
      });

      test('getCategories includes İçecekler (Beverages)', () {
        final categories = NutritionDatabase.getCategories();

        expect(
          categories.contains(NutritionDatabase.categoryBeverages),
          isTrue,
        );
      });

      test('getCategories includes Tatlılar (Desserts)', () {
        final categories = NutritionDatabase.getCategories();

        expect(categories.contains(NutritionDatabase.categoryDesserts), isTrue);
      });

      test('getCategories includes Atıştırmalıklar (Snacks)', () {
        final categories = NutritionDatabase.getCategories();

        expect(categories.contains(NutritionDatabase.categorySnacks), isTrue);
      });

      test('each category has foods', () {
        final categories = NutritionDatabase.getCategories();

        for (final category in categories) {
          final foods = NutritionDatabase.getFoodsByCategory(category);
          expect(
            foods,
            isNotEmpty,
            reason: 'Category $category should have foods',
          );
        }
      });

      test('getCategories count matches food coverage', () {
        final categories = NutritionDatabase.getCategories();
        final allFoods = NutritionDatabase.getAllFoods();

        expect(categories.length, equals(9));
        expect(allFoods.every((f) => categories.contains(f.category)), isTrue);
      });
    });

    group('Food item integrity', () {
      test('all foods have unique IDs', () {
        final allFoods = NutritionDatabase.getAllFoods();
        final ids = allFoods.map((f) => f.id).toList();

        expect(ids.length, equals(ids.toSet().length));
      });

      test('all foods have names', () {
        final allFoods = NutritionDatabase.getAllFoods();

        expect(allFoods.every((f) => f.name.isNotEmpty), isTrue);
      });

      test('all foods have English names', () {
        final allFoods = NutritionDatabase.getAllFoods();

        expect(allFoods.every((f) => f.nameEn.isNotEmpty), isTrue);
      });

      test('all foods have categories', () {
        final allFoods = NutritionDatabase.getAllFoods();

        expect(allFoods.every((f) => f.category.isNotEmpty), isTrue);
      });

      test('no duplicate food names within categories', () {
        final allFoods = NutritionDatabase.getAllFoods();

        for (final category in NutritionDatabase.getCategories()) {
          final categoryFoods = allFoods
              .where((f) => f.category == category)
              .map((f) => f.name)
              .toList();
          expect(
            categoryFoods.length,
            equals(categoryFoods.toSet().length),
            reason: 'Duplicate names in category $category',
          );
        }
      });
    });

    group('Turkish food diversity', () {
      test('database includes traditional Turkish dishes', () {
        final turkishDishes = [
          'Pilav',
          'Döner',
          'Baklava',
          'Simit',
          'Poğaça',
          'Lahmacun',
        ];

        for (final dish in turkishDishes) {
          final found = NutritionDatabase.searchFoods(dish);
          expect(
            found,
            isNotEmpty,
            reason: 'Turkish dish $dish should be in database',
          );
        }
      });

      test('database includes Turkish cheeses', () {
        final cheeses = ['Beyaz', 'Lor'];

        for (final cheese in cheeses) {
          final found = NutritionDatabase.searchFoods(cheese);
          expect(
            found,
            isNotEmpty,
            reason: 'Turkish cheese type $cheese should be in database',
          );
        }
      });

      test('database includes Turkish beverages', () {
        final beverages = ['Çay', 'Kahve', 'Ayran'];

        for (final beverage in beverages) {
          final found = NutritionDatabase.searchFoods(beverage);
          expect(
            found,
            isNotEmpty,
            reason: 'Turkish beverage $beverage should be in database',
          );
        }
      });
    });

    group('Portion calculations', () {
      test('food items support portion calculations', () {
        final chicken = NutritionDatabase.getFoodById(
          'protein_chicken_breast',
        )!;
        final portion = chicken.forPortion(200);

        expect(portion.calories, equals(330)); // 165 * 2
        expect(portion.protein, equals(62.0)); // 31 * 2
      });

      test('portion calculations are proportional', () {
        final apple = NutritionDatabase.getFoodById('fruit_apple')!;
        final portion100 = apple.forPortion(100);
        final portion200 = apple.forPortion(200);

        expect(portion200.calories, equals(portion100.calories * 2));
        expect(portion200.protein, closeTo(portion100.protein * 2, 0.01));
      });
    });
  });
}
