import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/health/health_compute_service.dart';

void main() {
  late HealthComputeService computeService;

  setUp(() {
    computeService = HealthComputeService();
  });

  group('HealthComputeService BMR', () {
    test('calculates correct BMR for male', () {
      // 10*80 + 6.25*180 - 5*25 + 5
      // 800 + 1125 - 125 + 5 = 1805
      final bmr = computeService.calculateBMR(
        weightKg: 80,
        heightCm: 180,
        age: 25,
        isMale: true,
      );
      expect(bmr, 1805.0);
    });

    test('calculates correct BMR for female', () {
      // 10*65 + 6.25*165 - 5*30 - 161
      // 650 + 1031.25 - 150 - 161 = 1370.25
      final bmr = computeService.calculateBMR(
        weightKg: 65,
        heightCm: 165,
        age: 30,
        isMale: false,
      );
      expect(bmr, 1370.25);
    });

    test('returns 0 for negative invalid inputs', () {
      final bmr = computeService.calculateBMR(
        weightKg: -80,
        heightCm: 180,
        age: 25,
        isMale: true,
      );
      expect(bmr, 0.0);
    });
  });

  group('HealthComputeService TDEE', () {
    test('calculates correct TDEE with activity', () {
      final tdee = computeService.calculateTDEE(1800, activityFactor: 1.2);
      expect(tdee, 2160.0);
    });
  });

  group('HealthComputeService Goal TDEE', () {
    test('reduces by 15% for cut', () {
      final goalTdee = computeService.calculateGoalTDEE(2000, goalType: 'cut');
      expect(goalTdee, 2000 * 0.85);
    });

    test('increases by 10% for bulk', () {
      final goalTdee = computeService.calculateGoalTDEE(2000, goalType: 'bulk');
      expect(goalTdee, 2000 * 1.10);
    });

    test('maintains for maintain or recomposition', () {
      final maintain = computeService.calculateGoalTDEE(
        2000,
        goalType: 'maintain',
      );
      final recomp = computeService.calculateGoalTDEE(
        2000,
        goalType: 'recomposition',
      );
      expect(maintain, 2000.0);
      expect(recomp, 2000.0);
    });
  });

  group('HealthComputeService Macros', () {
    test('distributes macros for maintain correctly', () {
      // 2500 kcal, 80kg
      // Protein: 1.5 * 80 = 120g
      // Fats: (2500 * 0.25) / 9 = 625 / 9 = 69.4 => 69g
      // Carbs: 2500 - (120*4 + 69*9) = 2500 - (480 + 621) = 2500 - 1101 = 1399 kcal
      // Carbs (g): 1399 / 4 = 349.75 => 350g
      final macros = computeService.calculateMacros(
        targetCalories: 2500,
        weightKg: 80,
        goalType: 'maintain',
      );

      expect(macros['proteinG'], 120);
      expect(macros['fatsG'], 69);
      expect(macros['carbsG'], 350);
    });

    test('distributes macros for cut correctly', () {
      // 2000 kcal, 80kg
      // Protein: 1.8 * 80 = 144g
      // Fats: (2000 * 0.25) / 9 = 500 / 9 = 55.5 => 56g
      // Carbs: 2000 - (144*4 + 56*9) = 2000 - (576 + 504) = 2000 - 1080 = 920 kcal
      // Carbs (g): 920 / 4 = 230g
      final macros = computeService.calculateMacros(
        targetCalories: 2000,
        weightKg: 80,
        goalType: 'cut',
      );

      expect(macros['proteinG'], 144);
      expect(macros['fatsG'], 56);
      expect(macros['carbsG'], 230);
    });
  });
}
