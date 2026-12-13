// LIFE-099c2b1 — açılış bağlaması, kalıcı silmede ters bilgi temizliği,
// Error'lu purge ve erase sonrası Recovery.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/write_gate_startup.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

class _ErrorPurgeStore extends DriftWriteJournalStore {
  _ErrorPurgeStore(super.db);
  @override
  Future<int> purgeInverseOlderThan(Duration maxAge, {required DateTime now}) =>
      throw StateError('purge Error');
}

void main() {
  late AppDatabase db;
  late DriftWriteJournalStore store;
  late FakeExecutor data;
  final now = DateTime.fromMillisecondsSinceEpoch(kNow, isUtc: true);

  DriftJournalExecutor exec() =>
      DriftJournalExecutor.unsealedForTest(journal: store, data: data);

  setUp(() {
    WriteGateRuntime.resetForTest();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    store = DriftWriteJournalStore(db);
    data = FakeExecutor();
  });
  tearDown(() async {
    WriteGateRuntime.resetForTest();
    await db.close();
  });

  Future<WritePlan> committedPlan(String key) async {
    final plan = planOf(makeReq(key: key));
    await WriteGate.commit(plan, exec());
    return plan;
  }

  test('açılış bağlaması: tutucu kurulur, kanca bağlanır, tanı satırı '
      'değer içermez, ikinci çağrı yok sayılır', () async {
    final lines = <String>[];
    final rt = WriteGateRuntime(
      journal: store,
      executor: exec(),
      planFor: (_) async => null,
    );
    final r = await startWriteGateRuntime(
      db,
      runtimeOverride: rt,
      clock: () => now,
      diag: lines.add,
    );
    expect(r, isNotNull);
    expect(WriteGateRuntime.current, same(rt));
    expect(RecordErasureHook.handler, isNotNull);
    expect(lines.single, startsWith('write_gate_startup: ok'));
    expect(
      await startWriteGateRuntime(db, runtimeOverride: rt, diag: lines.add),
      isNull,
    );
    expect(lines, hasLength(1));
  });

  test('açılış hatası yakalanır: fırlatmaz, yalnız tür adı yazılır', () async {
    final lines = <String>[];
    final rt = WriteGateRuntime(
      journal: _ErrorPurgeStore(db),
      executor: _ThrowingExec(),
      planFor: (_) async => null,
    );
    final r = await startWriteGateRuntime(
      db,
      runtimeOverride: rt,
      clock: () => now,
      diag: lines.add,
    );
    expect(r, isNull);
    expect(lines.single, startsWith('write_gate_startup: hata '));
  });

  test('purge Error atarsa purgeFailed true ve Recovery yine koşar', () async {
    final plan = await committedPlan('p');
    final done = (await store.getJournal(plan.journal.journalId))!;
    await store.putJournal(done.copyWith(status: JournalStatus.intent));
    await db.delete(db.writeJournalSteps).go();
    data.data.clear();
    final r = await runWriteGateStartup(
      journal: _ErrorPurgeStore(db),
      executor: exec(),
      planFor: (_) async => plan,
      now: now,
    );
    expect(r.purgeFailed, isTrue);
    expect(r.processedRows, 1);
    expect(
      (await store.getJournal(plan.journal.journalId))!.status,
      JournalStatus.applied,
    );
  });

  test(
    'kalıcı silme kancası ters bilgiyi siler; işleyici yoksa sessiz',
    () async {
      await RecordErasureHook.erased('x'); // işleyici yok: fırlatmaz
      final plan = await committedPlan('e');
      final id = plan.journal.journalId;
      expect((await store.getJournal(id))!.inverseEnc, isNotEmpty);
      final rt = WriteGateRuntime(
        journal: store,
        executor: exec(),
        planFor: (_) async => null,
      );
      await startWriteGateRuntime(db, runtimeOverride: rt, clock: () => now);
      await RecordErasureHook.erased(plan.journal.recordId);
      expect((await store.getJournal(id))!.inverseEnc, isEmpty);
    },
  );

  test('erase sonrası Recovery silinmiş kaydı yeniden yazmaz, satır '
      'failed', () async {
    final plan = await committedPlan('r');
    final id = plan.journal.journalId;
    final done = (await store.getJournal(id))!;
    await store.putJournal(done.copyWith(status: JournalStatus.intent));
    await db.delete(db.writeJournalSteps).go();
    await store.eraseInverseForRecord(done.recordId);
    data.data.clear(); // kayıt silinmiş
    final n = await Recovery.run(exec(), (_) async => plan);
    expect(n, 1);
    expect((await store.getJournal(id))!.status, JournalStatus.failed);
    expect(data.data, isEmpty, reason: 'silinmiş kayıt yeniden yazılmamalı');
  });
}

class _ThrowingExec extends DriftJournalExecutor {
  _ThrowingExec()
    : super.unsealedForTest(
        journal: DriftWriteJournalStore(
          AppDatabase.forTesting(NativeDatabase.memory()),
        ),
        data: FakeExecutor(),
      );
  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus status) =>
      throw StateError('x');
}
