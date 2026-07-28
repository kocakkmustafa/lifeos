// v2 L-051 / L-058 / L-064 — sağlık KAYIT akışları.
//
// Bu turdan önce `saveWorkout` / `saveCardioSession` / `saveNutritionRecord`
// lib içinde **0 çağıranlıydı**: üç ekran da okuyordu, hiçbiri yazamıyordu.
// Buradaki testler döngünün KAPANDIĞINI kanıtlar: sheet'ten yazılan kayıt,
// ekranın okuduğu provider'da görünür.
//
// Ayrıca L-064: yazma yolu oku-değiştir-yaz yaptığı için, okuma tarafı
// pencereliyse pencere dışı kayıtlar sessizce SİLİNİR. Yazar bağlandığı an
// aktifleşecek bir veri kaybıydı.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/screens/biology_detail_screen.dart';
import 'package:lifeos/features/health/screens/diet_detail_screen.dart';
import 'package:lifeos/features/health/widgets/health_log_sheets.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_l051_');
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

  // ── L-064: oku-değiştir-yaz veri düşürmüyor ─────────────────────────────

  test('ESKİ antrenman, yeni kayıt yazılınca SİLİNMEZ', () async {
    final container = makeContainer();
    final repo = container.read(healthRepoV2Provider);

    // 2 yıl önceki kayıt — eski ±365 gün penceresinin DIŞINDA.
    await repo.saveWorkout(WorkoutRecord(
      date: DateTime(2024, 7, 27),
      type: WorkoutType.strength,
      sessionName: 'Eski seans',
      durationMinutes: 40,
    ));
    await repo.saveWorkout(WorkoutRecord(
      date: DateTime(2026, 7, 27),
      type: WorkoutType.strength,
      sessionName: 'Yeni seans',
      durationMinutes: 50,
    ));

    final all = await repo.getWorkouts(DateTime(2020), DateTime(2030));
    expect(all.length, 2,
        reason: 'eski sürüm pencere dışındaki kaydı sessizce siliyordu');
    expect(all.map((w) => w.sessionName), containsAll(['Eski seans', 'Yeni seans']));
  });

  test('GELECEK tarihli kardiyo kaydı sonraki yazımda SİLİNMEZ', () async {
    final container = makeContainer();
    final repo = container.read(healthRepoV2Provider);

    await repo.saveCardioSession(CardioRecord(
      date: DateTime.now().add(const Duration(days: 30)),
      activityName: 'Planlı koşu',
      durationMinutes: 45,
    ));
    await repo.saveCardioSession(CardioRecord(
      date: DateTime.now(),
      activityName: 'Bugünkü koşu',
      durationMinutes: 20,
    ));

    final all =
        await repo.getCardioSessions(DateTime(2020), DateTime(2030));
    expect(all.length, 2);
  });

  // ── Yazma → okuma döngüsü kapalı mı ─────────────────────────────────────

  test('kaydedilen antrenman, ekranın okuduğu provider\'da GÖRÜNÜR', () async {
    final container = makeContainer();
    await container.read(healthRepoV2Provider).saveWorkout(WorkoutRecord(
          date: DateTime.now(),
          type: WorkoutType.hiit,
          sessionName: 'Tabata',
          durationMinutes: 25,
        ));

    final entries = await container.read(trainingEntriesProvider.future);
    expect(entries.single.title, 'Tabata');
    expect(entries.single.durationMinutes, 25);
  });

  test('vital ölçümü KANONİK anahtarla yazılır ve okunur', () async {
    // L-058'in kök nedeni: yazılan anahtar (`HealthDataType.restingHeartRate`)
    // ile okunan anahtar (`resting_hr`) FARKLIYDI. Sheet kanonik listeden
    // seçtiriyor, uydurma anahtar üretilemiyor.
    final container = makeContainer();
    final repo = container.read(healthRepoV2Provider);

    for (final key in kVitalMetricKeys) {
      await repo.saveBiometric(BiometricReading(
        timestamp: DateTime.now(),
        metricKey: key,
        value: 60,
        unit: vitalUnits[key] ?? '',
      ));
    }

    final vitals = await container.read(latestVitalsProvider.future);
    expect(vitals.length, kVitalMetricKeys.length,
        reason: 'yazılan her kanonik anahtar okuyucuda görünmeli');
  });

  test('her kanonik vital anahtarının bir BİRİMİ tanımlı', () {
    // Birim eşlemesi eksik kalırsa ölçüm birimsiz yazılır — sağlık
    // verisinde birimsiz sayı yanıltıcıdır.
    for (final key in kVitalMetricKeys) {
      expect(vitalUnits[key], isNotNull, reason: 'birim eksik: $key');
      expect(vitalUnits[key], isNotEmpty);
    }
  });

  // ── Giriş kapısı GERÇEKTEN var mı ───────────────────────────────────────
  //
  // L-045'in dersi: `onAdd` verilmemiş bir ekranda "ekle" butonu HİÇ
  // çizilmiyordu ve kimse fark etmemişti. Bu testler butonun var olduğunu ve
  // sheet'i açtığını sabitler. Kayıt sonrası UI koreografisi (invalidate →
  // belirsiz süreli ilerleme göstergesi) `pumpAndSettle`'ı kilitlediği için
  // yazma→okuma döngüsü YUKARIDAKİ provider testleriyle kanıtlanır — hatanın
  // yaşadığı katman zaten orası.

  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1170, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('beslenme ekranı boş durumda ÖĞÜN EKLE yolu sunar',
      (tester) async {
    await pump(tester, const DietDetailScreen());

    expect(find.textContaining('Henüz beslenme kaydı yok'), findsOneWidget);
    // Boş-durum metni artık "ekle butonuyla kaydet" diyor — o buton VAR mı?
    expect(find.text('Öğün ekle'), findsWidgets);

    await tester.tap(find.text('Öğün ekle').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Sheet açıldı: kendi alanları görünür.
    expect(find.text('Kalori (kcal)'), findsOneWidget);
    expect(find.text('Kahvaltı'), findsOneWidget);
    expect(find.text('Kaydet'), findsOneWidget);
  });

  testWidgets('biyoloji ekranı boş durumda ÖLÇÜM EKLE yolu sunar',
      (tester) async {
    await pump(tester, const BiologyDetailScreen());

    expect(find.text('Ölçüm ekle'), findsWidgets);
    await tester.tap(find.text('Ölçüm ekle').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // Kanonik anahtarların HEPSİ seçilebilir olmalı — biri eksik kalırsa
    // o metrik hiçbir zaman yazılamaz (L-058'in kök nedeni).
    expect(find.text('Dinlenme nabzı'), findsOneWidget);
    expect(find.text('Kan şekeri'), findsOneWidget);
    expect(find.text('Kaydet'), findsOneWidget);
  });

  // ── Adversarial tur 2026-07-28 düzeltmeleri ─────────────────────────────

  test('BOZUK kutu üzerine YAZILMAZ — geçmiş tek kayıtla yer değiştirmez',
      () async {
    // R1: `_rawList` bozuk kutuda sessizce [] dönüyordu; ardından yazma
    // "boş listeye tek kayıt ekle" deyip TÜM anahtarı eziyordu.
    final box = Hive.box<Map>('health_v2_cache');
    await box.put('workouts_list', {'list': 'bu bir liste değil'});

    final container = makeContainer();
    final repo = container.read(healthRepoV2Provider);

    await expectLater(
      repo.saveWorkout(WorkoutRecord(
        date: DateTime.now(),
        type: WorkoutType.strength,
        durationMinutes: 30,
      )),
      throwsA(isA<StateError>()),
      reason: 'bozuk veriyi sessizce ezmektense kaydetmeyi reddet',
    );

    // Bozuk değer HÂLÂ yerinde — üzerine yazılmadı.
    expect(box.get('workouts_list')?['list'], 'bu bir liste değil');
  });

  test('TEK bozuk kayıt ne okumayı öldürür ne yazmayı engeller', () async {
    // R1b: `fromJson` try dışındaydı — tek bozuk kayıt yazmayı KALICI olarak
    // fırlatıyordu; okuma tarafı ise tüm listeyi görünmez yapıyordu.
    final box = Hive.box<Map>('health_v2_cache');
    final good = WorkoutRecord(
      id: 'iyi',
      date: DateTime(2026, 7, 20),
      type: WorkoutType.strength,
      sessionName: 'Sağlam',
      durationMinutes: 40,
    );
    await box.put('workouts_list', {
      'list': [
        good.toJson(),
        {'id': 'bozuk', 'date': 'bu tarih değil'},
      ]
    });

    final container = makeContainer();
    final repo = container.read(healthRepoV2Provider);

    // Okuma: bozuk atlanır, sağlam görünür.
    final read = await repo.getWorkouts(DateTime(2020), DateTime(2030));
    expect(read.map((w) => w.sessionName), ['Sağlam']);

    // Yazma: fırlatmaz VE bozuk kayıt korunur (silinmez).
    await repo.saveWorkout(WorkoutRecord(
      date: DateTime(2026, 7, 22),
      type: WorkoutType.cardio,
      sessionName: 'Yeni',
      durationMinutes: 20,
    ));
    final rawIds =
        (box.get('workouts_list')!['list'] as List).map((e) => e['id']).toList();
    expect(rawIds, containsAll(['iyi', 'bozuk']),
        reason: 'ayrıştırılamayan kayıt yazma sırasında KAYBOLMAMALI');
  });

  test('ayrıştırılamayan makro girdisi KAYDI ENGELLER (sessiz 0 yok)', () {
    // P1-5: formatter birden çok ayırıcıya izin veriyor; `1,5,` gibi girdi
    // eski `_double` ile 0 dönüyor ve öğün "0 g protein" yazılıyordu.
    final ctrl = TextEditingController(text: '1,5,');
    addTearDown(ctrl.dispose);
    expect(isUnparseableForTest(ctrl), isTrue);

    ctrl.text = '70,5';
    expect(isUnparseableForTest(ctrl), isFalse);

    ctrl.text = '';
    expect(isUnparseableForTest(ctrl), isFalse,
        reason: 'boş alan geçerli — kullanıcı girmedi demektir');
  });
}
