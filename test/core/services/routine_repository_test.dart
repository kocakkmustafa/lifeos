// v2 L9.2 mühür fix (P1) — iki şeyi kilitler:
//   1) `countCompletedOn` DISTINCT davranışı: aynı rutin+günde iki satır
//      duruyorsa bile (eski kayıtlar) widget özeti "1" görmeli, "2" değil.
//      `markSkipped` satırları da sayıma hiç girmemeli.
//   2) `onMutated` merkezî kancası: create/complete/skip/soft-delete her
//      mutasyondan sonra tetiklenir (composition root bunu widget
//      güncellemesine bağlar — bkz. lib/app/di/home_widget_providers.dart).
//   3) One tick of a routine per day, from every button (L2-229).
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/routine_check_writes.dart';
import 'package:lifeos/data/repositories/write/routine_story_writes.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });
  tearDown(() async => db.close());

  group('countCompletedOn', () {
    test('aynı rutine aynı günde İKİ markCompleted → DISTINCT sayılır (1)',
        () async {
      final repo = RoutineRepository(db);
      final id = await repo.createCustom(
        name: 'Meditasyon',
        moduleType: 'life',
        frequency: 'Her gün',
      );
      final day = DateTime(2026, 7, 24);

      await repo.markCompleted(id, day);
      await repo.markCompleted(id, day); // ikinci çağrı

      expect(await repo.countCompletedOn(day), 1);
    });

    test('markSkipped satırı tamamlanan sayısına girmez', () async {
      final repo = RoutineRepository(db);
      final id = await repo.createCustom(
        name: 'Koşu',
        moduleType: 'health',
        frequency: 'Her gün',
      );
      final day = DateTime(2026, 7, 24);

      await repo.markSkipped(id, day);

      expect(await repo.countCompletedOn(day), 0);
    });

    test('iki farklı rutin aynı gün tamamlarsa 2 sayılır', () async {
      final repo = RoutineRepository(db);
      final a = await repo.createCustom(
          name: 'A', moduleType: 'life', frequency: 'Her gün');
      final b = await repo.createCustom(
          name: 'B', moduleType: 'life', frequency: 'Her gün');
      final day = DateTime(2026, 7, 24);

      await repo.markCompleted(a, day);
      await repo.markCompleted(b, day);

      expect(await repo.countCompletedOn(day), 2);
    });
  });

  group('onMutated kancası (mühür fix P1)', () {
    test('markCompleted onMutated\'ı tetikler', () async {
      var calls = 0;
      final repo = RoutineRepository(db, onMutated: () => calls++);
      final id = await repo.createCustom(
          name: 'Meditasyon', moduleType: 'life', frequency: 'Her gün');
      final afterCreate = calls; // createCustom da tetikler

      await repo.markCompleted(id, DateTime.now());

      expect(afterCreate, greaterThan(0));
      expect(calls, greaterThan(afterCreate));
    });

    test('markSkipped onMutated\'ı tetikler', () async {
      var calls = 0;
      final repo = RoutineRepository(db, onMutated: () => calls++);
      final id = await repo.createCustom(
          name: 'Koşu', moduleType: 'health', frequency: 'Her gün');
      final afterCreate = calls;

      await repo.markSkipped(id, DateTime.now());

      expect(calls, greaterThan(afterCreate));
    });

    test('softDelete onMutated\'ı tetikler', () async {
      var calls = 0;
      final repo = RoutineRepository(db, onMutated: () => calls++);
      final id = await repo.createCustom(
          name: 'Yoga', moduleType: 'life', frequency: 'Her gün');
      final afterCreate = calls;

      await repo.softDelete(id);

      expect(calls, greaterThan(afterCreate));
    });

    test('onMutated verilmediğinde (null) hiçbir mutasyon patlamaz',
        () async {
      final repo = RoutineRepository(db); // onMutated yok
      final id = await repo.createCustom(
          name: 'X', moduleType: 'life', frequency: 'Her gün');
      await repo.markCompleted(id, DateTime.now());
      await repo.markSkipped(id, DateTime.now());
      await repo.softDelete(id);
      // Hiçbiri exception fırlatmadı — expect'e gerek yok, akış buraya
      // ulaştıysa test geçer.
    });
  });

  // The same rules with the write gate (the running app) and without it
  // (very early start).
  for (final gated in [true, false]) {
    group('one tick a day, ${gated ? 'with' : 'without'} the gate', () {
      final day = DateTime(2026, 7, 24, 9);
      const key = '2026-07-24';
      late RoutineRepository repo;
      late String id;
      late int calls;

      setUp(() async {
        ScopeService.setCurrentUserId('synthetic-a');
        JournaledWriters.current = gated
            ? DriftJournaledWriter(db, families: writeFamilies(db))
            : null;
        calls = 0;
        repo = RoutineRepository(db, onMutated: () => calls++);
        id = await repo.createCustom(
          name: 'Reading',
          moduleType: 'life',
          frequency: 'daily',
        );
        calls = 0;
      });
      tearDown(() {
        JournaledWriters.current = null;
        ScopeService.setCurrentUserId(null);
      });

      Future<List<RoutineLogData>> rows() => db.select(db.routineLogs).get();
      Future<List<WriteJournalRow>> journal() async => [
        for (final j in await db.select(db.writeJournals).get())
          if (j.kind == 'routine_log') j,
      ];
      Future<void> put(
        String logId, {
        bool completed = true,
        bool skipped = false,
        double? value,
        String? note,
        DateTime? deletedAt,
        int minute = 0,
      }) async {
        final at = DateTime.utc(2026, 7, 24, 6, minute);
        await db
            .into(db.routineLogs)
            .insert(
              RoutineLogsCompanion.insert(
                id: logId,
                routineId: id,
                date: key,
                completed: completed,
                skipped: Value(skipped),
                value: Value(value),
                note: Value(note),
                createdAt: at,
                updatedAt: at,
                deletedAt: Value(deletedAt),
              ),
            );
      }

      test('done twice: one row, unchanged, one change told', () async {
        await repo.markCompleted(id, day, value: 3, note: 'first');
        final first = (await rows()).single;
        await repo.markCompleted(id, day.add(const Duration(hours: 5)));
        expect(await rows(), [first]);
        expect(calls, 1);
        expect(await journal(), hasLength(gated ? 1 : 0));
      });

      test('skipped twice: one row, one change told', () async {
        await repo.markSkipped(id, day, note: 'rest');
        final first = (await rows()).single;
        await repo.markSkipped(id, day);
        expect(await rows(), [first]);
        expect(calls, 1);
      });

      test('done after skipped: the row says done, its note stays', () async {
        await repo.markSkipped(id, day, note: 'rest');
        final was = (await rows()).single;
        await repo.markCompleted(id, day, value: 2);
        final now = (await rows()).single;
        expect(now.id, was.id);
        expect((now.completed, now.skipped), (true, false));
        expect((now.value, now.note), (2, 'rest'));
        expect(now.createdAt, was.createdAt);
        expect(await repo.countCompletedOn(day), 1);
        expect(calls, 2);
      });

      test('skipped after done changes nothing, its note neither', () async {
        await repo.markCompleted(id, day, value: 3, note: 'first');
        final first = (await rows()).single;
        await repo.markSkipped(id, day, note: 'later');
        expect(await rows(), [first]);
        expect(calls, 1);
      });

      test('a second value or note changes the row that stands', () async {
        await repo.markCompleted(id, day, value: 3, note: 'first');
        final firstId = (await rows()).single.id;
        await repo.markCompleted(id, day, value: 5);
        var now = (await rows()).single;
        expect((now.id, now.value, now.note), (firstId, 5, 'first'));
        await repo.markCompleted(id, day, note: 'second');
        now = (await rows()).single;
        expect((now.id, now.value, now.note), (firstId, 5, 'second'));
        // An empty note takes none away.
        await repo.markCompleted(id, day, note: '');
        expect(await rows(), [now]);
        expect(calls, 3);
      });

      test('calls at the same time leave one row', () async {
        await Future.wait([
          repo.markCompleted(id, day),
          repo.markCompleted(id, day),
          repo.markSkipped(id, day),
          RoutineRepository(db).markCompleted(id, day, value: 4),
          RoutineRepository(db).markCompleted(id, day),
        ]);
        final row = (await rows()).single;
        expect((row.completed, row.skipped, row.value), (true, false, 4));
      });

      test('a deleted tick does not block a new one and stays deleted', () async {
        await put('gone', deletedAt: DateTime.utc(2026, 7, 24, 7));
        final gone = (await rows()).single;
        await repo.markCompleted(id, day);
        await repo.markCompleted(id, day);
        final all = await rows();
        expect(all, hasLength(2));
        expect(all.singleWhere((r) => r.id == 'gone'), gone);
        expect(await repo.countCompletedOn(day), 1);
      });

      test('two days, two rows; midnight parts them', () async {
        await repo.markCompleted(id, DateTime(2026, 7, 24, 23, 59, 59));
        await repo.markCompleted(id, DateTime(2026, 7, 25));
        await repo.markCompleted(id, DateTime(2026, 7, 25, 0, 1));
        expect([for (final r in await rows()) r.date], [key, '2026-07-25']);
      });

      test('the day on the wall counts: the same date after a journey is '
          'the same day', () async {
        // The clock went back over midnight and the date came again.
        await repo.markCompleted(id, DateTime(2026, 7, 24, 22));
        await repo.markCompleted(id, DateTime(2026, 7, 25, 1));
        await repo.markCompleted(id, DateTime(2026, 7, 24, 18));
        await repo.markCompleted(id, DateTime(2026, 7, 25, 8));
        expect([for (final r in await rows()) r.date], [key, '2026-07-25']);
      });

      test('two routines on one day never meet', () async {
        final other = await repo.createCustom(
          name: 'Walk',
          moduleType: 'health',
          frequency: 'daily',
        );
        await repo.markCompleted(id, day);
        await repo.markCompleted(other, day);
        expect(await rows(), hasLength(2));
        expect(await repo.countCompletedOn(day), 2);
      });

      test('two owners never meet', () async {
        await repo.markCompleted(id, day, note: 'mine');
        final mine = (await rows()).single;
        ScopeService.setCurrentUserId('synthetic-b');
        calls = 0;
        await repo.markCompleted(id, day, value: 9, note: 'theirs');
        await repo.markSkipped(id, day);
        expect(await rows(), [mine]);
        expect(calls, 0);
        final theirs = await repo.createCustom(
          name: 'Reading',
          moduleType: 'life',
          frequency: 'daily',
        );
        await repo.markCompleted(theirs, day);
        expect(await rows(), hasLength(2));
        expect(await repo.countCompletedOn(day), 1);
      });

      test('rows that stand twice already stay and count once', () async {
        await put('skip', completed: false, skipped: true);
        await put('old', value: 1, note: 'a', minute: 1);
        await put('new', value: 2, note: 'b', minute: 2);
        final before = await rows();
        await repo.markCompleted(id, day);
        await repo.markSkipped(id, day);
        expect(await rows(), before);
        expect(await repo.countCompletedOn(day), 1);
        // A new value goes to the done row written last, to no other.
        await repo.markCompleted(id, day, value: 7);
        final after = {for (final r in await rows()) r.id: r};
        expect(after, hasLength(3));
        expect(after['new']!.value, 7);
        expect(after['new']!.note, 'b');
        expect(after['old'], before.singleWhere((r) => r.id == 'old'));
        expect(after['skip'], before.singleWhere((r) => r.id == 'skip'));
      });

      test('two skips of a day, then done: one of them says done', () async {
        await put('s1', completed: false, skipped: true);
        await put('s2', completed: false, skipped: true, minute: 1);
        await repo.markCompleted(id, day);
        final all = {for (final r in await rows()) r.id: r.completed};
        expect(all, {'s1': false, 's2': true});
        expect(await repo.countCompletedOn(day), 1);
      });

      test('a row that says neither takes the answer', () async {
        await put('none', completed: false, value: 2);
        await repo.markSkipped(id, day);
        var row = (await rows()).single;
        expect((row.completed, row.skipped, row.value), (false, true, 2));
        await repo.markCompleted(id, day);
        row = (await rows()).single;
        expect((row.completed, row.skipped, row.value), (true, false, 2));
      });

      if (!gated) return;

      RoutineStoryWrite told(String record) => RoutineStoryWrite(
        gate: JournaledWriters.current!,
        owner: OwnerAtWrite.now(),
        key: 'key-$record',
        storyRecordId: record,
        source: WriteSource.chat,
        occurredAt: day,
      );
      Future<RoutineWriteOutcome> chat(String record, {bool skipped = false}) =>
          RoutineStoryWrites(db).writeLog(
            told(record),
            routineId: id,
            day: key,
            skipped: skipped,
            now: day,
          );

      test('a tick from the chat and one on the screen: one row', () async {
        expect((await chat('r1')).result.ok, isTrue);
        final told = (await rows()).single;
        await repo.markCompleted(id, day);
        await repo.markSkipped(id, day);
        expect(await rows(), [told]);
      });

      test('a tick on the screen, then one from the chat: one row', () async {
        await repo.markCompleted(id, day);
        final row = (await rows()).single;
        final second = await chat('r1');
        expect(second.result.ok, isFalse);
        expect(second.existing, row.id);
        expect(await rows(), [row]);
      });

      test('chat, file and screen at the same time: one row', () async {
        await Future.wait<void>([
          repo.markCompleted(id, day),
          chat('r1'),
          RoutineCheckWrites(db).write(
            owner: OwnerAtWrite.now(),
            idempotencyKey: 'file-1',
            op: WriteOp.create,
            logId: 'file-log',
            routineId: id,
            day: key,
            skipped: false,
            note: '',
            occurredAt: day,
          ),
          repo.markCompleted(id, day),
        ]);
        expect(await rows(), hasLength(1));
      });

      test('undone and ticked again: one row, and it can be undone', () async {
        final gate = JournaledWriters.current!;
        final owner = OwnerAtWrite.now().ownerRef;
        await repo.markCompleted(id, day);
        final first = (await journal()).single;
        expect(
          (await gate.undo(first.journalId, ownerRef: owner)).status,
          UndoStatus.undone,
        );
        expect(await rows(), isEmpty);
        await repo.markCompleted(id, day);
        expect(await rows(), hasLength(1));
        final second = (await journal()).singleWhere(
          (j) => j.op == 'create' && j.journalId != first.journalId,
        );
        expect(
          (await gate.undo(second.journalId, ownerRef: owner)).status,
          UndoStatus.undone,
        );
        expect(await repo.countCompletedOn(day), 0);
      });

      test('done after skipped is one journaled change; its undo brings the '
          'skip back', () async {
        await repo.markSkipped(id, day, note: 'rest');
        final skip = (await rows()).single;
        await repo.markCompleted(id, day, note: 'after all');
        final change = (await journal()).singleWhere((j) => j.op == 'update');
        expect(change.recordId, skip.id);
        final undo = await JournaledWriters.current!.undo(
          change.journalId,
          ownerRef: OwnerAtWrite.now().ownerRef,
        );
        expect(undo.status, UndoStatus.undone);
        expect(await rows(), [skip]);
      });
    });
  }
}
