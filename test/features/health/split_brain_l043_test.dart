// v2 L-043 — SPLIT-BRAIN kapanışının kanıtı.
//
// Hata şuydu: kullanıcı vücut ölçümünü GERÇEKTEN kaydediyordu
// (`HealthRepositoryV2.saveBiometric('weight'|'body_fat')` +
// `saveBodyMeasurement` → `bodyMeasure_list`) ve `/health/body-measurements`
// ekranında görüyordu — ama `fitness_detail_screen` `bodyComp` anahtarını
// okuduğu için "Henüz vücut verisi yok" KALICI yazıyordu. Aynı veri iki
// yerde: biri yazar, öteki okur, hiç buluşmazlar.
//
// Bu testler YAZMA yolunu kullanır ve OKUMA yolunun onu gördüğünü doğrular.
// Sahte provider override'ıyla "sayı görünüyor" demek, bu ekranın
// tarihçesinde tam olarak yanıltıcı olan şeydi.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_l043_');
    Hive.init(tempDir.path);
    await Hive.openBox<Map>('health_v2_cache');
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  ProviderContainer makeContainer() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container;
  }

  test('yazılmamışken dürüst boş — sıfır UYDURULMAZ', () async {
    final container = makeContainer();
    final snapshot = await container.read(
      bodyCompositionSnapshotProvider.future,
    );

    expect(snapshot.hasData, isFalse);
    expect(snapshot.weightKg, isNull);
    expect(snapshot.bodyFatPct, isNull);
  });

  test('kaydedilen kilo/yağ oranı vücut kompozisyonunda GÖRÜNÜR', () async {
    final container = makeContainer();
    final repo = container.read(healthRepoV2Provider);

    // `health_screen`'in gerçek yazma yolu.
    await repo.saveBiometric(
      BiometricReading(
        timestamp: DateTime.now(),
        metricKey: 'weight',
        value: 78.4,
        unit: 'kg',
      ),
    );
    await repo.saveBiometric(
      BiometricReading(
        timestamp: DateTime.now(),
        metricKey: 'body_fat',
        value: 18.2,
        unit: '%',
      ),
    );

    final snapshot = await container.read(
      bodyCompositionSnapshotProvider.future,
    );

    expect(
      snapshot.hasData,
      isTrue,
      reason: 'eskiden burada KALICI "veri yok" vardı — split-brain',
    );
    expect(snapshot.weightKg, 78.4);
    expect(snapshot.bodyFatPct, 18.2);
  });

  test('kaydedilen çevre ölçümü vücut kompozisyonunda GÖRÜNÜR', () async {
    final container = makeContainer();
    final repo = container.read(healthRepoV2Provider);

    await repo.saveBodyMeasurement(
      BodyMeasurementRecord(date: DateTime.now(), waistCm: 82.0),
    );

    final snapshot = await container.read(
      bodyCompositionSnapshotProvider.future,
    );

    expect(snapshot.hasData, isTrue);
    expect(snapshot.measurement?.waistCm, 82.0);
  });

  test('en son kilo kaydı kazanır (eski okuma değil)', () async {
    final container = makeContainer();
    final repo = container.read(healthRepoV2Provider);

    await repo.saveBiometric(
      BiometricReading(
        timestamp: DateTime(2026, 1, 1),
        metricKey: 'weight',
        value: 90.0,
        unit: 'kg',
      ),
    );
    await repo.saveBiometric(
      BiometricReading(
        timestamp: DateTime(2026, 7, 1),
        metricKey: 'weight',
        value: 81.0,
        unit: 'kg',
      ),
    );

    final snapshot = await container.read(
      bodyCompositionSnapshotProvider.future,
    );
    expect(snapshot.weightKg, 81.0);
  });

  test('ARDIŞIK ölçümler birbirini EKRANDAN SİLMEZ', () async {
    // Adversarial tur bulgusu: her kayıt tek alan dolduruyor ve yalnız EN SON
    // kayıt okunuyordu. "Bel 85" kaydet → görünür; "Kalça 95" kaydet → en son
    // kaydın waistCm'i null olduğu için BEL SATIRI KAYBOLUYORDU.
    final container = makeContainer();
    final repo = container.read(healthRepoV2Provider);

    await repo.saveBodyMeasurement(
      BodyMeasurementRecord(date: DateTime(2026, 7, 20), waistCm: 85),
    );
    await repo.saveBodyMeasurement(
      BodyMeasurementRecord(date: DateTime(2026, 7, 21), hipsCm: 95),
    );

    final snapshot = await container.read(
      bodyCompositionSnapshotProvider.future,
    );

    expect(snapshot.measurement?.waistCm, 85, reason: 'bel kaybolmamalı');
    expect(snapshot.measurement?.hipsCm, 95);
  });

  test('7 GÜNDEN eski ölçüm zaman filtresine takılıp KAYBOLMAZ', () async {
    // `bodyMeasurementsProvider` `healthTimeFilterProvider`a bağlıydı
    // (varsayılan: son 7 gün) → 3 hafta önce ölçüm giren kullanıcı
    // "Henüz vücut verisi yok" görüyordu. Kapandığı iddia edilen bug,
    // 7 günlük pencerenin arkasında duruyordu.
    final container = makeContainer();
    final repo = container.read(healthRepoV2Provider);

    final threeWeeksAgo = DateTime.now().subtract(const Duration(days: 21));
    await repo.saveBodyMeasurement(
      BodyMeasurementRecord(date: threeWeeksAgo, waistCm: 82),
    );

    final snapshot = await container.read(
      bodyCompositionSnapshotProvider.future,
    );
    expect(snapshot.hasData, isTrue);
    expect(snapshot.measurement?.waistCm, 82);
  });

  test('antrenman ve kardiyo kayıtları tek listede, yeniden eskiye', () async {
    final container = makeContainer();
    final repo = container.read(healthRepoV2Provider);

    await repo.saveWorkout(
      WorkoutRecord(
        date: DateTime.now().subtract(const Duration(days: 2)),
        type: WorkoutType.strength,
        sessionName: 'Üst vücut',
        durationMinutes: 55,
      ),
    );
    await repo.saveCardioSession(
      CardioRecord(
        date: DateTime.now().subtract(const Duration(days: 1)),
        activityName: 'Koşu',
        durationMinutes: 30,
      ),
    );

    final entries = await container.read(trainingEntriesProvider.future);

    expect(entries.length, 2);
    expect(entries.first.title, 'Koşu', reason: 'en yeni kayıt başta');
    expect(entries.first.isCardio, isTrue);
    expect(entries.last.title, 'Üst vücut');
    expect(entries.last.durationMinutes, 55);
  });

  test('yaşamsal ölçümler yalnız GERÇEKTEN kaydedilenleri döner', () async {
    final container = makeContainer();
    final repo = container.read(healthRepoV2Provider);

    expect(await container.read(latestVitalsProvider.future), isEmpty);

    await repo.saveBiometric(
      BiometricReading(
        timestamp: DateTime.now(),
        metricKey: 'resting_hr',
        value: 58,
        unit: 'bpm',
      ),
    );

    container.invalidate(latestVitalsProvider);
    final vitals = await container.read(latestVitalsProvider.future);

    expect(vitals.length, 1);
    expect(vitals.single.metricKey, 'resting_hr');
    expect(vitals.single.value, 58);
  });

  test('beslenme toplamı kaydedilen öğünlerden gelir', () async {
    final container = makeContainer();
    final repo = container.read(healthRepoV2Provider);

    await repo.saveNutritionRecord(
      NutritionRecord(
        date: DateTime.now(),
        mealType: MealType.breakfast,
        mealName: 'Yulaf',
        calories: 420,
        proteinG: 18,
        carbsG: 60,
        fatG: 10,
      ),
    );

    final aggregate = await container.read(
      dailyNutritionAggregateProvider.future,
    );
    expect(aggregate.mealCount, 1);
    expect(aggregate.totalCalories, 420);
    expect(aggregate.totalProteinG, 18);
  });

  test('GÜNÜN ERKEN saatinde girilen öğün öğleden sonra da görünür', () async {
    // v2 L-043 regresyonu: `getNutritionRecords(DateTime.now())` gün değil AN
    // sınırıyla filtreliyordu (`!n.date.isBefore(from)`, from = şu an). Saat
    // 14:32'de ekranı açan kullanıcının 08:00 kahvaltısı ELENİYORDU.
    final container = makeContainer();
    final repo = container.read(healthRepoV2Provider);

    final now = DateTime.now();
    final thisMorning = DateTime(now.year, now.month, now.day, 6, 30);

    await repo.saveNutritionRecord(
      NutritionRecord(
        date: thisMorning,
        mealType: MealType.breakfast,
        calories: 300,
        proteinG: 12,
        carbsG: 40,
        fatG: 8,
      ),
    );

    final records = await repo.getNutritionRecords(now);
    expect(
      records.length,
      1,
      reason: 'sabah girilen kayıt gün boyunca görünmeli',
    );

    // Dünün kaydı BUGÜNE sızmamalı.
    final yesterday = DateTime(now.year, now.month, now.day - 1, 20, 0);
    await repo.saveNutritionRecord(
      NutritionRecord(
        date: yesterday,
        mealType: MealType.dinner,
        calories: 700,
        proteinG: 30,
        carbsG: 70,
        fatG: 20,
      ),
    );
    expect((await repo.getNutritionRecords(now)).length, 1);
  });
}
