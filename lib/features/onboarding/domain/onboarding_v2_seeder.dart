import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/validation/data_validator.dart';
import 'package:lifeos/data/database/app_database.dart';

/// Onboarding V2 niyetleri (Brief A, ekran 2).
enum OnboardingIntent { sleep, energy, money, focus, habit, balance }

/// Brief A ekran 4 — "SAHİCİ seed": sahte progress yerine seçimden GERÇEK
/// bir başlangıç kurar. Tek rutin (intent'e göre ad/saat/modül) + ekran 5'te
/// gerçek su logu. SeedRow copy'leri yalnız burada kurulanları söyler.
class OnboardingV2Seeder {
  OnboardingV2Seeder(this._routines, this._db);

  final RoutineRepository _routines;
  final AppDatabase _db;

  static String moduleFor(OnboardingIntent i) => switch (i) {
        OnboardingIntent.sleep || OnboardingIntent.energy => 'health',
        OnboardingIntent.money => 'finance',
        OnboardingIntent.focus => 'education',
        OnboardingIntent.habit || OnboardingIntent.balance => 'life',
      };

  /// Rutinin hatırlatma saati (ekran 6 önizlemesi + opsiyonel schedule).
  static String reminderFor(OnboardingIntent i) => switch (i) {
        OnboardingIntent.energy => '07:30',
        OnboardingIntent.focus => '09:00',
        OnboardingIntent.habit => '21:00',
        _ => '22:30', // sleep / money / balance — akşam
      };

  /// İlk rutini kurar; routine id döner. Idempotent değil — yalnız
  /// onboarding akışında bir kez çağrılır (geri gelinirse mevcut id korunur).
  Future<String> seedRoutine({
    required OnboardingIntent intent,
    required String localizedName,
  }) {
    return _routines.createCustom(
      name: localizedName,
      moduleType: moduleFor(intent),
      frequency: 'daily',
      streakType: 'flexible', // recovery-aware default — ceza yok
      metadata: {
        'intent': intent.name,
        'reminderTime': reminderFor(intent),
        'source': 'onboarding_v2',
        'steps': 3,
      },
    );
  }

  /// Ekran 5 — ilk su logu: bugünün health daily log'una GERÇEK yazım
  /// (Today/Doktor raporu aynı kaynağı okur).
  Future<void> logFirstWater({required int cups}) async {
    final ml = cups * 250;
    final dateStr = DateTime.now().toIso8601String().substring(0, 10);
    DataValidator.healthLog(
      date: dateStr,
      calories: 0,
      protein: 0,
      carbs: 0,
      fats: 0,
      waterMl: ml,
      sleepHours: 0,
      cardioMinutes: 0,
    );
    await _db.into(_db.healthDailyLogs).insertOnConflictUpdate(
          HealthDailyLogsCompanion.insert(
            date: dateStr,
            caloriesConsumed: 0,
            protein: 0,
            carbs: 0,
            fats: 0,
            waterMl: ml,
            sleepHours: 0,
            workoutCompleted: false,
            cardioMinutes: 0,
            stretchCompleted: false,
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
  }
}

final onboardingV2SeederProvider = Provider<OnboardingV2Seeder>((ref) {
  return OnboardingV2Seeder(
    ref.watch(routineRepositoryProvider),
    ref.watch(appDatabaseProvider),
  );
});
