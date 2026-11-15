import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/data/database/app_database.dart';

const _sleep = 'seed.sleep-reset-7';
const _morning = 'seed.morning-reset-21';

String _ymd(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late ProgramsRepository repo;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = ProgramsRepository(db);
    await repo.seedDefaultsIfEmpty();
  });
  tearDown(() => db.close());

  Future<ProgramEnrollment> byId(String id) async =>
      (await repo.allEnrollments()).firstWhere((e) => e.id == id);

  Future<void> finishAllDays(String id, int days) async {
    for (var d = 1; d <= days; d++) {
      await repo.markDayCompleted(id, d);
    }
  }

  test('start: active enrollment, empty progress, local start date', () async {
    final before = DateTime.now();
    final id = await repo.enroll(_sleep);
    final after = DateTime.now();

    final e = await byId(id);
    expect(e.programId, _sleep);
    expect(e.status, 'active');
    expect(e.completedDays, isEmpty);
    // Either side of a local midnight rollover during the call is acceptable.
    expect({_ymd(before), _ymd(after)}, contains(_ymd(e.startDate)));
    expect(await repo.activeEnrollments(), hasLength(1));
  });

  test('start: two concurrent starts yield one active enrollment', () async {
    final ids = await Future.wait([repo.enroll(_sleep), repo.enroll(_sleep)]);
    expect(ids[0], ids[1]);
    expect(await repo.activeEnrollments(), hasLength(1));
    expect(await repo.allEnrollments(), hasLength(1));
  });

  test('start: different programs run independently', () async {
    final a = await repo.enroll(_sleep);
    final b = await repo.enroll(_morning);
    expect(a, isNot(b));
    expect(await repo.activeEnrollments(), hasLength(2));
  });

  test(
    'restart: old run closed with progress kept, fresh run has none',
    () async {
      final old = await repo.enroll(_sleep);
      await finishAllDays(old, 3);

      final fresh = await repo.restart(_sleep);

      expect(fresh, isNot(old));
      final oldRun = await byId(old);
      expect(oldRun.status, 'completed');
      expect(oldRun.completedDays, {1, 2, 3});
      final freshRun = await byId(fresh);
      expect(freshRun.status, 'active');
      expect(freshRun.completedDays, isEmpty);
      final active = await repo.activeEnrollments();
      expect(active.map((e) => e.id), [fresh]);
    },
  );

  test('restart: without a prior run behaves like a first start', () async {
    final id = await repo.restart(_sleep);
    final e = await byId(id);
    expect(e.status, 'active');
    expect(e.completedDays, isEmpty);
    expect(await repo.allEnrollments(), hasLength(1));
  });

  test('restart: repeated restarts keep exactly one active run', () async {
    final first = await repo.enroll(_sleep);
    final second = await repo.restart(_sleep);
    final third = await repo.restart(_sleep);
    expect({first, second, third}, hasLength(3));
    expect((await repo.activeEnrollments()).map((e) => e.id), [third]);
    final all = await repo.allEnrollments();
    expect(all, hasLength(3));
    expect(all.where((e) => e.status == 'completed'), hasLength(2));
  });

  test(
    'restart of a finished program (all days done) starts clean run',
    () async {
      final id = await repo.enroll(_sleep);
      await finishAllDays(id, 7);
      expect((await byId(id)).completedDays, hasLength(7));

      final fresh = await repo.restart(_sleep);

      expect((await byId(id)).completedDays, hasLength(7));
      expect((await byId(fresh)).completedDays, isEmpty);
      expect((await byId(fresh)).status, 'active');
    },
  );

  test(
    'complete: last day makes progress 100% and re-marking is idempotent',
    () async {
      final id = await repo.enroll(_sleep);
      final days = await repo.daysFor(_sleep);
      expect(days, hasLength(7));
      await finishAllDays(id, days.length);
      // Re-complete every day and the last day again.
      await finishAllDays(id, days.length);
      await repo.markDayCompleted(id, 7);

      final e = await byId(id);
      expect(e.completedDays, {for (final d in days) d.dayNumber});
      expect(e.completedDays.length / days.length, 1.0);
      // Finishing days does not auto-close the run; it stays active until
      // the user restarts or abandons it.
      expect(e.status, 'active');
    },
  );

  test(
    'complete: out of order days are stored sorted without duplicates',
    () async {
      final id = await repo.enroll(_sleep);
      for (final d in [5, 2, 5, 1]) {
        await repo.markDayCompleted(id, d);
      }
      expect((await byId(id)).completedDays, {1, 2, 5});
      final raw = await (db.select(
        db.programEnrollments,
      )..where((e) => e.id.equals(id))).getSingle();
      expect(raw.completedDaysJson, '[1,2,5]');
    },
  );

  test('complete: unknown enrollment id is a no-op', () async {
    await repo.markDayCompleted('missing', 1);
    expect(await repo.allEnrollments(), isEmpty);
  });

  test(
    'abandon: leaves active list, keeps progress, new start is fresh',
    () async {
      final id = await repo.enroll(_sleep);
      await finishAllDays(id, 2);

      await repo.abandonEnrollment(id);

      expect(await repo.activeEnrollments(), isEmpty);
      final e = await byId(id);
      expect(e.status, 'abandoned');
      expect(e.completedDays, {1, 2});
      final next = await repo.enroll(_sleep);
      expect(next, isNot(id));
      expect((await byId(next)).completedDays, isEmpty);
    },
  );

  test('abandon: unknown id does not create or change rows', () async {
    final id = await repo.enroll(_sleep);
    await repo.abandonEnrollment('missing');
    expect((await byId(id)).status, 'active');
    expect(await repo.allEnrollments(), hasLength(1));
  });

  test(
    'pause then resume: same day, progress kept, status back to active',
    () async {
      final id = await repo.enroll(_sleep);
      await finishAllDays(id, 2);
      final startBefore = (await byId(id)).startDate;

      await repo.pauseEnrollment(id);
      final paused = await byId(id);
      expect(paused.status, 'paused');
      expect(paused.completedDays, {1, 2});
      expect(await repo.activeEnrollments(), isEmpty);

      await repo.resumeEnrollment(id);
      final resumed = await byId(id);
      expect(resumed.status, 'active');
      expect(resumed.completedDays, {1, 2});
      // Paused for 0 whole days: start date is not shifted.
      expect(resumed.startDate, startBefore);
    },
  );

  test('resume: start date shifts forward by whole days paused', () async {
    final id = await repo.enroll(_sleep);
    await repo.pauseEnrollment(id);
    final startBefore = (await byId(id)).startDate;
    // Local noon three calendar days ago (calendar-day semantics).
    final n = DateTime.now();
    final threeDaysAgo = DateTime(n.year, n.month, n.day - 3, 12).toUtc();
    await db.customStatement(
      'UPDATE program_enrollments SET updated_at=? WHERE id=?',
      [threeDaysAgo.millisecondsSinceEpoch ~/ 1000, id],
    );

    await repo.resumeEnrollment(id);

    final e = await byId(id);
    expect(e.status, 'active');
    expect(
      DateTime.utc(e.startDate.year, e.startDate.month, e.startDate.day)
          .difference(
            DateTime.utc(startBefore.year, startBefore.month, startBefore.day),
          )
          .inDays,
      3,
    );
  });

  test('resume: only paused runs resume; unknown id is a no-op', () async {
    final id = await repo.enroll(_sleep);
    final before = (await byId(id)).startDate;
    await repo.resumeEnrollment(id); // active, not paused
    await repo.resumeEnrollment('missing');
    final e = await byId(id);
    expect(e.status, 'active');
    expect(e.startDate, before);

    await repo.abandonEnrollment(id);
    await repo.resumeEnrollment(id); // abandoned must not come back
    expect((await byId(id)).status, 'abandoned');
  });

  test('paused run does not block a new start (separate active run)', () async {
    final paused = await repo.enroll(_sleep);
    await repo.pauseEnrollment(paused);
    final next = await repo.enroll(_sleep);
    expect(next, isNot(paused));
    expect((await repo.activeEnrollments()).map((e) => e.id), [next]);
    expect((await byId(paused)).status, 'paused');
  });

  test('unknown program id: lookups are empty', () async {
    expect(await repo.programById('seed.nope'), isNull);
    expect(await repo.daysFor('seed.nope'), isEmpty);
    expect(await repo.activeEnrollments(), isEmpty);
    final real = await repo.programById(_sleep);
    expect(real?.durationDays, 7);
  });

  test(
    'seeding is idempotent and does not touch existing enrollments',
    () async {
      final id = await repo.enroll(_sleep);
      await repo.markDayCompleted(id, 1);
      await repo.seedDefaultsIfEmpty();
      expect(await repo.listAllPrograms(), hasLength(3));
      expect((await byId(id)).completedDays, {1});
    },
  );

  group('persistence across a recreated database/repository', () {
    late Directory dir;
    late File file;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('lifeos_programs_');
      file = File('${dir.path}/p.sqlite');
    });
    tearDown(() {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });

    test('state written by one repository is read by a new one', () async {
      final db1 = AppDatabase.forTesting(NativeDatabase(file));
      final r1 = ProgramsRepository(db1);
      await r1.seedDefaultsIfEmpty();
      final old = await r1.enroll(_sleep);
      await r1.markDayCompleted(old, 1);
      await r1.markDayCompleted(old, 2);
      final fresh = await r1.restart(_sleep);
      await r1.markDayCompleted(fresh, 1);
      await r1.pauseEnrollment(fresh);
      await db1.close();

      final db2 = AppDatabase.forTesting(NativeDatabase(file));
      addTearDown(db2.close);
      final r2 = ProgramsRepository(db2);
      await r2.seedDefaultsIfEmpty();
      final all = await r2.allEnrollments();
      expect(all, hasLength(2));
      final o = all.firstWhere((e) => e.id == old);
      final f = all.firstWhere((e) => e.id == fresh);
      expect(o.status, 'completed');
      expect(o.completedDays, {1, 2});
      expect(f.status, 'paused');
      expect(f.completedDays, {1});
      expect(await r2.activeEnrollments(), isEmpty);

      await r2.resumeEnrollment(fresh);
      expect((await r2.activeEnrollments()).single.id, fresh);
    });
  });
}
