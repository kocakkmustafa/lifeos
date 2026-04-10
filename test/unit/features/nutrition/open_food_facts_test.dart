import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/shared/nutrition/open_food_facts_service.dart';

void main() {
  group('NutritionInfo', () {
    test('constructor creates instance with all fields', () {
      const info = NutritionInfo(
        productName: 'Nutella',
        energyKcal: 539.0,
        fat: 30.9,
        carbohydrates: 57.5,
        proteins: 6.3,
        fiber: 3.4,
        salt: 0.107,
      );

      expect(info.productName, 'Nutella');
      expect(info.energyKcal, 539.0);
      expect(info.fat, 30.9);
      expect(info.carbohydrates, 57.5);
      expect(info.proteins, 6.3);
      expect(info.fiber, 3.4);
      expect(info.salt, 0.107);
    });

    test('optional fields default to null', () {
      const info = NutritionInfo(productName: 'Unknown Product');

      expect(info.productName, 'Unknown Product');
      expect(info.energyKcal, isNull);
      expect(info.fat, isNull);
      expect(info.carbohydrates, isNull);
      expect(info.proteins, isNull);
      expect(info.fiber, isNull);
      expect(info.salt, isNull);
    });
  });
}
