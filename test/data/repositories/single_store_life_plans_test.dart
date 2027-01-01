// L2-229: the plans of a life in one store: long-term goals, the steps
// towards them and the runs of programs. A step has no owner of its own, it
// is whose its goal is; a guest of a phone without an account writes rows
// without a named owner. The catalogue of programs is nobody's.
// Real database, real gate, real boxes, invented values only.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/account_rows_follow.dart';
import 'package:lifeos/app/di/life_plan_binding.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/export/records_pdf_service.dart';
import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/services/moved_records.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/data/repositories/read/life_read_repository_impl.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/life_plan_story_writes.dart';
import 'package:lifeos/data/repositories/write/life_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/sources/old_tables_search_source.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/record_conflicts.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/finance/data/finance_export_owner_scope.dart';

const _a = 'acct:user-a', _b = 'acct:user-b', _guest = 'guest';
const _family = SingleStoreFamily.lifePlans;
const _tables = [
  'long_term_goals',
  'goal_progress_logs',
  'program_enrollments',
];
const _morning = 'seed.morning-reset-21', _sleep = 'seed.sleep-reset-7';
const _uuid = '22222222-2222-4222-8222-222222222222';

class _EmptyBrain implements LegacyCopySource {
  const _EmptyBrain(this.name);
  @override
  String get store => 'brain';
  @override
  final String name;
  @override
  Future<LegacyCopyPage> read({String? after, required int limit}) async =>
      const LegacyCopyPage([], null, done: true);
}

class _NoReminders extends Fake implements RoutineNotificationService {
  @override
  Future<bool> cancel(String routineId) async => true;
  @override
  Future<void> rehydrateAll() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late AppDatabase db;
  late DriftJournaledWriter gate;
  var told = 0;

  void signIn(String owner) => ScopeService.setCurrentUserId(
    owner == _guest ? null : owner.substring('acct:'.length),
  );

  /// Another person takes the phone: the rows follow, as in the app.
  Future<void> use(String owner) async {
    signIn(owner);
    await AccountRowsFollow(db, _NoReminders()).run();
  }

  ProgramsRepository programs() => ProgramsRepository(db);
  LifeReadRepositoryImpl life() => LifeReadRepositoryImpl(db);
  LifePlanStoryWrites story() => LifePlanStoryWrites(db);

  Future<LegacyHandoverOutcome> move(String owner, {bool enabled = true}) =>
      LegacyHandover(db, enabled: enabled).switchFamily(owner, _family, [
        for (final t in db.allTables)
          if (legacyDriftEntry(t.actualTableName) case final e?
              when e.outcome != LegacyOutcome.exempt)
            DriftTableCopySource(db, t.actualTableName, e),
        const _EmptyBrain('cells'),
        const _EmptyBrain('edges'),
      ]);

  Future<void> moved(String owner) async {
    final o = await move(owner);
    expect(o.step, LegacyHandoverStep.switched, reason: o.reason);
  }

  Future<LegacyHandoverOutcome> back(String owner) => LegacyHandover(
    db,
    enabled: true,
  ).rollback(owner, 'test', family: _family);

  Future<List<Map<String, Object?>>> all(String sql) async => [
    for (final r in await db.customSelect(sql).get()) r.data,
  ];

  Future<String> oldTables() async => jsonEncode([
    for (final t in _tables) await all('SELECT * FROM $t ORDER BY rowid'),
  ]);

  Future<List<Map<String, Object?>>> records([String? owner]) => all(
    'SELECT * FROM records '
    '${owner == null ? '' : "WHERE owner_ref = '$owner' "}ORDER BY rowid',
  );

  Future<String> lastJournal() async =>
      (await all(
            'SELECT journal_id FROM write_journals ORDER BY ts DESC, rowid '
            'DESC LIMIT 1',
          )).single['journal_id']!
          as String;

  Future<void> goal(
    String owner,
    String id, {
    String title = 'boat',
    String? type = 'project',
    String? milestones,
    int made = 1700000000,
    int? deleted,
  }) => db.customStatement(
    'INSERT INTO long_term_goals (owner_ref, id, horizon, title, '
    'description, target_date, linked_module, measurable_target, '
    'milestones_json, created_at, updated_at, deleted_at) VALUES '
    "(?, ?, '3Y', ?, 'by hand', '2029-02-03', ?, 'six metres', ?, ?, ?, ?)",
    [owner, id, title, type, milestones, made, made + 5, deleted],
  );

  Future<void> step(
    String goal,
    String id, {
    String day = '2026-03-04',
    double percent = 12.5,
    int made = 1700000000,
    int? deleted,
  }) => db.customStatement(
    'INSERT INTO goal_progress_logs (id, goal_id, date, progress_percent, '
    'created_at, updated_at, deleted_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
    [id, goal, day, percent, made, made + 5, deleted],
  );

