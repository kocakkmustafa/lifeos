import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/validation/data_validator.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';

/// Onboarding V2 niyetleri (Brief A, ekran 2).
enum OnboardingIntent { sleep, energy, money, focus, habit, balance }

/// İlk su logunu uygulamanın GÖRÜNÜR su yüzeyine yazan kablo.
/// Prod bağlaması `onboardingV2SeederProvider`'da; L3 hızlı-giriş ile
/// AYNI yolu kullanır (Hive tracker + korelasyon köprüsü).
typedef WaterSink = Future<void> Function(double ml, DateTime date);

/// Brief A ekran 4 — "SAHİCİ seed": sahte progress yerine seçimden GERÇEK
/// bir başlangıç kurar. Tek rutin (intent'e göre ad/saat/modül) + ekran 5'te
/// gerçek su logu. SeedRow copy'leri yalnız burada kurulanları söyler.
class OnboardingV2Seeder {
  OnboardingV2Seeder(this._routines, this._db, {WaterSink? waterSink})
      : _waterSink = waterSink;

  final RoutineRepository _routines;
  final AppDatabase _db;

  /// Suyu kullanıcının GÖRDÜĞÜ yüzeye yazan kablo (bkz. [logFirstWater]).
  /// Composition root'ta bağlanır; null ise yalnız Drift kaydı yapılır.
  final WaterSink? _waterSink;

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

  /// İlk rutini kurar; routine id döner.
  ///
  /// **IDEMPOTENT:** onboarding daha önce bir rutin seed'lediyse yenisini
  /// açmaz, mevcudun id'sini döndürür. (2026-07-25 canlı UI turu: onboarding
  /// ikinci kez tamamlandığında "Akşam denge rutini" listede İKİ KEZ
  /// görünüyordu; edit-mode / yeniden-kurulum yollarında da çoğalıyordu.)
  Future<String> seedRoutine({
    required OnboardingIntent intent,
    required String localizedName,
  }) async {
    final existing = await _existingOnboardingRoutineId();
    if (existing != null) return existing;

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

  /// Daha önce onboarding tarafından kurulmuş (ve silinmemiş) rutinin id'si.
  /// İşaret: `metadataJson.source == 'onboarding_v2'` — [seedRoutine] bunu
  /// yazar. Bozuk/boş metadata sessizce atlanır (rutin çoğaltmaktansa
  /// kullanıcıyı bilinen duruma bırak).
  Future<String?> _existingOnboardingRoutineId() async {
    try {
      final routines = await _routines.listActive();
      for (final r in routines) {
        final meta = jsonDecode(r.metadataJson);
        if (meta is Map && meta['source'] == 'onboarding_v2') return r.id;
      }
    } catch (_) {
      // metadata okunamadıysa idempotency'yi zorlamayız
    }
    return null;
  }

  /// Ekran 5 — ilk su logu ("aha" anı).
  ///
  /// İKİ yüzeye birden yazar (L4.0 tek-yazar köprüsünün su karşılığı):
  ///  1. **Görünür yüzey** — Hive tracker `hydration_ml` ([_waterSink]).
  ///     Hidrasyon ekranı, Sağlık ve Today buradan okur.
  ///  2. **Drift `healthDailyLogs`** — doktor raporunun (`doctor_report_service`)
  ///     okuduğu kaynak.
  ///
  /// TARİHSEL HATA (2026-07-25 canlı UI turu): yalnız (2) yazılıyordu, ama
  /// hiçbir su yüzeyi o tabloyu okumuyor → kullanıcının uygulamadaki İLK
  /// verisi (aha anı) hiçbir ekranda görünmüyordu; Sağlık "Bugün için kayıt
  /// yok" diyordu.
  Future<void> logFirstWater({required int cups}) async {
    final ml = cups * 250;
    final now = DateTime.now();
    final dateStr = now.toIso8601String().substring(0, 10);

    // (1) Görünür yüzey — hata olsa bile Drift kaydı yine denenir.
    try {
      await _waterSink?.call(ml.toDouble(), now);
    } catch (_) {
      // best-effort; (2) doktor raporu kaydını engellemez
    }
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
    // L3 hızlı-girişin su yolunun AYNISI: görünür Hive tracker + korelasyon
    // köprüsü. Böylece onboarding'de girilen ilk su, uygulamanın her su
    // yüzeyinde (hidrasyon/Sağlık/Today) anında görünür.
    waterSink: (ml, date) async {
      final day = DateTime(date.year, date.month, date.day);
      await ref.read(healthEntriesProvider(day).notifier).addEntry(
            DailyEntry(
              date: day,
              trackerType: TrackerTypes.hydrationMl,
              value: ml,
              unit: 'ml',
              source: 'onboarding_v2',
            ),
          );
      await CaptureBrainBridge.fromService(ref.read(brainServiceProvider))
          .ingest(CaptureType.water, ml, date);
    },
  );
});
