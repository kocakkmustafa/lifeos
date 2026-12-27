// L2-039: one transaction holds the change, the journal row and the outbox
// entry; undo needs the owner key (contract requests/L2-038.md 2, 4, 5, 6).
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/write_gate/confirmed_entry_hook.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// A family over the `records` table of schema 27: enough of a real Drift
/// writer to prove the gate without the files of L2-041 to L2-044.
class _RecordFamily implements TxFamily {
  _RecordFamily(this.db);
  final AppDatabase db;

  @override
  String get kind => 'test_note';

  @override
  Future<Map<String, Object?>?> read(String recordId) async {
    final r = await (db.select(
      db.records,
    )..where((t) => t.id.equals(recordId))).getSingleOrNull();
    return r?.toJson();
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    await (db.delete(db.records)..where((t) => t.id.equals(recordId))).go();
    if (state != null) {
      await db.into(db.records).insert(RecordRow.fromJson(state));
    }
  }

  Future<void> put(String id, String owner, String text, {int rev = 1}) => db
      .into(db.records)
      .insertOnConflictUpdate(
        RecordsCompanion.insert(
          id: id,
          ownerRef: Value(owner),
          sourceRef: 'new/$id',
          kind: kind,
          kindVersion: 1,
          occurredAt: 1,
          recordedAt: 1,
          localDay: '2026-12-23',
          utcOffsetMinutes: 180,
          source: 'manual',
          revision: Value(rev),
          payload: jsonEncode({'text': text}),
        ),
      );

  Future<void> remove(String id) =>
      (db.delete(db.records)..where((t) => t.id.equals(id))).go();
}

