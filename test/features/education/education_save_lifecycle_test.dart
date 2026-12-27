import 'dart:async';

import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/app/routes/education_routes.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/education_screen.dart';
import 'package:lifeos/features/education/presentation/screens/pomodoro_screen.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/presentation/screens/ai_journal_entry_screen.dart';
import 'package:lifeos/features/today/presentation/widgets/ai_confirmation_sheet.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';

import '../../helpers/day_turn.dart';

class _WriteGate {
  final release = Completer<void>();
  final finished = Completer<void>();
  int calls = 0;

  Future<T> run<T>(Future<T> Function() write) async {
    calls++;
    try {
      await release.future;
      return await write();
    } finally {
      if (!finished.isCompleted) finished.complete();
    }
  }
}

class _DelayedLog extends StudyLogService {
  _DelayedLog(super.db, this.gate);
  final _WriteGate gate;

  @override
  Future<bool> logStudy({
    required int minutes,
    String? courseId,
    String? courseName,
    bool createCourseIfMissing = false,
    DateTime? date,
    bool completed = true,
    String? note,
  }) => gate.run(
    () => super.logStudy(
      minutes: minutes,
      courseId: courseId,
      courseName: courseName,
      createCourseIfMissing: createCourseIfMissing,
      date: date,
      completed: completed,
    ),
  );
}

class _DelayedPlan extends StudyPlanService {
  _DelayedPlan(super.db, this.gate);
  final _WriteGate gate;

  @override
  Future<int> saveWeeklyPlan(Map<String, int> minutesByCourse) {
    final captured = Map<String, int>.of(minutesByCourse);
    return gate.run(() => super.saveWeeklyPlan(captured));
  }
}

class _DelayedApply extends AiEntryApplyService {
  _DelayedApply(super.db, this.gate);
  final _WriteGate gate;

  @override
  Future<int> apply(
    AiParseResult result, {
    required AiAnswerSource source,
    void Function()? checkCurrent,
    String? photoText,
    void Function()? onPhotoTextNotKept,
  }) => gate.run(
    () => super.apply(result, source: source, checkCurrent: checkCurrent),
  );
}

class _Parse extends AiParseService {
  const _Parse(this.confidence);
  final double confidence;

  @override
  Future<AiParseResult> parse(AiInput input) async => AiParseResult(
    confidence: confidence,
    actions: [
      AiAction(
        type: 'education_log',
        date: StudyLogService.dayKey(DateTime.now()),
        data: {'minutes_studied': 51, 'course_name': 'New AI Course'},
      ),
    ],
  );
}

class _Premium extends PremiumService {
  const _Premium();
  @override
  bool hasAccess(PremiumFeature feature) => true;
}

class _Fixture {
  _Fixture(this.db, this.container, this.gate, this.id);
  final AppDatabase db;
  final ProviderContainer container;
  final _WriteGate gate;
  final String id;
  final closeListeners = <void Function()>[];
  GoRouter? router;

