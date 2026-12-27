import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/routes/education_routes.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/education_screen.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/day_turn.dart';

void main() {
  late AppDatabase db;
  late CoursesRepository repo;
  late ProviderContainer container;
  setUp(() async {
    // `educationRangeStatsProvider` watches the streak preferences, which read
    // `SharedPreferences`. Without a mock the plugin channel has no handler and
    // the read fails with `MissingPluginException` whenever it lands inside a
    // test body (timing-dependent, seen on CI).
    SharedPreferences.setMockInitialValues(<String, Object>{});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement('PRAGMA foreign_keys = ON');
    repo = CoursesRepository(db);
    container = ProviderContainer(
      overrides: [
        // The listeners outlive the tree: no real midnight timer.
        ...DayTurn(DateTime.now()).overrides,
        appDatabaseProvider.overrideWithValue(db),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> warm() async {
    final subscriptions = [
      container.listen(todayStudyLogsProvider, (_, _) {}),
      container.listen(studyHeatmapProvider, (_, _) {}),
      container.listen(educationRangeStatsProvider, (_, _) {}),
      container.listen(weeklyReviewStatsProvider, (_, _) {}),
      container.listen(coursesListProvider, (_, _) {}),
    ];
    addTearDown(() {
      for (final subscription in subscriptions) {
        subscription.close();
      }
    });
    await container.read(todayStudyLogsProvider.future);
    await container.read(studyHeatmapProvider.future);
    await container.read(educationRangeStatsProvider.future);
    await container.read(weeklyReviewStatsProvider.future);
    await container.read(coursesListProvider.future);
  }

  Future<GoRouter> pumpHub(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/education',
      routes: educationRoutes,
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: buildAppTheme(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  AppLocalizations l10n(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(EducationScreen)))!;

  test(
    'cached review follows course-list invalidation for rename and delete',
    () async {
      final id = await repo.upsertCourse(
        name: 'Before',
        type: 'online',
        startDate: '2026-01-01',
      );
      await StudyLogService(db).logStudy(minutes: 51, courseId: id);
      await StudyPlanService(db).saveWeeklyPlan({id: 120});
      await warm();
      expect(
        (await container.read(
          weeklyReviewStatsProvider.future,
        )).subjects.single.name,
        'Before',
      );
      await repo.upsertCourse(
        id: id,
        name: 'After',
        type: 'online',
        startDate: '2026-01-01',
      );
      container.invalidate(coursesListProvider);
      await container.read(coursesListProvider.future);
      await container.pump();
      final renamed = await container.read(weeklyReviewStatsProvider.future);
      expect(renamed.subjects.single.name, 'After');
      expect((renamed.totalMinutes, renamed.plannedMinutes), (51, 120));
      // Its course marked deleted without it, as an older app did.
      await (db.update(db.courses)..where((t) => t.id.equals(id))).write(
        CoursesCompanion(deletedAt: Value(DateTime.now().toUtc())),
      );
      container.invalidate(coursesListProvider);
      await container.read(coursesListProvider.future);
      await container.pump();
      final deleted = await container.read(weeklyReviewStatsProvider.future);
      expect(deleted.subjects.single.name, isEmpty);
      // Its goal is on no screen to change any more: it is not counted.
      expect((deleted.totalMinutes, deleted.plannedMinutes), (51, 0));
      expect((await db.select(db.studyDailyLogs).get()).length, 1);
    },
  );

  // Kurs adı/silme formu ekrandan kalktı (LIFE-UI-06): bugünün satırı yine
  // kurs adını depodan okur; yeniden adlandırma sağlayıcı geçersizlenince
  // açık hub'a yansır.
  testWidgets('hub today row follows course rename after invalidation', (
    tester,
  ) async {
    final id = await repo.upsertCourse(
      name: 'Before',
      type: 'online',
      startDate: '2026-01-01',
    );
    await StudyLogService(db).logStudy(minutes: 51, courseId: id);
    await warm();
    await pumpHub(tester);
    final state = tester.state(find.byType(EducationScreen));
    expect(find.text('Before'), findsOneWidget);
    expect(find.text('51 min'), findsNWidgets(2));
    await repo.upsertCourse(
      id: id,
      name: 'After',
      type: 'online',
      startDate: '2026-01-01',
    );
    container.invalidate(coursesListProvider);
    await tester.pumpAndSettle();
    expect(find.text('After'), findsOneWidget);
    expect(find.text('Before'), findsNothing);
    expect(tester.state(find.byType(EducationScreen)), same(state));
    // Salt okur liste: satıra dokunmak düzenleme formu açmaz.
    expect((await db.select(db.studyDailyLogs).get()).length, 1);
  });

  // Haftalık plan arayüzü başka pakette (A2) yeniden yazıldı; burada yalnız
  // hub'ın plan satırına gittiği ve plan kaydının önbellekteki değerlendirmeyi
  // güncellediği sabitlenir.
  testWidgets('saved plan updates cached review under an open hub', (
    tester,
  ) async {
    final id = await repo.upsertCourse(
      name: 'Plan Course',
      type: 'online',
      startDate: '2026-01-01',
    );
    await StudyLogService(db).logStudy(minutes: 51, courseId: id);
    await StudyPlanService(db).saveWeeklyPlan({id: 120});
    await warm();
    await pumpHub(tester);
    final state = tester.state(find.byType(EducationScreen));
    await StudyPlanService(db).saveWeeklyPlan({id: 180});
    container.invalidate(weeklyStudyPlanProvider);
    container.invalidate(weeklyReviewStatsProvider);
    final review = await container.read(weeklyReviewStatsProvider.future);
    expect((review.totalMinutes, review.plannedMinutes), (51, 180));
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(EducationScreen)), same(state));
  });

  for (final mode in ['complete', 'paused', 'no-course']) {
    testWidgets(
      'real Pomodoro $mode writes only completed selected-course time',
      (tester) async {
        if (mode != 'no-course') {
          await repo.upsertCourse(
            name: 'Timer Course',
            type: 'online',
            startDate: '2026-01-01',
          );
        }
        await warm();
        final router = await pumpHub(tester);
        final labels = l10n(tester);
        router.push('/education/pomodoro');
        await tester.pumpAndSettle();
        if (mode != 'no-course') {
          await tester.tap(find.byType(DropdownButtonFormField<String>));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Timer Course').last);
          await tester.pumpAndSettle();
        }
        if (mode != 'paused') {
          await tester.tap(find.text(labels.educationPomodoroResume));
          await tester.pump();
        }
        await tester.pump(const Duration(minutes: 25));
        await tester.pumpAndSettle();
        if (mode == 'no-course') {
          expect(
            find.text(labels.educationPomodoroUnsavedBlocks(1)),
            findsOneWidget,
          );
        }
        router.pop();
        await tester.pumpAndSettle();
        final expected = mode == 'complete' ? 25 : 0;
        expect(
          (await db.select(db.studyDailyLogs).get()).length,
          expected == 0 ? 0 : 1,
        );
        expect(
          (await container.read(
            todayStudyLogsProvider.future,
          )).fold<int>(0, (sum, row) => sum + row.minutesStudied),
          expected,
        );
        expect(
          (await container.read(
            studyHeatmapProvider.future,
          )).values.fold<int>(0, (s, v) => s + v),
          expected,
        );
        expect(
          (await container.read(
            educationRangeStatsProvider.future,
          )).totalMinutes,
          expected,
        );
        expect(
          (await container.read(weeklyReviewStatsProvider.future)).totalMinutes,
          expected,
        );
        if (expected > 0) {
          expect(find.text('Today total $expected min'), findsOneWidget);
        }
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
