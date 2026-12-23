// LIFE-099c2c1 — permanent erasure content deletes go through the single write
// gate: journal row (delete/applied), record lock, account check, idempotency,
// and the unchanged behaviour of TrackerErasureService.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/tracker_erasure_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_erasure_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournalExecutor exec;
  final erased = <String>[];

  Future<List<JournalEntry>> applied() =>
      exec.journalByStatus(JournalStatus.applied);

  Future<void> seed(String type, String id, {String scope = 'user-a'}) {
    switch (type) {
      case 'tracker':
        final t = Tracker(
          id: id,
          title: 'T $id',
          icon: 'category',
          colorHex: '#5B8DEF',
          sortOrder: 0,
          isArchived: true,
          valueType: TrackerValueType.numeric,
          unit: 'count',
          createdAtEpochMs: 100,
          updatedAtEpochMs: 200,
        );
        return HiveService.putTrackerRecordInScope(
          'trackers',
          scope,
          id,
          t.toMap(),
        );
      case 'entry':
        return HiveService.putTrackerRecordInScope(
          'tracker_entries',
          scope,
          id,
          {'id': id, 'trackerId': 'tr-1', 'value': 1},
        );
      default:
        return HiveService.putTrackerRecordInScope('tracker_plans', scope, id, {
          'id': id,
          'trackerId': 'tr-1',
          'title': 'P',
        });
    }
  }

  const boxes = {
    'tracker': 'trackers',
    'entry': 'tracker_entries',
    'plan': 'tracker_plans',
  };
  const kinds = {
    'tracker': 'tracker',
    'entry': 'tracker_entry',
    'plan': 'tracker_plan',
  };
  Map<String, dynamic>? read(
    String type,
    String id, [
    String scope = 'user-a',
  ]) => HiveService.readTrackerRecordInScope(boxes[type]!, scope, id);

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_erasure_gate_');
    ScopeService.setCurrentUserId('user-a');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 11 + 1) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    exec = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: TrackerHiveExecutor(others: FakeExecutor()),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
    erased.clear();
    RecordErasureHook.handler = (id) async => erased.add(id);
  });
  tearDown(() async {
    TrackerEntryGateWriter.executor = null;
    RecordErasureHook.handler = null;
    RecordErasureHook.pendingFilter = null;
    RecordWriteLock.locker = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  for (final type in boxes.keys) {
    group(type, () {
      test('gate bound: delete is journaled as delete/applied and the row '
          'is removed', () async {
        TrackerEntryGateWriter.executor = exec;
        await seed(type, 'r-1');
        await TrackerErasureGateWriter.delete(type, 'r-1', scope: 'user-a');
        expect(read(type, 'r-1'), isNull);
        final del = (await applied()).where((r) => r.op == WriteOp.delete);
        expect(del.map((r) => (r.recordId, r.kind)), [('r-1', kinds[type])]);
      });

      test('gate bound: the record lock is taken (delete waits for a holder '
          'of erase:<id>)', () async {
        TrackerEntryGateWriter.executor = exec;
        await seed(type, 'r-2');
        final release = Completer<void>();
        final holder = writeGateLock.synchronized({
          recordEraseLockKey('r-2'),
        }, () => release.future);
        var done = false;
        final f = TrackerErasureGateWriter.delete(
          type,
          'r-2',
          scope: 'user-a',
        ).then((_) => done = true);
        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(done, isFalse);
        expect(read(type, 'r-2'), isNotNull);
        release.complete();
        await holder;
        await f;
        expect(read(type, 'r-2'), isNull);
      });

      test('gate bound: other account current -> refused, no row of either '
          'account is touched, no journal row', () async {
        TrackerEntryGateWriter.executor = exec;
        await seed(type, 'r-3');
        await seed(type, 'r-3', scope: 'user-b');
        ScopeService.setCurrentUserId('user-b');
        await expectLater(
          TrackerErasureGateWriter.delete(type, 'r-3', scope: 'user-a'),
          throwsA(isA<BackupOperationCancelled>()),
        );
        expect(read(type, 'r-3'), isNotNull);
        expect(read(type, 'r-3', 'user-b'), isNotNull);
        expect(await applied(), isEmpty);
      });

      test(
        'repeated delete is idempotent (no error, row stays gone)',
        () async {
          TrackerEntryGateWriter.executor = exec;
          await seed(type, 'r-4');
          await TrackerErasureGateWriter.delete(type, 'r-4', scope: 'user-a');
          await TrackerErasureGateWriter.delete(type, 'r-4', scope: 'user-a');
          expect(read(type, 'r-4'), isNull);
          final del = (await applied()).where((r) => r.op == WriteOp.delete);
          expect(del.every((r) => r.recordId == 'r-4'), isTrue);
        },
      );

      test('no gate: legacy direct path under the record lock, scope checked '
          'inside the lock', () async {
        await seed(type, 'r-5');
        await seed(type, 'r-5', scope: 'user-b');
        final locked = <String>[];
        RecordWriteLock.locker =
            <T>(Iterable<String> ids, Future<T> Function() body) {
              locked.addAll(ids);
              return body();
            };
        await TrackerErasureGateWriter.delete(type, 'r-5', scope: 'user-a');
        expect(locked, ['r-5']);
        expect(read(type, 'r-5'), isNull);
        expect(read(type, 'r-5', 'user-b'), isNotNull);

        await seed(type, 'r-6');
        RecordWriteLock.locker =
            <T>(Iterable<String> ids, Future<T> Function() body) {
              ScopeService.setCurrentUserId('user-b'); // switch while waiting
              return body();
            };
        await expectLater(
          TrackerErasureGateWriter.delete(type, 'r-6', scope: 'user-a'),
          throwsA(isA<BackupOperationCancelled>()),
        );
        expect(read(type, 'r-6'), isNotNull);
      });
    });
  }

  group('TrackerErasureService through the gate', () {
    test('archived tracker + children: all three deletes are journaled, rows '
        'gone, inverse hook called, result unchanged', () async {
      TrackerEntryGateWriter.executor = exec;
      await seed('tracker', 'tr-1');
      await seed('entry', 'e-1');
      await seed('plan', 'p-1');
      final r = await TrackerErasureService.deleteArchived(['tr-1']);
      expect(r.deletedCount, 1);
      expect(HiveService.readTrackers(), isEmpty);
      expect(HiveService.readTrackerEntries(), isEmpty);
      expect(HiveService.readTrackerPlans(), isEmpty);
      final del = (await applied()).where((x) => x.op == WriteOp.delete);
      expect(del.map((x) => (x.recordId, x.kind)).toSet(), {
        ('e-1', 'tracker_entry'),
        ('p-1', 'tracker_plan'),
        ('tr-1', 'tracker'),
      });
      expect(erased.toSet(), {'e-1', 'p-1', 'tr-1'});
      expect(HiveService.isPermanentlyErased('tr-1'), isTrue);
    });

    test('repeating the erasure is safe and idempotent', () async {
      TrackerEntryGateWriter.executor = exec;
      await seed('tracker', 'tr-1');
      await TrackerErasureService.deleteArchived(['tr-1']);
      final again = await TrackerErasureService.deleteArchived(['tr-1']);
      expect(again.deletedCount, 0);
      expect(HiveService.readTrackers(), isEmpty);
    });

    test('account switch before the delete: the new account row survives, '
        'nothing is journaled, no row of either account is deleted', () async {
      TrackerEntryGateWriter.executor = exec;
      await seed('tracker', 'tr-1');
      await seed('tracker', 'tr-1', scope: 'user-b');
      // Switch right after the erasure marker is written, before the delete.
      final sub = Hive.box<Map>(
        'lifeos_tombstones',
      ).watch().listen((_) => ScopeService.setCurrentUserId('user-b'));
      addTearDown(sub.cancel);
      await expectLater(
        TrackerErasureService.deleteArchived(['tr-1']),
        throwsA(isA<BackupOperationCancelled>()),
      );
      expect(read('tracker', 'tr-1', 'user-b'), isNotNull);
      expect(read('tracker', 'tr-1'), isNotNull);
      expect(await applied(), isEmpty);
    });
  });

  group('service level: refusals, gate-refused targets, the gap', () {
    test(
      'account changes INSIDE the purge (between the first and the second '
      'delete): rows of the same ids in BOTH accounts stay consistent',
      () async {
        TrackerEntryGateWriter.executor = exec;
        await seed('tracker', 'tr-1');
        await seed('entry', 'e-1');
        await seed('entry', 'e-2');
        await seed('tracker', 'tr-1', scope: 'user-b');
        await seed('entry', 'e-1', scope: 'user-b');
        await seed('entry', 'e-2', scope: 'user-b');
        var deletes = 0;
        final sub = Hive.box<Map>('lifeos_category_entries').watch().listen((
          e,
        ) {
          if (e.deleted && ++deletes == 1) {
            ScopeService.setCurrentUserId('user-b');
          }
        });
        addTearDown(sub.cancel);
        await expectLater(
          TrackerErasureService.deleteArchived(['tr-1']),
          throwsA(isA<BackupOperationCancelled>()),
        );
        // Account B: nothing deleted, nothing journaled for it.
        for (final id in ['e-1', 'e-2']) {
          expect(read('entry', id, 'user-b'), isNotNull);
        }
        expect(read('tracker', 'tr-1', 'user-b'), isNotNull);
        // Account A: the intent stays; the root tracker was NOT deleted.
        expect(read('tracker', 'tr-1'), isNotNull);
        final del = (await applied()).where((r) => r.op == WriteOp.delete);
        expect(del.length, lessThanOrEqualTo(1));
      },
    );

    test('gate-refused target (id with ::) is deleted directly; later rows '
        'and the root tracker are deleted too', () async {
      TrackerEntryGateWriter.executor = exec;
      await seed('tracker', 'tr-1');
      await seed('entry', 'bad::id');
      await seed('entry', 'e-2');
      await seed('plan', 'p-1');
      final r = await TrackerErasureService.deleteArchived(['tr-1']);
      expect(r.deletedCount, 1);
      expect(HiveService.readTrackerEntries(), isEmpty);
      expect(HiveService.readTrackerPlans(), isEmpty);
      expect(HiveService.readTrackers(), isEmpty);
    });

    test('the gap between the delete and erased: the erasure marker refuses a '
        're-write of that record', () async {
      TrackerEntryGateWriter.executor = exec;
      await seed('entry', 'e-gap');
      await HiveService.writePermanentErasures({'e-gap': 'entry'});
      await TrackerErasureGateWriter.delete('entry', 'e-gap', scope: 'user-a');
      // erased() has not run yet; a late write must still be refused.
      await expectLater(
        TrackerEntryGateWriter.write('e-gap', {
          'id': 'e-gap',
          'trackerId': 'tr-1',
          'value': 2,
        }, op: WriteOp.create),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        HiveService.putTrackerRecordInScope(
          'tracker_entries',
          'user-a',
          'e-gap',
          {'id': 'e-gap', 'value': 3},
        ),
        throwsA(isA<PermanentlyErasedRecord>()),
      );
      expect(read('entry', 'e-gap'), isNull);
    });
  });

  group('undo copy does not outlive the purge (real journal + real erase)', () {
    // Silmeden sonra satırda kimlik kalmaz: satır, görüldüğü günlük
    // kimliğiyle izlenir.
    final seen = <String, Set<String>>{};
    setUp(seen.clear);
    Future<int> undoBytes(String id) async {
      final mine = seen.putIfAbsent(id, () => {});
      var bytes = 0;
      for (final r in await db.select(db.writeJournals).get()) {
        if (r.recordId == id) mine.add(r.journalId);
        if (mine.contains(r.journalId)) bytes += r.inverseEnc.length;
      }
      return bytes;
    }

    final erasedCalls = <String>[];
    final undoBefore = <String, int>{};
    void realHandler() {
      erasedCalls.clear();
      undoBefore.clear();
      RecordErasureHook.handler = (id) async {
        erasedCalls.add(id);
        undoBefore.putIfAbsent(id, () => -1);
        if (undoBefore[id] == -1) undoBefore[id] = await undoBytes(id);
        await DriftWriteJournalStore(db).eraseRecordTrace(id);
      };
      RecordErasureHook.pendingFilter = DriftWriteJournalStore(
        db,
      ).recordIdsInJournal;
    }

    test('(a) after a normal permanent delete the delete row undo bytes are '
        'empty', () async {
      realHandler();
      TrackerEntryGateWriter.executor = exec;
      await seed('tracker', 'tr-1');
      await seed('entry', 'e-1');
      await TrackerErasureService.deleteArchived(['tr-1']);
      final rows = await db.select(db.writeJournals).get();
      expect(rows.where((r) => r.op == WriteOp.delete.name), isNotEmpty);
      expect(undoBefore['tr-1'], greaterThan(0));
      expect(undoBefore['e-1'], greaterThan(0));
      expect(await undoBytes('tr-1'), 0);
      expect(await undoBytes('e-1'), 0);
    });

    test('(b) crash window: applied delete row with undo bytes, Hive row '
        'gone, marker present -> the next purge empties the bytes', () async {
      realHandler();
      TrackerEntryGateWriter.executor = exec;
      await seed('entry', 'e-gone');
      // Delete through the gate but never call erased (process died).
      await TrackerErasureGateWriter.delete('entry', 'e-gone', scope: 'user-a');
      await HiveService.writePermanentErasures({'e-gone': 'entry'});
      expect(read('entry', 'e-gone'), isNull);
      expect(await undoBytes('e-gone'), greaterThan(0));
      await seed('tracker', 'tr-2');
      await TrackerErasureService.deleteArchived(['tr-2']);
      expect(await undoBytes('e-gone'), 0);
    });

    test('(c) marking the journal row fails: StateError, erased still '
        'called for that id', () async {
      realHandler();
      final calls = erasedCalls;
      TrackerEntryGateWriter.executor = _FailApplied(exec);
      await seed('tracker', 'tr-1');
      await expectLater(
        TrackerErasureService.deleteArchived(['tr-1']),
        throwsA(isA<StateError>()),
      );
      expect(calls, contains('tr-1'));
      expect(undoBefore['tr-1'], greaterThan(0));
      expect(await undoBytes('tr-1'), 0);
    });

    test('bounded sweep: 200 markers, no pending undo data -> no per-marker '
        'erase call', () async {
      realHandler();
      TrackerEntryGateWriter.executor = exec;
      await HiveService.writePermanentErasures({
        for (var i = 0; i < 200; i++) 'm-$i': 'entry',
      });
      await seed('tracker', 'tr-2');
      await TrackerErasureService.deleteArchived(['tr-2']);
      expect(erasedCalls.where((id) => id.startsWith('m-')), isEmpty);
      expect(erasedCalls, contains('tr-2'));
    });

    test('bounded sweep: exactly one marker holding undo bytes -> only that '
        'one is erased', () async {
      realHandler();
      TrackerEntryGateWriter.executor = exec;
      await seed('entry', 'm-7');
      await TrackerErasureGateWriter.delete('entry', 'm-7', scope: 'user-a');
      expect(await undoBytes('m-7'), greaterThan(0));
      await HiveService.writePermanentErasures({
        for (var i = 0; i < 200; i++) 'm-$i': 'entry',
      });
      await seed('tracker', 'tr-2');
      await TrackerErasureService.deleteArchived(['tr-2']);
      expect(erasedCalls.where((id) => id.startsWith('m-')).toList(), ['m-7']);
      expect(await undoBytes('m-7'), 0);
    });
  });
}

/// Marking a journal row `applied` fails after the delete step was applied.
class _FailApplied extends DriftJournalExecutor {
  _FailApplied(DriftJournalExecutor e)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);

  @override
  Future<void> putJournal(JournalEntry entry) {
    if (entry.status == JournalStatus.applied) {
      throw Exception('mark applied failed');
    }
    return super.putJournal(entry);
  }
}
