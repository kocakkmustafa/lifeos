// L2-042: routine, education and asset writers behind the write gate
// (contract requests/L2-038.md section 6). In-memory SQLite; synthetic values
// only.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/education_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/models/education/course.dart';
import 'package:lifeos/domain/models/education/education_profile.dart';
import 'package:lifeos/domain/models/education/study_daily_log.dart';
import 'package:lifeos/domain/models/education/study_program.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/onboarding/domain/onboarding_v2_seeder.dart';
import 'package:lifeos/features/templates/data/template_registry.dart';

const _secret = 'zz-secret-zz';
const _a = 'synthetic-a';
const _b = 'synthetic-b';

late AppDatabase db;

const _tables = [
  'routines',
  'routine_logs',
  'program_enrollments',
  'physical_assets',
  'asset_maintenance_records',
  'asset_reminders',
  'courses',
  'study_daily_logs',
  'study_programs',
  'education_profiles',
  'health_daily_logs',
];

Future<List<Map<String, Object?>>> _rows(
  String table, [
  String where = '',
]) async => [
  for (final r in await db.customSelect('SELECT * FROM $table $where').get())
    r.data,
];

/// Every row of every table of the family.
Future<Map<String, List<Map<String, Object?>>>> _snapshot() async => {
  for (final t in _tables) t: await _rows(t, 'ORDER BY rowid'),
};

Future<List<Map<String, Object?>>> _journal() =>
    _rows('write_journals', 'ORDER BY ts, rowid');

DriftJournaledWriter _bind({void Function(TxStep)? cut}) {
  final g = DriftJournaledWriter(db, families: writeFamilies(db), cutAt: cut);
  JournaledWriters.current = g;
  return g;
}

String _owner([String scope = _a]) => FinanceOwnerRefs.forScope(scope);

void _plainColumnsClean(Map<String, Object?> r) {
  for (final e in r.entries) {
    if (e.key == 'inverse_enc') continue;
    expect('${e.value}', isNot(contains(_secret)), reason: e.key);
  }
}

/// Repositories of the family over [db].
class _Repos {
  _Repos()
    : routines = RoutineRepository(db),
      programs = ProgramsRepository(db),
      assets = AssetsRepository(db),
      courses = CoursesRepository(db),
      studyLog = StudyLogService(db),
      studyPlan = StudyPlanService(db),
      education = EducationWriteRepositoryImpl(db),
      seeder = OnboardingV2Seeder(RoutineRepository(db), db);
  final RoutineRepository routines;
  final ProgramsRepository programs;
  final AssetsRepository assets;
  final CoursesRepository courses;
  final StudyLogService studyLog;
  final StudyPlanService studyPlan;
  final EducationWriteRepositoryImpl education;
  final OnboardingV2Seeder seeder;
}

/// One writer call of the family: [prepare] runs without a gate (rows the
/// call needs), [act] is the call under test.
class _Case {
  const _Case(this.name, this.kind, this.op, this.prepare, this.act);
  final String name;
  final String kind;
  final String op;
  final Future<Map<String, String>> Function(_Repos r) prepare;
  final Future<void> Function(_Repos r, Map<String, String> ctx) act;
}

const _program = 'seed.sleep-reset-7';

Future<Map<String, String>> _none(_Repos r) async => {};

Future<Map<String, String>> _routine(_Repos r) async {
  final id = await r.routines.createCustom(
    name: 'r',
    moduleType: 'life',
    frequency: 'daily',
  );
  // A log points at the routine: its undo must still put the row back.
  await r.routines.markCompleted(id, DateTime(2026, 12, 1));
  return {'routine': id};
}

Future<Map<String, String>> _asset(_Repos r) async {
  final asset = await r.assets.upsertAsset(name: 'car', kind: 'vehicle');
  final record = await r.assets.insertRecord(
    assetId: asset,
    type: 'service',
    date: DateTime(2026, 12, 1),
  );
  final reminder = await r.assets.upsertReminder(
    assetId: asset,
    kind: 'oil_change',
    dueDate: '2027-01-01',
  );
  return {'asset': asset, 'record': record, 'reminder': reminder};
}

