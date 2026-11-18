import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/screens/diet_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';

void main() {
  test('nutrition pill keeps persisted protein, carbs and fat in order', () {
    final saved = NutritionRecord(
      date: DateTime(2026, 9, 23),
      mealType: MealType.breakfast,
      mealName: 'Oats and yogurt',
      calories: 420,
      proteinG: 20,
      carbsG: 58,
      fatG: 12,
    );
    final restored = NutritionRecord.fromJson(saved.toJson());

    expect(restored.proteinG, 20);
    expect(restored.carbsG, 58);
    expect(restored.fatG, 12);
    expect(
      healthPillMacroDetail(AppLocalizationsEn(), restored),
      'P 20 · C 58 · F 12',
    );
    expect(
      healthPillMacroDetail(AppLocalizationsTr(), restored),
      'P 20 · K 58 · Y 12',
    );
  });

  test('English nutrition summary uses singular only for one meal', () {
    final l10n = AppLocalizationsEn();
    expect(l10n.healthMealsCount(0), '0 meals');
    expect(l10n.healthMealsCount(1), '1 meal');
    expect(l10n.healthMealsCount(2), '2 meals');
  });
}
