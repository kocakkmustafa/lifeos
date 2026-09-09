import 'dart:async';

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';

void main() {
  late AppDatabase db;
  late CoursesRepository repo;
  late StudyLogService logs;
  late StudyPlanService plans;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement('PRAGMA foreign_keys = ON');
    repo = CoursesRepository(db);
    logs = StudyLogService(db);
    plans = StudyPlanService(db);
  });
  tearDown(() => db.close());

  Future<String> addCourse({String name = 'QA Reading'}) => repo.upsertCourse(
    name: name,
    type: 'book',
    startDate: '2026-01-01',
    progressPct: 51,
  );

  Future<
    ({GoRouter router, ProviderContainer container, AppLocalizations l10n})
  >
  pumpHub(
    WidgetTester tester, {
    String language = 'en',
    double width = 800,
    double scale = 1,
    Future<List<StudyDailyLogData>> Function()? today,
    Future<List<CourseData>> Function()? courses,
    Future<Map<String, int>> Function()? plan,
    Future<WeeklyReviewStats> Function()? review,
    Future<Map<String, int>> Function()? heatmap,
    bool settle = true,
    bool keepCourseCache = false,
  }) async {
    tester.view.physicalSize = Size(width, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        if (today != null) todayStudyLogsProvider.overrideWith((_) => today()),
        if (courses != null) coursesListProvider.overrideWith((_) => courses()),
        if (plan != null) weeklyStudyPlanProvider.overrideWith((_) => plan()),
        if (review != null)
          weeklyReviewStatsProvider.overrideWith((_) => review()),
        if (heatmap != null)
          studyHeatmapProvider.overrideWith((_) => heatmap()),
      ],
    );
    addTearDown(container.dispose);
    if (keepCourseCache) {
      final listener = container.listen(coursesListProvider, (_, _) {});
      addTearDown(listener.close);
    }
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
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }
    return (
      router: router,
      container: container,
      l10n: AppLocalizations.of(tester.element(find.byType(EducationScreen)))!,
    );
  }

  Future<void> select(
    WidgetTester tester,
    String label, {
    bool settle = true,
  }) async {
    final pill = find.descendant(
      of: find.byType(PillNav),
      matching: find.text(label),
    );
    expect(
      find.byType(EducationScreen),
      findsOneWidget,
      reason: 'hub before selecting $label',
    );
    if (pill.evaluate().isEmpty) {
      final outer = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first;
      final position = tester.state<ScrollableState>(outer).position;
      await tester.scrollUntilVisible(
        find.byType(PillNav),
        position.pixels <= position.minScrollExtent ? 250 : -250,
        scrollable: outer,
      );
    }
    await tester.ensureVisible(pill);
    await tester.pump();
    await tester.tap(pill);
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  void textFits(WidgetTester tester, Finder finder) {
    final paragraph = tester.renderObject<RenderParagraph>(finder);
    final painter = TextPainter(
      text: paragraph.text,
      textDirection: paragraph.textDirection,
      textScaler: paragraph.textScaler,
      locale: paragraph.locale,
      textHeightBehavior: paragraph.textHeightBehavior,
    )..layout(maxWidth: paragraph.size.width);
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(paragraph.size.height + .1, greaterThanOrEqualTo(painter.height));
    for (final line in painter.computeLineMetrics()) {
      expect(line.width, lessThanOrEqualTo(paragraph.size.width + .1));
    }
    painter.dispose();
  }

  testWidgets('canonical records survive revisit, date and deletion filters', (
    tester,
  ) async {
    final id = await addCourse();
    await logs.logStudy(minutes: 51, courseId: id);
    final now = DateTime.now();
    await logs.logStudy(
      minutes: 17,
      courseId: id,
      date: DateTime(now.year, now.month, now.day - 1),
    );
    await logs.logStudy(minutes: 9, courseId: id);
    await (db.update(db.studyDailyLogs)
          ..where((t) => t.minutesStudied.equals(9)))
        .write(StudyDailyLogsCompanion(deletedAt: drift.Value(now)));
    await plans.saveWeeklyPlan({id: 120});
    for (var visit = 0; visit < 2; visit++) {
      final hub = await pumpHub(tester);
      final l10n = hub.l10n;
      expect(find.text('QA Reading'), findsOneWidget);
      expect(find.text(l10n.homeMetricMinutesToday(51)), findsOneWidget);
      expect(
        find.text(l10n.educationPomodoroDurationMinutes(51)),
        findsOneWidget,
      );
      expect(find.text(l10n.educationEmptyToday), findsNothing);
      await select(tester, l10n.educationPillPlan);
      expect(find.text('QA Reading'), findsOneWidget);
      expect(
        find.text(l10n.educationPomodoroDurationHoursMinutes(2, 0)),
        findsOneWidget,
      );
      expect(find.text(l10n.educationEmptyPlan), findsNothing);
      await select(tester, l10n.educationPillReview);
      final actual = now.weekday == DateTime.monday ? 51 : 68;
      expect(
        find.text(l10n.unitMinutesRange('$actual', '120')),
        findsOneWidget,
      );
      expect(find.text(l10n.educationEmptyReview), findsNothing);
      expect(find.byType(ListView), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    expect((await db.select(db.studyDailyLogs).get()).length, 3);
    expect((await repo.getCourses()).single.progressPct, 51);
  });

  testWidgets('today delayed/error is not empty, retry reaches true empty', (
    tester,
  ) async {
    final pending = Completer<List<StudyDailyLogData>>();
    var reads = 0;
    final hub = await pumpHub(
      tester,
      settle: false,
      today: () => ++reads == 1 ? pending.future : Future.value([]),
      heatmap: () async => {},
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(hub.l10n.educationEmptyToday), findsNothing);
    pending.completeError(StateError('today failed'));
    await tester.pumpAndSettle();
    expect(find.text(hub.l10n.genericError), findsOneWidget);
    expect(find.text(hub.l10n.educationEmptyToday), findsNothing);
    await tester.tap(find.text(hub.l10n.retry));
    await tester.pumpAndSettle();
    expect(reads, 2);
    expect(find.text(hub.l10n.educationEmptyToday), findsOneWidget);
  });

  for (final pill in ['today', 'plan']) {
    testWidgets(
      '$pill awaits course metadata, retry never invents empty names',
      (tester) async {
        final id = await addCourse();
        await logs.logStudy(minutes: 51, courseId: id);
        await plans.saveWeeklyPlan({id: 120});
        final pending = Completer<List<CourseData>>();
        var reads = 0;
        final hub = await pumpHub(
          tester,
          settle: false,
          courses: () => ++reads == 1 ? pending.future : repo.getCourses(),
          heatmap: () async => {},
        );
        if (pill == 'plan') {
          await select(tester, hub.l10n.educationPillPlan, settle: false);
        }
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text(id), findsNothing);
        pending.completeError(StateError('metadata failed'));
        await tester.pumpAndSettle();
        expect(find.text(hub.l10n.genericError), findsOneWidget);
        await tester.tap(find.text(hub.l10n.retry));
        await tester.pumpAndSettle();
        expect(find.text('QA Reading'), findsOneWidget);
        expect(reads, 2);
      },
    );
  }

  testWidgets(
    'plan pending/error/true empty and retained deleted-course plan',
    (tester) async {
      final id = await addCourse();
      await plans.saveWeeklyPlan({id: 120});
      await repo.softDeleteCourse(id);
      final pending = Completer<Map<String, int>>();
      var reads = 0;
      final hub = await pumpHub(
        tester,
        plan: () => ++reads == 1 ? pending.future : plans.loadWeeklyPlan(),
      );
      await select(tester, hub.l10n.educationPillPlan, settle: false);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text(hub.l10n.educationEmptyPlan), findsNothing);
      pending.completeError(StateError('plan failed'));
      await tester.pumpAndSettle();
      expect(find.text(hub.l10n.genericError), findsOneWidget);
      await tester.tap(find.text(hub.l10n.retry));
      await tester.pumpAndSettle();
      expect(find.text(id), findsOneWidget);
      expect(
        find.text(hub.l10n.educationPomodoroDurationHoursMinutes(2, 0)),
        findsOneWidget,
      );
      expect(reads, 2);
      expect((await plans.loadWeeklyPlan())[id], 120);
      await tester.pumpWidget(const SizedBox.shrink());
      final empty = await pumpHub(tester, plan: () async => {});
      await select(tester, empty.l10n.educationPillPlan);
      expect(find.text(empty.l10n.educationEmptyPlan), findsOneWidget);
    },
  );

  for (final actual in [0, 51]) {
    testWidgets(
      'review actual $actual without target is not zero-percent scoring',
      (tester) async {
        final hub = await pumpHub(
          tester,
          review: () async => WeeklyReviewStats(
            totalMinutes: actual,
            plannedMinutes: 0,
            subjects: actual == 0
                ? []
                : [
                    WeeklySubjectProgress(
                      name: 'QA Reading',
                      actualMinutes: actual,
                      plannedMinutes: 0,
                    ),
                  ],
          ),
        );
        await select(tester, hub.l10n.educationPillReview);
        expect(find.text(hub.l10n.educationEmptyPlan), findsOneWidget);
        expect(
          find.text(hub.l10n.educationWeeklyReviewGoalsCompleted(0)),
          findsNothing,
        );
        expect(find.text(hub.l10n.educationEmptyReview), findsNothing);
        expect(
          find.text(hub.l10n.unitMinutesRange('$actual', '0')),
          findsNothing,
        );
        expect(find.byType(LinearProgressIndicator), findsNothing);
      },
    );
  }

  testWidgets('review pending/error retries to real planned zero', (
    tester,
  ) async {
    final pending = Completer<WeeklyReviewStats>();
    var reads = 0;
    final hub = await pumpHub(
      tester,
      review: () => ++reads == 1
          ? pending.future
          : Future.value(
              const WeeklyReviewStats(
                totalMinutes: 0,
                plannedMinutes: 120,
                subjects: [],
              ),
            ),
    );
    await select(tester, hub.l10n.educationPillReview, settle: false);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(hub.l10n.educationEmptyReview), findsNothing);
    pending.completeError(StateError('review failed'));
    await tester.pumpAndSettle();
    expect(find.text(hub.l10n.genericError), findsOneWidget);
    await tester.tap(find.text(hub.l10n.retry));
    await tester.pumpAndSettle();
    expect(
      find.text(hub.l10n.educationWeeklyReviewGoalsCompleted(0)),
      findsOneWidget,
    );
  });

  for (final dependency in ['plan', 'courses']) {
    testWidgets(
      'review retries failed $dependency dependency, not a cached error',
      (tester) async {
        final id = await addCourse();
        await logs.logStudy(minutes: 51, courseId: id);
        var planReads = 0;
        var courseReads = 0;
        final hub = await pumpHub(
          tester,
          keepCourseCache: true,
          today: () async => [],
          plan: () async {
            if (++planReads == 1 && dependency == 'plan') {
              throw StateError('plan');
            }
            return {id: 120};
          },
          courses: () async {
            if (++courseReads == 1 && dependency == 'courses') {
              throw StateError('courses');
            }
            return repo.getCourses();
          },
        );
        await select(tester, hub.l10n.educationPillReview);
        expect(find.text(hub.l10n.genericError), findsOneWidget);
        await tester.tap(find.text(hub.l10n.retry));
        await tester.pumpAndSettle();
        expect(
          find.text(hub.l10n.unitMinutesRange('51', '120')),
          findsOneWidget,
        );
        expect(planReads, dependency == 'plan' ? 2 : 1);
        expect(courseReads, dependency == 'courses' ? 2 : 1);
      },
    );
  }

  testWidgets(
    'Pomodoro keeps timer and history routes while general minutes load or fail',
    (tester) async {
      final pending = Completer<Map<String, int>>();
      var reads = 0;
      final hub = await pumpHub(
        tester,
        settle: false,
        today: () async => [],
        heatmap: () => ++reads == 1 ? pending.future : Future.value({}),
      );
      await select(tester, hub.l10n.educationPillPomodoro, settle: false);
      expect(find.byType(CircularProgressIndicator), findsNWidgets(2));
      expect(find.text(hub.l10n.educationPomodoroFocusLabel), findsOneWidget);
      expect(find.text(hub.l10n.educationHubHistoryTitle), findsOneWidget);
      expect(
        find.text(hub.l10n.educationPomodoroDurationMinutes(0)),
        findsNothing,
      );
      expect(find.text(hub.l10n.educationEmptyPomodoro), findsNothing);
      pending.completeError(StateError('history unavailable'));
      await tester.pumpAndSettle();
      expect(find.text(hub.l10n.genericError), findsNWidgets(2));
      expect(find.text(hub.l10n.educationPomodoroFocusLabel), findsOneWidget);
      await tester.tap(find.text(hub.l10n.retry).last);
      await tester.pumpAndSettle();
      expect(reads, 2);
      expect(
        find.text(hub.l10n.educationPomodoroDurationMinutes(0)),
        findsOneWidget,
      );
      expect(find.text(hub.l10n.educationEmptyPomodoro), findsNothing);
    },
  );

  testWidgets(
    'AI study is general history and timer/plan/review routes return to same hub',
    (tester) async {
      final today = StudyLogService.dayKey(DateTime.now());
      await AiEntryApplyService(db).apply(
        AiParseResult(
          confidence: .9,
          actions: [
            AiAction(
              type: 'education_log',
              date: today,
              data: const {'course_name': 'AI Reading', 'minutes_studied': 51},
            ),
          ],
        ),
      );
      final hub = await pumpHub(tester);
      final state = tester.state(find.byType(EducationScreen));
      final l10n = hub.l10n;
      await select(tester, l10n.educationPillPomodoro);
      expect(find.text(l10n.educationHistoryStudyHistory), findsOneWidget);
      expect(
        find.text(l10n.educationPomodoroDurationMinutes(51)),
        findsOneWidget,
      );
      expect(find.text(l10n.educationEmptyPomodoro), findsNothing);
      expect(find.text(l10n.educationPomodoroTodaySessions), findsNothing);
      for (final target in [
        (
          l10n.educationPillPomodoro,
          l10n.educationPomodoroFocusLabel,
          '/education/pomodoro',
          3,
        ),
        (
          l10n.educationPillPomodoro,
          l10n.educationHubHistoryTitle,
          '/education/history',
          3,
        ),
        (
          l10n.educationPillPlan,
          l10n.educationHubWeeklyPlanningTitle,
          '/education/weekly-plan',
          4,
        ),
        (
          l10n.educationPillReview,
          l10n.educationHubWeeklyReviewTitle,
          '/education/weekly-review',
          5,
        ),
      ]) {
        await select(tester, target.$1);
        final cta = find.text(target.$2);
        await tester.ensureVisible(cta);
        await tester.pumpAndSettle();
        await tester.tap(cta);
        await tester.pumpAndSettle();
        expect(
          GoRouterState.of(
            tester.element(find.byType(LifePageScaffold).first),
          ).uri.path,
          target.$3,
        );
        if (target.$3 == '/education/pomodoro') {
          expect(find.text('25:00'), findsOneWidget);
          expect(find.text(l10n.educationPomodoroResume), findsOneWidget);
        }
        hub.router.pop();
        await tester.pumpAndSettle();
        expect(tester.state(find.byType(EducationScreen)), same(state));
        expect(
          tester.widget<PillNav>(find.byType(PillNav)).selectedIndex,
          target.$4,
        );
      }
      expect((await db.select(db.studyDailyLogs).get()).length, 1);
    },
  );

  for (final language in ['en', 'tr']) {
    for (final width in [320.0, 390.0]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets('$language full data hub $width scale $scale', (
          tester,
        ) async {
          const name = 'QA Reading uzun ders adı — accessible reading record';
          final id = await addCourse(name: name);
          await logs.logStudy(minutes: 51, courseId: id);
          await plans.saveWeeklyPlan({id: 120});
          final hub = await pumpHub(
            tester,
            language: language,
            width: width,
            scale: scale,
          );
          final l10n = hub.l10n;
          for (final label in [
            l10n.educationPillToday,
            l10n.educationPillPlan,
            l10n.educationPillReview,
            l10n.educationPillPomodoro,
            l10n.educationPillBooks,
          ]) {
            await select(tester, label);
            expect(tester.takeException(), isNull);
            expect(find.byType(ListView), findsOneWidget);
            if (label != l10n.educationPillPomodoro) {
              expect(find.text(name), findsOneWidget);
              textFits(tester, find.text(name));
            }
            if (label == l10n.educationPillBooks) {
              expect(find.text(l10n.coursesProgressPct(51)), findsOneWidget);
            }
          }
          await tester.scrollUntilVisible(
            find.text(l10n.educationAddTaskTemplateChip),
            150,
            scrollable: find
                .descendant(
                  of: find.byType(ListView),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await tester.pumpAndSettle();
          textFits(tester, find.text(l10n.educationAddTaskTemplateChip));
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
