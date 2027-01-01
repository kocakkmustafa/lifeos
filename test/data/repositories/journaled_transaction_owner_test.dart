// L2-039: the gate of the main database refuses a record of another owner
// (contract requests/L2-038.md section 5, TxFamily.read names the owner) and
// keeps the owner of a write across an account switch (section 6 point 4).
import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// A family over `records` (schema 27); [read] names the owner like Drift's
/// `toJson`. [onRestore] lets a test hold an undo inside its transaction.
class _Family implements TxFamily {
  _Family(this.db);
  final AppDatabase db;
  Future<void> Function()? onRestore;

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
    await onRestore?.call();
    await (db.delete(db.records)..where((t) => t.id.equals(recordId))).go();
    if (state != null) {
      await db.into(db.records).insert(RecordRow.fromJson(state));
    }
  }

  /// The one record [id] under [owner]. Since schema 30 the key names the
  /// owner, so a record that changes its owner is written as its removal and
  /// its insert; this family still finds a record by its id alone.
  Future<void> put(String id, String owner, String text, {int rev = 1}) async {
    await (db.delete(db.records)..where((t) => t.id.equals(id))).go();
    await db
        .into(db.records)
        .insert(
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
  }

  Future<String?> text(String id) async {
    final r = await (db.select(
      db.records,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return r == null ? null : jsonDecode(r.payload)['text'] as String;
  }

  Future<String?> owner(String id) async => (await (db.select(
    db.records,
  )..where((t) => t.id.equals(id))).getSingleOrNull())?.ownerRef;
}

void main() {
  late AppDatabase db;
  late _Family fam;

  DriftJournaledWriter gate() =>
      DriftJournaledWriter(db, families: {fam.kind: fam});

  TxWrite tx(WriteOp op, String key, String owner, {String id = 'r1'}) =>
      TxWrite(
        kind: fam.kind,
        op: op,
        recordId: id,
        ownerRef: owner,
        source: WriteSource.ui,
        occurredAt: 1000,
        idempotencyKey: key,
        enqueueSync: true,
      );

  Future<List<Map<String, Object?>>> rows(String table) async => [
    for (final r in await db.customSelect('SELECT * FROM $table').get()) r.data,
  ];

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    fam = _Family(db);
  });
  tearDown(() async {
    WriteGateBarrier.hold = null;
    AccountSwitchBarrier.debugReset();
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  test('txOwnerOf reads the owner of a state', () {
    expect(txOwnerOf(null), isNull);
    expect(txOwnerOf({'id': 'x'}), isNull);
    expect(txOwnerOf({kTxOwnerField: 'acct:a'}), 'acct:a');
    expect(txOwnerOf({kTxOwnerField: 3}), isNull);
  });

  test('a change of a record that names another owner is refused and leaves '
      'nothing', () async {
    await fam.put('r1', 'acct:b', 'of b');
    final r = await gate().run(
      tx(WriteOp.update, 'k1', 'acct:a'),
      () => fam.put('r1', 'acct:a', 'taken by a', rev: 2),
    );
    expect(r.status, WriteStatus.rejected);
    expect(r.error, 'kayıt başka sahipte');
    expect(await fam.text('r1'), 'of b');
    expect(await fam.owner('r1'), 'acct:b');
    expect(await rows('write_journals'), isEmpty);
    expect(await rows('record_outbox'), isEmpty);
  });

  test('a change that gives the record to another owner, or takes its owner '
      'away, is rolled back', () async {
    final g = gate();
    final r = await g.run(
      tx(WriteOp.create, 'k1', 'acct:a'),
      () => fam.put('r1', 'acct:b', 'written for b'),
    );
    expect(r.status, WriteStatus.rejected);
    expect(await rows('records'), isEmpty);
    expect(await rows('write_journals'), isEmpty);

    await fam.put('r1', 'acct:a', 'of a');
    final cleared = await g.run(
      tx(WriteOp.update, 'k2', 'acct:a'),
      () => fam.put('r1', '', 'unowned now', rev: 2),
    );
    expect(cleared.status, WriteStatus.rejected);
    expect(await fam.owner('r1'), 'acct:a');
    expect(await fam.text('r1'), 'of a');
    expect(await rows('write_journals'), isEmpty);
  });

  test('a row of no named owner is the family\'s rule: the gate lets it '
      'through and journals the writer', () async {
    await fam.put('r1', '', 'bare');
    final r = await gate().run(
      tx(WriteOp.update, 'k1', 'guest'),
      () => fam.put('r1', '', 'bare 2', rev: 2),
    );
    expect(r.ok, isTrue);
    expect((await rows('write_journals')).single['owner_ref'], 'guest');
  });

  test('undo when the record names another owner now: foreignOwner, nothing '
      'changes', () async {
    final g = gate();
    expect(
      (await g.run(
        tx(WriteOp.create, 'k1', 'acct:a'),
        () => fam.put('r1', 'acct:a', 'of a'),
      )).ok,
      isTrue,
    );
    // The record moved to B after the write (outside the gate).
    await fam.put('r1', 'acct:b', 'of a', rev: 2);
    final u = await g.undo('j-k1', ownerRef: 'acct:a');
    expect(u.status, UndoStatus.foreignOwner);
    expect(await fam.owner('r1'), 'acct:b');
    expect(await fam.text('r1'), 'of a');
    expect(await rows('write_journals'), hasLength(1));
  });

  group('account switch through the barrier', () {
    setUp(() {
      WriteGateBarrier.hold = AccountSwitchBarrier.hold;
      ScopeService.setCurrentUserId('a');
    });

    String owner() => ownerRefForScope(ScopeService.currentScope());

    test('run: a switch to B waits for A\'s write; A\'s row never takes B, '
        'B cannot change it', () async {
      final g = gate();
      final inApply = Completer<void>();
      final release = Completer<void>();
      String? scopeAtEnd;
      final w = tx(WriteOp.create, 'k1', owner());
      final running = g.run(w, () async {
        await fam.put('r1', w.ownerRef, 'of a');
        inApply.complete();
        await release.future;
        scopeAtEnd = ScopeService.currentScope();
      });
      await inApply.future;
      final switched = AccountSwitchBarrier.switchTo('b');
      expect(switched, isA<Future<void>>(), reason: 'the switch waits');
      expect(ScopeService.currentScope(), 'a');
      release.complete();
      expect((await running).ok, isTrue);
      await switched;
      expect(scopeAtEnd, 'a');
      expect(ScopeService.currentScope(), 'b');

      final j = (await rows('write_journals')).single;
      expect(j['owner_ref'], 'acct:a');
      expect(await fam.owner('r1'), 'acct:a');
      expect(
        {for (final o in await rows('record_outbox')) o['owner_ref']},
        {'acct:a'},
      );

      // B, now active, takes its owner once and cannot change A's record.
      final byB = await g.run(
        tx(WriteOp.update, 'k2', owner()),
        () => fam.put('r1', owner(), 'by b', rev: 2),
      );
      expect(byB.status, WriteStatus.rejected);
      expect(await fam.text('r1'), 'of a');
      expect(
        (await g.undo('j-k1', ownerRef: owner())).status,
        UndoStatus.foreignOwner,
      );
      expect(await fam.owner('r1'), 'acct:a');
    });

    test(
      'undo: a switch to B waits for A\'s undo; the undo row keeps A',
      () async {
        final g = gate();
        expect(
          (await g.run(
            tx(WriteOp.update, 'k1', owner()),
            () => fam.put('r1', 'acct:a', 'after'),
          )).ok,
          isTrue,
        );
        final inRestore = Completer<void>();
        final release = Completer<void>();
        fam.onRestore = () async {
          inRestore.complete();
          await release.future;
        };
        final undoing = g.undo('j-k1', ownerRef: owner());
        await inRestore.future;
        final switched = AccountSwitchBarrier.switchTo('b');
        expect(switched, isA<Future<void>>(), reason: 'the switch waits');
        expect(ScopeService.currentScope(), 'a');
        release.complete();
        final u = await undoing;
        expect(u.status, UndoStatus.undone);
        await switched;
        expect(ScopeService.currentScope(), 'b');
        expect(await rows('records'), isEmpty);
        final undoRow = (await rows(
          'write_journals',
        )).firstWhere((r) => r['undo_of'] == 'j-k1');
        expect(undoRow['owner_ref'], 'acct:a');
        expect(
          {for (final o in await rows('record_outbox')) o['owner_ref']},
          {'acct:a'},
        );
      },
    );
  });
}
