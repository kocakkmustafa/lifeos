// LIFE-UI-06 — Eğitim ve İş ana ekranı (Gümüş Erik, salt okur) ve CourseRow.
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/education_screen.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/education/widgets/course_row.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;
  late CoursesRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = CoursesRepository(db);
  });
  tearDown(() async => db.close());

  Future<String> addBook({double progress = 51}) => repo.upsertCourse(
    name: 'QA Reading',
    type: 'book',
    platform: 'QA Press',
    startDate: '2026-01-01',
    progressPct: progress,
  );

  StudyDailyLogData log(String id, String courseId, int minutes) =>
      StudyDailyLogData(
        id: id,
        date: StudyLogService.dayKey(DateTime.now()),
        courseId: courseId,
        minutesStudied: minutes,
        completed: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

  Future<void> pumpHub(
    WidgetTester tester, {
    Locale locale = const Locale('tr'),
    Size size = const Size(800, 2400),
    double scale = 1,
    Future<List<StudyDailyLogData>> Function()? logs,
    Future<Map<String, int>> Function()? heatmap,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/education',
      routes: [
        GoRoute(path: '/education', builder: (_, _) => const EducationScreen()),
        GoRoute(
          path: '/education/pomodoro',
          builder: (_, _) => const Scaffold(body: Text('POMODORO_STUB')),
        ),
        GoRoute(
          path: '/chat',
          builder: (_, _) => const Scaffold(body: Text('CHAT_STUB')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          todayStudyLogsProvider.overrideWith(
            (_) => logs != null ? logs() : Future.value(<StudyDailyLogData>[]),
          ),
          coursesRepositoryProvider.overrideWithValue(repo),
          studyHeatmapProvider.overrideWith(
            (_) => heatmap != null ? heatmap() : Future.value(<String, int>{}),
          ),
        ],
        child: MaterialApp.router(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'boş durum nötr; çalışma kaydı bağlantısı ve araç satırları var',
    (tester) async {
      await pumpHub(tester);
      expect(find.text('Eğitim ve İş'), findsOneWidget);
      expect(find.text('Bugün için çalışma kaydı yok.'), findsOneWidget);
      // Sohbet yalnız çalışma kaydı yazar; bu ekran o depoyu okur.
      expect(find.text('Sohbette çalışma kaydı ekle'), findsOneWidget);
      expect(find.text('Sohbette ekle'), findsNothing);
      expect(find.text('Sohbette düzelt'), findsNothing);
      expect(find.text('Kurslar'), findsOneWidget);
      expect(find.text('Kitaplar'), findsOneWidget);
      expect(find.text('Odak'), findsOneWidget);
      expect(find.text('Haftalık plan'), findsOneWidget);
      // Eski form girişleri kalktı.
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
    },
  );

  testWidgets('bugünün gerçek kayıtları süreyle listelenir, toplam yazılır', (
    tester,
  ) async {
    final id = await addBook();
    await pumpHub(
      tester,
      logs: () async => [log('l1', id, 45), log('l2', id, 75)],
      heatmap: () async => {StudyLogService.dayKey(DateTime.now()): 120},
    );
    expect(find.text('QA Reading'), findsNWidgets(2));
    expect(find.text('45 dk'), findsOneWidget);
    expect(find.text('1 sa 15 dk'), findsOneWidget);
    expect(find.text('Bugün toplam 2 sa'), findsOneWidget);
  });

  testWidgets('yükleme boş değildir; hata yeniden dene ile düzelir', (
    tester,
  ) async {
    final delayed = Completer<List<StudyDailyLogData>>();
    await tester.runAsync(() async {});
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var attempts = 0;
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const EducationScreen())],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayStudyLogsProvider.overrideWith((_) {
            attempts++;
            if (attempts == 1) return delayed.future;
            return Future.value(<StudyDailyLogData>[]);
          }),
          coursesRepositoryProvider.overrideWithValue(repo),
          studyHeatmapProvider.overrideWith((_) async => <String, int>{}),
        ],
        child: MaterialApp.router(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Bugün için çalışma kaydı yok.'), findsNothing);
    delayed.completeError(StateError('read failed'));
    await tester.pumpAndSettle();
    expect(find.text('Veriler okunamadı.'), findsOneWidget);
    expect(find.text('Bugün için çalışma kaydı yok.'), findsNothing);
    await tester.tap(find.text('Yeniden dene'));
    await tester.pumpAndSettle();
    expect(find.text('Bugün için çalışma kaydı yok.'), findsOneWidget);
  });

  testWidgets('araç satırı rotaya gider', (tester) async {
    await pumpHub(tester);
    await tester.ensureVisible(find.text('Odak'));
    await tester.tap(find.text('Odak'));
    await tester.pumpAndSettle();
    expect(find.text('POMODORO_STUB'), findsOneWidget);
  });

  for (final language in ['en', 'tr']) {
    testWidgets('$language ana ekran 320 genişlik, textScaler 2.0: taşma yok', (
      tester,
    ) async {
      final id = await addBook();
      await pumpHub(
        tester,
        locale: Locale(language),
        size: const Size(320, 2400),
        scale: 2.0,
        logs: () async => [log('l1', id, 1234)],
        heatmap: () async => {StudyLogService.dayKey(DateTime.now()): 1234},
      );
      expect(tester.takeException(), isNull);
    });

    for (final layout in [(320.0, 1.0), (390.0, 2.0)]) {
      testWidgets(
        '$language course row renders at width ${layout.$1}, scale ${layout.$2}',
        (tester) async {
          final id = await addBook();
          final book = (await repo.getCourse(id))!;
          tester.view.physicalSize = Size(layout.$1, 1000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              locale: Locale(language),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(layout.$2)),
                child: child!,
              ),
              home: Scaffold(
                body: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    CourseRow(
                      course: book,
                      typeFilter: 'book',
                      showTopBorder: false,
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('QA Reading'), findsOneWidget);
          expect(find.text('QA Press'), findsOneWidget);
          expect(find.text('%51'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('NaN/sonsuz ilerleme çökmez, %0 gösterir', (tester) async {
    final id = await addBook(progress: 10);
    final book = (await repo.getCourse(id))!.copyWith(progressPct: double.nan);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: CourseRow(course: book, showTopBorder: false)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('%0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
