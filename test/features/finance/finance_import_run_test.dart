// L2-043: the import run keyed by the content of its file
// (requests/L2-151.md section 10 point 6, section 11): one journaled write of
// the rows the owner does not hold yet; the same file again is a duplicate.
// In-memory SQLite; synthetic values only.
import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/finance_gate_write.dart';
import 'package:lifeos/data/repositories/write/finance_import_run_store.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

late AppDatabase db;

ImportRunRow _row(String rowId, double amount, {String day = '2026-12-02'}) {
  final at = DateTime.utc(2026, 12, 2, 10);
  return ImportRunRow(
    rowId,
    FinanceTransaction(
      id: 'ignored',
      date: day,
      type: 'expense',
      amount: amount,
      category: 'general',
      note: 'n',
      createdAt: at,
      updatedAt: at,
    ),
  );
}

Future<List<Map<String, Object?>>> _tx() async => [
  for (final r
      in await db
          .customSelect(
            'SELECT id, owner_ref, amount, deleted_at FROM finance_transactions '
            'ORDER BY id',
          )
          .get())
    r.data,
];

Future<List<WriteJournalRow>> _journal() => db.select(db.writeJournals).get();

void main() {
  late DriftJournaledWriter gate;
  late FinanceImportRunStore runs;
  void Function(TxStep)? cut;

  String owner() => FinanceOwner.capture().ref;

  setUp(() {
    AccountSwitchBarrier.debugReset();
    ScopeService.setCurrentUserId('synthetic-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    cut = null;
    gate = DriftJournaledWriter(
      db,
      families: writeFamilies(db),
      cutAt: (s) => cut?.call(s),
    );
    JournaledWriters.current = gate;
    runs = FinanceImportRunStore(db, () {
      final o = FinanceOwner.capture();
      return (ref: o.ref, check: o.check);
    });
  });
  tearDown(() async {
    JournaledWriters.current = null;
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  test('a run is ONE journal row of its owner; its rows carry the owner and '
      'keyed ids', () async {
    final r = await runs.recordImportRun(
      owner(),
      batchId: 'b1',
      rows: [_row('r1', 10), _row('r2', 20)],
    );
    expect(r.duplicate, isFalse);
    expect(r.writtenRowIds, ['r1', 'r2']);
    expect(r.heldRowIds, isEmpty);
    expect(r.journalId, txJournalId(FinanceImportRuns.runKey(owner(), 'b1')));
    final j = await _journal();
    expect(j.single.kind, FinanceImportRuns.kind);
    expect(j.single.ownerRef, owner());
    expect(j.single.recordId, FinanceImportRuns.runId(owner(), 'b1'));
    expect(j.single.status, 'applied');
    expect([for (final t in await _tx()) t['id']], ['imr-b1-r1', 'imr-b1-r2']);
    expect({for (final t in await _tx()) t['owner_ref']}, {owner()});
  });

  test('the same file again is a duplicate: no row, no journal row', () async {
    final first = await runs.recordImportRun(
      owner(),
      batchId: 'b1',
      rows: [_row('r1', 10)],
    );
    final before = await _tx();
    final again = await runs.recordImportRun(
      owner(),
      batchId: 'b1',
      rows: [_row('r1', 10)],
    );
    expect(again.duplicate, isTrue);
    expect(again.journalId, first.journalId);
    expect(again.writtenRowIds, isEmpty);
    expect(await _tx(), before);
    expect(await _journal(), hasLength(1));
  });

  test('a newer file with old rows writes only the rows not held yet; held '
      'rows are named', () async {
    await runs.recordImportRun(
      owner(),
      batchId: 'b1',
      rows: [_row('r1', 10), _row('r2', 20)],
    );
    expect(await runs.heldRowIds(owner(), {'r1', 'r2', 'r3'}), {'r1', 'r2'});
    final r = await runs.recordImportRun(
      owner(),
      batchId: 'b2',
      rows: [_row('r1', 10), _row('r2', 20), _row('r3', 30)],
    );
    expect(r.writtenRowIds, ['r3']);
    expect(r.heldRowIds, ['r1', 'r2']);
    expect(
      [for (final t in await _tx()) t['id']],
      ['imr-b1-r1', 'imr-b1-r2', 'imr-b2-r3'],
    );
    expect(await _journal(), hasLength(2));
    expect(await runs.heldRowIds(owner(), {'r1', 'r2', 'r3'}), {
      'r1',
      'r2',
      'r3',
    });
  });

  test('a file whose rows are all held leaves no journal row', () async {
    await runs.recordImportRun(owner(), batchId: 'b1', rows: [_row('r1', 10)]);
    final r = await runs.recordImportRun(
      owner(),
      batchId: 'b2',
      rows: [_row('r1', 10)],
    );
    expect(r.journalId, isNull);
    expect(r.duplicate, isFalse);
    expect(r.writtenRowIds, isEmpty);
    expect(r.heldRowIds, ['r1']);
    expect(await _journal(), hasLength(1));
    expect(await _tx(), hasLength(1));
  });

  test('a row the person deleted afterwards stays held', () async {
    await runs.recordImportRun(owner(), batchId: 'b1', rows: [_row('r1', 10)]);
    await db.customStatement(
      "UPDATE finance_transactions SET deleted_at = 1 WHERE id = 'imr-b1-r1'",
    );
    expect(await runs.heldRowIds(owner(), {'r1'}), {'r1'});
    final r = await runs.recordImportRun(
      owner(),
      batchId: 'b2',
      rows: [_row('r1', 10)],
    );
    expect(r.writtenRowIds, isEmpty);
  });

  test('undo of a run is one undo: exactly its rows go, a row it skipped '
      'stays; the mirror sees them taken back', () async {
    await runs.recordImportRun(owner(), batchId: 'b1', rows: [_row('r1', 10)]);
    final second = await runs.recordImportRun(
      owner(),
      batchId: 'b2',
      rows: [_row('r1', 10), _row('r2', 20)],
    );
    final writer = FinanceWriteRepositoryImpl(db);
    expect([
      for (final t in await writer.importedOn('2026-12-02')) t.id,
    ], unorderedEquals(['imr-b1-r1', 'imr-b2-r2']));
    final u = await gate.undo(second.journalId!, ownerRef: owner());
    expect(u.status, UndoStatus.undone);
    expect([for (final t in await _tx()) t['id']], ['imr-b1-r1']);
    expect(await runs.heldRowIds(owner(), {'r1', 'r2'}), {'r1'});
    expect(await writer.importIdsTakenBack({'imr-b2-r2', 'imr-b1-r1'}), {
      'imr-b2-r2',
    });
    final again = await gate.undo(second.journalId!, ownerRef: owner());
    expect(again.status, isNot(UndoStatus.undone));
    expect([for (final t in await _tx()) t['id']], ['imr-b1-r1']);
  });

  test('the same file after its run was taken back is written again, under '
      'a new generation key; a repeat of that is a duplicate', () async {
    final first = await runs.recordImportRun(
      owner(),
      batchId: 'b1',
      rows: [_row('r1', 10), _row('r2', 20)],
    );
    await gate.undo(first.journalId!, ownerRef: owner());
    expect(await _tx(), isEmpty);
    final again = await runs.recordImportRun(
      owner(),
      batchId: 'b1',
      rows: [_row('r1', 10), _row('r2', 20)],
    );
    expect(again.duplicate, isFalse);
    expect(again.writtenRowIds, ['r1', 'r2']);
    expect(
      again.journalId,
      txJournalId('${FinanceImportRuns.runKey(owner(), 'b1')}#1'),
    );
    expect([for (final t in await _tx()) t['id']], ['imr-b1-r1', 'imr-b1-r2']);
    final third = await runs.recordImportRun(
      owner(),
      batchId: 'b1',
      rows: [_row('r1', 10), _row('r2', 20)],
    );
    expect(third.duplicate, isTrue);
    expect(third.journalId, again.journalId);
    expect(await _tx(), hasLength(2));
  });

  test('rows a newer file skipped come back when the older run that held '
      'them is taken back and the newer file is read again', () async {
    final older = await runs.recordImportRun(
      owner(),
      batchId: 'b1',
      rows: [_row('r1', 10), _row('r2', 20)],
    );
    await runs.recordImportRun(
      owner(),
      batchId: 'b2',
      rows: [_row('r1', 10), _row('r2', 20), _row('r3', 30)],
    );
    await gate.undo(older.journalId!, ownerRef: owner());
    expect([for (final t in await _tx()) t['id']], ['imr-b2-r3']);
    final r = await runs.recordImportRun(
      owner(),
      batchId: 'b2',
      rows: [_row('r1', 10), _row('r2', 20), _row('r3', 30)],
    );
    expect(r.writtenRowIds, ['r1', 'r2']);
    expect(r.heldRowIds, ['r3']);
    expect(
      [for (final t in await _tx()) t['id']],
      ['imr-b2-r1', 'imr-b2-r2', 'imr-b2-r3'],
    );
    // Its undo takes back only what that generation wrote.
    await gate.undo(r.journalId!, ownerRef: owner());
    expect([for (final t in await _tx()) t['id']], ['imr-b2-r3']);
  });

  for (final step in [TxStep.afterApply, TxStep.afterJournal]) {
    test('a cut at $step leaves no row and no journal row', () async {
      cut = (s) {
        if (s == step) throw StateError('cut');
      };
      await expectLater(
        runs.recordImportRun(
          owner(),
          batchId: 'b1',
          rows: [_row('r1', 10), _row('r2', 20)],
        ),
        throwsA(anything),
      );
      expect(await _tx(), isEmpty);
      expect(await _journal(), isEmpty);
      cut = null;
      final r = await runs.recordImportRun(
        owner(),
        batchId: 'b1',
        rows: [_row('r1', 10), _row('r2', 20)],
      );
      expect(r.writtenRowIds, ['r1', 'r2']);
    });
  }

  test('another owner: refused while A is active; B never takes A\'s rows '
      'and B\'s held rows are only B\'s', () async {
    final a = owner();
    await runs.recordImportRun(a, batchId: 'b1', rows: [_row('r1', 10)]);
    await expectLater(
      runs.recordImportRun(
        'acct:synthetic-b',
        batchId: 'b9',
        rows: [_row('r9', 1)],
      ),
      throwsA(isA<StateError>()),
    );
    ScopeService.setCurrentUserId('synthetic-b');
    final b = owner();
    expect(b, isNot(a));
    expect(await runs.heldRowIds(b, {'r1'}), isEmpty);
    // The same keyed ids under another owner (never so with per-owner keys)
    // are refused whole, and A's row stays A's.
    await expectLater(
      runs.recordImportRun(b, batchId: 'b1', rows: [_row('r1', 99)]),
      throwsA(anything),
    );
    final rows = await _tx();
    expect(rows.single['owner_ref'], a);
    expect(rows.single['amount'], 10);
    expect(await _journal(), hasLength(1));
    final own = await runs.recordImportRun(
      b,
      batchId: 'c1',
      rows: [_row('r1', 5)],
    );
    expect(own.writtenRowIds, ['r1']);
    expect(await runs.heldRowIds(b, {'r1'}), {'r1'});
  });

  test('the gate refuses another owner\'s run with the reason the finance '
      'writers answer as FinanceForeignRecord', () async {
    final a = owner();
    await runs.recordImportRun(a, batchId: 'b1', rows: [_row('r1', 10)]);
    ScopeService.setCurrentUserId('synthetic-b');
    final r = await gate.run(
      TxWrite(
        kind: FinanceImportRuns.kind,
        op: WriteOp.update,
        recordId: FinanceImportRuns.runId(a, 'b1'),
        ownerRef: owner(),
        source: WriteSource.import,
        occurredAt: 1,
        idempotencyKey: 'k-foreign-run',
      ),
      () async {},
    );
    expect(r.status, WriteStatus.rejected);
    expect(r.error, kFinanceGateForeignOwnerReason);
  });

  test('bad keys are refused before anything is written', () async {
    for (final bad in ['', 'a-b', 'a_b', 'a%', 'ä']) {
      await expectLater(
        runs.recordImportRun(owner(), batchId: bad, rows: [_row('r1', 1)]),
        throwsArgumentError,
      );
      await expectLater(
        runs.recordImportRun(owner(), batchId: 'b1', rows: [_row(bad, 1)]),
        throwsArgumentError,
      );
    }
    await expectLater(
      runs.recordImportRun(
        owner(),
        batchId: 'b1',
        rows: [_row('r1', 1), _row('r1', 2)],
      ),
      throwsArgumentError,
    );
    await expectLater(
      runs.recordImportRun(
        owner(),
        batchId: 'b1',
        rows: [_row('r1', double.nan)],
      ),
      throwsA(isA<FinanceTransactionConflict>()),
    );
    expect(await _tx(), isEmpty);
    expect(await _journal(), isEmpty);
  });

  test('ids parse back; other ids are not keyed run ids', () {
    expect(FinanceImportRuns.parseTxId('imr-b1-r1'), ('b1', 'r1'));
    expect(FinanceImportRuns.parseTxId('imr-b1-r1-x'), isNull);
    expect(FinanceImportRuns.parseTxId('imp-b1-0'), isNull);
    expect(
      FinanceImportRuns.parseRunId(FinanceImportRuns.runId('acct:a/b', 'b1')),
      ('acct:a/b', 'b1'),
    );
    expect(FinanceImportRuns.parseRunId('finance_import_run:x/b-1'), isNull);
    expect(isFinanceImportTxId('imp-b-0'), isTrue);
    expect(isFinanceImportTxId('imr-b1-r1'), isTrue);
    expect(isFinanceImportTxId('stx-2026-12-02:k'), isFalse);
  });

  test('without a gate the run writes the same rows the old way', () async {
    JournaledWriters.current = null;
    final r = await runs.recordImportRun(
      owner(),
      batchId: 'b1',
      rows: [_row('r1', 10)],
    );
    expect(r.journalId, isNull);
    expect(r.writtenRowIds, ['r1']);
    expect(await _journal(), isEmpty);
    expect(
      (await db
              .customSelect(
                'SELECT owner_ref FROM finance_transactions WHERE id = ?',
                variables: [Variable.withString('imr-b1-r1')],
              )
              .getSingle())
          .read<String>('owner_ref'),
      owner(),
    );
  });
}
