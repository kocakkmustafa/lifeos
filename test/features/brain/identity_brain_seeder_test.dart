import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/models/identity_models.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/identity_brain_seeder.dart';

UserIdentity _identity() => UserIdentity(
  biometrics: Biometrics(age: 30, gender: 'Female', height: 165, weight: 60),
  health: HealthProfile(
    conditions: ['astım'],
    medications: ['ventolin'],
    supplements: ['D vitamini'],
    allergies: ['polen'],
  ),
  fitness: FitnessRoutine(
    activityLevel: ActivityLevel.moderatelyActive,
    workoutsPerWeek: 3,
    workoutDays: const [1, 3, 5],
    goalType: GoalType.maintain,
  ),
  sleep: SleepProfile(
    targetSleepHours: 8,
    typicalBedtime: '23:00',
    typicalWakeTime: '07:00',
  ),
  calculatedTargets: NutritionTargets(
    dailyCalories: 2000,
    proteinGrams: 120,
    carbGrams: 200,
    fatGrams: 60,
  ),
);

void main() {
  final now = DateTime(2026, 6, 1);

  group('seedCellsFromIdentity', () {
    test('demografi + sağlık + uyku/aktivite/hedef hücreleri (userStated)', () {
      final cells = seedCellsFromIdentity(_identity(), now: now);
      final byKind = {for (final c in cells) c.kind: c};

      // demografi (daha önce beyne HİÇ ulaşmayan veri)
      expect(byKind['age']!.data['value'], 30);
      expect(byKind['sex']!.label, 'Female');
      expect(byKind['height']!.data['value'], 165.0);
      expect(byKind['weight']!.data['value'], 60.0);
      expect(byKind['weight']!.family, CellFamily.measurement);

      // sağlık varlıkları
      expect(byKind['disease']!.label, 'astım');
      expect(byKind['medication']!.label, 'ventolin');
      expect(byKind['supplement']!.label, 'D vitamini');
      expect(byKind['allergy']!.label, 'polen');

      // uyku/aktivite/hedef
      expect(byKind['sleep_target']!.data['value'], 8.0);
      expect(byKind['activity_level']!.label, 'moderatelyActive');
      expect(byKind['fitness_goal']!.family, CellFamily.goal);
      expect(byKind['calorie_target']!.data['value'], 2000);

      // hepsi userStated + kararlı idn: id (idempotent)
      expect(cells.every((c) => c.provenance == Provenance.userStated), isTrue);
      expect(cells.every((c) => c.id.startsWith('idn:')), isTrue);
    });

    test('idempotent: aynı identity → aynı id kümesi', () {
      final a = seedCellsFromIdentity(_identity(), now: now);
      final b = seedCellsFromIdentity(_identity(), now: now);
      expect(a.map((c) => c.id).toSet(), b.map((c) => c.id).toSet());
    });

    test('sıfır/boş alanlar atlanır (age 0, boş listeler)', () {
      final empty = UserIdentity(
        biometrics: Biometrics(age: 0, gender: '', height: 0, weight: 0),
        health: HealthProfile(),
        fitness: FitnessRoutine(
          activityLevel: ActivityLevel.sedentary,
          workoutsPerWeek: 0,
          workoutDays: const [],
          goalType: GoalType.maintain,
        ),
        sleep: SleepProfile(
          targetSleepHours: 0,
          typicalBedtime: '',
          typicalWakeTime: '',
        ),
        calculatedTargets: NutritionTargets(
          dailyCalories: 0,
          proteinGrams: 0,
          carbGrams: 0,
          fatGrams: 0,
        ),
      );
      final kinds = seedCellsFromIdentity(
        empty,
        now: now,
      ).map((c) => c.kind).toSet();
      for (final k in [
        'age',
        'sex',
        'height',
        'weight',
        'sleep_target',
        'calorie_target',
      ]) {
        expect(kinds.contains(k), isFalse, reason: '$k boşken üretilmemeli');
      }
      // activity_level + fitness_goal her zaman üretilir (enum varsayılanı var).
      expect(kinds.contains('activity_level'), isTrue);
      expect(kinds.contains('fitness_goal'), isTrue);
    });
  });
}
