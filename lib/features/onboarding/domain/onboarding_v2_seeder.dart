import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/database/owned_rows.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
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
  OnboardingV2Seeder(
    this._routines,
    this._db, {
    this._waterSink,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final RoutineRepository _routines;
  final AppDatabase _db;
  final DateTime Function() _now;
  final _lifetime = PrivateDataLifetime();
  Future<void> _waterQueue = Future<void>.value();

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
        // The next screen offers a reminder; a seed is not consent.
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

  /// Adds water to the SQL daily record, then the visible Hive/Brain sink.
  /// The sink is best-effort, not a cross-store transaction. DoctorReportService
  /// reads its own Hive source, not this SQL table.
  Future<void> logFirstWater({required int cups}) {
    // Capture the tap's date before queuing: midnight cannot move this entry.
    final now = _now();
    final pending = _waterQueue.then((_) => _logWater(cups, now));
    // A failed operation does not poison the next explicit retry.
    _waterQueue = pending.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return pending;
  }

  Future<void> _logWater(int cups, DateTime now) async {
    if (cups <= 0) throw ArgumentError.value(cups, 'cups', 'Must be positive');
    final ml = cups * 250;
    final dateStr = now.toIso8601String().substring(0, 10);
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
    await _lifetime.run(
      () => _db.transaction(() async {
        _lifetime.checkCurrent();
        final saved = await _db
            .into(_db.healthDailyLogs)
            .insertReturning(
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
                id: const Uuid().v4(),
                createdAt: now,
                updatedAt: now,
              ),
              onConflict: DoUpdate(
                (old) => HealthDailyLogsCompanion.custom(
                  waterMl: old.waterMl + Variable(ml),
                  updatedAt: Variable(now),
                ),
                target: [_db.healthDailyLogs.ownerRef, _db.healthDailyLogs.date],
                // An archived day is not permission to restore private data.
                where: (old) => old.deletedAt.isNull(),
              ),
            );
        _lifetime.checkCurrent();
        final actual = await (_db.selectOwn(
          _db.healthDailyLogs,
        )..where((row) => row.date.equals(dateStr))).getSingleOrNull();
        if (actual != saved) throw StateError('Water record was not saved');
        _lifetime.checkCurrent();
      }),
    );
    _lifetime.checkCurrent();
    // No network/model lease: erasure must not wait for this optional bridge.
    // Production health repository and captured BrainService fence late IO.
    try {
      await _waterSink?.call(ml.toDouble(), now);
    } catch (_) {
      // Preserve the existing best-effort sink contract after SQL success.
    }
  }
}

final onboardingV2SeederProvider = Provider<OnboardingV2Seeder>((ref) {
  final brain = ref.watch(brainServiceProvider);
  return OnboardingV2Seeder(
    ref.watch(routineRepositoryProvider),
    ref.watch(appDatabaseProvider),
    // L3 hızlı-girişin su yolunun AYNISI: görünür Hive tracker + korelasyon
    // köprüsü. Böylece onboarding'de girilen ilk su, uygulamanın her su
    // yüzeyinde (hidrasyon/Sağlık/Today) anında görünür.
    waterSink: (ml, date) async {
      final day = DateTime(date.year, date.month, date.day);
      await ref
          .read(healthEntriesProvider(day).notifier)
          .addEntry(
            DailyEntry(
              date: day,
              trackerType: TrackerTypes.hydrationMl,
              value: ml,
              unit: 'ml',
              source: 'onboarding_v2',
            ),
          );
      await CaptureBrainBridge.fromService(
        brain,
      ).ingest(CaptureType.water, ml, date);
    },
  );
});
