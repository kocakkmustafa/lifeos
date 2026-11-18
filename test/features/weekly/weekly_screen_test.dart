// v2 L-044 — `/weekly` uçtan uca: ham loglar → motor → ekranda GERÇEK sayı.
//
// Bu testler gerçek `AppDatabase` (bellek içi) + gerçek `SummaryOrchestrator`
// + gerçek `WeeklySummaryCalculator` zincirini koşturur. Ekranın sayı
// göstermesi, motorun gerçekten çalıştığının kanıtıdır — sahte provider
// override'ıyla "sayı görünüyor" demek bu ekranın tarihçesinde tam olarak
// yanıltıcı olan şeydi.
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/weekly/weekly_providers.dart';
import 'package:lifeos/features/weekly/weekly_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;

  // Sabit bir geçmiş hafta — "bu hafta"ya bağlı kalmamak için imleç oraya
  // taşınır. Pazartesi.
  final weekMonday = DateTime(2026, 7, 20);
  const weekKey = '2026-07-20';

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });
  tearDown(() async => db.close());

  Future<void> seedHealth(String date, {int waterMl = 0, double sleep = 0}) {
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
            cardioMinutes: 0,
            stretchCompleted: false,
            createdAt: DateTime(2026, 7, 20),
            updatedAt: DateTime(2026, 7, 20),
          ),
        );
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    List<Map<String, dynamic>> insights = const [],
  }) async {
    tester.view.physicalSize = const Size(1170, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/weekly',
      routes: [
        GoRoute(path: '/weekly', builder: (_, _) => const WeeklyScreen()),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          weeklyInsightsSourceProvider.overrideWith((ref) async => insights),
        ],
        child: MaterialApp.router(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// İmleci sabit test haftasına taşır.
  Future<void> moveCursor(WidgetTester tester) async {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(WeeklyScreen)),
      listen: false,
    );
    container.read(weekCursorProvider.notifier).state = weekMonday;
    await tester.pumpAndSettle();
  }

  testWidgets('sohbet bağlantı satırı görünür (elle girdi yok)', (
    tester,
  ) async {
    await pumpScreen(tester);
    await moveCursor(tester);
    expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
    expect(find.text('Sohbette yanıtla'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  // ── Boş hafta = dürüst boş durum, uydurma sıfır DEĞİL ────────────────────

  testWidgets('kayıt yokken dürüst boş durum gösterilir', (tester) async {
    await pumpScreen(tester);
    await moveCursor(tester);

    expect(
      find.textContaining('Haftalık özetin için henüz yeterli veri yok'),
      findsOneWidget,
    );
    // Sıfır metrik satırı ÇİZİLMEZ — "0 sa" göstermek veri yokluğunu
    // bir değermiş gibi sunardı.
    expect(find.text('Uyku ortalaması'), findsNothing);
  });

  // ── Ham log → motor → gerçek sayı ────────────────────────────────────────

  testWidgets('ham sağlık logu ekranda GERÇEK metriğe dönüşür', (tester) async {
    await seedHealth('2026-07-20', waterMl: 2000, sleep: 8.0);
    await seedHealth('2026-07-21', waterMl: 1000, sleep: 7.0);

    await pumpScreen(tester);
    await moveCursor(tester);

    expect(find.text('Uyku ortalaması'), findsOneWidget);
    expect(find.text('7,5 sa'), findsOneWidget); // (8+7)/2
    expect(find.text('Su'), findsOneWidget);
    expect(find.text('3 L'), findsOneWidget); // 3000 ml
  });

  testWidgets('çalışma logu "Odak süresi" satırını doldurur', (tester) async {
    await db
        .into(db.courses)
        .insert(
          CoursesCompanion.insert(
            id: 'c1',
            name: 'Ders',
            type: 'online',
            startDate: '2026-07-20',
            createdAt: DateTime(2026, 7, 20),
            updatedAt: DateTime(2026, 7, 20),
          ),
        );
    await db
        .into(db.studyDailyLogs)
        .insert(
          StudyDailyLogsCompanion.insert(
            id: 's1',
            date: '2026-07-22',
            courseId: 'c1',
            minutesStudied: 140,
            completed: true,
            createdAt: DateTime(2026, 7, 22),
            updatedAt: DateTime(2026, 7, 22),
          ),
        );

    await pumpScreen(tester);
    await moveCursor(tester);

    expect(find.text('Odak süresi'), findsOneWidget);
    expect(find.text('2s 20d'), findsOneWidget); // 140 dk
  });

  testWidgets('hizalama günleri "Hizalama" satırını doldurur', (tester) async {
    await db
        .into(db.alignmentDays)
        .insert(
          AlignmentDaysCompanion.insert(
            id: 'a1',
            date: '2026-07-23',
            overallScore: 72,
            routineScore: 70,
            selfScore: const Value(null),
            completenessRatio: 1.0,
            reasonsJson: '[]',
            sourceHash: 'x',
            createdAt: DateTime(2026, 7, 23),
            updatedAt: DateTime(2026, 7, 23),
          ),
        );

    await pumpScreen(tester);
    await moveCursor(tester);

    expect(find.text('Hizalama'), findsOneWidget);
    expect(find.text('72/100'), findsOneWidget);
  });

  // ── Sökülen vaat ─────────────────────────────────────────────────────────

  testWidgets('tema bulutu bölümü SÖKÜLDÜ (üreteni olmayan vaat)', (
    tester,
  ) async {
    await pumpScreen(tester);
    await moveCursor(tester);

    expect(find.text('TEMA BULUTLARI (SON 30G)'), findsNothing);
    expect(find.textContaining('Tema bulutu için'), findsNothing);
  });

  // ── AI refleksiyonu: yalnız ÖRTÜŞEN kayıt, kendi aralığıyla ─────────────

  testWidgets('örtüşen AI içgörüsü kendi tarih aralığıyla gösterilir', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      insights: [
        {
          'startDate': '2026-07-18',
          'endDate': '2026-07-24',
          'weekly_summary': 'Bu blokta uyku düzeni toparlandı.',
        },
      ],
    );
    await moveCursor(tester);

    expect(find.text('Bu blokta uyku düzeni toparlandı.'), findsOneWidget);
    // Kayıt 7 günlük NOT bloğuna göre tarihli; takvim haftasıyla birebir
    // örtüşmediği için gerçek aralık yazılmak zorunda.
    expect(find.textContaining('arası notlardan'), findsOneWidget);
  });

  testWidgets('örtüşmeyen AI içgörüsü GÖSTERİLMEZ', (tester) async {
    await pumpScreen(
      tester,
      insights: [
        {
          'startDate': '2026-05-01',
          'endDate': '2026-05-07',
          'weekly_summary': 'Başka bir haftanın metni.',
        },
      ],
    );
    await moveCursor(tester);

    expect(find.text('Başka bir haftanın metni.'), findsNothing);
  });

  // ── Üreticisi koşamayan bölüm HİÇ ÇİZİLMEZ ──────────────────────────────
  //
  // Adversarial tur bulgusu: refleksiyon bölümünün tek üreticisi
  // `SmartMemoryService` ve o BULUT AI gerektiriyor; `build_store.sh`
  // `ENABLE_CLOUD_AI`/`GEMINI_API_KEY` define'larını BİLİNÇLİ olarak
  // geçmiyor. Yani mağaza build'inde bölüm YAPISAL OLARAK asla dolamazdı —
  // ama boş-durum metni "…takip ettikçe burada görünür" diyordu. Testler
  // `ENABLE_CLOUD_AI` olmadan koşar, yani mağaza build'inin tam koşulu.

  testWidgets(
    'bulut AI kapalıyken ve içgörü yokken refleksiyon bölümü HİÇ ÇİZİLMEZ',
    (tester) async {
      await pumpScreen(tester);
      await moveCursor(tester);

      expect(
        find.text('HAFTALIK REFLEKSİYON'),
        findsNothing,
        reason: 'üreticisi koşamayan bölüm vaat üretmemeli',
      );
      expect(find.textContaining('Henüz refleksiyon yok'), findsNothing);
    },
  );

  testWidgets('eski bir build\'den kalan içgörü VARSA bölüm yine gösterilir', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      insights: [
        {
          'startDate': '2026-07-18',
          'endDate': '2026-07-24',
          'weekly_summary': 'Eski build içgörüsü.',
        },
      ],
    );
    await moveCursor(tester);

    expect(find.text('HAFTALIK REFLEKSİYON'), findsOneWidget);
    expect(find.text('Eski build içgörüsü.'), findsOneWidget);
  });

  // ── Hafta imleci ────────────────────────────────────────────────────────

  testWidgets('imleç bu haftadan İLERİ gidemez', (tester) async {
    await pumpScreen(tester);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(WeeklyScreen)),
      listen: false,
    );
    final before = container.read(weekCursorProvider);
    container.read(weekCursorProvider.notifier).next();
    expect(
      container.read(weekCursorProvider),
      before,
      reason: 'gelecek haftanın özeti diye bir şey yok',
    );

    container.read(weekCursorProvider.notifier).prev();
    expect(container.read(weekCursorProvider).isBefore(before), isTrue);
  });

  test('hafta aritmetiği DST sınırında gün kaydırmaz', () {
    // Türkiye DST kaldırdı ama uygulama 10 dilli; kural evrensel olmalı.
    // `DateTime(y, m, d - 7)` takvim aritmetiğidir, saat kaymasından etkilenmez.
    final monday = mondayOf(DateTime(2026, 3, 30, 12));
    final week = DateTime(monday.year, monday.month, monday.day - 7);
    expect(week.weekday, DateTime.monday);
    expect(week.day, 23);
    expect(week.month, 3);
  });

  test('boş haftaya bakmak veritabanına satır AÇMAZ', () async {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    final summary = await container.read(weeklySummaryProvider(weekKey).future);
    expect(summary, isNull);

    final rows = await db.select(db.weeklySummaries).get();
    expect(
      rows,
      isEmpty,
      reason: 'sıfır-metrikli satırlar aylık ortalamayı aşağı çekerdi',
    );
  });

  test(
    'SONRADAN eklenen log bir sonraki görüntülemede sayıya YANSIR',
    () async {
      // Adversarial tur bulgusu: provider satır varsa olduğu gibi dönüyordu ve
      // satırı tazeleyecek başka bir yol yoktu (olay veri yolu bağlı değil).
      // Pazartesi "6,5 sa" gören kullanıcı hafta boyunca log girip Cuma yine
      // "6,5 sa" görüyordu — KALICI BAYAT SAYI.
      await seedHealth('2026-07-20', sleep: 6.0);

      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);

      final first = await container.read(weeklySummaryProvider(weekKey).future);
      expect(first!.metrics['health_sleep_avg'], 6.0);

      await seedHealth('2026-07-21', sleep: 8.0);
      container.invalidate(weeklySummaryProvider(weekKey));

      final second = await container.read(
        weeklySummaryProvider(weekKey).future,
      );
      expect(
        second!.metrics['health_sleep_avg'],
        7.0,
        reason: 'eskiden 6,0 kalıyordu — satır varsa yeniden hesaplanmıyordu',
      );
    },
  );

  test('SOFT-SİLİNMİŞ log haftalık sayıya girmez', () async {
    // Bu uygulamada silme = soft-delete. Orkestratör `deletedAt` filtresi
    // uygulamıyordu: kullanıcının sildiği kayıt sayılmaya devam ediyordu.
    await seedHealth('2026-07-20', sleep: 8.0);
    await db
        .into(db.healthDailyLogs)
        .insert(
          HealthDailyLogsCompanion.insert(
            id: 'h-silinmis',
            date: '2026-07-21',
            caloriesConsumed: 0,
            protein: 0,
            carbs: 0,
            fats: 0,
            waterMl: 0,
            sleepHours: 2.0,
            workoutCompleted: false,
            cardioMinutes: 0,
            stretchCompleted: false,
            createdAt: DateTime(2026, 7, 21),
            updatedAt: DateTime(2026, 7, 21),
            deletedAt: Value(DateTime(2026, 7, 22)),
          ),
        );

    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    final summary = await container.read(weeklySummaryProvider(weekKey).future);
    expect(
      summary!.metrics['health_log_count'],
      1,
      reason: 'silinen kayıt sayılmamalı',
    );
    expect(
      summary.metrics['health_sleep_avg'],
      8.0,
      reason: 'silinen 2 saat ortalamayı düşürmemeli',
    );
  });

  test('veri olan haftaya bakmak satırı üretir ve kalıcılaştırır', () async {
    await seedHealth('2026-07-20', waterMl: 500, sleep: 6.0);

    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    final summary = await container.read(weeklySummaryProvider(weekKey).future);
    expect(summary, isNotNull);
    expect(weeklySummaryHasData(summary), isTrue);

    final rows = await db.select(db.weeklySummaries).get();
    expect(rows.length, 1);
    expect(rows.single.weekEndDate, '2026-07-26');
  });

  test('alışkanlık okunamayınca metrik TAŞINIR, diğerleri TAZELENİR', () async {
    // Adversarial tur R2 + kendi ilk düzeltmemin regresyonu:
    //   • bilinmeyeni 0 yazmak → ekrandaki alışkanlık satırı yok olur
    //   • o haftayı hiç yazmamak → özet TAMAMEN donar (uyku/su da güncellenmez)
    // Doğrusu: bilinmeyen metriği önceki değerinden taşı, gerisini tazele.
    // Bu testte Hive init EDİLMEZ → alışkanlık okuyucusu null döner.
    await seedHealth('2026-07-20', sleep: 6.0);

    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);

    final first = await container.read(weeklySummaryProvider(weekKey).future);
    expect(first!.metrics['health_sleep_avg'], 6.0);

    await seedHealth('2026-07-21', sleep: 8.0);
    container.invalidate(weeklySummaryProvider(weekKey));

    final second = await container.read(weeklySummaryProvider(weekKey).future);
    expect(
      second!.metrics['health_sleep_avg'],
      7.0,
      reason: 'alışkanlık okunamasa da diğer metrikler tazelenmeli',
    );
  });
}
