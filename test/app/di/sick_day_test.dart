// L2-103 — a day marked as a sick day, over the real stores and the real
// write gate: the app asks whether to put today's plans off. Without the
// answer nothing moves; "yes" moves exactly what was chosen; "no" moves
// nothing. Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/models/education/education_task_item.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/features/education/data/repositories/daily_task_progress_repository.dart';
import 'package:lifeos/features/education/data/repositories/education_task_repository.dart';
import 'package:lifeos/features/today/domain/sick_day.dart';
import 'package:lifeos/shared/widgets/story_history_screen.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  const programId = 'seed.sleep-reset-7';
  final today = DateTime.now();
  DateTime plus(int n) => DateTime(today.year, today.month, today.day + n);
  String ymd(DateTime d) =>
      '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

  late StoryKinds kinds;
  late RoutineRepository routines;
  late ProgramsRepository programs;
  late EducationTaskRepository study;
  late SickDayService sick;

  SickDayService service() => SickDayService(
    routines: routines,
    programs: programs,
    studyTasks: study,
    studyProgress: DailyTaskProgressRepository(),
    history: (owner) => storyHistoryNow(activeOwner: owner, kinds: kinds),
  );

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([TaskKind()]);
    routines = RoutineRepository(h.db);
    programs = ProgramsRepository(h.db);
    study = EducationTaskRepository(const SystemClock());
    sick = service();
    await routines.createCustom(
      name: 'Read',
      moduleType: 'education',
      frequency: 'daily',
    );
    await routines.createCustom(
      name: 'Run',
      moduleType: 'health',
      frequency: 'daily',
    );
    await programs.seedDefaultsIfEmpty();
    await programs.enroll(programId);
    await study.addTask(
      EducationTaskItem(
        id: 'essay',
        title: 'Essay',
        dueDate: DateTime(today.year, today.month, today.day, 17),
        createdAt: plus(-3),
      ),
    );
    await study.addTask(
      EducationTaskItem(
        id: 'later',
        title: 'Later',
        dueDate: plus(4),
        createdAt: plus(-3),
      ),
    );
    // Told on 2026-12-24 or read as overdue: an open chat task.
    final c = h.commit(kinds);
    final item = await c.prepare(
      h.items(kinds, 'bugün raporu yaz').single,
      h.now,
    );
    final saved = await c.choose(
      item,
      ownerRefNow: storyBindingOwnerA,
      now: h.now,
    );
    expect(saved.state, StripItemState.saved);
  });
  tearDown(h.tearDown);

  /// Everything a move could change.
  Future<Map<String, String>> stored() async => {
    for (final r in await routines.listActive())
      r.name: [
        for (final l in await routines.logsForRoutine(r.id))
          '${l.date} ${l.completed ? 'done' : 'skipped ${l.skipped}'}',
      ].join(','),
    'program': ymd((await programs.activeEnrollments()).single.startDate),
    'essay': study.getTask('essay')!.dueDate!.toIso8601String(),
    'later': study.getTask('later')!.dueDate!.toIso8601String(),
    'task': [
      for (final r in await storyHistoryNow(
        activeOwner: () => storyBindingOwnerA,
        kinds: kinds,
      )!.list(storyBindingOwnerA))
        '${(r.proposal! as TaskProposal).day.value}',
    ].join(','),
  };

  Future<List<String>> asked() async => [
    for (final p in (await sick.read(today)).plans) p.title,
  ];

  test('without a mark nothing is asked', () async {
    final s = await sick.read(today);
    expect((s.sick, s.asks, s.plans.length), (false, false, 0));
  });

  test('a mark asks, training first, and moves nothing by itself', () async {
    final before = await stored();
    expect(await sick.mark(today, sick: true), isTrue);
    expect((await sick.read(today)).asks, isTrue);
    expect((await asked()).first, 'Run');
    expect((await asked()).toSet(), {
      'Run',
      'Read',
      (await programs.programById(programId))!.name,
      'Essay',
      'raporu yaz',
    });
    expect(await stored(), before);
    // Asked again after a restart, still nothing moved.
    sick = service();
    expect((await sick.read(today)).asks, isTrue);
    expect(await stored(), before);
  });

  test('yes moves exactly the chosen ones, once', () async {
    final before = await stored();
    await sick.mark(today, sick: true);
    final all = (await sick.read(today)).plans;
    expect(await sick.putOff(today, all), isTrue);
    final after = await stored();
    expect(after, {
      'Run': '${ymd(today)} skipped true',
      'Read': '${ymd(today)} skipped true',
      'program': ymd(plus(1)),
      'essay': DateTime(
        today.year,
        today.month,
        today.day + 1,
        17,
      ).toIso8601String(),
      'later': before['later'],
      'task': ymd(plus(1)),
    });
    // The same tap again, and a restart: not moved a second time or asked.
    expect(await sick.putOff(today, all), isTrue);
    sick = service();
    final s = await sick.read(today);
    expect((s.sick, s.asks, s.putOff), (true, false, 5));
    expect(await stored(), after);
  });

  test('what was not chosen stays where it was', () async {
    final before = await stored();
    await sick.mark(today, sick: true);
    final plans = (await sick.read(today)).plans;
    expect(
      await sick.putOff(today, [plans.firstWhere((p) => p.title == 'Run')]),
      isTrue,
    );
    expect(await stored(), {...before, 'Run': '${ymd(today)} skipped true'});
    expect((await sick.read(today)).asks, isFalse);
  });

  test('no moves nothing and is not asked again that day', () async {
    final before = await stored();
    await sick.mark(today, sick: true);
    await sick.keepAll(today);
    final s = await sick.read(today);
    expect((s.sick, s.asks, s.putOff), (true, false, 0));
    expect(await stored(), before);
  });

  test('the mark holds for its own day only', () async {
    await sick.mark(today, sick: true);
    expect((await sick.read(plus(1))).sick, isFalse);
    final now = StreakService.computeOverallStreak(now: today);
    final next = StreakService.computeOverallStreak(now: plus(1));
    expect(now.status, UserStatus.sick);
    expect(next.status, UserStatus.active);
  });

  test(
    'a plan that was not moved stays asked, the moved ones do not',
    () async {
      await sick.mark(today, sick: true);
      final plans = (await sick.read(today)).plans;
      final essay = plans.firstWhere((p) => p.title == 'Essay');
      final broken = [
        SickDayPlan(
          id: 'x',
          title: 'x',
          owner: 'user-a',
          putOff: () async => false,
        ),
        SickDayPlan(
          id: 'y',
          title: 'y',
          owner: 'user-a',
          putOff: () => throw StateError('no'),
        ),
      ];
      expect(await sick.putOff(today, [essay, ...broken]), isFalse);
      final s = await sick.read(today);
      expect((s.asks, s.putOff), (true, 1));
      expect(await asked(), isNot(contains('Essay')));
    },
  );

  test('taking the mark back moves nothing back and forgets the no', () async {
    await sick.mark(today, sick: true);
    final plans = (await sick.read(today)).plans;
    await sick.putOff(today, [plans.first]);
    final moved = await stored();
    expect(await sick.mark(today, sick: false), isTrue);
    expect((await sick.read(today)).sick, isFalse);
    expect(await stored(), moved);
    await sick.mark(today, sick: true);
    expect(await asked(), isNot(contains('Run')));
    expect(await asked(), contains('Essay'));
  });

  test('what was done in the meantime is left as it is', () async {
    await sick.mark(today, sick: true);
    final plans = (await sick.read(today)).plans;
    final run = (await routines.listActive()).firstWhere(
      (r) => r.name == 'Run',
    );
    await routines.markCompleted(run.id, today);
    final c = h.commit(kinds);
    final done = await c.prepare(
      h.items(kinds, 'raporu bitirdim', id: 'in-2').single,
      h.now,
    );
    await c.choose(done, ownerRefNow: storyBindingOwnerA, now: h.now);
    final before = await stored();
    await sick.putOff(today, [
      for (final p in plans)
        if (p.title == 'Run' || p.title == 'raporu yaz') p,
    ]);
    expect(await stored(), before);
  });

  test(
    'another account: the question is not shown, nothing is written',
    () async {
      await sick.mark(today, sick: true);
      final plans = (await sick.read(today)).plans;
      final before = await stored();
      ScopeService.setCurrentUserId('user-b');
      expect((await sick.read(today)).sick, isFalse);
      expect(await sick.putOff(today, plans), isFalse);
      expect(await RoutineRepository(h.db).listActive(), isEmpty);
      ScopeService.setCurrentUserId('user-a');
      study = EducationTaskRepository(const SystemClock());
      await study.ensureBoxOpen();
      expect(await stored(), before);
    },
  );
}
