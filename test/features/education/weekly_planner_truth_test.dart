import 'dart:async';
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/education/screens/weekly_planning_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';

class ControlledPlanService extends StudyPlanService {
  ControlledPlanService(super.db);

  final pendingWrites = <Completer<int>>[];
  final attempts = <Map<String, int>>[];

  @override
  Future<int> saveWeeklyPlan(Map<String, int> minutesByCourse) {
    attempts.add(Map.of(minutesByCourse));
    final completion = Completer<int>();
    pendingWrites.add(completion);
    return completion.future;
  }
}

class _PopObserver extends NavigatorObserver {
  int pops = 0;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pops++;
    super.didPop(route, previousRoute);
  }
}

class _Harness {
  _Harness(this.container, this.labels, this.scale, this.observer);

  final ProviderContainer container;
  final AppLocalizations labels;
  final ValueNotifier<double> scale;
  final _PopObserver observer;
}

void textFits(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  final painter =
      TextPainter(
        text: paragraph.text,
        textAlign: paragraph.textAlign,
        textDirection: paragraph.textDirection,
        textScaler: paragraph.textScaler,
        locale: paragraph.locale,
        strutStyle: paragraph.strutStyle,
        textWidthBasis: paragraph.textWidthBasis,
        textHeightBehavior: paragraph.textHeightBehavior,
      )..layout(
        minWidth: paragraph.constraints.minWidth,
        maxWidth: paragraph.constraints.maxWidth,
      );
  final metrics = jsonEncode({
    'text': paragraph.text.toPlainText(),
    'constraints': paragraph.constraints.toString(),
    'size': [paragraph.size.width, paragraph.size.height],
    'scaleAt10': paragraph.textScaler.scale(10),
    'style': paragraph.text.style.toString(),
    'strutStyle': paragraph.strutStyle.toString(),
    'maxLines': paragraph.maxLines,
    'softWrap': paragraph.softWrap,
    'overflow': paragraph.overflow.name,
    'textAlign': paragraph.textAlign.name,
    'textWidthBasis': paragraph.textWidthBasis.name,
    'textHeightBehavior': paragraph.textHeightBehavior.toString(),
    'didExceedMaxLines': paragraph.didExceedMaxLines,
    'naturalPainter': {
      'size': [painter.width, painter.height],
      'lines': [
        for (final l in painter.computeLineMetrics())
          {'width': l.width, 'height': l.height, 'baseline': l.baseline},
      ],
    },
    'actualBoxes': [
      for (final box in paragraph.getBoxesForSelection(
        TextSelection(
          baseOffset: 0,
          extentOffset: paragraph.text.toPlainText().length,
        ),
      ))
        [box.left, box.top, box.right, box.bottom],
    ],
  });
  expect(paragraph.didExceedMaxLines, isFalse, reason: metrics);
  expect(
    paragraph.size.height + .1,
    greaterThanOrEqualTo(painter.height),
    reason: metrics,
  );
  for (final line in painter.computeLineMetrics()) {
    expect(
      line.width,
      lessThanOrEqualTo(paragraph.size.width + .1),
      reason: metrics,
    );
  }
  painter.dispose();
}

