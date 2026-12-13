// LIFE-099c2a — açılış sırası: önce saklama (purge), sonra Recovery.
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/write_gate_startup.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

const _day = 24 * 3600 * 1000;

void main() {
  late AppDatabase db;
  late DriftWriteJournalStore store;
  late FakeExecutor data;
  final now = DateTime.fromMillisecondsSinceEpoch(kNow, isUtc: true);

  DriftJournalExecutor exec() =>
      DriftJournalExecutor.unsealedForTest(journal: store, data: data);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    store = DriftWriteJournalStore(db);
    data = FakeExecutor();
  });
  tearDown(() => db.close());

  JournalEntry row(String id, int ageDays, JournalStatus s) => JournalEntry(
    journalId: id,
    ts: kNow - ageDays * _day,
    source: WriteSource.chat,
    origin: WriteOrigin.confirmed,
    kind: 'movement',
    op: WriteOp.create,
    recordId: kRecId2,
    occurredAt: kNow,
    status: s,
    stepCount: 1,
    schemaVersion: 1,
    inverseEnc: Uint8List.fromList([1, 2, 3]),
  );

  test('eski applied boşalır, taze kalır; yarım intent Recovery ile '
      'tamamlanır; sonuç sayıları doğru', () async {
    await store.putJournal(row('old', 31, JournalStatus.applied));
    await store.putJournal(row('new', 1, JournalStatus.applied));
    final plan = planOf(makeReq(key: 'p'));
    await WriteGate.commit(plan, exec());
    final done = (await store.getJournal(plan.journal.journalId))!;
    // 40 günlük yarım intent: purge DOKUNMAZ, Recovery planla tamamlar
    await store.putJournal(
      JournalEntry(
        journalId: done.journalId,
        ts: kNow - 40 * _day,
        source: done.source,
        origin: done.origin,
        kind: done.kind,
        op: done.op,
        recordId: done.recordId,
        occurredAt: done.occurredAt,
        status: JournalStatus.intent,
        stepCount: done.stepCount,
        schemaVersion: done.schemaVersion,
        inverseEnc: done.inverseEnc,
      ),
    );
    await db.delete(db.writeJournalSteps).go();
    data.data.clear();

    final r = await runWriteGateStartup(
      journal: store,
      executor: exec(),
      planFor: (id) async => id == plan.journal.journalId ? plan : null,
      now: now,
    );
    expect(r.purgedRows, 1);
    expect(r.processedRows, 1);
    expect(r.purgeFailed, isFalse);
    expect((await store.getJournal('old'))!.inverseEnc, isEmpty);
    expect((await store.getJournal('new'))!.inverseEnc, isNotEmpty);
    expect(
      (await store.getJournal(plan.journal.journalId))!.status,
      JournalStatus.applied,
    );
    expect(data.data.containsKey('drift/$kRecId'), isTrue);
  });

  test('sıra: Recovery başladığında purge zaten bitmiş; intent ters bilgisi '
      'korunmuş', () async {
    final order = <String>[];
    final spy = _SpyExec(exec(), () async {
      final old = await store.getJournal('old');
      order.add(old!.inverseEnc.isEmpty ? 'purge-bitti' : 'purge-bitmedi');
    });
    await store.putJournal(row('old', 31, JournalStatus.applied));
    await store.putJournal(row('int', 45, JournalStatus.intent));
    final r = await runWriteGateStartup(
      journal: store,
      executor: spy,
      planFor: (id) async => null,
      now: now,
    );
    expect(r.purgedRows, 1); // intent'e dokunulmadı
    expect(order.first, 'purge-bitti');
    expect(r.processedRows, 1);
  });

  test('purge hatası görünür (purgeFailed) ve Recovery yine çalışır', () async {
    final plan = planOf(makeReq(key: 'p'));
    await WriteGate.commit(plan, exec());
    final done = (await store.getJournal(plan.journal.journalId))!;
    await store.putJournal(done.copyWith(status: JournalStatus.intent));
    await db.delete(db.writeJournalSteps).go();
    data.data.clear();
    final r = await runWriteGateStartup(
      journal: _BrokenPurgeStore(db),
      executor: exec(),
      planFor: (id) async => plan,
      now: now,
    );
    expect(r.purgeFailed, isTrue);
    expect(r.purgedRows, 0);
    expect(r.processedRows, 1);
    expect(
      (await store.getJournal(plan.journal.journalId))!.status,
      JournalStatus.applied,
    );
  });

  test('purge sayısı ve Recovery sayısı bağımsız; boş günlükte 0/0', () async {
    final r = await runWriteGateStartup(
      journal: store,
      executor: exec(),
      planFor: (id) async => null,
      now: now,
    );
    expect((r.purgedRows, r.processedRows), (0, 0));
  });
}

class _BrokenPurgeStore extends DriftWriteJournalStore {
  _BrokenPurgeStore(super.db);

  @override
  Future<int> purgeInverseOlderThan(Duration maxAge, {required DateTime now}) =>
      Future.error(Exception('saklama hatası'));
}

class _SpyExec extends DriftJournalExecutor {
  _SpyExec(DriftJournalExecutor inner, this.onFirstScan)
    : super.unsealedForTest(journal: inner.journal, data: inner.data);
  final Future<void> Function() onFirstScan;
  var _scanned = false;

  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus s) async {
    if (!_scanned) {
      _scanned = true;
      await onFirstScan();
    }
    return super.journalByStatus(s);
  }
}
