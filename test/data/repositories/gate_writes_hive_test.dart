// L2-039 W1 (requests/L2-038.md wishes 19:04): GateWrites.hive takes an
// idempotency key and returns the journal id, so a Hive write can be undone
// like a Drift write; the same key twice writes once.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/gate_writes.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

void main() {
  late AppDatabase db;
  late FakeExecutor data;
  late DriftJournalExecutor ex;
  var directWrites = 0;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    data = FakeExecutor();
    ex = DriftJournalExecutor.unsealedForTest(
      journal: DriftWriteJournalStore(db),
      data: data,
    );
    directWrites = 0;
  });
  tearDown(() => db.close());

  Future<WriteResult> write(
    String text, {
    String? key,
    String scope = 'a',
    String id = 'e1',
    WriteOp op = WriteOp.create,
  }) => GateWrites.hive(
    ex,
    box: 'tracker_entries',
    kind: 'tracker_entry',
    label: 'measure',
    scope: scope,
    id: id,
    stored: {'id': id, 'text': text},
    op: op,
    occurredAt: kNow,
    direct: () async => directWrites++,
    idempotencyKey: key,
  );

  Future<int> journalRows() async =>
      (await db.customSelect('SELECT 1 FROM write_journals').get()).length;

  test(
    'the same key twice writes once and answers the same journal id',
    () async {
      final first = await write('250 ml', key: 'tap-1');
      expect(first.status, WriteStatus.applied);
      expect(first.duplicate, isFalse);
      expect(first.journalId, 'j-tap-1');
      final second = await write('250 ml', key: 'tap-1');
      expect(second.status, WriteStatus.applied);
      expect(second.duplicate, isTrue);
      expect(second.journalId, 'j-tap-1');
      expect(data.writes, 1);
      expect(await journalRows(), 1);
      expect(directWrites, 0);
      final row = await ex.getJournal('j-tap-1');
      expect(row!.ownerRef, 'acct:a');
    },
  );

  test('without a key every call is its own write (old callers)', () async {
    final a = await write('one');
    final b = await write('two', op: WriteOp.update);
    expect(a.ok && b.ok, isTrue);
    expect(a.journalId, isNot(b.journalId));
    expect(data.writes, 2);
    expect(await journalRows(), 2);
  });

  test('the returned journal id undoes the write through the gate of the '
      'main database, by the owner only', () async {
    data.data['hive/tracker_entries/a/e1'] = {'id': 'e1', 'text': 'before'};
    final r = await write('after', key: 'k-up', op: WriteOp.update);
    expect(r.ok, isTrue);
    final gate = DriftJournaledWriter(db, families: const {}, planned: ex);
    expect(
      (await gate.undo(r.journalId!, ownerRef: 'acct:b')).status,
      UndoStatus.foreignOwner,
    );
    expect(data.data['hive/tracker_entries/a/e1']!['text'], 'after');
    final u = await gate.undo(r.journalId!, ownerRef: ownerRefForScope('a'));
    expect(u.status, UndoStatus.undone);
    expect(data.data['hive/tracker_entries/a/e1'], {
      'id': 'e1',
      'text': 'before',
    });
    // A retry of the first tap after the undo does not write it again.
    final retry = await write('after', key: 'k-up', op: WriteOp.update);
    expect(retry.duplicate, isTrue);
    expect(data.data['hive/tracker_entries/a/e1']!['text'], 'before');
  });

  test('a key used for another record or by another owner throws and writes '
      'nothing, also not the old way', () async {
    expect((await write('mine', key: 'k1')).ok, isTrue);
    final before = Map.of(data.data);
    await expectLater(write('other', key: 'k1', id: 'e2'), throwsStateError);
    await expectLater(write('of b', key: 'k1', scope: 'b'), throwsStateError);
    expect(data.data, before);
    expect(directWrites, 0);
    expect(await journalRows(), 1);
  });
}