Future<Map<String, String>> _course(_Repos r) async {
  final id = await r.courses.upsertCourse(
    name: 'c',
    type: 'self_study',
    startDate: '2026-12-01',
  );
  // A log points at the course: its undo must still put the row back.
  expect(await r.studyLog.logStudy(minutes: 5, courseId: id), isTrue);
  return {'course': id};
}

Future<Map<String, String>> _run(_Repos r) async {
  await r.programs.seedDefaultsIfEmpty();
  return {'run': await r.programs.enroll(_program)};
}

final _cases = <_Case>[
  _Case('routine create', Kinds042.routine, 'create', _none, (r, _) async {
    await r.routines.createCustom(
      name: _secret,
      moduleType: 'life',
      frequency: 'daily',
    );
  }),
  _Case('routine from a template', Kinds042.routine, 'create', _none, (
    r,
    _,
  ) async {
    expect(
      await r.routines.ensureFromTemplate(
        TemplateRegistry.byId('tiny_habits')!,
      ),
      isTrue,
    );
  }),
  _Case('routine change', Kinds042.routine, 'update', _routine, (r, c) async {
    await r.routines.update(c['routine']!, name: _secret);
  }),
  _Case('routine delete', Kinds042.routine, 'delete', _routine, (r, c) async {
    await r.routines.softDelete(c['routine']!);
  }),
  _Case('routine done', Kinds042.routineLog, 'create', _routine, (r, c) async {
    await r.routines.markCompleted(
      c['routine']!,
      DateTime(2026, 12, 2),
      note: _secret,
    );
  }),
  _Case('routine skipped', Kinds042.routineLog, 'create', _routine, (
    r,
    c,
  ) async {
    await r.routines.markSkipped(
      c['routine']!,
      DateTime(2026, 12, 2),
      note: _secret,
    );
  }),
  _Case(
    'program start',
    Kinds042.programRuns,
    'create',
    (r) async {
      await r.programs.seedDefaultsIfEmpty();
      return {};
    },
    (r, _) async {
      await r.programs.enroll(_program);
    },
  ),
  _Case('program day done', Kinds042.programRuns, 'update', _run, (r, c) async {
    await r.programs.markDayCompleted(c['run']!, 2);
  }),
  _Case('program restart', Kinds042.programRuns, 'update', _run, (r, c) async {
    await r.programs.restart(_program);
  }),
  _Case('program pause', Kinds042.programRuns, 'update', _run, (r, c) async {
    await r.programs.pauseEnrollment(c['run']!);
  }),
  _Case(
    'program resume',
    Kinds042.programRuns,
    'update',
    (r) async {
      final c = await _run(r);
      await r.programs.pauseEnrollment(c['run']!);
      return c;
    },
    (r, c) async {
      await r.programs.resumeEnrollment(c['run']!);
    },
  ),
  _Case('program abandon', Kinds042.programRuns, 'update', _run, (r, c) async {
    await r.programs.abandonEnrollment(c['run']!);
  }),
  _Case('asset create', Kinds042.asset, 'create', _none, (r, _) async {
    await r.assets.upsertAsset(name: _secret, kind: 'vehicle');
  }),
  _Case('asset change', Kinds042.asset, 'update', _asset, (r, c) async {
    await r.assets.upsertAsset(id: c['asset'], name: _secret, kind: 'vehicle');
  }),
  _Case('asset mileage', Kinds042.asset, 'update', _asset, (r, c) async {
    await r.assets.updateMileage(c['asset']!, 1234);
  }),
  _Case('asset delete with its records', Kinds042.asset, 'delete', _asset, (
    r,
    c,
  ) async {
    await r.assets.softDeleteAsset(c['asset']!);
  }),
  _Case('maintenance record', Kinds042.assetRecord, 'create', _asset, (
    r,
    c,
  ) async {
    await r.assets.insertRecord(
      assetId: c['asset']!,
      type: 'fuel',
      date: DateTime(2026, 12, 3),
      note: _secret,
    );
  }),
  _Case('maintenance record delete', Kinds042.assetRecord, 'delete', _asset, (
    r,
    c,
  ) async {
    await r.assets.softDeleteRecord(c['record']!);
  }),
  _Case('maintenance record link', Kinds042.assetRecord, 'update', _asset, (
    r,
    c,
  ) async {
    await r.assets.setRecordFinanceTx(c['record']!, 'tx-1');
  }),
  _Case('reminder create', Kinds042.assetReminder, 'create', _asset, (
    r,
    c,
  ) async {
    await r.assets.upsertReminder(assetId: c['asset']!, title: _secret);
  }),
  _Case('reminder change', Kinds042.assetReminder, 'update', _asset, (
    r,
    c,
  ) async {
    await r.assets.upsertReminder(
      id: c['reminder'],
      assetId: c['asset']!,
      title: _secret,
    );
  }),
  _Case('reminder delete', Kinds042.assetReminder, 'delete', _asset, (
    r,
    c,
  ) async {
    await r.assets.softDeleteReminder(c['reminder']!);
  }),
  _Case('course create', Kinds042.course, 'create', _none, (r, _) async {
    await r.courses.upsertCourse(
      name: _secret,
      type: 'self_study',
      startDate: '2026-12-01',
    );
  }),
  _Case('course change', Kinds042.course, 'update', _course, (r, c) async {
    await r.courses.upsertCourse(
      id: c['course'],
      name: _secret,
      type: 'self_study',
      startDate: '2026-12-01',
    );
  }),
  _Case('course delete', Kinds042.studyCourseStart, 'delete', _course, (
    r,
    c,
  ) async {
    await r.courses.softDeleteCourse(c['course']!);
  }),
  _Case(
    'course named in a study log',
    Kinds042.studyCourseStart,
    'create',
    _none,
    (r, _) async {
      expect(
        await r.studyLog.logStudy(
          minutes: 25,
          courseName: _secret,
          createCourseIfMissing: true,
        ),
        isTrue,
      );
    },
  ),
  _Case('study log', Kinds042.studyLog, 'create', _course, (r, c) async {
    expect(await r.studyLog.logStudy(minutes: 25, courseId: c['course']), true);
  }),
  _Case('weekly plan', Kinds042.studyWeekPlan, 'update', _course, (r, c) async {
    expect(await r.studyPlan.saveWeeklyPlan({c['course']!: 90}), 1);
  }),
  _Case('course from onboarding', Kinds042.course, 'update', _none, (
    r,
    _,
  ) async {
    await r.education.insertCourse(
      Course(
        id: 'course-onb',
        name: _secret,
        type: 'self_study',
        startDate: '2026-12-01',
        createdAt: DateTime.utc(2026, 12, 1),
        updatedAt: DateTime.utc(2026, 12, 1),
      ),
    );
  }),
  _Case(
    'study plan row from onboarding',
    Kinds042.studyProgram,
    'update',
    _course,
    (r, c) async {
      await r.education.insertStudyProgram(
        StudyProgram(
          id: 'sp-1',
          courseId: c['course']!,
          scheduledDay: 'mon',
          plannedMinutes: 30,
          createdAt: DateTime.utc(2026, 12, 1),
          updatedAt: DateTime.utc(2026, 12, 1),
        ),
      );
    },
  ),
  _Case('study log from onboarding', Kinds042.studyLog, 'create', _course, (
    r,
    c,
  ) async {
    await r.education.insertStudyDailyLog(
      StudyDailyLog(
        id: 'sl-1',
        date: '2026-12-02',
        courseId: c['course']!,
        minutesStudied: 20,
        completed: true,
        createdAt: DateTime.utc(2026, 12, 2),
        updatedAt: DateTime.utc(2026, 12, 2),
      ),
    );
  }),
  _Case('first water of onboarding', Kinds042.healthDay, 'update', _none, (
    r,
    _,
  ) async {
    await r.seeder.logFirstWater(cups: 2);
  }),
];