void main() {
  late AppDatabase db;
  late CoursesRepository repo;
  final now = DateTime(2026, 9, 8);
  final course = CourseData(
    id: 'planner-course',
    name: 'QA weekly study course with a long visible title',
    type: 'online',
    startDate: '2026-01-01',
    progressPct: 0,
    createdAt: now,
    updatedAt: now,
  );

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement('PRAGMA foreign_keys = ON');
    repo = CoursesRepository(db);
  });
  tearDown(() async => db.close());

  Future<_Harness> pumpPlanner(
    WidgetTester tester, {
    Future<List<CourseData>> Function()? courses,
    Future<Map<String, int>> Function()? plan,
    StudyPlanService? service,
    String language = 'en',
    double width = 800,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        if (courses != null)
          coursesListProvider.overrideWith((ref) => courses()),
        if (plan != null) weeklyStudyPlanProvider.overrideWith((ref) => plan()),
        if (service != null)
          studyPlanServiceProvider.overrideWithValue(service),
      ],
    );
    final scaleNotifier = ValueNotifier(scale);
    final observer = _PopObserver();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
      scaleNotifier.dispose();
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          navigatorObservers: [observer],
          builder: (context, child) => ValueListenableBuilder<double>(
            valueListenable: scaleNotifier,
            builder: (context, value, _) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(value)),
              child: child!,
            ),
          ),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => const WeeklyPlanningScreen(),
                    ),
                  ),
                  child: const Text('Open planner'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open planner'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 100));
    final labels = AppLocalizations.of(
      tester.element(find.byType(WeeklyPlanningScreen)),
    )!;
    expect(labels.localeName, language);
    return _Harness(container, labels, scaleNotifier, observer);
  }

  LifeButton saveButton(WidgetTester tester, AppLocalizations labels) =>
      tester.widget<LifeButton>(
        find.widgetWithText(LifeButton, labels.educationWeeklyPlanSave),
      );

  void expectUnknown(WidgetTester tester, AppLocalizations labels) {
    expect(find.text(labels.educationWeeklyPlanNoCourses), findsNothing);
    expect(find.text(labels.educationWeeklyPlanTotalHours), findsNothing);
    expect(find.byType(Slider), findsNothing);
    expect(saveButton(tester, labels).onPressed, isNull);
    expect(tester.takeException(), isNull);
  }

  Future<void> setHours(WidgetTester tester, double hours) async {
    final slider = find.byType(Slider).first;
    await tester.ensureVisible(slider);
    await tester.pump();
    final rect = tester.getRect(slider);
    await tester.tapAt(
      Offset(rect.left + 24 + (rect.width - 48) * hours / 20, rect.center.dy),
    );
    await tester.pump();
    expect(tester.widget<Slider>(slider).value, hours);
  }

  Future<void> tapSave(WidgetTester tester, AppLocalizations labels) async {
    final save = find.text(labels.educationWeeklyPlanSave);
    await tester.ensureVisible(save);
    await tester.pump();
    await tester.tap(save);
    await tester.pump();
  }

  testWidgets('courses pending cannot become empty or zero', (tester) async {
    final pending = Completer<List<CourseData>>();
    final h = await pumpPlanner(
      tester,
      courses: () => pending.future,
      plan: () async => {course.id: 120},
    );
    expectUnknown(tester, h.labels);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete([course]);
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(find.byType(Slider)).value, 2);
  });

  testWidgets('saved plan pending cannot expose a zero editor', (tester) async {
    final pending = Completer<Map<String, int>>();
    final h = await pumpPlanner(
      tester,
      courses: () async => [course],
      plan: () => pending.future,
    );
    expectUnknown(tester, h.labels);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    pending.complete({course.id: 120});
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(find.byType(Slider)).value, 2);
  });

  for (final failingRead in ['courses', 'plan', 'both']) {
    testWidgets('$failingRead failure retries only failed reads', (
      tester,
    ) async {
      var courseReads = 0;
      var planReads = 0;
      final h = await pumpPlanner(
        tester,
        courses: () async {
          courseReads++;
          if (courseReads == 1 && failingRead != 'plan') {
            throw StateError('courses failed');
          }
          return [course];
        },
        plan: () async {
          planReads++;
          if (planReads == 1 && failingRead != 'courses') {
            throw StateError('plan failed');
          }
          return {course.id: 120};
        },
      );
      expect(find.text(h.labels.genericError), findsOneWidget);
      expectUnknown(tester, h.labels);
      await tester.tap(find.text(h.labels.retry));
      await tester.pumpAndSettle();
      expect(courseReads, failingRead == 'plan' ? 1 : 2);
      expect(planReads, failingRead == 'courses' ? 1 : 2);
      expect(tester.widget<Slider>(find.byType(Slider)).value, 2);
      expect(find.text(h.labels.genericError), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('true empty courses disables Save', (tester) async {
    final h = await pumpPlanner(
      tester,
      courses: () async => [],
      plan: () async => {},
    );
    expect(find.text(h.labels.educationWeeklyPlanNoCourses), findsOneWidget);
    expect(find.byType(Slider), findsNothing);
    expect(saveButton(tester, h.labels).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('successful courses with no saved plan have real zero', (
    tester,
  ) async {
    final h = await pumpPlanner(
      tester,
      courses: () async => [course],
      plan: () async => {},
    );
    expect(find.text(h.labels.educationWeeklyPlanNoCourses), findsNothing);
    expect(tester.widget<Slider>(find.byType(Slider)).value, 0);
    expect(saveButton(tester, h.labels).onPressed, isNotNull);
  });

  testWidgets('empty then first course hydrates its persisted 120 minutes', (
    tester,
  ) async {
    var courseReads = 0;
    var planReads = 0;
    final h = await pumpPlanner(
      tester,
      courses: () async => ++courseReads == 1 ? [] : [course],
      plan: () async => ++planReads == 1 ? {} : {course.id: 120},
    );
    expect(find.text(h.labels.educationWeeklyPlanNoCourses), findsOneWidget);
    h.container.invalidate(coursesListProvider);
    h.container.invalidate(weeklyStudyPlanProvider);
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(find.byType(Slider)).value, 2);
  });

  for (final refreshingRead in ['courses', 'plan']) {
    testWidgets('draft survives rebuild and $refreshingRead refresh failure', (
      tester,
    ) async {
      var courseReads = 0;
      var planReads = 0;
      final pendingCourses = Completer<List<CourseData>>();
      final pendingPlan = Completer<Map<String, int>>();
      final service = ControlledPlanService(db);
      final h = await pumpPlanner(
        tester,
        service: service,
        courses: () {
          courseReads++;
          if (refreshingRead == 'courses' && courseReads == 2) {
            return pendingCourses.future;
          }
          return Future.value([course]);
        },
        plan: () {
          planReads++;
          if (refreshingRead == 'plan' && planReads == 2) {
            return pendingPlan.future;
          }
          return Future.value({course.id: 120});
        },
      );
      await setHours(tester, 3);
      h.scale.value = 1.3;
      await tester.pump();
      expect(tester.widget<Slider>(find.byType(Slider)).value, 3);
      if (refreshingRead == 'courses') {
        h.container.invalidate(coursesListProvider);
      } else {
        h.container.invalidate(weeklyStudyPlanProvider);
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expectUnknown(tester, h.labels);
      if (refreshingRead == 'courses') {
        pendingCourses.completeError(StateError('refresh failed'));
      } else {
        pendingPlan.completeError(StateError('refresh failed'));
      }
      await tester.pumpAndSettle();
      expect(find.text(h.labels.genericError), findsOneWidget);
      expectUnknown(tester, h.labels);
      await tester.tap(find.text(h.labels.retry));
      await tester.pumpAndSettle();
      expect(tester.widget<Slider>(find.byType(Slider)).value, 3);
      expect(find.text('3.0 ${h.labels.unitHourShort}'), findsNWidgets(2));
      expect(service.attempts, isEmpty);
    });
  }

  testWidgets('pending Save blocks duplicate callback and slider edits', (
    tester,
  ) async {
    final service = ControlledPlanService(db);
    final h = await pumpPlanner(
      tester,
      service: service,
      courses: () async => [course],
      plan: () async => {course.id: 120},
    );
    await setHours(tester, 3);
    final save = saveButton(tester, h.labels).onPressed!;
    save();
    save();
    await tester.pump();
    expect(service.attempts, [
      {course.id: 180},
    ]);
    expect(saveButton(tester, h.labels).onPressed, isNull);
    expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
    service.pendingWrites.single.complete(1);
    await tester.pumpAndSettle();
    expect(find.byType(WeeklyPlanningScreen), findsNothing);
    expect(find.text(h.labels.educationWeeklyPlanSaved), findsOneWidget);
    expect(h.observer.pops, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed Save keeps draft and route then retries same minutes', (
    tester,
  ) async {
    final service = ControlledPlanService(db);
    final h = await pumpPlanner(
      tester,
      service: service,
      courses: () async => [course],
      plan: () async => {course.id: 120},
    );
    await setHours(tester, 3);
    await tapSave(tester, h.labels);
    service.pendingWrites.single.completeError(StateError('write failed'));
    await tester.pumpAndSettle();
    expect(find.text(h.labels.genericError), findsOneWidget);
    expect(find.text(h.labels.educationWeeklyPlanSaved), findsNothing);
    expect(find.byType(WeeklyPlanningScreen), findsOneWidget);
    expect(tester.widget<Slider>(find.byType(Slider)).value, 3);
    expect(saveButton(tester, h.labels).onPressed, isNotNull);
    expect(h.observer.pops, 0);
    expect(tester.takeException(), isNull);
    await tapSave(tester, h.labels);
    expect(service.attempts, [
      {course.id: 180},
      {course.id: 180},
    ]);
    service.pendingWrites.last.complete(1);
    await tester.pumpAndSettle();
    expect(h.observer.pops, 1);
    expect(find.byType(WeeklyPlanningScreen), findsNothing);
  });

  testWidgets('zero returned from a clear still means successful Save', (
    tester,
  ) async {
    final service = ControlledPlanService(db);
    final h = await pumpPlanner(
      tester,
      service: service,
      courses: () async => [course],
      plan: () async => {course.id: 120},
    );
    await setHours(tester, 0);
    await tapSave(tester, h.labels);
    expect(service.attempts, [
      {course.id: 0},
    ]);
    service.pendingWrites.single.complete(0);
    await tester.pumpAndSettle();
    expect(h.observer.pops, 1);
    expect(find.text(h.labels.educationWeeklyPlanSaved), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('real Save changes 120 to 180 in original weekly bucket', (
    tester,
  ) async {
    final id = await repo.upsertCourse(
      name: 'Real plan',
      type: 'online',
      startDate: '2026-01-01',
    );
    final service = StudyPlanService(db);
    await service.saveWeeklyPlan({id: 120});
    final rowBefore = (await db.select(db.studyPrograms).get()).single;
    final h = await pumpPlanner(tester);
    await tester.pumpAndSettle();
    expect(tester.widget<Slider>(find.byType(Slider)).value, 2);
    await setHours(tester, 3);
    await tapSave(tester, h.labels);
    await tester.pumpAndSettle();
    final rows = await db.select(db.studyPrograms).get();
    expect(rows, hasLength(1));
    expect(rows.single.id, rowBefore.id);
    expect(rows.single.scheduledDay, StudyPlanService.kWeeklyBucket);
    expect(rows.single.plannedMinutes, 180);
    expect(await service.loadWeeklyPlan(), {id: 180});
    expect(h.observer.pops, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'saving active draft preserves omitted deleted-course allocation',
    (tester) async {
      final active = await repo.upsertCourse(
        name: 'Active',
        type: 'online',
        startDate: '2026-01-01',
      );
      final deleted = await repo.upsertCourse(
        name: 'Deleted',
        type: 'online',
        startDate: '2026-01-01',
      );
      final service = StudyPlanService(db);
      await service.saveWeeklyPlan({active: 120, deleted: 300});
      await repo.softDeleteCourse(deleted);
      final h = await pumpPlanner(tester);
      await tester.pumpAndSettle();
      expect(await service.loadWeeklyPlan(), {active: 120, deleted: 300});
      expect(find.byType(Slider), findsOneWidget);
      await setHours(tester, 3);
      await tapSave(tester, h.labels);
      await tester.pumpAndSettle();
      expect(await service.loadWeeklyPlan(), {active: 180, deleted: 300});
      expect((await db.select(db.studyPrograms).get()), hasLength(2));
      expect(tester.takeException(), isNull);
    },
  );

  for (final language in ['en', 'tr']) {
    for (final width in [320.0, 390.0]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets('$language full planner width $width scale $scale', (
          tester,
        ) async {
          final h = await pumpPlanner(
            tester,
            language: language,
            width: width,
            scale: scale,
            courses: () async => [course],
            plan: () async => {course.id: 120},
          );
          expect(tester.takeException(), isNull);
          for (final label in [
            h.labels.educationWeeklyPlanAppBar,
            h.labels.educationWeeklyPlanGoalLabel,
            h.labels.educationWeeklyPlanSetGoal,
            h.labels.educationWeeklyPlanTotalHours,
            h.labels.educationWeeklyPlanAllocate,
            h.labels.educationWeeklyPlanDistribute,
            h.labels.educationWeeklyPlanSave,
          ]) {
            final text = find.text(label);
            await tester.ensureVisible(text);
            await tester.pump();
            textFits(tester, text);
          }
          for (final amount
              in find.text('2.0 ${h.labels.unitHourShort}').evaluate()) {
            textFits(tester, find.byWidget(amount.widget));
          }
          expect(saveButton(tester, h.labels).onPressed, isNotNull);
          expect(tester.takeException(), isNull);
        });

        testWidgets('$language pending error retry width $width scale $scale', (
          tester,
        ) async {
          final pending = Completer<Map<String, int>>();
          var reads = 0;
          final h = await pumpPlanner(
            tester,
            language: language,
            width: width,
            scale: scale,
            courses: () async => [course],
            plan: () =>
                ++reads == 1 ? pending.future : Future.value({course.id: 120}),
          );
          expectUnknown(tester, h.labels);
          textFits(tester, find.text(h.labels.educationWeeklyPlanSave));
          pending.completeError(StateError('read failed'));
          await tester.pumpAndSettle();
          expectUnknown(tester, h.labels);
          textFits(tester, find.text(h.labels.genericError));
          textFits(tester, find.text(h.labels.retry));
          await tester.ensureVisible(find.text(h.labels.retry));
          await tester.pump();
          await tester.tap(find.text(h.labels.retry));
          await tester.pumpAndSettle();
          expect(reads, 2);
          expect(tester.widget<Slider>(find.byType(Slider)).value, 2);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