  static Future<_Fixture> create({
    bool plan = false,
    double confidence = .9,
  }) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement('PRAGMA foreign_keys = ON');
    final id = await CoursesRepository(db).upsertCourse(
      name: 'Existing Course',
      type: 'online',
      startDate: '2026-01-01',
    );
    if (plan) await StudyPlanService(db).saveWeeklyPlan({id: 120});
    final gate = _WriteGate();
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        // The listeners outlive the tree: no real midnight timer.
        ...DayTurn(DateTime.now()).overrides,
        appDatabaseProvider.overrideWithValue(db),
        studyLogServiceProvider.overrideWithValue(_DelayedLog(db, gate)),
        studyPlanServiceProvider.overrideWithValue(_DelayedPlan(db, gate)),
        aiEntryApplyServiceProvider.overrideWithValue(_DelayedApply(db, gate)),
        aiParseServiceProvider.overrideWithValue(_Parse(confidence)),
        premiumServiceProvider.overrideWithValue(const _Premium()),
        // This file tests the AI journey itself, so the provider is live
        // (entry gating by availability is covered in ai_availability_test).
        aiAvailableProvider.overrideWith((ref) async => true),
      ],
    );
    final fixture = _Fixture(db, container, gate, id);
    fixture.closeListeners.addAll([
      container.listen(todayStudyLogsProvider, (_, _) {}).close,
      container.listen(studyHeatmapProvider, (_, _) {}).close,
      container.listen(educationRangeStatsProvider, (_, _) {}).close,
      container.listen(weeklyStudyPlanProvider, (_, _) {}).close,
      container.listen(weeklyReviewStatsProvider, (_, _) {}).close,
      container.listen(coursesListProvider, (_, _) {}).close,
    ]);
    await fixture.expectCached(study: 0, planned: plan ? 120 : 0);
    expect(await container.read(coursesListProvider.future), hasLength(1));
    return fixture;
  }

  Future<void> expectCached({required int study, required int planned}) async {
    expect(
      (await container.read(
        todayStudyLogsProvider.future,
      )).fold<int>(0, (sum, row) => sum + row.minutesStudied),
      study,
    );
    expect(
      (await container.read(
        studyHeatmapProvider.future,
      )).values.fold<int>(0, (sum, value) => sum + value),
      study,
    );
    expect(
      (await container.read(educationRangeStatsProvider.future)).totalMinutes,
      study,
    );
    expect(
      (await container.read(
        weeklyStudyPlanProvider.future,
      )).values.fold<int>(0, (sum, value) => sum + value),
      planned,
    );
    final review = await container.read(weeklyReviewStatsProvider.future);
    expect((review.totalMinutes, review.plannedMinutes), (study, planned));
  }

  Widget scope(Widget child) =>
      UncontrolledProviderScope(container: container, child: child);

  Future<void> mountHub(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    router = GoRouter(
      initialLocation: '/education',
      routes: [
        ...educationRoutes,
        GoRoute(
          path: '/ai-journal',
          builder: (_, _) => const AiJournalEntryScreen(),
        ),
      ],
    );
    await tester.pumpWidget(
      scope(
        MaterialApp.router(
          theme: buildAppTheme(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> start(WidgetTester tester, String writer) async {
    final labels = AppLocalizations.of(
      tester.element(find.byType(EducationScreen)),
    )!;
    router!.push(switch (writer) {
      'pomodoro' => '/education/pomodoro',
      'plan' || 'clear' => '/education/weekly-plan',
      _ => '/ai-journal',
    });
    await tester.pumpAndSettle();
    switch (writer) {
      case 'pomodoro':
        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Existing Course').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text(labels.educationPomodoroResume));
        await tester.pump();
        await tester.pump(const Duration(minutes: 25));
      case 'plan':
      case 'clear':
        final slider = find.byType(Slider);
        await tester.ensureVisible(slider);
        final rect = tester.getRect(slider);
        final hours = writer == 'clear' ? 0.0 : 3.0;
        await tester.tapAt(
          Offset(
            rect.left + 24 + (rect.width - 48) * hours / 20,
            rect.center.dy,
          ),
        );
        await tester.pump();
        expect(tester.widget<Slider>(slider).value, hours);
        await tester.ensureVisible(find.text(labels.educationWeeklyPlanSave));
        await tester.tap(find.text(labels.educationWeeklyPlanSave));
      case 'journal':
        await tester.enterText(
          find.byType(TextField),
          'Studied New AI Course for 51 minutes.',
        );
        await tester.tap(find.text(labels.aiJournalSubmitButton));
        // Since ae69541d every AI result is reviewed before any write, even
        // at high confidence; nothing is written until the user approves.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byType(AiConfirmationSheet), findsOneWidget);
        expect(gate.calls, 0);
        await tester.tap(find.text(labels.aiConfirmApplyActions(1)));
    }
    await tester.pump(const Duration(milliseconds: 100));
    expect(gate.calls, 1);
    expect(await db.select(db.studyDailyLogs).get(), isEmpty);
    await expectCached(
      study: 0,
      planned: writer == 'plan' || writer == 'clear' ? 120 : 0,
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    for (final close in closeListeners) {
      close();
    }
    container.dispose();
    router?.dispose();
    await db.close();
    tester.view.reset();
  }
}

void _invalidateTargets(ProviderContainer container) {
  container.invalidate(todayStudyLogsProvider);
  container.invalidate(studyHeatmapProvider);
  container.invalidate(educationRangeStatsProvider);
  container.invalidate(weeklyStudyPlanProvider);
  container.invalidate(weeklyReviewStatsProvider);
  container.invalidate(coursesListProvider);
}

void main() {
  test(
    'locked Riverpod public invalidate is no-op after root disposal',
    () async {
      var syncBuilds = 0;
      var asyncBuilds = 0;
      var disposals = 0;
      final sync = Provider<int>((ref) {
        syncBuilds++;
        ref.onDispose(() => disposals++);
        return syncBuilds;
      });
      final asynchronous = FutureProvider<int>((ref) async {
        asyncBuilds++;
        ref.onDispose(() => disposals++);
        return asyncBuilds;
      });
      final absent = Provider<int>((_) => throw StateError('must not build'));
      final container = ProviderContainer();
      container.listen(sync, (_, _) {});
      container.listen(asynchronous, (_, _) {});
      await container.read(asynchronous.future);
      expect((syncBuilds, asyncBuilds), (1, 1));
      container.dispose();
      expect(disposals, 2);
      expect(() {
        container.invalidate(sync);
        container.invalidate(asynchronous);
        container.invalidate(absent);
      }, returnsNormally);
      await Future<void>.delayed(Duration.zero);
      expect((syncBuilds, asyncBuilds, disposals), (1, 1, 2));
    },
  );

  // LIFE-UI-06: haftalık plan düzenleme (kaydırıcı + Kaydet) ekrandan kalktı;
  // 'plan'/'clear' yazıcıları artık UI'dan sürülemez. Pomodoro ve günlük
  // (sohbet yolu) kalır.
  for (final writer in ['pomodoro', 'journal']) {
    testWidgets('$writer delayed real save refreshes same hub after pop', (
      tester,
    ) async {
      final fixture = await _Fixture.create(
        plan: writer == 'plan' || writer == 'clear',
      );
      addTearDown(() => fixture.close(tester));
      await fixture.mountHub(tester);
      final hub = tester.state(find.byType(EducationScreen));
      await fixture.start(tester, writer);
      fixture.router!.pop();
      await tester.pumpAndSettle();
      expect(tester.state(find.byType(EducationScreen)), same(hub));
      expect(hub.mounted, isTrue);
      fixture.gate.release.complete();
      await fixture.gate.finished.future;
      await tester.pumpAndSettle();
      final expectedStudy = writer == 'pomodoro'
          ? 25
          : writer == 'journal'
          ? 51
          : 0;
      final rows = await fixture.db.select(fixture.db.studyDailyLogs).get();
      expect(rows, hasLength(writer == 'plan' || writer == 'clear' ? 0 : 1));
      if (rows.isNotEmpty) expect(rows.single.minutesStudied, expectedStudy);
      final storedPlan = await StudyPlanService(fixture.db).loadWeeklyPlan();
      expect(storedPlan[fixture.id], writer == 'plan' ? 180 : isNull);
      // No manual invalidation is allowed in this case: retained subscriptions
      // and the same mounted hub make accidental remount/cache expiry impossible.
      await fixture.expectCached(
        study: expectedStudy,
        planned: writer == 'plan' ? 180 : 0,
      );
      if (writer == 'journal') {
        expect(
          (await fixture.container.read(
            coursesListProvider.future,
          )).map((course) => course.name),
          contains('New AI Course'),
        );
      }
      if (expectedStudy > 0) {
        expect(find.text('Today total $expectedStudy min'), findsOneWidget);
      }
      await tester.pump(const Duration(seconds: 3));
      expect(
        fixture.router!.routeInformationProvider.value.uri.path,
        '/education',
      );
      expect(tester.state(find.byType(EducationScreen)), same(hub));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '$writer completion after root disposal does not revive providers',
      (tester) async {
        final fixture = await _Fixture.create(
          plan: writer == 'plan' || writer == 'clear',
        );
        addTearDown(() => fixture.close(tester));
        await fixture.mountHub(tester);
        await fixture.start(tester, writer);
        await tester.pumpWidget(const SizedBox.shrink());
        fixture.container.dispose();
        fixture.gate.release.complete();
        await fixture.gate.finished.future;
        await tester.pumpAndSettle();
        final rows = await fixture.db.select(fixture.db.studyDailyLogs).get();
        expect(rows, hasLength(writer == 'plan' || writer == 'clear' ? 0 : 1));
        if (writer == 'plan' || writer == 'clear') {
          expect(
            (await StudyPlanService(fixture.db).loadWeeklyPlan())[fixture.id],
            writer == 'plan' ? 180 : isNull,
          );
        }
        // Actual prewarmed application targets, plus the counted public probe above.
        expect(() => _invalidateTargets(fixture.container), returnsNormally);
        await tester.pump(const Duration(seconds: 3));
        expect(find.byType(EducationScreen), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final popped in [false, true]) {
    testWidgets('Pomodoro write rejection with popped=$popped stays truthful', (
      tester,
    ) async {
      final fixture = await _Fixture.create();
      addTearDown(() => fixture.close(tester));
      await fixture.mountHub(tester);
      final labels = AppLocalizations.of(
        tester.element(find.byType(EducationScreen)),
      )!;
      await fixture.start(tester, 'pomodoro');
      if (popped) {
        fixture.router!.pop();
        await tester.pumpAndSettle();
      }
      fixture.gate.release.completeError(StateError('test write rejected'));
      await fixture.gate.finished.future;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(await fixture.db.select(fixture.db.studyDailyLogs).get(), isEmpty);
      await fixture.expectCached(study: 0, planned: 0);
      if (!popped) {
        expect(find.byType(PomodoroScreen), findsOneWidget);
        final warning = find.text(labels.educationPomodoroUnsavedBlocks(1));
        expect(warning, findsOneWidget);
        await tester.ensureVisible(warning);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'confirmation completion after journal removal performs no apply',
    (tester) async {
      final fixture = await _Fixture.create(confidence: .5);
      addTearDown(() => fixture.close(tester));
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        fixture.scope(
          MaterialApp(
            theme: buildAppTheme(),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AiJournalEntryScreen(),
                    ),
                  ),
                  child: const Text('Open journal'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open journal'));
      await tester.pumpAndSettle();
      final journalElement = tester.element(find.byType(AiJournalEntryScreen));
      final journalState = tester.state(find.byType(AiJournalEntryScreen));
      final route = ModalRoute.of(journalElement)!;
      final navigator = Navigator.of(journalElement);
      final labels = AppLocalizations.of(journalElement)!;
      await tester.enterText(
        find.byType(TextField),
        'Studied New AI Course for 51 minutes.',
      );
      await tester.tap(find.text(labels.aiJournalSubmitButton));
      // The journal progress indicator keeps animating beneath the sheet.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(AiConfirmationSheet), findsOneWidget);
      navigator.removeRoute(route);
      await tester.pumpAndSettle();
      expect(journalState.mounted, isFalse);
      navigator.pop(false);
      await tester.pumpAndSettle();
      expect(fixture.gate.calls, 0);
      expect(await fixture.db.select(fixture.db.studyDailyLogs).get(), isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
}
