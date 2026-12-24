// v2 L-069 + L-070 — özet motorunun iki kapanmamış ucu.
//
// L-069: alışkanlıklar (`/life/habits`, Hive) haftalık özete HİÇ girmiyordu.
//        Rutinler Drift'te olduğu için görülüyor, alışkanlıklar görülmüyordu.
// L-070: `MonthlySummaries` tablosuna YAZILIYOR ama lib içinde OKUYUCUSU
//        yoktu — paywall'da paralı satılan "Aylık özet" satırının arkasındaki
//        hesap kimsenin görmediği bir tabloya gidiyordu.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/monthly/monthly_summary_providers.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() async => db.close());

  Future<void> seedHealth(
    String date, {
    int waterMl = 0,
    double sleep = 0,
    int cardio = 0,
  }) {
    return db
        .into(db.healthDailyLogs)
        .insert(
          HealthDailyLogsCompanion.insert(
            id: 'h-$date',
            date: date,
            caloriesConsumed: 0,
            protein: 0,
            carbs: 0,
            fats: 0,
            waterMl: waterMl,
            sleepHours: sleep,
            workoutCompleted: false,
            cardioMinutes: cardio,
            stretchCompleted: false,
            createdAt: DateTime(2026, 7, 20),
            updatedAt: DateTime(2026, 7, 20),
          ),
        );
  }

  ProviderContainer makeContainer() {
    final c = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('ayın haftaları DST-güvenli takvim aritmetiğiyle üretilir', () {
    // Avrupa sonbahar geçişi ekimde; `Duration(days: 7)` gün kaydırıyor.
    final mondays = mondaysOfMonth(2026, 10);
    expect(mondays, isNotEmpty);
    for (final m in mondays) {
      expect(m.weekday, DateTime.monday, reason: 'her giriş Pazartesi olmalı');
    }
    // Ayın ilk gününü içeren hafta da kapsanmalı.
    expect(
      mondays.first.isAfter(DateTime(2026, 10, 1)),
      isFalse,
      reason: 'ayın başındaki günler haftasız kalmamalı',
    );
  });

  test('veri yokken aylık özet YOK — sıfır kart uydurulmaz', () async {
    final container = makeContainer();
    final summary = await container.read(
      monthlySummaryProvider('2026-07').future,
    );
    expect(monthlySummaryHasData(summary), isFalse);
  });

  test('ham log → aylık özet tablosunda GERÇEK metrik', () async {
    await seedHealth('2026-07-20', waterMl: 2000, sleep: 8.0, cardio: 30);
    await seedHealth('2026-07-21', waterMl: 1000, sleep: 7.0, cardio: 15);

    final container = makeContainer();
    final summary = await container.read(
      monthlySummaryProvider('2026-07').future,
    );

    expect(
      summary,
      isNotNull,
      reason: 'tablo yazılıyordu ama kimse okumuyordu — artık okunuyor',
    );
    expect(monthlySummaryHasData(summary), isTrue);
    expect(summary!.metrics['health_water_sum'], 3000);
    // L-059: eskiden `activeSum` hiç artırılmadığı için DAİMA 0 idi.
    // L-078: anahtar artık haftalıkla ortak (`health_active_minutes`).
    expect(summary.metrics['health_active_minutes'], 45);
  });

  // ── v2 L-078: ay sınırı GÜNLE çizilir, hafta başlangıcıyla değil ──────
  //
  // Eski davranışta 27 Tem 2026 Pazartesi'siyle başlayan hafta 31 Tem +
  // 1-2 Ağu günlerini birlikte taşıyor ve TAMAMEN Temmuz'a sayıyordu
  // (`weekStartDate LIKE '2026-07-%'`). Gün-bazlı hesapta 31 Temmuz kaydı
  // Temmuz'a, 1 Ağustos kaydı Ağustos'a gider — bu test o ayrımı kilitler.
  test('L-078: ay sınırındaki hafta iki aya GÜN bazında bölünür', () async {
    await seedHealth('2026-07-31', waterMl: 700, sleep: 7.0);
    await seedHealth('2026-08-01', waterMl: 800, sleep: 8.0, cardio: 20);

    final container = makeContainer();

    final july = await container.read(monthlySummaryProvider('2026-07').future);
    expect(july, isNotNull);
    expect(
      july!.metrics['health_water_sum'],
      700,
      reason: '1 Ağustos kaydı Temmuz özetine SIZMAMALI',
    );
    expect(july.metrics['health_active_minutes'], 0);

    final august = await container.read(
      monthlySummaryProvider('2026-08').future,
    );
    expect(august, isNotNull);
    expect(
      august!.metrics['health_water_sum'],
      800,
      reason: '31 Temmuz kaydı Ağustos özetine SIZMAMALI',
    );
    expect(august.metrics['health_active_minutes'], 20);
  });
}
