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
import 'package:lifeos/shared/design/atoms.dart';

void main() {
  late AppDatabase db;
  late CoursesRepository repo;
  late ProviderContainer container;
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement('PRAGMA foreign_keys = ON');
    repo = CoursesRepository(db);
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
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
  Future<void> select(WidgetTester tester, String label) async {
    final pill = find.descendant(
      of: find.byType(PillNav),
      matching: find.text(label),
    );
    await tester.ensureVisible(pill);
    await tester.pumpAndSettle();
    await tester.tap(pill);
    await tester.pumpAndSettle();
  }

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
      await repo.softDeleteCourse(id);
      container.invalidate(coursesListProvider);
      await container.read(coursesListProvider.future);
      await container.pump();
      final deleted = await container.read(weeklyReviewStatsProvider.future);
      expect(deleted.subjects.single.name, id);
      expect((deleted.totalMinutes, deleted.plannedMinutes), (51, 120));
      expect((await db.select(db.studyDailyLogs).get()).length, 1);
    },
  );

  testWidgets(
    'real form rename and confirmed deletion refresh retained hub review',
    (tester) async {
      final id = await repo.upsertCourse(
        name: 'Before',
        type: 'online',
        startDate: '2026-01-01',
      );
      await StudyLogService(db).logStudy(minutes: 51, courseId: id);
      await StudyPlanService(db).saveWeeklyPlan({id: 120});
      await warm();
      final router = await pumpHub(tester);
      final labels = l10n(tester);
      final state = tester.state(find.byType(EducationScreen));
      await select(tester, labels.educationPillCourses);
      await tester.tap(find.text('Before'));
      await tester.pumpAndSettle();
      expect(
        GoRouterState.of(
          tester.element(find.byType(LifePageScaffold).first),
        ).uri.path,
        '/education/courses/$id/edit',
      );
      await tester.enterText(find.byType(TextField).first, 'After');
      await tester.ensureVisible(find.text(labels.courseFormSave));
      await tester.pumpAndSettle();
      await tester.tap(find.text(labels.courseFormSave));
      await tester.pumpAndSettle();
      await select(tester, labels.educationPillReview);
      expect(find.text('After'), findsOneWidget);
      expect(find.text(labels.unitMinutesRange('51', '120')), findsOneWidget);
      expect(tester.state(find.byType(EducationScreen)), same(state));
      router.push('/education/courses');
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Dismissible), const Offset(-650, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text(labels.coursesDeleteConfirmConfirm).last);
      await tester.pumpAndSettle();
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text(id), findsOneWidget);
      expect(find.text(labels.unitMinutesRange('51', '120')), findsOneWidget);
      expect((await db.select(db.studyDailyLogs).get()).length, 1);
      expect((await StudyPlanService(db).loadWeeklyPlan())[id], 120);
    },
  );

  testWidgets(
    'real weekly plan save returns to same hub and updates cached review',
    (tester) async {
      final id = await repo.upsertCourse(
        name: 'Plan Course',
        type: 'online',
        startDate: '2026-01-01',
      );
      await StudyLogService(db).logStudy(minutes: 51, courseId: id);
      await StudyPlanService(db).saveWeeklyPlan({id: 120});
      await warm();
      await pumpHub(tester);
      final labels = l10n(tester);
      final state = tester.state(find.byType(EducationScreen));
      await select(tester, labels.educationPillPlan);
      await tester.tap(find.text(labels.educationHubWeeklyPlanningTitle));
      await tester.pumpAndSettle();
      // Drive the actual slider control, not the persistence service.
      final slider = find.byType(Slider);
      final rect = tester.getRect(slider);
      await tester.tapAt(
        Offset(rect.left + 24 + (rect.width - 48) * 3 / 20, rect.center.dy),
      );
      await tester.pumpAndSettle();
      expect(tester.widget<Slider>(slider).value, 3);
      await tester.tap(find.text(labels.educationWeeklyPlanSave));
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(EducationScreen)), same(state));
      expect(tester.widget<PillNav>(find.byType(PillNav)).selectedIndex, 4);
      expect(
        find.text(labels.educationPomodoroDurationHoursMinutes(3, 0)),
        findsOneWidget,
      );
      await select(tester, labels.educationPillReview);
      expect(find.text(labels.unitMinutesRange('51', '180')), findsOneWidget);
      final rows = await db.select(db.studyPrograms).get();
      expect(rows.length, 1);
      expect(
        (rows.single.scheduledDay, rows.single.plannedMinutes),
        ('weekly', 180),
      );
    },
  );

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
          expect(
            find.text(labels.homeMetricMinutesToday(expected)),
            findsOneWidget,
          );
        }
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