  Future<void> run(
    String owner,
    String id, {
    String program = _morning,
    String status = 'active',
    String days = '[1,2]',
    int made = 1700000000,
    int? deleted,
  }) => db.customStatement(
    'INSERT INTO program_enrollments (owner_ref, id, program_id, start_date, '
    'status, completed_days_json, created_at, updated_at, deleted_at) VALUES '
    "(?, ?, ?, '2026-04-05', ?, ?, ?, ?, ?)",
    [owner, id, program, status, days, made, made + 5, deleted],
  );

  List<Object?> ofRun(ProgramEnrollment r) => [
    r.id,
    r.programId,
    '${r.startDate}',
    r.status,
    [...r.completedDays]..sort(),
  ];

  /// Everything the screens and the chat show [owner].
  Future<String> shown(String owner) async {
    signIn(owner);
    final me = OwnerAtWrite.now();
    return jsonEncode([
      // The screen asks for no order of the goals.
      for (final g
          in (await life().getLongTermGoals())
            ..sort((a, b) => a.id.compareTo(b.id)))
        [
          g.id,
          g.horizon,
          g.title,
          g.description,
          g.targetDate,
          g.linkedModule,
          g.measurableTarget,
          g.milestonesJson,
          '${g.createdAt.toUtc()}',
          '${g.updatedAt.toUtc()}',
        ],
      for (final s in await life().getGoalProgress())
        [s.id, s.goalId, '${s.day}', s.percent],
      for (final p in await story().activePlans(me))
        [p.id, for (final s in await story().progressOf(me, p.id)) s.id],
      [for (final r in await programs().activeEnrollments()) ofRun(r)],
      [for (final r in await programs().allEnrollments()) ofRun(r)],
    ]);
  }

  Future<List<String>> titles() async => [
    for (final g in await life().getLongTermGoals()) g.title,
  ];

  LifePlanStoryWrite write(String recordId) => LifePlanStoryWrite(
    gate: gate,
    owner: OwnerAtWrite.now(),
    key: 'story-${told++}',
    storyRecordId: recordId,
    source: WriteSource.chat,
    occurredAt: DateTime.utc(2026, 9, 9),
  );
  final now = DateTime.utc(2026, 9, 9, 10);

