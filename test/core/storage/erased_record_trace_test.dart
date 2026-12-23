// L2-031: kalıcı silmeden sonra kimliksiz iz kalır: günlük satırında kayıt
// kimliği, olay zamanı ve ters bilgi yoktur; yedek ve çakışma kopyaları gider.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/tracker_erasure_service.dart';
import 'package:lifeos/core/storage/erased_record_copies.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';
import 'package:lifeos/core/storage/resync_backup_store.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftWriteJournalStore store;

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_erased_trace_');
    final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 3));
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    ScopeService.setCurrentUserId('user-a');
    await HiveService.initForTesting('${fixture.path}/hive', cipher: cipher);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    store = DriftWriteJournalStore(db);
    await startWriteGateRuntime(
      db,
      diag: (_) {},
      runtimeOverride: WriteGateRuntime(
        journal: store,
        executor: DriftJournalExecutor(
          journal: store,
          data: TrackerHiveExecutor(others: FakeExecutor()),
          inverseCipher: AesGcmInverseCipher(
            () async =>
                Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
          ),
        ),
        planFor: (_) async => null,
      ),
    );
  });
  tearDown(() async {
    TrackerEntryGateWriter.executor = null;
    RecordErasureHook.handler = null;
    RecordErasureHook.pendingFilter = null;
    RecordErasureHook.locker = null;
    RecordWriteLock.locker = null;
    ScopeService.setCurrentUserId(null);
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    await fixture.delete(recursive: true);
  });

  Map<String, dynamic> tracker(String id) => {
    'id': id,
    'title': 'T $id',
    'icon': 'category',
    'colorHex': '#5B8DEF',
    'sortOrder': 0,
    'isArchived': true,
    'valueType': 'numeric',
    'unit': '',
    'createdAtEpochMs': 1,
    'updatedAtEpochMs': 2,
  };
  Map<String, dynamic> entry(String id, String parent) => {
    'id': id,
    'trackerId': parent,
    'occurredAtEpochMs': 777,
    'entryDateEpochMs': 0,
    'valueNum': 4.0,
    'createdAtEpochMs': 1,
    'updatedAtEpochMs': 2,
  };

  Future<void> seed() async {
    for (final t in ['t-gone', 't-stay']) {
      await HiveService.writeTracker(t, tracker(t));
    }
    await TrackerEntryGateWriter.write(
      'e-gone',
      entry('e-gone', 't-gone'),
      op: WriteOp.create,
    );
    await TrackerEntryGateWriter.write(
      'e-stay',
      entry('e-stay', 't-stay'),
      op: WriteOp.create,
    );
  }

  JournalEntry row(String id, String recordId, {List<int> undo = const []}) =>
      JournalEntry(
        journalId: id,
        ts: 5,
        source: WriteSource.ui,
        origin: WriteOrigin.confirmed,
        kind: 'tracker_entry',
        op: WriteOp.update,
        recordId: recordId,
        occurredAt: 777,
        status: JournalStatus.applied,
        stepCount: 1,
        schemaVersion: 1,
        inverseEnc: Uint8List.fromList(undo),
      );

  test('günlükte silinen kaydın kimliği, olay zamanı ve ters bilgisi kalmaz; '
      'satırlar ve başka kayıtlar kalır', () async {
    await seed();
    final before = (await db.select(db.writeJournals).get()).length;
    await TrackerErasureService.deleteArchived(['t-gone']);
    final rows = await db.select(db.writeJournals).get();
    // İki silme (girdi, izci) eklendi; hiçbir satır düşmedi.
    expect(rows, hasLength(before + 2));
    expect(rows.where((r) => r.recordId.endsWith('-gone')), isEmpty);
    final traces = rows.where((r) => r.recordId.isEmpty).toList();
    expect(traces, hasLength(3));
    for (final r in traces) {
      expect(r.inverseEnc, isEmpty);
      expect(r.occurredAt, 0);
      expect(r.status, JournalStatus.applied.name);
      expect(r.kind, isNotEmpty);
      expect(r.ts, greaterThan(0));
    }
    final stay = rows.where((r) => r.recordId == 'e-stay').single;
    expect(stay.inverseEnc, isNotEmpty);
    expect(stay.occurredAt, 777);
  });

  test('bellekteki eski satırın durum yazımı kimliği geri getirmez', () async {
    await store.putJournal(row('j-1', 'e-1', undo: [1, 2]));
    final stale = (await store.getJournal('j-1'))!;
    await RecordErasureHook.erased('e-1');
    await store.putJournal(stale.copyWith(status: JournalStatus.failed));
    final after = (await store.getJournal('j-1'))!;
    expect(after.status, JournalStatus.failed);
    expect(after.recordId, isEmpty);
    expect(after.occurredAt, 0);
    expect(after.inverseEnc, isEmpty);
  });

  test('ters bilgisi önceden boşalmış satırın kimliği sonraki temizlikte '
      'gider', () async {
    await store.putJournal(row('j-old', 'e-old'));
    await HiveService.writePermanentErasures({'e-old': 'entry'});
    await seed();
    await TrackerErasureService.deleteArchived(['t-gone']);
    expect((await store.getJournal('j-old'))!.recordId, isEmpty);
  });

  test('yeniden eşitle yedeğinden ve çakışma kayıtlarından silinen kaydın '
      'kopyası gider, ötekiler kalır', () async {
    await seed();
    Map<String, dynamic> copy(String kind, Map<String, dynamic> record) => {
      'kind': kind,
      'record': record,
    };
    await ResyncBackupStore.write({
      'mixed': {
        'at': 10,
        'records': {
          't-gone': copy('tracker', tracker('t-gone')),
          // Yerelde artık olmayan, yalnız yedekte duran çocuk.
          'e-backup-only': copy('entry', entry('e-backup-only', 't-gone')),
          'e-stay': copy('entry', entry('e-stay', 't-stay')),
        },
      },
      'only-gone': {
        'at': 11,
        'records': {'e-gone': copy('entry', entry('e-gone', 't-gone'))},
      },
    });
    Map<String, dynamic> audit(String id, String parent) => {
      'id': 'a-$id',
      'entityType': 'entry',
      'entityId': id,
      'localSnapshot': entry(id, parent),
      'remoteSnapshot': entry(id, parent),
      'mergedSnapshot': entry(id, parent),
    };
    await HiveService.appendConflictAudit(audit('e-gone', 't-gone'));
    await HiveService.appendConflictAudit(audit('e-child', 't-gone'));
    await HiveService.appendConflictAudit(audit('e-stay', 't-stay'));

    await TrackerErasureService.deleteArchived(['t-gone']);

    final backups = ResyncBackupStore.read()! as Map;
    expect(jsonEncode(backups), isNot(contains('gone')));
    expect(backups.keys, ['mixed']);
    expect(((backups['mixed'] as Map)['records'] as Map).keys, ['e-stay']);
    expect((backups['mixed'] as Map)['at'], 10);
    final audits = HiveService.readConflictAudits();
    expect(audits.map((a) => a['entityId']), ['e-stay']);
    expect(jsonEncode(audits), isNot(contains('t-gone')));
  });

  Map<String, dynamic> backupOf(String id, String parent) => {
    'at': 1,
    'records': {
      id: {'kind': 'entry', 'record': entry(id, parent)},
    },
  };

  test('temizlik sürerken hesap değişirse yeni hesaba yazılmaz', () async {
    await HiveService.writePermanentErasures({'e-gone': 'entry'});
    await ResyncBackupStore.write({
      'gone': backupOf('e-gone', 't-1'),
      'stay': backupOf('e-stay', 't-1'),
    });
    final cleaning = ErasedRecordCopies.purge();
    ScopeService.setCurrentUserId('user-b');
    await cleaning;
    expect(ResyncBackupStore.read(), isNull);
    ScopeService.setCurrentUserId('user-a');
    expect((ResyncBackupStore.read()! as Map).keys, contains('stay'));
  });

  test('silme yarıda kalsa da kopyalar önce gitmiştir', () async {
    await seed();
    await ResyncBackupStore.write({
      'gone': backupOf('e-gone', 't-gone'),
      'stay': backupOf('e-stay', 't-stay'),
    });
    TrackerEntryGateWriter.executor = DriftJournalExecutor(
      journal: _RefusingJournal(db),
      data: TrackerHiveExecutor(others: FakeExecutor()),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
    await expectLater(
      TrackerErasureService.deleteArchived(['t-gone']),
      throwsA(anything),
    );
    expect((ResyncBackupStore.read()! as Map).keys, ['stay']);
  });

  test('başka hesabın yedeğine dokunulmaz', () async {
    await seed();
    final other = {
      'run': {
        'at': 1,
        'records': {
          'e-gone': {'kind': 'entry', 'record': entry('e-gone', 't-gone')},
        },
      },
    };
    ScopeService.setCurrentUserId('user-b');
    await ResyncBackupStore.write(other);
    ScopeService.setCurrentUserId('user-a');
    await TrackerErasureService.deleteArchived(['t-gone']);
    ScopeService.setCurrentUserId('user-b');
    expect(ResyncBackupStore.read(), other);
  });
}

class _RefusingJournal extends DriftWriteJournalStore {
  _RefusingJournal(super.db);
  @override
  Future<void> putJournal(JournalEntry e) => throw StateError('fixture');
}
