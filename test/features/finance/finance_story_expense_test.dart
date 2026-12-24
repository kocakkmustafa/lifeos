// L2-043: the expense of a story (requests/L2-062.md sections 11 P1, 12
// point 1, 13, 14 point 1): one journaled Drift movement; the Today strip
// row and the brain cell are derived by settle. In-memory SQLite, temporary
// Hive directory, in-memory brain; synthetic values only.
import 'dart:io';

import 'package:drift/drift.dart' show OrderingTerm, Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/finance_story_expense_store.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/finance_story_expense.dart';

late AppDatabase db;

/// Fails once, the first time it is called: a cut between the stores.
class _CutOnce implements SpendingBrainCell {
  _CutOnce(this.inner);
  final SpendingBrainCell inner;
  bool armed = false;
  @override
  Future<void> add(double amount, DateTime day, String id) {
    if (armed) {
      armed = false;
      throw StateError('cut');
    }
    return inner.add(amount, day, id);
  }

  @override
  Future<void> remove(DateTime day, String id) {
    if (armed) {
      armed = false;
      throw StateError('cut');
    }
    return inner.remove(day, id);
  }
}

void main() {
  late Directory hiveDir;
  late FinanceRepository repo;
  late InMemoryBrainRepository brain;
  late _CutOnce cell;
  late FinanceStoryExpense expense;
  late DriftJournaledWriter gate;
  final day = DateTime(2026, 12, 2);
  const dayKey = '2026-12-02';

  String owner() => FinanceOwner.capture().ref;
  String brainId() => 'spending:${owner()}:$dayKey';

  double strip() => repo
      .listEntriesByDate(day)
      .where((e) => e.type == 'expense')
      .fold(0, (s, e) => s + e.amount);

  Future<double> drift() async {
    final rows = await db
        .customSelect(
          'SELECT amount FROM finance_transactions WHERE owner_ref = ? '
          'AND deleted_at IS NULL AND date = ?',
          variables: [
            Variable.withString(owner()),
            Variable.withString(dayKey),
          ],
        )
        .get();
    return rows.fold<double>(0, (s, r) => s + r.read<double>('amount'));
  }

  Future<double> brainTotal() async =>
      ((await brain.cellById(brainId()))?.data['value'] as num?)?.toDouble() ??
      0;

  Future<List<double>> totals() async => [
    strip(),
    await drift(),
    await brainTotal(),
  ];

  Future<WriteResult> save(String key, double amount) => expense.record(
    gate,
    ownerRef: owner(),
    key: key,
    amount: amount,
    day: day,
    note: 'n',
  );

  setUp(() async {
    AccountSwitchBarrier.debugReset();
    ScopeService.setCurrentUserId('synthetic-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    gate = DriftJournaledWriter(db, families: writeFamilies(db));
    JournaledWriters.current = gate;
    hiveDir = await Directory.systemTemp.createTemp('l2043-story-');
    Hive.init(hiveDir.path);
    for (final name in [
      FinanceRepository.entriesBoxName,
      FinanceRepository.assetsBoxName,
      FinanceRepository.snapshotsBoxName,
      FinanceBridgeJournal.boxName,
    ]) {
      await Hive.openBox<Map>(name);
    }
    repo = FinanceRepository();
    await repo.ensureBoxOpen();
    brain = InMemoryBrainRepository();
    final bridge = CaptureBrainBridge(brain, (_) async {});
    cell = _CutOnce(BridgeSpendingBrainCell(bridge.ingest, bridge.withdraw));
    expense = FinanceStoryExpense(
      FinanceStoryExpenseStore(db),
      repo,
      cell,
      FinanceBridgeJournal(),
    );
  });
  tearDown(() async {
    JournaledWriters.current = null;
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    await hiveDir.delete(recursive: true);
    await db.close();
  });

  test(
    'record writes ONE journaled movement and nothing else; settle '
    'derives the strip row and the brain cell; a repeat adds nothing',
    () async {
      final r = await save('story:i1:0:0:1', 250);
      expect(r.status, WriteStatus.applied);
      expect(r.journalId, txJournalId('story:i1:0:0:1'));
      final journal = await db.select(db.writeJournals).get();
      expect(journal.single.kind, 'finance_tx');
      expect(journal.single.ownerRef, owner());
      expect(await totals(), [0, 250, 0]);

      await expense.settle(owner(), dayKey);
      expect(await totals(), [250, 250, 250]);
      await expense.settle(owner(), dayKey);
      expect(await totals(), [250, 250, 250]);

      final again = await save('story:i1:0:0:1', 250);
      expect(again.duplicate, isTrue);
      expect(again.journalId, r.journalId);
      await expense.settle(owner(), dayKey);
      expect(await totals(), [250, 250, 250]);
      expect(await db.select(db.writeJournals).get(), hasLength(1));
    },
  );

  test(
    'the same key after an undo is refused, never answered as stored',
    () async {
      final a = await save('story:i1:0:0:1', 250);
      await gate.undo(a.journalId!, ownerRef: owner());
      await expectLater(
        save('story:i1:0:0:1', 250),
        throwsA(isA<FinanceStoryKeyTakenBack>()),
      );
      expect(await drift(), 0);
      final b = await save('story:i1:0:0:2', 250);
      expect(b.status, WriteStatus.applied);
      expect(await drift(), 250);
    },
  );

  test('a cut between applied and the derived rows (save) is repaired by '
      'the next settle, without a double', () async {
    await save('story:i1:0:0:1', 250);
    await save('story:i2:0:0:1', 40);
    cell.armed = true;
    await expectLater(
      expense.settle(owner(), dayKey),
      throwsA(isA<StateError>()),
    );
    expect(strip(), greaterThan(0));
    await expense.settle(owner(), dayKey);
    expect(await totals(), [290, 290, 290]);
  });

  test('undo, then a cut between undone and the derived rows: the next '
      'settle removes exactly the undone movement\'s rows', () async {
    final a = await save('story:i1:0:0:1', 250);
    await save('story:i2:0:0:1', 40);
    await expense.settle(owner(), dayKey);
    final u = await gate.undo(a.journalId!, ownerRef: owner());
    expect(u.status, UndoStatus.undone);
    expect(await totals(), [290, 40, 290]);

    cell.armed = true;
    await expectLater(
      expense.settle(owner(), dayKey),
      throwsA(isA<StateError>()),
    );
    await expense.settle(owner(), dayKey);
    expect(await totals(), [40, 40, 40]);
    await expense.settle(owner(), dayKey);
    expect(await totals(), [40, 40, 40]);
  });

  test('settle and record refuse when the active owner is another; '
      'nothing of A changes', () async {
    final a = owner();
    await save('story:i1:0:0:1', 250);
    ScopeService.setCurrentUserId('synthetic-b');
    await expectLater(expense.settle(a, dayKey), throwsA(isA<StateError>()));
    await expectLater(
      expense.record(
        gate,
        ownerRef: a,
        key: 'story:i9:0:0:1',
        amount: 5,
        day: day,
      ),
      throwsA(isA<StateError>()),
    );
    // B's own settle sees nothing of A.
    await expense.settle(owner(), dayKey);
    expect(strip(), 0);
    ScopeService.setCurrentUserId('synthetic-a');
    expect(await db.select(db.writeJournals).get(), hasLength(1));
    await expense.settle(a, dayKey);
    expect(await totals(), [250, 250, 250]);
  });

  test('start: every day with a journal row newer than the mark is '
      'settled, however old; the mark moves only after success', () async {
    final journal = FinanceBridgeJournal();
    await save('story:i1:0:0:1', 250);
    cell.armed = true;
    await expectLater(
      expense.settlePending(owner()),
      throwsA(isA<StateError>()),
    );
    expect(await journal.settleMark(FinanceOwner.capture()), 0);
    await expense.settlePending(owner());
    expect(await totals(), [250, 250, 250]);
    final mark = await journal.settleMark(FinanceOwner.capture());
    expect(mark, greaterThan(0));
    await expense.settlePending(owner());
    expect(await journal.settleMark(FinanceOwner.capture()), mark);
  });

  test('the journal row carries the origin of the write (confirmed when '
      'not named, unconfirmed when saved without asking)', () async {
    await save('story:o1:0:0:1', 10);
    await expense.record(
      gate,
      ownerRef: owner(),
      key: 'story:o2:0:0:1',
      amount: 20,
      day: day,
      note: 'n',
      origin: WriteOrigin.unconfirmed,
    );
    final rows = await (db.select(
      db.writeJournals,
    )..orderBy([(t) => OrderingTerm(expression: t.ts)])).get();
    expect(rows.map((r) => r.origin), ['confirmed', 'unconfirmed']);
  });

  test('a movement id names its day; other ids are not story movements', () {
    expect(financeStoryDayOf(FinanceStoryExpense.txId(day, 'k')), dayKey);
    expect(financeStoryDayOf('imp-x-1'), isNull);
    expect(financeStoryDayOf('stx-2026-1-02:k'), isNull);
  });

  // L2-080: the history corrects and deletes through a port whose brain
  // cell keeps nothing; the screen's settle afterwards must still bring the
  // brain to the movement as it stands.
  test('a correction, a deletion and their undo settled elsewhere reach the '
      'brain at the next settle', () async {
    final elsewhere = FinanceStoryExpense(
      FinanceStoryExpenseStore(db),
      repo,
      const _NoBrain(),
      FinanceBridgeJournal(),
    );
    await save('k1', 100);
    await expense.settle(owner(), dayKey);
    expect(await totals(), [100, 100, 100]);

    final c = await expense.change(
      gate,
      ownerRef: owner(),
      key: 'edit:k1:1',
      storyKey: 'k1',
      amount: 50,
      day: day,
      note: 'n',
    );
    expect(c.status, WriteStatus.applied);
    await elsewhere.settle(owner(), dayKey);
    await expense.settle(owner(), dayKey);
    expect(await totals(), [50, 50, 50]);

    expect(
      (await gate.undo(c.journalId!, ownerRef: owner())).status,
      UndoStatus.undone,
    );
    await elsewhere.settle(owner(), dayKey);
    await expense.settle(owner(), dayKey);
    expect(await totals(), [100, 100, 100]);

    final d = await expense.remove(
      gate,
      ownerRef: owner(),
      key: 'delete:k1:1',
      storyKey: 'k1',
      day: day,
    );
    expect(d.status, WriteStatus.applied);
    await elsewhere.settle(owner(), dayKey);
    await expense.settle(owner(), dayKey);
    expect(await totals(), [0, 0, 0]);
    await gate.undo(d.journalId!, ownerRef: owner());
    await expense.settle(owner(), dayKey);
    expect(await totals(), [100, 100, 100]);
  });
}

class _NoBrain implements SpendingBrainCell {
  const _NoBrain();
  @override
  Future<void> add(double amount, DateTime day, String id) async {}
  @override
  Future<void> remove(DateTime day, String id) async {}
}