void main() {
  late AppDatabase db;
  late _RecordFamily fam;

  DriftJournaledWriter gate({void Function(TxStep)? cut}) =>
      DriftJournaledWriter(db, families: {fam.kind: fam}, cutAt: cut);

  TxWrite tx(
    WriteOp op,
    String key, {
    String id = 'r1',
    String owner = 'acct:a',
    bool sync = true,
  }) => TxWrite(
    kind: fam.kind,
    op: op,
    recordId: id,
    ownerRef: owner,
    source: WriteSource.ui,
    occurredAt: 1000,
    idempotencyKey: key,
    enqueueSync: sync,
  );

  Future<List<Map<String, Object?>>> rows(String table) async => [
    for (final r in await db.customSelect('SELECT * FROM $table').get()) r.data,
  ];

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    fam = _RecordFamily(db);
  });
  tearDown(() => db.close());

  test('a confirmed new record of a person is heard once, an automatic, '
      'changed or failed one not (L2-220a)', () async {
    var heard = 0;
    ConfirmedEntryHook.onCreated = () => heard++;
    addTearDown(() => ConfirmedEntryHook.onCreated = null);
    TxWrite w(WriteOp op, String key, WriteSource source) => TxWrite(
      kind: fam.kind,
      op: op,
      recordId: 'heard',
      ownerRef: 'acct:a',
      source: source,
      occurredAt: 1,
      idempotencyKey: key,
    );
    Future<void> put() => fam.put('heard', 'acct:a', 'x');
    final g = gate();
    await g.run(w(WriteOp.create, 'h0', WriteSource.import), put);
    await g.run(
      w(WriteOp.create, 'h1', WriteSource.chat),
      () async => throw StateError('x'),
    );
    await g.run(w(WriteOp.update, 'h2', WriteSource.chat), put);
    expect(heard, 0);
    await g.run(w(WriteOp.create, 'h3', WriteSource.chat), put);
    await g.run(w(WriteOp.create, 'h3', WriteSource.chat), put);
    expect(heard, 1);
  });

  test('create, change and delete each leave one applied row of the owner, '
      'no value in a plain column', () async {
    final g = gate();
    expect(
      (await g.run(
        tx(WriteOp.create, 'k1'),
        () => fam.put('r1', 'acct:a', 'secret-1'),
      )).ok,
      isTrue,
    );
    expect(
      (await g.run(
        tx(WriteOp.update, 'k2'),
        () => fam.put('r1', 'acct:a', 'secret-2', rev: 2),
      )).ok,
      isTrue,
    );
    expect(
      (await g.run(tx(WriteOp.delete, 'k3'), () => fam.remove('r1'))).ok,
      isTrue,
    );
    final journal = await rows('write_journals');
    expect([for (final r in journal) r['op']], ['create', 'update', 'delete']);
    for (final r in journal) {
      expect(r['status'], 'applied');
      expect(r['owner_ref'], 'acct:a');
      expect(r['kind'], 'test_note');
      expect(r['source'], 'ui');
      expect(r['undo_of'], isNull);
      for (final e in r.entries) {
        if (e.key == 'inverse_enc') continue;
        expect('${e.value}', isNot(contains('secret')), reason: e.key);
      }
    }
    final outbox = await rows('record_outbox');
    expect([for (final o in outbox) o['revision']], [1, 2, 3]);
    expect({for (final o in outbox) o['owner_ref']}, {'acct:a'});
    expect(await rows('records'), isEmpty);
  });

  for (final step in TxStep.values) {
    test('a cut at ${step.name} leaves all of it or none of it', () async {
      await fam.put('r1', 'acct:a', 'before');
      final before = await rows('records');
      final r =
          await gate(
            cut: (s) {
              if (s == step) throw StateError('cut');
            },
          ).run(
            tx(WriteOp.update, 'k1'),
            () => fam.put('r1', 'acct:a', 'after', rev: 2),
          );
      expect(r.status, WriteStatus.failed);
      expect(await rows('records'), before);
      expect(await rows('write_journals'), isEmpty);
      expect(await rows('record_outbox'), isEmpty);
      // The same write again, uncut, goes through once.
      expect(
        (await gate().run(
          tx(WriteOp.update, 'k1'),
          () => fam.put('r1', 'acct:a', 'after', rev: 2),
        )).ok,
        isTrue,
      );
      expect((await rows('write_journals')).length, 1);
    });
  }

  test('a repeated key is a duplicate; a key of another record, an empty '
      'owner and an unknown kind are refused and write nothing', () async {
    final g = gate();
    await g.run(tx(WriteOp.create, 'k1'), () => fam.put('r1', 'acct:a', 'x'));
    var calls = 0;
    final again = await g.run(tx(WriteOp.create, 'k1'), () async => calls++);
    expect(again.duplicate, isTrue);
    expect(
      (await g.run(
        tx(WriteOp.create, 'k1', id: 'r2'),
        () async => calls++,
      )).status,
      WriteStatus.rejected,
    );
    expect(
      (await g.run(
        tx(WriteOp.create, 'k2', owner: ''),
        () async => calls++,
      )).status,
      WriteStatus.rejected,
    );
    const other = TxWrite(
      kind: 'nobody',
      op: WriteOp.create,
      recordId: 'r3',
      ownerRef: 'acct:a',
      source: WriteSource.ui,
      occurredAt: 1,
      idempotencyKey: 'k3',
    );
    expect(
      (await g.run(other, () async => calls++)).status,
      WriteStatus.rejected,
    );
    expect(calls, 0);
    expect((await rows('write_journals')).length, 1);
  });

  test('undo by the owner brings the prior state back exactly; another owner '
      'and a second undo change nothing', () async {
    final g = gate();
    await fam.put('r1', 'acct:a', 'before');
    final before = await rows('records');
    final w = await g.run(
      tx(WriteOp.update, 'k1'),
      () => fam.put('r1', 'acct:a', 'after', rev: 2),
    );
    final changed = await rows('records');

    expect(
      (await g.undo(w.journalId!, ownerRef: 'acct:b')).status,
      UndoStatus.foreignOwner,
    );
    expect(await rows('records'), changed);

    final u = await g.undo(w.journalId!, ownerRef: 'acct:a');
    expect(u.status, UndoStatus.undone);
    expect(await rows('records'), before);
    final undoRow = (await rows('write_journals')).last;
    expect(undoRow['undo_of'], w.journalId);
    expect(undoRow['owner_ref'], 'acct:a');
    expect(undoRow['journal_id'], undoJournalId(w.journalId!));

    final again = await g.undo(w.journalId!, ownerRef: 'acct:a');
    expect(again.status, UndoStatus.duplicate);
    expect(await rows('records'), before);
    expect((await rows('write_journals')).length, 2);
    // The undo is queued like the write it undid.
    expect(
      [for (final o in await rows('record_outbox')) o['revision']],
      [1, 2],
    );
  });

  test(
    'undo of a create removes the record; of a delete puts it back',
    () async {
      final g = gate();
      final c = await g.run(
        tx(WriteOp.create, 'k1', sync: false),
        () => fam.put('r1', 'acct:a', 'x'),
      );
      expect((await g.undo(c.journalId!, ownerRef: 'acct:a')).ok, isTrue);
      expect(await rows('records'), isEmpty);

      await fam.put('r2', 'acct:a', 'kept');
      final kept = await rows('records');
      final d = await g.run(
        tx(WriteOp.delete, 'k2', id: 'r2', sync: false),
        () => fam.remove('r2'),
      );
      expect(await rows('records'), isEmpty);
      expect((await g.undo(d.journalId!, ownerRef: 'acct:a')).ok, isTrue);
      expect(await rows('records'), kept);
    },
  );

  test('a row without an owner, an expired prior value and a later write '
      'refuse the undo and change nothing', () async {
    final g = gate();
    await fam.put('r1', 'acct:a', 'v1');
    final w = await g.run(
      tx(WriteOp.update, 'k1'),
      () => fam.put('r1', 'acct:a', 'v2', rev: 2),
    );

    // Someone wrote in between: nothing is overwritten.
    await fam.put('r1', 'acct:a', 'v3', rev: 3);
    final later = await rows('records');
    expect(
      (await g.undo(w.journalId!, ownerRef: 'acct:a')).status,
      UndoStatus.interfered,
    );
    expect(await rows('records'), later);

    // A row from before schema 27 has no owner.
    await db.customStatement("UPDATE write_journals SET owner_ref = ''");
    expect(
      (await g.undo(w.journalId!, ownerRef: 'acct:a')).status,
      UndoStatus.foreignOwner,
    );
    expect(
      (await g.undo(w.journalId!, ownerRef: '')).status,
      UndoStatus.foreignOwner,
    );

    // Permanent erasure empties the prior value; it never comes back.
    await db.customStatement("UPDATE write_journals SET owner_ref = 'acct:a'");
    await DriftWriteJournalStore(db).eraseRecordTrace('r1');
    final undo = await g.undo(w.journalId!, ownerRef: 'acct:a');
    expect(undo.status, anyOf(UndoStatus.expired, UndoStatus.unknown));
    expect(await rows('records'), later);
    expect(
      (await g.undo('j-none', ownerRef: 'acct:a')).status,
      UndoStatus.unknown,
    );
  });

  test('the prior value is emptied after 30 days: undo is expired', () async {
    final g = gate();
    await fam.put('r1', 'acct:a', 'v1');
    final w = await g.run(
      tx(WriteOp.update, 'k1'),
      () => fam.put('r1', 'acct:a', 'v2', rev: 2),
    );
    await DriftWriteJournalStore(db).purgeInverseOlderThan(
      const Duration(days: 30),
      now: DateTime.now().add(const Duration(days: 31)),
    );
    expect(
      (await g.undo(w.journalId!, ownerRef: 'acct:a')).status,
      UndoStatus.expired,
    );
  });

  test('a kind registered twice is an error of the start', () {
    expect(() => writeFamilies(db, extra: [fam, fam]), throwsStateError);
    expect(writeFamilies(db, extra: [fam]).keys, contains('test_note'));
  });
}
