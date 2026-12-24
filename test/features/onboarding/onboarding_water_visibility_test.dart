// P1 REGRESYON: onboarding'in ilk su logu ("aha" anı) GÖRÜNÜR olmalı.
//
// 2026-07-25 canlı UI turu: onboarding'de 3 bardak (750 ml) girildi, ama
// uygulamanın hiçbir su yüzeyinde görünmedi — Sağlık ekranı "Bugün için
// kayıt yok" diyordu. Sebep ikiz-yazar: seeder yalnız Drift
// `healthDailyLogs.waterMl`'e yazıyordu; hidrasyon/Sağlık/Today ise Hive
// tracker `hydration_ml`'den okuyor (L3 hızlı-girişin yazdığı yer).
//
// Bu test, seeder'ın GÖRÜNÜR yüzey kablosunu (waterSink) gerçekten
// çağırdığını ve doğru ml'yi geçirdiğini kilitler.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/onboarding/domain/onboarding_v2_seeder.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('logFirstWater görünür yüzeye de yazar (bardak × 250 ml)', () async {
    final written = <double>[];
    final seeder = OnboardingV2Seeder(
      RoutineRepository(db),
      db,
      waterSink: (ml, date) async => written.add(ml),
    );

    await seeder.logFirstWater(cups: 3);

    expect(written, [
      750.0,
    ], reason: 'görünür yüzeye yazılmazsa kullanıcının ilk verisi kaybolur');
  });

  test('görünür yüzey hata verse bile SQL günlük kaydı yazılır', () async {
    final seeder = OnboardingV2Seeder(
      RoutineRepository(db),
      db,
      waterSink: (ml, date) async => throw StateError('sink down'),
    );

    await expectLater(seeder.logFirstWater(cups: 2), completes);

    final rows = await db.select(db.healthDailyLogs).get();
    expect(rows.single.waterMl, 500);
  });

  // P2 REGRESYON: onboarding tekrar tamamlanırsa (edit-mode, yeniden kurulum
  // ya da eski anket-döngüsü hatası) rutin ÇOĞALMAMALI — 2026-07-25 canlı
  // turunda "Akşam denge rutini" listede iki kez göründü.
  test('seedRoutine IDEMPOTENT — ikinci çağrı yeni rutin açmaz', () async {
    final repo = RoutineRepository(db);
    final seeder = OnboardingV2Seeder(repo, db);

    final first = await seeder.seedRoutine(
      intent: OnboardingIntent.balance,
      localizedName: 'Akşam denge rutini',
    );
    final second = await seeder.seedRoutine(
      intent: OnboardingIntent.balance,
      localizedName: 'Akşam denge rutini',
    );

    expect(
      second,
      first,
      reason: 'mevcut onboarding rutini yeniden kullanılır',
    );
    expect((await repo.listActive()).length, 1);
  });
}
