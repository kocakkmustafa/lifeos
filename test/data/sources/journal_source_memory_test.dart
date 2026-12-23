// L2-151 — the source memory is the write journal: written records stay
// known (also after an undo and after an erasure for good), per owner and per
// source, with owner and source taken literally.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class _Family implements TxFamily {
  _Family(this.db);
  final AppDatabase db;

  @override
  String get kind => 'test_measure';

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

  Future<void> put(String id, String owner) => db
      .into(db.records)
      .insertOnConflictUpdate(
        RecordsCompanion.insert(
          id: id,
          ownerRef: Value(owner),
          sourceRef: 'src/$id',
          kind: kind,
          kindVersion: 1,
          occurredAt: 1,
          recordedAt: 1,
          localDay: '2026-12-19',
          utcOffsetMinutes: 180,
          source: 'import',
          payload: jsonEncode({'steps': 4200}),
        ),
      );
}

SourceRecordRef _ref(String id, {String source = 'healthkit'}) =>
    SourceRecordRef(
      sourceId: source,
      externalId: id,
      readAt: DateTime(2026, 12, 20),
    );

void main() {
  late AppDatabase db;
  late DriftWriteJournalStore store;
  late JournalSourceMemory memory;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    store = DriftWriteJournalStore(db);
    memory = JournalSourceMemory(db);
  });
  tearDown(() => db.close());

  Future<void> row(
    String key, {
    required String owner,
    JournalStatus status = JournalStatus.applied,
    String? undoOf,
  }) => store.putJournal(
    JournalEntry(
      journalId: txJournalId(key),
      ts: 1,
      source: WriteSource.import,
      origin: WriteOrigin.confirmed,
      kind: 'test_measure',
      op: WriteOp.create,
      recordId: 'rec-$key',
      occurredAt: 1,
      status: status,
      stepCount: 1,
      schemaVersion: 27,
      inverseEnc: JournalEntry.emptyInverse,
      ownerRef: owner,
      undoOf: undoOf,
    ),
  );

  test('a write through the gate is known; after its undo it stays known as '
      'undone; the next attempt is known again', () async {
    final fam = _Family(db);
    final gate = DriftJournaledWriter(db, families: {fam.kind: fam});
    final ref = _ref('hk-1');
    expect(await memory.traces('acct:a', [ref]), isEmpty);

    final w = await gate.run(
      TxWrite(
        kind: fam.kind,
        op: WriteOp.create,
        recordId: 'm1',
        ownerRef: 'acct:a',
        source: WriteSource.import,
        occurredAt: 1,
        idempotencyKey: ref.key('acct:a'),
      ),
      () => fam.put('m1', 'acct:a'),
    );
    expect(w.ok, isTrue);
    expect(await memory.traces('acct:a', [ref]), {
      ref: const SourceTrace(lastAttempt: 1),
    });

    final u = await gate.undo(w.journalId!, ownerRef: 'acct:a');
    expect(u.status, UndoStatus.undone);
    final t = (await memory.traces('acct:a', [ref]))[ref]!;
    expect(t, const SourceTrace(lastAttempt: 1, undone: true));
    expect(t.nextAttempt, 2);

    final again = await gate.run(
      TxWrite(
        kind: fam.kind,
        op: WriteOp.create,
        recordId: 'm1',
        ownerRef: 'acct:a',
        source: WriteSource.import,
        occurredAt: 2,
        idempotencyKey: ref.key('acct:a', attempt: 2),
      ),
      () => fam.put('m1', 'acct:a'),
    );
    expect(again.ok, isTrue);
    expect(await memory.traces('acct:a', [ref]), {
      ref: const SourceTrace(lastAttempt: 2),
    });
  });

  test('an undo row of another owner, or one not applied, does not make a '
      'write undone', () async {
    final ref = _ref('u');
    final jid = txJournalId(ref.key('acct:a'));
    await row(ref.key('acct:a'), owner: 'acct:a');
    await row('undo-$jid', owner: 'acct:b', undoOf: jid);
    expect((await memory.traces('acct:a', [ref]))[ref]!.undone, isFalse);
    final ref2 = _ref('v');
    final jid2 = txJournalId(ref2.key('acct:a'));
    await row(ref2.key('acct:a'), owner: 'acct:a');
    await row(
      'undo-$jid2',
      owner: 'acct:a',
      undoOf: jid2,
      status: JournalStatus.failed,
    );
    expect((await memory.traces('acct:a', [ref2]))[ref2]!.undone, isFalse);
  });

  test(
    'a record erased for good stays known (its row keeps the key)',
    () async {
      final ref = _ref('hk-2');
      await row(ref.key('acct:a'), owner: 'acct:a');
      expect(await store.eraseRecordTrace('rec-${ref.key('acct:a')}'), 1);
      expect(await memory.traces('acct:a', [ref]), {
        ref: const SourceTrace(lastAttempt: 1),
      });
    },
  );

  test('only applied writes make a record known; failed, rolled back and '
      'intent rows still move the next attempt on', () async {
    await row(
      _ref('f').key('acct:a'),
      owner: 'acct:a',
      status: JournalStatus.failed,
    );
    await row(
      _ref('r').key('acct:a', attempt: 2),
      owner: 'acct:a',
      status: JournalStatus.rolledBack,
    );
    await row(
      _ref('i').key('acct:a'),
      owner: 'acct:a',
      status: JournalStatus.intent,
    );
    final t = await memory.traces('acct:a', [_ref('f'), _ref('r'), _ref('i')]);
    expect(t, {
      _ref('f'): const SourceTrace(lastAttempt: 1, written: false),
      _ref('r'): const SourceTrace(lastAttempt: 2, written: false),
      _ref('i'): const SourceTrace(lastAttempt: 1, written: false),
    });
    expect(t[_ref('r')]!.nextAttempt, 3);
  });

  test('written attempt 1, failed attempt 2: known, next attempt 3', () async {
    final ref = _ref('w');
    await row(ref.key('acct:a'), owner: 'acct:a');
    await row(
      ref.key('acct:a', attempt: 2),
      owner: 'acct:a',
      status: JournalStatus.failed,
    );
    expect(await memory.traces('acct:a', [ref]), {
      ref: const SourceTrace(lastAttempt: 2),
    });
  });

  test('a "replace" write counts as its attempt', () async {
    final ref = _ref('hk-3');
    await row('${ref.key('acct:a', attempt: 3)}:replace', owner: 'acct:a');
    expect(await memory.traces('acct:a', [ref]), {
      ref: const SourceTrace(lastAttempt: 3),
    });
  });

  test('one phone, two accounts, the same platform record: each owner sees '
      'only its own write', () async {
    final ref = _ref('same-id');
    await row(ref.key('acct:a'), owner: 'acct:a');
    expect(await memory.traces('acct:b', [ref]), isEmpty);
    await row(ref.key('acct:b'), owner: 'acct:b');
    expect((await memory.traces('acct:b', [ref])).keys, [ref]);
    expect(await memory.traces('', [ref]), isEmpty);
  });

  test(
    'a row whose key names A but whose owner column is B is not A\'s',
    () async {
      final ref = _ref('x');
      await row(ref.key('acct:a'), owner: 'acct:b');
      expect(await memory.traces('acct:a', [ref]), isEmpty);
    },
  );

  group('owner and source are taken literally', () {
    test('% and _ in the owner do not match other owners', () async {
      // An owner 'acct:%' must not see 'acct:a', 'acct:_' must not see 'acct:b'.
      await row(_ref('1').key('acct:a'), owner: 'acct:%');
      await row(_ref('1').key('acct:b'), owner: 'acct:_');
      expect(await memory.traces('acct:%', [_ref('1')]), isEmpty);
      expect(await memory.traces('acct:_', [_ref('1')]), isEmpty);
      await row(_ref('1').key('acct:%'), owner: 'acct:%');
      expect((await memory.traces('acct:%', [_ref('1')])).keys, [_ref('1')]);
      expect(await memory.traces('acct:_', [_ref('1')]), isEmpty);
    });

    test('% and _ in the source do not match other sources', () async {
      await row(
        _ref('1', source: 'file:fuelio').key('acct:a'),
        owner: 'acct:a',
      );
      expect(
        await memory.traces('acct:a', [
          _ref('1', source: 'file:%'),
          _ref('1', source: 'file:fueli_'),
          _ref('1', source: 'file'),
        ]),
        isEmpty,
      );
    });

    test(
      'a ":" in the owner cannot borrow a source of another owner',
      () async {
        // Owner 'acct:a:healthkit' reading source 'x' has the prefix
        // 'j-src:acct:a:healthkit:x:'; owner 'acct:a' reading 'healthkit' with
        // externalId 'x:1' has 'j-src:acct:a:healthkit:x:1:1'. Same text, other
        // owner column: never mixed.
        await row(_ref('x:1').key('acct:a'), owner: 'acct:a');
        expect(
          await memory.traces('acct:a:healthkit', [_ref('1', source: 'x')]),
          isEmpty,
        );
        expect((await memory.traces('acct:a', [_ref('x:1')])).keys, [
          _ref('x:1'),
        ]);
      },
    );

    test('% and _ in the external id match only that id', () async {
      await row(_ref('a%').key('acct:a'), owner: 'acct:a');
      await row(_ref('b_').key('acct:a'), owner: 'acct:a');
      expect(
        await memory.traces('acct:a', [_ref('a1'), _ref('bc'), _ref('a')]),
        isEmpty,
      );
      expect(
        (await memory.traces('acct:a', [_ref('a%'), _ref('b_')])).keys.toSet(),
        {_ref('a%'), _ref('b_')},
      );
    });

    test('rows that are not a source write of that form are ignored', () async {
      await row('src:acct:a:healthkit:', owner: 'acct:a');
      await row('src:acct:a:healthkit:id:x', owner: 'acct:a');
      await row('src:acct:a:healthkit:id:0', owner: 'acct:a');
      await row('src:acct:a:healthkit:id:01', owner: 'acct:a');
      await row('story:acct:a:healthkit:id:1', owner: 'acct:a');
      expect(await memory.traces('acct:a', [_ref('id')]), isEmpty);
    });
  });

  test('refs of two sources in one call: one answer per source', () async {
    await row(_ref('1').key('acct:a'), owner: 'acct:a');
    await row(
      _ref('1', source: 'health_connect').key('acct:a'),
      owner: 'acct:a',
    );
    final t = await memory.traces('acct:a', [
      _ref('1'),
      _ref('1', source: 'health_connect'),
      _ref('2'),
    ]);
    expect(t.keys.toSet(), {_ref('1'), _ref('1', source: 'health_connect')});
  });

  test('sortRead with the journal: known records are not offered and the '
      'undone ones are counted', () async {
    await row(_ref('a').key('acct:a'), owner: 'acct:a');
    await row(
      _ref('d').key('acct:a'),
      owner: 'acct:a',
      status: JournalStatus.failed,
    );
    await row(_ref('b').key('acct:a'), owner: 'acct:a');
    await row(
      'undo-${txJournalId(_ref('b').key('acct:a'))}',
      owner: 'acct:a',
      undoOf: txJournalId(_ref('b').key('acct:a')),
    );
    SourceRecord rec(String id) =>
        SourceRecord(ref: _ref(id), type: 'steps', day: '2026-12-19');
    final s = await sortRead(
      SourceRead(
        sourceId: 'healthkit',
        readAt: DateTime(2026, 12, 20),
        records: [rec('a'), rec('b'), rec('c'), rec('d')],
      ),
      ownerRef: 'acct:a',
      memory: memory,
    );
    expect(s.fresh.map((r) => r.ref.externalId), ['c', 'd']);
    expect(s.known.map((r) => r.ref.externalId), ['a', 'b']);
    expect(s.undoneCount, 1);
    final st = statusOfSorted(s);
    expect([st.newCount, st.knownCount, st.undoneCount], [2, 2, 1]);
  });
}
