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
import 'package:lifeos/features/education/screens/course_form_screen.dart';
import 'package:lifeos/features/education/widgets/course_row.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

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

  Future<GoRouter> pumpHub(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = const Size(800, 1400),
    double scale = 1,
    Future<List<CourseData>> Function()? load,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/education',
      routes: [
        GoRoute(path: '/education', builder: (_, _) => const EducationScreen()),
        GoRoute(
          path: '/education/courses/:id/edit',
          builder: (_, state) =>
              CourseFormScreen(courseId: state.pathParameters['id']),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          todayStudyLogsProvider.overrideWith((_) async => <StudyDailyLogData>[]),
          coursesRepositoryProvider.overrideWithValue(repo),
          studyHeatmapProvider.overrideWith((_) async => <String, int>{}),
          if (load != null) coursesListProvider.overrideWith((_) => load()),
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
    return router;
  }

  AppLocalizations l10n(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(EducationScreen)))!;

  Future<void> selectPill(WidgetTester tester, String label) async {
    final pill = find.descendant(
      of: find.byType(PillNav),
      matching: find.text(label),
    );
    await tester.ensureVisible(pill);
    await tester.tap(pill);
    await tester.pump();
  }

  testWidgets(
    'persisted book at 51 percent is filtered and survives hub reload',
    (tester) async {
      await addBook();
      await repo.upsertCourse(
        name: 'Online Course',
        type: 'online',
        startDate: '2026-01-01',
      );
      final deleted = await repo.upsertCourse(
        name: 'Deleted Book',
        type: 'book',
        startDate: '2026-01-01',
      );
      await repo.softDeleteCourse(deleted);

      for (var visit = 0; visit < 2; visit++) {
        final router = await pumpHub(tester);
        final labels = l10n(tester);
        await selectPill(tester, labels.educationPillBooks);
        await tester.pumpAndSettle();

        expect(find.text('QA Reading'), findsOneWidget);
        expect(find.text('QA Press'), findsOneWidget);
        expect(find.text(labels.coursesProgressPct(51)), findsOneWidget);
        expect(find.text('Online Course'), findsNothing);
        expect(find.text('Deleted Book'), findsNothing);
        expect(find.text(labels.educationEmptyBooks), findsNothing);
        expect(find.byType(Dismissible), findsNothing);
        expect(find.byType(ListView), findsOneWidget);
        expect(router.routeInformationProvider.value.uri.path, '/education');

        await selectPill(tester, labels.educationPillCourses);
        await tester.pumpAndSettle();
        expect(find.text('QA Reading'), findsOneWidget);
        expect(find.text('Online Course'), findsOneWidget);
        expect(find.text('Deleted Book'), findsNothing);
        expect(find.text(labels.educationEmptyCourses), findsNothing);
      }
      expect((await repo.getCourses()).length, 2);
    },
  );

  testWidgets('book empty state follows the filtered successful result', (
    tester,
  ) async {
    await repo.upsertCourse(
      name: 'Online Course',
      type: 'online',
      startDate: '2026-01-01',
    );
    await pumpHub(tester);
    final labels = l10n(tester);
    await selectPill(tester, labels.educationPillBooks);
    await tester.pumpAndSettle();
    expect(find.text(labels.educationEmptyBooks), findsOneWidget);
    expect(find.text(labels.educationEmptyCourses), findsNothing);
    expect(find.text('Online Course'), findsNothing);
  });

  testWidgets('loading is not empty and resolves to the persisted book', (
    tester,
  ) async {
    await addBook();
    final delayed = Completer<List<CourseData>>();
    await pumpHub(tester, load: () => delayed.future);
    final labels = l10n(tester);
    await selectPill(tester, labels.educationPillBooks);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(labels.educationEmptyBooks), findsNothing);

    delayed.complete(await repo.getCourses());
    await tester.pumpAndSettle();
    expect(find.text('QA Reading'), findsOneWidget);
    expect(find.text(labels.coursesProgressPct(51)), findsOneWidget);
  });

  testWidgets('failed read is not empty and retry loads real courses', (
    tester,
  ) async {
    await addBook();
    var attempts = 0;
    await pumpHub(
      tester,
      load: () {
        attempts++;
        if (attempts == 1) return Future.error(StateError('read failed'));
        return repo.getCourses();
      },
    );
    final labels = l10n(tester);
    await selectPill(tester, labels.educationPillCourses);
    await tester.pumpAndSettle();
    expect(find.text(labels.genericError), findsOneWidget);
    expect(find.text(labels.educationEmptyCourses), findsNothing);
    expect(find.text(labels.educationEmptyBooks), findsNothing);
    await tester.tap(find.text(labels.retry));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.text('QA Reading'), findsOneWidget);
    expect(find.text(labels.genericError), findsNothing);
  });

  testWidgets('edit navigates by record ID and saving refreshes the same hub', (
    tester,
  ) async {
    final id = await addBook();
    final router = await pumpHub(tester);
    final labels = l10n(tester);
    await selectPill(tester, labels.educationPillBooks);
    await tester.pumpAndSettle();
    final hubState = tester.state(find.byType(EducationScreen));

    await tester.tap(find.text('QA Reading'));
    await tester.pumpAndSettle();
    expect(find.byType(CourseFormScreen), findsOneWidget);
    final editContext = tester.element(find.byType(CourseFormScreen));
    expect(
      GoRouterState.of(editContext).uri.path,
      '/education/courses/$id/edit',
    );
    expect(
      tester.widget<CourseFormScreen>(find.byType(CourseFormScreen)).courseId,
      id,
    );
    expect(tester.widget<Slider>(find.byType(Slider)).value, 51);

    tester.widget<Slider>(find.byType(Slider)).onChanged!(73);
    await tester.pump();
    await tester.ensureVisible(find.text(labels.courseFormSave));
    await tester.tap(find.text(labels.courseFormSave));
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/education');
    expect(tester.state(find.byType(EducationScreen)), same(hubState));
    expect(tester.widget<PillNav>(find.byType(PillNav)).selectedIndex, 2);
    expect(find.text('QA Reading'), findsOneWidget);
    expect(find.text(labels.coursesProgressPct(73)), findsOneWidget);
    expect(find.text(labels.coursesProgressPct(51)), findsNothing);
    expect((await repo.getCourse(id))!.progressPct, 73);
    expect((await repo.getCourses()).length, 1);
  });

  for (final language in ['en', 'tr']) {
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
          final labels = AppLocalizations.of(
            tester.element(find.byType(CourseRow)),
          )!;
          expect(labels.localeName, language);
          expect(find.text('QA Reading'), findsOneWidget);
          expect(find.text('QA Press'), findsOneWidget);
          expect(find.text(labels.coursesProgressPct(51)), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
