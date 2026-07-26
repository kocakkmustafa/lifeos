// v2 L-045 — "Yeni kitap · Okuma listesine ekle" vaadi gerçek depoya bağlandı.
//
// ÖNCE: `/education/books` = `DomainContentScreen(items: const [])`, `onAdd`
// verilmemiş → hub bir ekleme akışı vaat ediyor, ekranda ekleme yolu yok.
// SONRA: ayrı bir "kitap" deposu AÇILMADI — `Courses.type` zaten `'book'`
// değerini taşıyordu. `/education/books` o tablonun filtreli GÖRÜNÜMÜdür.
//
// Bu testler üç şeyi sabitler:
//   1) görünüm gerçekten filtreler (kurslar kitap listesine sızmaz),
//   2) boş durum kitap dilinde konuşur ve ÇALIŞAN bir CTA taşır,
//   3) form türü ön-seçer, tanınmayan tür sessizce `online`'a düşer.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/routes/education_routes.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/education/screens/course_form_screen.dart';
import 'package:lifeos/features/education/screens/courses_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;
  late CoursesRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = CoursesRepository(db);
  });
  tearDown(() async => db.close());

  Widget wrap(Widget home) => ProviderScope(
        overrides: [coursesRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      );

  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1170, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap(home));
    await tester.pumpAndSettle();
  }

  // ── 1) Filtre gerçekten filtreliyor mu ───────────────────────────────────

  testWidgets('kitap görünümü yalnız type==book satırlarını gösterir',
      (tester) async {
    await repo.upsertCourse(
        name: 'Savaş ve Barış', type: 'book', startDate: '2026-01-01');
    await repo.upsertCourse(
        name: 'Flutter Bootcamp', type: 'online', startDate: '2026-01-01');

    await pump(tester, const CoursesScreen(typeFilter: 'book'));

    expect(find.text('Savaş ve Barış'), findsOneWidget);
    expect(find.text('Flutter Bootcamp'), findsNothing);
  });

  testWidgets('filtresiz kurs listesi kitabı DA gösterir (hiçbir kayıt gizlenmez)',
      (tester) async {
    await repo.upsertCourse(
        name: 'Savaş ve Barış', type: 'book', startDate: '2026-01-01');
    await repo.upsertCourse(
        name: 'Flutter Bootcamp', type: 'online', startDate: '2026-01-01');

    await pump(tester, const CoursesScreen());

    expect(find.text('Savaş ve Barış'), findsOneWidget);
    expect(find.text('Flutter Bootcamp'), findsOneWidget);
  });

  // ── 2) Boş durum kitap dilinde + CTA çalışıyor ───────────────────────────

  testWidgets(
      'yalnız kurs varken kitap görünümü KİTAP boş durumunu gösterir',
      (tester) async {
    await repo.upsertCourse(
        name: 'Flutter Bootcamp', type: 'online', startDate: '2026-01-01');

    await pump(tester, const CoursesScreen(typeFilter: 'book'));

    expect(find.text('Henüz kitap eklemedin.'), findsOneWidget);
    // Kurs boş-durum metni sızmamalı.
    expect(find.textContaining('Henüz kurs eklemedin'), findsNothing);
    expect(find.text('Kitap ekle'), findsWidgets);
  });

  testWidgets('kitap görünümünde alt satır tür etiketini TEKRARLAMAZ',
      (tester) async {
    await repo.upsertCourse(
      name: 'Savaş ve Barış',
      type: 'book',
      platform: 'Can Yayınları',
      startDate: '2026-01-01',
    );

    await pump(tester, const CoursesScreen(typeFilter: 'book'));

    expect(find.text('Can Yayınları'), findsOneWidget);
    expect(find.text('Kitap · Can Yayınları'), findsNothing);
  });

  // ── 3) Form türü ön-seçiyor ──────────────────────────────────────────────

  testWidgets('form ?type=book ile Kitap türünü ön-seçer ve başlığı değişir',
      (tester) async {
    await pump(tester, const CourseFormScreen(initialType: 'book'));

    expect(find.text('Kitap ekle'), findsWidgets);
    expect(find.text('Kurs ekle'), findsNothing);

    final chip =
        tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Kitap'));
    expect(chip.selected, isTrue);
  });

  testWidgets('tanınmayan tür sessizce online\'a düşer, kitap dili açılmaz',
      (tester) async {
    await pump(tester, const CourseFormScreen(initialType: 'hayali-tur'));

    expect(find.text('Kurs ekle'), findsWidgets);
    expect(find.text('Kitap ekle'), findsNothing);

    final online =
        tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Online'));
    expect(online.selected, isTrue);
  });

  testWidgets('type verilmezse eski davranış korunur (online ön-seçili)',
      (tester) async {
    await pump(tester, const CourseFormScreen());

    final online =
        tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Online'));
    expect(online.selected, isTrue);
  });

  // ── 4) Öksüz ikizler kanonik yüzeye yönleniyor ───────────────────────────
  //
  // `/education/habits` ve `/education/goals` lib içinde HİÇ nav kaynağı
  // olmayan öksüz rotalardı ve çalışan ikizleri life modülünde duruyordu.
  // Yeni bir depo yazmak yerine yönlendirildiler; bu test yönlendirmenin
  // sessizce geri alınmasını engeller.

  Future<void> pumpRouter(WidgetTester tester, String initial) async {
    final router = GoRouter(
      initialLocation: initial,
      routes: [
        ...educationRoutes,
        GoRoute(
          path: '/life/habits',
          builder: (_, _) =>
              const Scaffold(body: Center(child: Text('HABITS_STUB'))),
        ),
        GoRoute(
          path: '/life/goals/new',
          builder: (_, _) =>
              const Scaffold(body: Center(child: Text('GOALS_STUB'))),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [coursesRepositoryProvider.overrideWithValue(repo)],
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

  testWidgets('/education/habits kanonik alışkanlık ekranına yönlenir',
      (tester) async {
    await pumpRouter(tester, '/education/habits');
    expect(find.text('HABITS_STUB'), findsOneWidget);
  });

  testWidgets('/education/goals kanonik hedef ekranına yönlenir',
      (tester) async {
    await pumpRouter(tester, '/education/goals');
    expect(find.text('GOALS_STUB'), findsOneWidget);
  });

  testWidgets('/education/books gerçek kitap görünümünü açar (boş durum)',
      (tester) async {
    await pumpRouter(tester, '/education/books');
    expect(find.text('Henüz kitap eklemedin.'), findsOneWidget);
    expect(find.text('Kitap ekle'), findsWidgets);
  });
}