  Future<WriteResult> plan(String told, String title) => story().writePlan(
    write(told),
    type: 'vision',
    title: title,
    keyOf: (t) => t.toLowerCase(),
    horizon: '1Y',
    targetDate: '2027-09-09',
    now: now,
  );
  Future<WriteResult> progress(String told, String goalId, double percent) =>
      story().writeProgress(
        write(told),
        goalId: goalId,
        percent: percent,
        day: '2026-09-09',
        now: now,
      );
  Future<WriteResult> amendStep(String id, double percent, String day) =>
      story().amendProgress(write(id), percent: percent, day: day, now: now);

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    dir = await Directory.systemTemp.createTemp('single_store_plans_');
    ScopeService.setCurrentUserId(null);
    await HiveService.initForTesting(
      dir.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    gate = DriftJournaledWriter(
      db,
      families: {
        ...writeFamilies(db),
        for (final f in lifePlanFamilies(db)) f.kind: f,
      },
    );
    JournaledWriters.current = gate;
    await programs().seedDefaultsIfEmpty();
  });

  tearDown(() async {
    JournaledWriters.current = null;
    ScopeService.setCurrentUserId(null);
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    await dir.delete(recursive: true);
  });

  /// The phone of two accounts and a later guest; the first one is [_a].
  Future<void> twoAccounts() async {
    await use(_a);
    await goal(_a, _uuid, milestones: '[{"title":"keel","date":null}]');
    await goal(
      _a,
      'life_plan:story:1',
      title: 'degree',
      type: 'education',
      made: 1700000100,
    );
    await goal(
      _a,
      'g-move',
      title: 'walking',
      type: 'health',
      made: 1700000200,
    );
    await goal(_a, 'g-gone', title: 'of the gone', deleted: 1700000900);
    await goal(_b, 'g-b', title: 'theirs');
    await goal(_guest, 'g-g', title: 'of a guest');
    await step(_uuid, 's-1');
    await step(_uuid, 's-2', day: '2026-05-06', percent: 40);
    // Two of one day: the one made later counts as the later one.
    await step(_uuid, 's-3', day: '2026-05-06', percent: 45, made: 1700000300);
    await step(_uuid, 's-away', percent: 99, deleted: 1700000900);
    await step('life_plan:story:1', 's-4', day: '2026-04-01', percent: 5);
    await step('g-gone', 's-5', percent: 77, made: 1690000000);
    await step('g-b', 's-b', percent: 66);
    await run(_a, 'r-1');
    await run(_a, 'r-2', status: 'completed', made: 1690000000);
    await run(_a, 'r-3', program: _sleep, status: 'paused', made: 1700000400);
    await run(_a, 'r-gone', program: _sleep, deleted: 1700000900);
    await run(_b, 'r-b', days: '[7]');
    signIn(_a);
  }

  group('handover', () {
    setUp(twoAccounts);

    test('each owner sees the same goals, steps and runs before and after; no '
        'old row and no program of the catalogue is touched', () async {
      final owners = [_a, _b, _guest];
      final before = {for (final o in owners) o: await shown(o)};
      for (final word in ['keel', 'degree', 's-5', 'r-3']) {
        expect(before[_a], contains(word));
      }
      final old = await oldTables();
      for (final o in owners) {
        await moved(o);
        for (final other in owners) {
          expect(await shown(other), before[other], reason: '$o: $other');
        }
      }
      expect(await oldTables(), old);
      expect(
        {
          for (final o in owners)
            o: [for (final r in await records(o)) r['form']],
        },
        {
          _a: hasLength(4 + 6 + 4),
          _b: ['life_goal', 'goal_progress', 'programme_run'],
          _guest: ['life_goal'],
        },
      );
      expect(
        {
          for (final r in await records())
            if (r['form'] == 'goal_progress') r['natural_key'],
        },
        hasLength(5),
        reason: 'goal and day; steps of one day share theirs',
      );
    });

    test('one damaged step keeps the whole family on the old store', () async {
      await db.customStatement(
        "UPDATE goal_progress_logs SET date = '2026-5-6' WHERE id = 's-3'",
      );
      final before = await shown(_a);
      final o = await move(_a);
      expect(o.step, LegacyHandoverStep.refused, reason: o.reason);
      expect(await records(), isEmpty);
      expect(await shown(_a), before);
      await moved(_b);
    });

    test('a cut at every table and at the mark leaves all as it was; the next '
        'try is whole', () async {
      final before = await shown(_a);
      for (final (table, cond) in [
        ('records', "NEW.form = 'life_goal'"),
        ('records', "NEW.form = 'goal_progress'"),
        ('records', "NEW.source_ref LIKE '%r-3%'"),
        ('legacy_copy_runs', "NEW.name = 'on'"),
      ]) {
        await db.customStatement(
          'CREATE TRIGGER cut BEFORE INSERT ON $table WHEN $cond '
          "BEGIN SELECT RAISE(ABORT, 'cut'); END",
        );
        await expectLater(move(_a), throwsA(anything), reason: cond);
        await db.customStatement('DROP TRIGGER cut');
        expect(await records(), isEmpty, reason: cond);
        expect(await SingleStoreMarks.isOn(db, _a, _family), isFalse);
        expect(await shown(_a), before, reason: cond);
      }
      await moved(_a);
      expect(await shown(_a), before);
    });

    for (final (what, make) in <(String, Future<void> Function())>[
      ('a goal', () => goal('', 'g-old', title: 'attic')),
      ('a run', () => run('', 'r-old', program: _sleep)),
    ]) {
      test('$what without a named owner holds the family back, until the '
          'first account has it', () async {
        await make();
        expect((await move(_a)).step, LegacyHandoverStep.refused);
        expect(await records(), isEmpty);
        await use(_a);
        final before = await shown(_a);
        expect(before, contains('-old'));
        await moved(_a);
        expect(await shown(_a), before);
      });
    }

    test('way back before the first write: the old store as it was, and a '
        'second handover is equal', () async {
      final before = await shown(_a);
      await moved(_a);
      expect((await back(_a)).step, LegacyHandoverStep.rolledBack);
      expect(await records(_a), isEmpty);
      expect(await shown(_a), before);
      await programs().markDayCompleted('r-1', 9);
      final changed = await shown(_a);
      expect(changed, isNot(before));
      await moved(_a);
      expect(await shown(_a), changed);
    });

    for (final (what, go) in <(String, Future<void> Function())>[
      ('a new plan', () async => plan('story:n', 'garden')),
      ('a changed step', () async => amendStep('s-1', 13, '2026-03-04')),
      ('a day of a run', () => programs().markDayCompleted('r-1', 3)),
    ]) {
      test('way back after $what: refused, nothing is lost', () async {
        await moved(_a);
        signIn(_a);
        await go();
        final was = (await records(_a), await shown(_a)).toString();
        expect((await back(_a)).step, LegacyHandoverStep.refused);
        expect((await records(_a), await shown(_a)).toString(), was);
      });
    }
  });

  for (final (name, on) in [('old tables', false), ('record store', true)]) {
    group('in the $name', () {
      late String old;
      setUp(() async {
        await twoAccounts();
        if (on) await moved(_a);
        signIn(_a);
        old = await oldTables();
      });

      Future<void> untouched() async => on
          ? expect(await oldTables(), old, reason: 'the old writer is stopped')
          : expect(await records(), isEmpty);

      test('goals: the screen lists and adds; the chat adds, corrects and '
          'removes; order and values are the same', () async {
        expect(await titles(), ['boat', 'degree', 'walking']);
        await LifeWriteRepositoryImpl(db).insertLongTermGoal(
          LongTermGoal(
            id: 'g-new',
            horizon: '5Y',
            title: 'orchard',
            description: 'ten trees',
            targetDate: '2031-01-01',
            linkedModule: 'life',
            milestonesJson: '[]',
            createdAt: now,
            updatedAt: now,
          ),
        );
        expect(await titles(), ['boat', 'degree', 'walking', 'orchard']);
        final added = (await life().getLongTermGoals()).last;
        expect(
          (added.id, added.horizon, added.description, added.milestonesJson),
          ('g-new', '5Y', 'ten trees', '[]'),
        );
        expect(added.createdAt.toUtc(), now);

        expect((await plan('story:n', 'Boat')).error, 'exists');
        expect((await plan('story:n', 'garden')).ok, isTrue);
        final id = lifePlanIdOf('story:n');
        final me = OwnerAtWrite.now();
        // A goal of another area is no plan of the chat.
        expect(
          [for (final p in await story().activePlans(me)) p.title],
          ['boat', 'degree', 'garden'],
        );
        final amended = await story().amendPlan(
          write(id),
          type: 'project',
          title: 'big garden',
          keyOf: (t) => t,
          horizon: '3Y',
          targetDateFrom: (made) => '${made.toUtc().year + 3}-01-01',
          now: now.add(const Duration(minutes: 1)),
        );
        expect(amended.ok, isTrue, reason: '$amended');
        final g = (await story().activePlans(me)).last;
        expect(
          (g.title, g.description, g.linkedModule, g.horizon, g.targetDate),
          ('big garden', 'big garden', 'project', '3Y', '2029-01-01'),
        );
        expect((await story().removePlan(write(id), now: now)).ok, isTrue);
        expect((await story().removePlan(write(id), now: now)).error, 'gone');
        expect(await titles(), ['boat', 'degree', 'walking', 'orchard']);
        await untouched();
      });

      test('steps: newest day first on the screen, oldest first in the chat; '
          'added, corrected and removed', () async {
        final me = OwnerAtWrite.now();
        Future<List<String>> screen() async => [
          for (final s in await life().getGoalProgress()) s.id,
        ];
        Future<List<String>> chat(String goal) async => [
          for (final s in await story().progressOf(me, goal)) s.id,
        ];
        expect(await screen(), ['s-3', 's-2', 's-4', 's-1', 's-5']);
        expect(await chat(_uuid), ['s-1', 's-2', 's-3']);
        expect((await progress('story:s', _uuid, 50)).ok, isTrue);
        final id = lifePlanProgressIdOf('story:s');
        expect(await screen(), [id, 's-3', 's-2', 's-4', 's-1', 's-5']);
        expect(await chat(_uuid), ['s-1', 's-2', 's-3', id]);
        expect((await amendStep(id, 55, '2026-01-01')).ok, isTrue);
        expect(await chat(_uuid), [id, 's-1', 's-2', 's-3']);
        final s = (await story().standingStep(me, id))!;
        expect((s.step.progressPercent, s.plan.title), (55, 'boat'));
        if (on) {
          expect(
            (await records(_a)).last['natural_key'],
            contains('2026-01-01'),
          );
        }
        expect((await story().removeProgress(write(id), now: now)).ok, isTrue);
        expect(await chat(_uuid), ['s-1', 's-2', 's-3']);
        expect(await story().standingStep(me, id), isNull);
        expect((await amendStep(id, 1, '2026-01-01')).error, 'gone');
        // Of a goal that is gone, or none of the chat's, nothing is taken.
        for (final of in ['g-gone', 'g-move', 'none']) {
          expect((await progress('story:x', of, 1)).error, 'gone');
        }
        expect(await story().standingStep(me, 's-5'), isNull);
        await untouched();
      });

      test('runs: started once, days, pause, resumed, given up, started '
          'anew', () async {
        final p = programs();
        Future<List<String>> having(bool active) async => [
          for (final r
              in await (active ? p.activeEnrollments() : p.allEnrollments()))
            r.id,
        ];
        expect(await having(true), ['r-1']);
        expect(await having(false), ['r-3', 'r-1', 'r-2']);
        expect(await p.enroll(_morning), 'r-1');
        await p.markDayCompleted('r-1', 5);
        expect((await p.activeEnrollments()).single.completedDays, {1, 2, 5});
        final id = await p.enroll(_sleep);
        expect(await having(true), [id, 'r-1']);
        await p.pauseEnrollment(id);
        expect(await having(true), ['r-1']);
        await p.resumeEnrollment(id);
        expect(await having(true), [id, 'r-1']);
        await p.abandonEnrollment(id);
        final again = await p.restart(_morning);
        expect(await having(true), [again]);
        final runs = {for (final r in await p.allEnrollments()) r.id: r.status};
        expect(runs, {
          id: 'abandoned',
          again: 'active',
          'r-3': 'paused',
          'r-1': 'completed',
          'r-2': 'completed',
        });
        await untouched();
      });

      test('what is somebody else\'s, or not there, is refused and changes '
          'nothing', () async {
        final was = (await oldTables(), await records()).toString();
        final me = OwnerAtWrite.now();
        expect(await story().progressOf(me, 'g-b'), isEmpty);
        expect(await story().standingStep(me, 's-b'), isNull);
        for (final id in ['g-b', 'g-g', 'none']) {
          expect((await progress('story:x', id, 1)).ok, isFalse);
          expect((await story().removePlan(write(id), now: now)).ok, isFalse);
        }
        for (final id in ['s-b', 'none']) {
          expect((await amendStep(id, 1, '2026-01-01')).ok, isFalse);
          expect(
            (await story().removeProgress(write(id), now: now)).ok,
            isFalse,
          );
        }
        for (final id in ['r-b', 'none']) {
          await programs().markDayCompleted(id, 1);
          await programs().abandonEnrollment(id);
        }
        expect((await oldTables(), await records()).toString(), was);
      });

      test('undo of every write, newest first', () async {
        final p = programs();
        final states = [await shown(_a)];
        final undo = <String>[];
        for (final go in <Future<void> Function()>[
          () async => plan('story:n', 'garden'),
          () async => progress('story:s', lifePlanIdOf('story:n'), 50),
          () async =>
              amendStep(lifePlanProgressIdOf('story:s'), 55, '2026-01-01'),
          () async => story().removeProgress(write('s-2'), now: now),
          () async => story().removePlan(write(_uuid), now: now),
          () => p.markDayCompleted('r-1', 5),
          () async => p.restart(_morning),
          () async => p.enroll(_sleep),
          () => p.abandonEnrollment('r-3'),
        ]) {
          await go();
          states.add(await shown(_a));
          expect(states.last, isNot(states[states.length - 2]));
          undo.add(await lastJournal());
        }
        states.removeLast();
        for (final id in undo.reversed) {
          final u = await gate.undo(id, ownerRef: _a);
          expect(u.ok, isTrue, reason: '$u');
          expect(await shown(_a), states.removeLast());
        }
        await untouched();
      });

      test('a plan with a step told after it is not taken back; the steps '
          'come back with a removed plan', () async {
        await plan('story:n', 'garden');
        final made = await lastJournal();
        await progress('story:s', lifePlanIdOf('story:n'), 50);
        final was = await shown(_a);
        expect((await gate.undo(made, ownerRef: _a)).ok, isFalse);
        expect(await shown(_a), was);
      });

      test('the search has each standing row once, a step by the name of its '
          'goal; none of a goal that is gone', () async {
        final source = WithOldRecords(
          DatabaseSearchRecordSource(db),
          old: () => OldTablesSearchSource(db),
        );
        Future<int> having(String word) async => [
          for (final r in await source.recordsOf(_a))
            if (r.payload.contains(word)) r,
        ].length;
        for (final (word, n) in [
          ('boat', 1 + 3),
          ('keel', 1),
          ('degree', 1 + 1),
          ('walking', 1),
          ('of the gone', 0),
          ('theirs', 0),
          ('of a guest', 0),
          (_morning, 2),
        ]) {
          expect(await having(word), n, reason: word);
        }
        await plan('story:n', 'zither');
        await progress('story:s', lifePlanIdOf('story:n'), 50);
        expect(await having('zither'), 2);
        await story().removePlan(write(_uuid), now: now);
        expect(await having('boat'), 0);
      });

      test('a file of all records holds every row once; so does the '
          'PDF', () async {
        await plan('story:n', 'zither');
        final z = await FullExportService(
          databases: {'app_database': db},
          appVersion: 'test',
          financeScope: FinanceExportOwnerScope.capture,
        ).buildZip();
        final files = ZipDecoder().decodeBytes(z);
        List<Object?> rows(String t) {
          final j = jsonDecode(
            utf8.decode(files.findFile('db/$t.json')!.content as List<int>),
          );
          return j is List ? j : (j as Map).values.whereType<List>().first;
        }

        expect(rows('long_term_goals'), hasLength(5));
        expect(rows('goal_progress_logs'), hasLength(6));
        expect(rows('program_enrollments'), hasLength(4));
        for (final t in _tables) {
          expect(jsonEncode(rows(t)), isNot(contains('theirs')));
          expect(jsonEncode(rows(t)), isNot(contains('r-b')));
        }
        final pdf = const RecordsPdfService().read(z);
        for (final word in ['degree', 'walking', 'zither']) {
          expect(
            [
              for (final k in pdf.kinds)
                for (final e in k.entries)
                  if (e.fields.any((f) => f.$2 == word)) k.kind,
            ],
            isNotEmpty,
            reason: word,
          );
        }
        int printed(String kind) => pdf.kinds
            .where((k) => k.kind == kind)
            .fold(0, (n, k) => n + k.entries.length);
        expect(printed('long_term_goals'), 5);
        expect(printed('goal_progress_logs'), 6);
        expect(printed('program_enrollments'), 4);
        expect(printed('records'), 0);
      });

      test('erasing the account takes its rows, records and mark, nobody '
          'else\'s', () async {
        await moved(_b);
        final theirs = (
          await records(_b),
          await shown(_b),
          await shown(_guest),
        ).toString();
        signIn(_a);
        await OwnedRows.deleteOf(db, ScopeService.currentScope());
        expect(await records(_a), isEmpty);
        expect(await SingleStoreMarks.isOn(db, _a, _family), isFalse);
        expect(await titles(), isEmpty);
        expect(await programs().allEnrollments(), isEmpty);
        expect(await oldTables(), isNot(contains(_uuid)));
        expect(
          (await records(_b), await shown(_b), await shown(_guest)).toString(),
          theirs,
        );
        expect(await programs().listAllPrograms(), hasLength(3));
      });
    });
  }

  /// [text] with the id the goal without one has now read as none again.
  Future<String> asUnnamed(String title, String text) async {
    final id =
        (await all(
              "SELECT id FROM long_term_goals WHERE title = '$title'",
            )).single['id']!
            as String;
    return id.isEmpty ? text : text.replaceAll(id, '');
  }

  test('the goal 1.6.1 saved without an id gets one of its own and moves with '
      'its steps, once, also after a cut, a change and a way back', () async {
    await goal(_a, '');
    await goal(_a, 'later', title: 'house', made: 99999999999);
    await step('', _uuid);
    await step('', 'step-2', day: '2026-03-05');
    await run(_a, 'run-1');
    final sources = [
      for (final t in db.allTables)
        if (legacyDriftEntry(t.actualTableName) case final e?
            when e.outcome != LegacyOutcome.exempt)
          DriftTableCopySource(db, t.actualTableName, e),
    ];
    Future<String> idNow() async =>
        (await all(
              "SELECT id FROM long_term_goals WHERE title <> 'house'",
            )).single['id']!
            as String;
    // The app is closed in the middle of the copy, then started again.
    await expectLater(
      LegacyCopier(
        db,
        cutAt: (_, _, _) => throw StateError('cut'),
      ).run(sources),
      throwsStateError,
    );
    expect((await move(_a)).step, LegacyHandoverStep.refused);
    expect(await records(), isEmpty);
    await LegacyCopier(db).run(sources);
    final unnamed = await shown(_a), old = await oldTables();
    // Cut at every write while the goal gets its id, also when the goal or
    // its steps have it already: all stay as they were, no step without its
    // goal, and the next run does the whole.
    for (final (table, cond) in [
      ('goal_progress_logs', "OLD.id = '$_uuid'"),
      ('goal_progress_logs', "OLD.id = 'step-2'"),
      ('long_term_goals', "OLD.id = ''"),
      ('legacy_holds', "OLD.source_ref = 'drift/long_term_goals/[\"\"]'"),
    ]) {
      await db.customStatement(
        'CREATE TRIGGER cut AFTER UPDATE ON $table WHEN $cond '
        "BEGIN SELECT RAISE(ABORT, 'cut'); END",
      );
      await expectLater(move(_a), throwsA(anything), reason: cond);
      await db.customStatement('DROP TRIGGER cut');
      expect(await oldTables(), old, reason: cond);
      expect(await shown(_a), unnamed, reason: cond);
    }
    // Refused after that (a goal made in the future): the id stays for good,
    // and nothing else of any old row changed.
    expect((await move(_a)).step, LegacyHandoverStep.refused);
    expect(await records(), isEmpty);
    final id = await idNow();
    expect(id, matches(RegExp(r'^[0-9a-f-]{36}$')));
    expect(await asUnnamed('boat', await oldTables()), old);
    expect(await asUnnamed('boat', await shown(_a)), unnamed);
    for (final s in [_uuid, 'step-2']) {
      expect(await shown(_a), contains('"$s","$id"'), reason: 'its step');
    }
    await db.customStatement(
      "UPDATE long_term_goals SET created_at = 1700000001 WHERE id = 'later'",
    );
    // Changed between two tries: still the same goal.
    await db.customStatement(
      "UPDATE long_term_goals SET title = 'ship' WHERE id = '$id'",
    );
    final before = await shown(_a);
    await moved(_a);

    // One record for each row, whatever was tried before.
    Future<List<Object?>> refs() async => [
      for (final r in await records(_a)) r['source_ref'],
    ];
    final once = [
      'drift/long_term_goals/["later"]',
      'drift/long_term_goals/["$id"]',
      'drift/goal_progress_logs/["$_uuid"]',
      'drift/goal_progress_logs/["step-2"]',
      'drift/program_enrollments/["run-1"]',
    ];
    expect(await refs(), unorderedEquals(once));
    expect(await shown(_a), before);

    // The way back and a second handover make no second one either.
    expect((await back(_a)).step, LegacyHandoverStep.rolledBack);
    expect(await shown(_a), before);
    await moved(_a);
    expect(await refs(), unorderedEquals(once));
    expect(await shown(_a), before);
    expect(await idNow(), id);
  });

  test('a goal without an id of somebody else waits for their own '
      'handover', () async {
    await goal(_b, '', title: 'theirs');
    await goal(_a, 'g');
    final old = await oldTables();
    await moved(_a);
    expect(await oldTables(), old);
    await moved(_b);
    signIn(_a);
    expect(await titles(), ['boat']);
    signIn(_b);
    expect(await titles(), ['theirs']);
  });

  test('two phones of one account, each with its own goal without an id: two '
      'goals, and both fit on one phone with their steps', () async {
    Future<List<Map<String, Object?>>> phone(String title, String s) async {
      signIn(_a);
      await goal(_a, '', title: title);
      await step('', s);
      await moved(_a);
      return records(_a);
    }

    RecordVersion version(Map<String, Object?> r, String device) =>
        RecordVersion(
          id: r['id']! as String,
          form: r['form']! as String,
          kind: r['kind']! as String,
          kindVersion: r['kind_version']! as int,
          sourceRef: r['source_ref']! as String,
          naturalKey: r['natural_key'] as String?,
          occurredAt: r['occurred_at']! as int,
          recordedAt: r['recorded_at']! as int,
          localDay: r['local_day']! as String,
          utcOffsetMinutes: 0,
          source: r['source']! as String,
          updatedAt: 1,
          deviceId: device,
          payload: jsonDecode(r['payload']! as String) as Map<String, Object?>,
        );

    final one = await phone('sail', 'step-1');
    await db.close();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final two = await phone('house', 'step-2');
    // Made in the same second, steps of the same day: still two and two.
    for (final x in one) {
      for (final y in two) {
        final (a, b) = (version(x, 'p1'), version(y, 'p2'));
        expect(sameThing(a, b), isFalse, reason: '${x['source_ref']}');
        final d = decideTwins(a, b, const RecordStamp(nowMs: 9, deviceId: 'x'));
        expect(d.deletions, isEmpty);
      }
    }
    for (final r in one) {
      await db.customStatement(
        'INSERT INTO records (${r.keys.join(', ')}) '
        'VALUES (${List.filled(r.length, '?').join(', ')})',
        r.values.toList(),
      );
    }
    signIn(_a);
    final me = OwnerAtWrite.now();
    expect(
      {
        for (final g in await life().getLongTermGoals())
          g.title: [for (final s in await story().progressOf(me, g.id)) s.id],
      },
      {
        'sail': ['step-1'],
        'house': ['step-2'],
      },
    );
  });

  test('writes from before the handover are undone after it, in the store '
      'that counts now', () async {
    await twoAccounts();
    final start = await shown(_a);
    final undo = <String>[];
    for (final go in <Future<void> Function()>[
      () async => plan('story:n', 'garden'),
      () async => progress('story:s', lifePlanIdOf('story:n'), 50),
      () async => story().removePlan(write('life_plan:story:1'), now: now),
      () async => story().removeProgress(write('s-1'), now: now),
      () async => programs().restart(_morning),
      () async => programs().enroll(_sleep),
    ]) {
      await go();
      undo.add(await lastJournal());
    }
    await moved(_a);
    signIn(_a);
    final old = await oldTables();
    for (final id in undo.reversed) {
      final u = await gate.undo(id, ownerRef: _a);
      expect(u.ok, isTrue, reason: '$u');
    }
    expect(await shown(_a), start);
    expect(await oldTables(), old);
  });

  test('a step is only written beside a record of its goal', () async {
    await twoAccounts();
    await moved(_a);
    await moved(_b);
    final rows = SingleStoreRows(db, db.goalProgressLogs);
    GoalProgressLogsCompanion at(String of) => GoalProgressLogsCompanion.insert(
      id: 's-new',
      goalId: of,
      date: '2026-01-02',
      progressPercent: 1,
      createdAt: now,
      updatedAt: now,
    );
    final before = await records();
    for (final of in ['g-b', 'g-g', 'none']) {
      await expectLater(
        rows.insert(_a, at(of)),
        throwsA(isA<SingleStoreRefused>()),
        reason: of,
      );
      await expectLater(
        rows.update(_a, 's-1', GoalProgressLogsCompanion(goalId: Value(of))),
        throwsA(isA<SingleStoreRefused>()),
        reason: of,
      );
    }
    expect(await records(), before);
  });

  group('a guest before the first account', () {
    /// Handed over empty, then the guest saves: only records.
    Future<void> asGuest() async {
      await use(_guest);
      await moved(_guest);
      await plan('story:n', 'kite');
      await progress('story:s', lifePlanIdOf('story:n'), 50);
      await programs().enroll(_morning);
      expect(jsonDecode(await oldTables()), everyElement(isEmpty));
    }

    test('with plans in the old tables is not handed over; they become the '
        'account\'s and then move', () async {
      await use(_guest);
      await plan('story:n', 'kite');
      await programs().enroll(_morning);
      expect((await move(_guest)).step, LegacyHandoverStep.refused);
      final before = await shown(_guest);
      await use(_a);
      expect(await shown(_a), before);
      await moved(_a);
      expect(await shown(_a), before);
      expect(await shown(_guest), '[[],[]]');
    });

    test('the records become the first account\'s, every value kept, with the '
        'undo data; a later guest and a second account have none', () async {
      await asGuest();
      final before = await shown(_guest);
      final was = await records(_guest);
      await use(_a);
      expect(await shown(_a), before);
      expect(await records(_a), [
        for (final r in was) {...r, 'owner_ref': _a},
      ]);
      // The plan, its step and the program, named by its id.
      final emptied = await DriftWriteJournalStore(db).eraseTracesOf(
        {_guest},
        (rows) => MovedRecords(
          db,
          (_, _) async => const {},
          () => const [],
        ).rowsOf('user-a', rows),
      );
      expect(emptied, 3);
      for (final o in [_b, _guest]) {
        await use(o);
        expect(await shown(o), '[[],[]]', reason: o);
      }
      await programs().enroll(_morning);
      await moved(_guest);
      await use(_a);
      expect(await shown(_a), before);
    });

    test('a goal without an id the account has in the old tables comes along '
        'with one of its own', () async {
      await asGuest();
      await goal(_a, '', title: 'sail');
      await step('', 's-old');
      await use(_a);
      expect(await titles(), unorderedEquals(['kite', 'sail']));
      final sail = (await life().getLongTermGoals()).singleWhere(
        (g) => g.title == 'sail',
      );
      expect(sail.id, hasLength(36));
      final steps = await story().progressOf(OwnerAtWrite.now(), sail.id);
      expect([for (final s in steps) s.id], ['s-old']);
    });

    test('the move fails at every start: the next guest sees nothing of the '
        'earlier one, and the account gets only the earlier ones '
        'later', () async {
      await asGuest();
      final before = await shown(_guest);
      final was = await records(_guest);
      await goal(_a, 'g-bad', title: 'damaged');
      await db.customStatement('UPDATE long_term_goals SET created_at = -5');
      for (var start = 0; start < 2; start++) {
        await use(_a);
        expect(await titles(), ['damaged']);
        expect(await programs().allEnrollments(), isEmpty);
        await use(_guest);
        if (start == 0) {
          expect(await shown(_guest), '[[],[]]');
          expect((await move(_guest)).step, LegacyHandoverStep.refused);
          // The same program: a run of their own.
          await plan('story:m', 'later');
          await programs().enroll(_morning);
        }
        expect(await titles(), ['later']);
        expect(await programs().activeEnrollments(), hasLength(1));
        expect(await records(_guest), was);
      }
      final later = await shown(_guest);
      await db.customStatement(
        "DELETE FROM long_term_goals WHERE id = 'g-bad'",
      );
      await use(_a);
      expect(await shown(_a), before);
      await use(_guest);
      expect(await shown(_guest), later);
    });
  });
}