void main() {
  late _Repos repos;

  setUp(() {
    ScopeService.setCurrentUserId(_a);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repos = _Repos();
    JournaledWriters.current = null;
  });
  tearDown(() async {
    JournaledWriters.current = null;
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  for (final c in _cases) {
    group(c.name, () {
      test('one applied journal row with the owner, the kind and no value '
          'in a plain column', () async {
        final ctx = await c.prepare(repos);
        final before = (await _journal()).length;
        _bind();
        await c.act(repos, ctx);
        final j = (await _journal()).sublist(before);
        expect(j, hasLength(1));
        final r = j.single;
        expect(r['status'], 'applied');
        expect(r['owner_ref'], _owner());
        expect(r['kind'], c.kind);
        expect(r['op'], c.op);
        expect(r['source'], 'ui');
        expect(r['undo_of'], isNull);
        _plainColumnsClean(r);
      });

      for (final step in [TxStep.afterApply, TxStep.afterJournal]) {
        test('a cut at ${step.name} leaves every table as it was and no '
            'journal row', () async {
          final ctx = await c.prepare(repos);
          final before = await _snapshot();
          final journal = await _journal();
          _bind(
            cut: (s) {
              if (s == step) throw StateError('cut');
            },
          );
          await expectLater(c.act(repos, ctx), throwsA(isA<GateWriteFailed>()));
          expect(await _snapshot(), before);
          expect(await _journal(), journal);
        });
      }

      test('undo by the owner puts every row back; another owner and a '
          'second undo change nothing', () async {
        final ctx = await c.prepare(repos);
        final before = await _snapshot();
        final g = _bind();
        await c.act(repos, ctx);
        final id = (await _journal()).last['journal_id']! as String;
        final after = await _snapshot();

        final foreign = await g.undo(id, ownerRef: _owner(_b));
        expect(foreign.status, UndoStatus.foreignOwner);
        expect(await _snapshot(), after);

        final undone = await g.undo(id, ownerRef: _owner());
        expect(undone.status, UndoStatus.undone);
        expect(await _snapshot(), before);
        final u = (await _journal()).last;
        expect(u['undo_of'], id);
        expect(u['owner_ref'], _owner());

        final again = await g.undo(id, ownerRef: _owner());
        expect(again.status, UndoStatus.duplicate);
        expect(await _snapshot(), before);
      });

      test(
        'without a gate it writes the old way, with no journal row',
        () async {
          final ctx = await c.prepare(repos);
          final before = await _snapshot();
          await c.act(repos, ctx);
          expect(await _snapshot(), isNot(before));
          expect(await _journal(), isEmpty);
        },
      );
    });
  }

  group('two accounts', () {
    test('an account switch during a write keeps the row and the journal row '
        'with the owner taken at the start', () async {
      _bind(
        cut: (s) {
          if (s == TxStep.afterRead) ScopeService.setCurrentUserId(_b);
        },
      );
      final id = await repos.routines.createCustom(
        name: 'r',
        moduleType: 'life',
        frequency: 'daily',
      );
      final row = (await _rows('routines')).single;
      expect(row['id'], id);
      expect(row['owner_ref'], _owner(_a));
      expect((await _journal()).single['owner_ref'], _owner(_a));
    });

    test('a switch during a weekly plan writes only the first owner\'s '
        'courses', () async {
      final mine = await repos.courses.upsertCourse(
        name: 'a',
        type: 'self_study',
        startDate: '2026-12-01',
      );
      ScopeService.setCurrentUserId(_b);
      final theirs = await repos.courses.upsertCourse(
        name: 'b',
        type: 'self_study',
        startDate: '2026-12-01',
      );
      ScopeService.setCurrentUserId(_a);
      _bind(
        cut: (s) {
          if (s == TxStep.afterRead) ScopeService.setCurrentUserId(_b);
        },
      );
      expect(await repos.studyPlan.saveWeeklyPlan({mine: 30, theirs: 40}), 1);
      final plan = await _rows('study_programs');
      expect([for (final p in plan) p['course_id']], [mine]);
      expect((await _journal()).single['owner_ref'], _owner(_a));
    });

    test(
      'another account changes nothing of A and leaves no journal row',
      () async {
        final a = await _asset(repos);
        final routine = (await _routine(repos))['routine']!;
        final course = (await _course(repos))['course']!;
        await repos.programs.seedDefaultsIfEmpty();
        final run = await repos.programs.enroll(_program);
        final before = await _snapshot();

        ScopeService.setCurrentUserId(_b);
        _bind();
        await repos.routines.update(routine, name: 'x');
        await repos.routines.softDelete(routine);
        await repos.routines.markCompleted(routine, DateTime(2026, 12, 2));
        await repos.assets.updateMileage(a['asset']!, 9);
        await repos.assets.softDeleteAsset(a['asset']!);
        expect(await repos.assets.softDeleteRecord(a['record']!), isNull);
        await repos.assets.setRecordFinanceTx(a['record']!, 'tx');
        await repos.assets.softDeleteReminder(a['reminder']!);
        await expectLater(
          repos.assets.upsertAsset(id: a['asset'], name: 'x', kind: 'vehicle'),
          throwsA(isA<NotOwnedRecord>()),
        );
        await expectLater(
          repos.assets.insertRecord(
            assetId: a['asset']!,
            type: 'fuel',
            date: DateTime(2026, 12, 3),
          ),
          throwsA(isA<NotOwnedRecord>()),
        );
        await expectLater(
          repos.assets.upsertReminder(id: a['reminder'], assetId: a['asset']!),
          throwsA(isA<NotOwnedRecord>()),
        );
        await expectLater(
          repos.courses.upsertCourse(
            id: course,
            name: 'x',
            type: 'self_study',
            startDate: '2026-12-01',
          ),
          throwsA(isA<NotOwnedRecord>()),
        );
        await repos.courses.softDeleteCourse(course);
        expect(
          await repos.studyLog.logStudy(minutes: 5, courseId: course),
          false,
        );
        expect(await repos.studyPlan.saveWeeklyPlan({course: 30}), 0);
        await repos.programs.markDayCompleted(run, 1);
        await repos.programs.pauseEnrollment(run);
        await repos.programs.abandonEnrollment(run);

        expect(await _snapshot(), before);
        // Only the empty weekly plan of B (no row of A) is journaled.
        final j = await _journal();
        expect([for (final r in j) r['kind']], [Kinds042.studyWeekPlan]);
        expect(j.single['owner_ref'], _owner(_b));
      },
    );

    test('B starts its own run of the same program; A\'s run stays', () async {
      await repos.programs.seedDefaultsIfEmpty();
      final runA = await repos.programs.enroll(_program);
      ScopeService.setCurrentUserId(_b);
      _bind();
      final runB = await repos.programs.enroll(_program);
      expect(runB, isNot(runA));
      final rows = await _rows('program_enrollments', 'ORDER BY rowid');
      expect([for (final r in rows) r['owner_ref']], [_owner(_a), _owner(_b)]);
      expect(
        (await _journal()).single['record_id'],
        Kinds042.programRunsId(_b, _program),
      );
    });
  });

  group('rules of the writers', () {
    test('the gate refuses another owner\'s record with the reason the '
        'writers answer as NotOwnedRecord', () async {
      final a = await _asset(repos);
      ScopeService.setCurrentUserId(_b);
      final g = _bind();
      final r = await g.run(
        TxWrite(
          kind: Kinds042.asset,
          op: WriteOp.update,
          recordId: a['asset']!,
          ownerRef: _owner(_b),
          source: WriteSource.ui,
          occurredAt: 1,
          idempotencyKey: 'k-foreign',
        ),
        () async {},
      );
      expect(r.status, WriteStatus.rejected);
      expect(r.error, kGateForeignOwnerReason);
    });

    test('onboarding education rows on a course that is not the person\'s '
        'are refused, not dropped', () async {
      final course = (await _course(repos))['course']!;
      ScopeService.setCurrentUserId(_b);
      _bind();
      final before = await _snapshot();
      await expectLater(
        repos.education.insertStudyProgram(
          StudyProgram(
            id: 'sp-x',
            courseId: course,
            scheduledDay: 'mon',
            plannedMinutes: 30,
            createdAt: DateTime.utc(2026, 12, 1),
            updatedAt: DateTime.utc(2026, 12, 1),
          ),
        ),
        throwsA(isA<NotOwnedRecord>()),
      );
      await expectLater(
        repos.education.insertStudyDailyLog(
          StudyDailyLog(
            id: 'sl-x',
            date: '2026-12-02',
            courseId: course,
            minutesStudied: 20,
            completed: true,
            createdAt: DateTime.utc(2026, 12, 2),
            updatedAt: DateTime.utc(2026, 12, 2),
          ),
        ),
        throwsA(isA<NotOwnedRecord>()),
      );
      expect(await _snapshot(), before);
      expect(await _journal(), isEmpty);
    });

    test('a second start of an active program writes nothing', () async {
      await repos.programs.seedDefaultsIfEmpty();
      _bind();
      final first = await repos.programs.enroll(_program);
      final second = await repos.programs.enroll(_program);
      expect(second, first);
      expect(await _journal(), hasLength(1));
    });

    test('a template routine that exists is not added again', () async {
      _bind();
      final t = TemplateRegistry.byId('tiny_habits')!;
      expect(await repos.routines.ensureFromTemplate(t), isTrue);
      expect(await repos.routines.ensureFromTemplate(t), isFalse);
      expect(await _rows('routines'), hasLength(1));
      expect(await _journal(), hasLength(1));
    });

    test('resume of a run that is not paused writes nothing', () async {
      final c = await _run(repos);
      _bind();
      await repos.programs.resumeEnrollment(c['run']!);
      expect(await _journal(), isEmpty);
    });

    test(
      'undo of a routine create is refused while a log points at it',
      () async {
        final g = _bind();
        final id = await repos.routines.createCustom(
          name: 'r',
          moduleType: 'life',
          frequency: 'daily',
        );
        final create = (await _journal()).single['journal_id']! as String;
        await repos.routines.markCompleted(id, DateTime(2026, 12, 2));
        final before = await _snapshot();
        final r = await g.undo(create, ownerRef: _owner());
        expect(r.status, UndoStatus.failed);
        expect(await _snapshot(), before);
      },
    );

    test(
      'undo of an asset change after a new record of it is interfered',
      () async {
        final c = await _asset(repos);
        final g = _bind();
        await repos.assets.updateMileage(c['asset']!, 50);
        final change = (await _journal()).single['journal_id']! as String;
        await repos.assets.insertRecord(
          assetId: c['asset']!,
          type: 'fuel',
          date: DateTime(2026, 12, 4),
        );
        final before = await _snapshot();
        expect(
          (await g.undo(change, ownerRef: _owner())).status,
          UndoStatus.interfered,
        );
        expect(await _snapshot(), before);
      },
    );

    test('a repeated key of the helper runs nothing', () async {
      _bind();
      final owner = OwnerAtWrite.now();
      var runs = 0;
      Future<int?> write() => ownedGateWrite<int>(
        db,
        kind: Kinds042.routine,
        op: WriteOp.create,
        recordId: 'x',
        owner: owner,
        idempotencyKey: 'k-1',
        body: () async => ++runs,
      );
      expect(await write(), 1);
      expect(await write(), isNull);
      expect(runs, 1);
    });

    test('ids of the family records parse back and refuse bad ones', () {
      expect(
        Kinds042.parsePair(Kinds042.programRunsId('a/b', 'p'), 'program_runs:'),
        ('a/b', 'p'),
      );
      expect(Kinds042.parsePair('program_runs:a', 'program_runs:'), isNull);
      expect(Kinds042.parsePair('program_runs:/p', 'program_runs:'), isNull);
      expect(Kinds042.parsePair('program_runs:%E0/p', 'program_runs:'), isNull);
      expect(Kinds042.parsePair('x:a/p', 'program_runs:'), isNull);
      expect(
        Kinds042.parseScope(Kinds042.studyWeekPlanId('s'), 'study_week_plan:'),
        's',
      );
      expect(
        Kinds042.parseScope('study_week_plan:', 'study_week_plan:'),
        isNull,
      );
      expect(
        Kinds042.parseScope('study_week_plan:%E0', 'study_week_plan:'),
        isNull,
      );
      expect(Kinds042.parseScope('x', 'study_week_plan:'), isNull);
    });

    test('families read null and refuse to restore an unknown id', () async {
      for (final f in writeFamilies(db).values) {
        if (!f.kind.startsWith('routine') &&
            !Kinds042Probe.kinds.contains(f.kind)) {
          continue;
        }
        if (f.kind == Kinds042.asset) continue; // any id is an asset id
        expect(await f.read('bad'), isNull, reason: f.kind);
        if (Kinds042Probe.keyed.contains(f.kind)) {
          await expectLater(
            f.restore('bad', null),
            throwsArgumentError,
            reason: f.kind,
          );
        }
      }
    });

    test('a session without a note reads as it did before the note came: '
        'what was written then can still be undone', () async {
      final log = StudyLogService(db);
      for (final note in [null, 'a word']) {
        expect(
          await log.logStudy(
            minutes: 5,
            courseName: 'c-$note',
            createCourseIfMissing: true,
            note: note,
          ),
          isTrue,
        );
        final row = (await db.select(db.studyDailyLogs).get()).singleWhere(
          (r) => r.note == note,
        );
        final one = (await writeFamilies(db)[Kinds042.studyLog]!.read(row.id))!;
        final start = (await writeFamilies(
          db,
        )[Kinds042.studyCourseStart]!.read(row.courseId))!;
        expect(one.containsKey('note'), note != null);
        expect(
          ((start['logs']! as List).single as Map).containsKey('note'),
          note != null,
        );
      }
    });

    test('the family registers each kind once', () {
      final kinds = [for (final f in families042(db)) f.kind];
      expect(kinds.toSet(), hasLength(kinds.length));
      expect(kinds.toSet(), Kinds042Probe.kinds);
    });
  });

  group('the device guest owns the bare rows', () {
    late Directory dir;
    final key = List<int>.generate(32, (i) => i + 3);
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('lifeos_l2_042_');
      EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
      ScopeService.setCurrentUserId(null);
      await HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));
      await HiveService.writeAppMeta({'schemaVersion': 1});
      await db.customStatement(
        "INSERT INTO user_profiles (id, created_at, updated_at, name, age, "
        "gender, height_cm, weight_kg) VALUES ('u-1', 0, 0, 'n', 30, 'x', 1, 1)",
      );
    });
    tearDown(() async {
      EncryptedBoxOpener.debugCipherProvider = null;
      await Hive.close();
      await dir.delete(recursive: true);
    });

    EducationProfile profile(String focus) => EducationProfile(
      userId: 'u-1',
      primaryFocus: focus,
      weeklyTargetHours: 3,
      createdAt: DateTime.utc(2026, 12, 1),
      updatedAt: DateTime.utc(2026, 12, 1),
    );

    test('a guest row carries no named owner; its journal row says guest; '
        'undo puts it back', () async {
      final g = _bind();
      await repos.routines.createCustom(
        name: _secret,
        moduleType: 'life',
        frequency: 'daily',
      );
      expect((await _rows('routines')).single['owner_ref'], '');
      final j = (await _journal()).single;
      expect(j['owner_ref'], 'guest');
      _plainColumnsClean(j);
      final undo = await g.undo(j['journal_id']! as String, ownerRef: 'guest');
      expect(undo.status, UndoStatus.undone);
      expect(await _rows('routines'), isEmpty);
    });

    test(
      'the profile of the device: written by its owner through the '
      'gate (cut: nothing; undo: back); another account writes nothing',
      () async {
        final before = await _snapshot();
        _bind(
          cut: (s) {
            if (s == TxStep.afterApply) throw StateError('cut');
          },
        );
        await expectLater(
          repos.education.insertEducationProfile(profile(_secret)),
          throwsA(isA<GateWriteFailed>()),
        );
        expect(await _snapshot(), before);
        expect(await _journal(), isEmpty);

        final g = _bind();
        await repos.education.insertEducationProfile(profile(_secret));
        final j = (await _journal()).single;
        expect(j['kind'], Kinds042.educationProfile);
        expect(j['owner_ref'], 'guest');
        _plainColumnsClean(j);
        final written = await _snapshot();
        expect(written, isNot(before));

        ScopeService.setCurrentUserId(_b);
        await expectLater(
          repos.education.insertEducationProfile(profile('other')),
          throwsA(isA<NotOwnedRecord>()),
        );
        expect(await _snapshot(), written);
        expect(await _journal(), hasLength(1));
        expect(
          (await g.undo(
            j['journal_id']! as String,
            ownerRef: _owner(_b),
          )).status,
          UndoStatus.foreignOwner,
        );

        ScopeService.setCurrentUserId(null);
        final undo = await g.undo(
          j['journal_id']! as String,
          ownerRef: 'guest',
        );
        expect(undo.status, UndoStatus.undone);
        expect(await _snapshot(), before);
      },
    );

    Future<void> claimBy(String scope) async {
      await HiveService.writeAppMeta({
        'schemaVersion': 1,
        GuestDataClaim.metaKey: {GuestDataClaim.ownerField: scope},
      });
    }

    test('after the first account took the bare rows over, an undo of the '
        'guest removes nothing of that account', () async {
      final g = _bind();
      await repos.routines.createCustom(
        name: 'r',
        moduleType: 'life',
        frequency: 'daily',
      );
      final routineId = (await _rows('routines')).single['id']! as String;
      await repos.routines.markCompleted(routineId, DateTime(2026, 12, 2));
      await repos.education.insertEducationProfile(profile('p'));
      final journal = await _journal();
      expect(journal.map((j) => j['owner_ref']).toSet(), {'guest'});
      expect(journal, hasLength(3));

      await claimBy(_a);
      await OwnedRows.adopt(db);
      final adopted = await _snapshot();
      expect((await _rows('routines')).single['owner_ref'], _owner());

      for (final j in journal.reversed) {
        final undo = await g.undo(
          j['journal_id']! as String,
          ownerRef: 'guest',
        );
        // The routine names its new owner itself, so the gate refuses it as
        // another owner's; log and profile are refused by their writers.
        expect(
          undo.status,
          j['kind'] == Kinds042.routine
              ? UndoStatus.foreignOwner
              : UndoStatus.interfered,
          reason: '${j['kind']}',
        );
      }
      expect(await _snapshot(), adopted);
    });

    test('a claim without the rows adopted yet already keeps the guest\'s '
        'undo away from the account\'s profile and log', () async {
      final g = _bind();
      await repos.routines.createCustom(
        name: 'r',
        moduleType: 'life',
        frequency: 'daily',
      );
      final routineId = (await _rows('routines')).single['id']! as String;
      await repos.routines.markCompleted(routineId, DateTime(2026, 12, 2));
      await repos.education.insertEducationProfile(profile('p'));
      final journal = await _journal();

      await claimBy(_a);
      final claimed = await _snapshot();
      for (final j in journal.reversed) {
        final undo = await g.undo(
          j['journal_id']! as String,
          ownerRef: 'guest',
        );
        expect(undo.status, UndoStatus.interfered, reason: '${j['kind']}');
      }
      expect(await _snapshot(), claimed);
    });

    test(
      'without a gate the device owner writes the profile the old way',
      () async {
        await repos.education.insertEducationProfile(profile('p'));
        expect(await _rows('education_profiles'), hasLength(1));
        expect(await _journal(), isEmpty);
      },
    );
  });
}

/// The kinds of the family, and those whose id must have its prefix.
abstract final class Kinds042Probe {
  static const kinds = {
    Kinds042.routine,
    Kinds042.routineLog,
    Kinds042.programRuns,
    Kinds042.course,
    Kinds042.studyLog,
    Kinds042.studyProgram,
    Kinds042.studyCourseStart,
    Kinds042.studyWeekPlan,
    Kinds042.educationProfile,
    Kinds042.asset,
    Kinds042.assetRecord,
    Kinds042.assetReminder,
    Kinds042.healthDay,
  };
  static const keyed = {
    Kinds042.programRuns,
    Kinds042.studyWeekPlan,
    Kinds042.educationProfile,
    Kinds042.healthDay,
  };
}
