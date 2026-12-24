// L2-043: finance and import writers behind the write gate (contract
// requests/L2-038.md section 6). In-memory SQLite and a temporary Hive
// directory; synthetic values only.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/finance_gate_write.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/data/write_families/families_043.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/finance_import_mirror.dart';
import 'package:lifeos/features/finance/domain/manual_finance_coordinator.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/import/domain/import_apply_service.dart';
import 'package:lifeos/domain/compute/import_model.dart';

const _secret = 'zz-secret-zz';

late AppDatabase db;

Future<List<Map<String, Object?>>> _rows(
  String table, [
  String where = '',
]) async => [
  for (final r in await db.customSelect('SELECT * FROM $table $where').get())
    r.data,
];

Future<List<Map<String, Object?>>> _journal() =>
    // Insertion order: two writes may share one millisecond, and the ids are
    // random, so (ts, journal_id) would sometimes swap them.
    _rows('write_journals', 'ORDER BY rowid');

DriftJournaledWriter _bind({void Function(TxStep)? cut}) {
  final g = DriftJournaledWriter(db, families: writeFamilies(db), cutAt: cut);
  JournaledWriters.current = g;
  return g;
}

String _owner() => FinanceOwnerRefs.forScope(ScopeService.currentScope());

void _plainColumnsClean(Map<String, Object?> r) {
  for (final e in r.entries) {
    if (e.key == 'inverse_enc') continue;
    expect('${e.value}', isNot(contains(_secret)), reason: e.key);
  }
}

/// The planning kinds, each with a create, an edit and a delete.
final _planning =
    <
      String,
      (
        Future<String> Function(FinancePlanningRepository, String?, String),
        Future<void> Function(FinancePlanningRepository, String),
        String,
      )
    >{
      FinanceKinds.budget: (
        (r, id, v) => r.upsertBudget(id: id, category: v, monthlyLimit: 100),
        (r, id) => r.deleteBudget(id),
        'finance_budgets',
      ),
      FinanceKinds.goal: (
        (r, id, v) => r.upsertGoal(id: id, name: v, targetAmount: 500),
        (r, id) => r.deleteGoal(id),
        'finance_goals',
      ),
      FinanceKinds.asset: (
        (r, id, v) => r.upsertAsset(id: id, assetName: v, assetType: 'cash'),
        (r, id) => r.deleteAsset(id),
        'assets',
      ),
      FinanceKinds.subscription: (
        (r, id, v) => r.upsertSubscription(id: id, title: v, amount: 9),
        (r, id) => r.deleteSubscription(id),
        'subscriptions',
      ),
    };

FinanceTransaction _tx(String id, double amount, {String day = '2026-12-01'}) =>
    FinanceTransaction(
      id: id,
      date: day,
      type: 'expense',
      amount: amount,
      category: 'food',
      note: _secret,
      createdAt: DateTime.utc(2026, 12, 1),
      updatedAt: DateTime.utc(2026, 12, 1),
    );

void main() {
  late FinancePlanningRepository planning;
  late FinanceWriteRepositoryImpl writer;

  setUp(() {
    AccountSwitchBarrier.debugReset();
    ScopeService.setCurrentUserId('synthetic-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    planning = FinancePlanningRepository(db);
    writer = FinanceWriteRepositoryImpl(db);
    JournaledWriters.current = null;
  });
  tearDown(() async {
    JournaledWriters.current = null;
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  group('planning rows', () {
    for (final MapEntry(key: kind, value: (save, delete, table))
        in _planning.entries) {
      test('$kind: create, change, delete leave one applied row each, '
          'with the owner and no value in a plain column', () async {
        _bind();
        final id = await save(planning, null, '$_secret-1');
        await save(planning, id, '$_secret-2');
        await delete(planning, id);
        final j = await _journal();
        expect([for (final r in j) r['op']], ['create', 'update', 'delete']);
        for (final r in j) {
          expect(r['status'], 'applied');
          expect(r['owner_ref'], _owner());
          expect(r['kind'], kind);
          expect(r['source'], 'ui');
          expect(r['record_id'], id);
          _plainColumnsClean(r);
        }
        // Soft delete: the row is kept (no old record is removed).
        expect((await _rows(table)).single['deleted_at'], isNotNull);
      });
    }

    for (final step in [
      TxStep.afterRead,
      TxStep.afterApply,
      TxStep.afterJournal,
    ]) {
      test(
        'a cut at ${step.name} leaves the table and the journal as before',
        () async {
          _bind();
          final id = await planning.upsertBudget(
            category: 'before',
            monthlyLimit: 10,
          );
          final before = await _rows('finance_budgets');
          final journal = await _journal();
          _bind(
            cut: (s) {
              if (s == step) throw StateError('cut');
            },
          );
          await expectLater(
            planning.upsertBudget(id: id, category: 'after', monthlyLimit: 99),
            throwsA(isA<FinanceGateWriteFailed>()),
          );
          await expectLater(
            planning.upsertBudget(category: 'new', monthlyLimit: 1),
            throwsA(isA<FinanceGateWriteFailed>()),
          );
          expect(await _rows('finance_budgets'), before);
          expect(await _journal(), journal);
        },
      );
    }

    test('undo by the same owner restores exactly; another owner is refused; '
        'a second undo is a duplicate', () async {
      final gate = _bind();
      final id = await planning.upsertGoal(name: 'g', targetAmount: 100);
      final created = await _rows('finance_goals');
      await planning.upsertGoal(id: id, name: 'g2', targetAmount: 300);
      final changed = await _rows('finance_goals');
      final update = (await _journal()).last['journal_id']! as String;

      expect(
        (await gate.undo(update, ownerRef: 'acct:synthetic-b')).status,
        UndoStatus.foreignOwner,
      );
      expect(await _rows('finance_goals'), changed);

      expect(
        (await gate.undo(update, ownerRef: _owner())).status,
        UndoStatus.undone,
      );
      expect(await _rows('finance_goals'), created);
      expect(
        (await gate.undo(update, ownerRef: _owner())).status,
        UndoStatus.duplicate,
      );
      expect(await _rows('finance_goals'), created);
    });

    test('two accounts: A\'s row and journal never carry B, B cannot change '
        'A\'s row and leaves no journal row trying', () async {
      _bind();
      final idA = await planning.upsertBudget(category: 'a', monthlyLimit: 1);
      await AccountSwitchBarrier.switchTo('synthetic-b');
      final idB = await planning.upsertBudget(category: 'b', monthlyLimit: 2);
      await expectLater(
        planning.upsertBudget(id: idA, category: 'stolen', monthlyLimit: 3),
        throwsA(isA<FinanceOwnerMutationDenied>()),
      );
      await planning.deleteBudget(idA); // silent no-op
      final rows = {for (final r in await _rows('finance_budgets')) r['id']: r};
      expect(rows[idA]!['owner_ref'], 'acct:synthetic-a');
      expect(rows[idA]!['category'], 'a');
      expect(rows[idA]!['deleted_at'], isNull);
      expect(rows[idB]!['owner_ref'], 'acct:synthetic-b');
      final j = await _journal();
      expect(
        {for (final r in j) r['record_id']: r['owner_ref']},
        {idA: 'acct:synthetic-a', idB: 'acct:synthetic-b'},
      );
      expect(j, hasLength(2));
    });

    test('no gate: the same writes work the old way, no journal row', () async {
      expect(JournaledWriters.current, isNull);
      final id = await planning.upsertSubscription(title: 's', amount: 5);
      await planning.advanceSubscription(id, '2027-01-01');
      await planning.deleteSubscription(id);
      final row = (await _rows('subscriptions')).single;
      expect(row['next_charge_date'], '2027-01-01');
      expect(row['deleted_at'], isNotNull);
      expect(await _journal(), isEmpty);
    });
  });

  group('transactions', () {
    test(
      'create, change, delete through the writer leave one row each',
      () async {
        _bind();
        await writer.insertTransaction(_tx('t1', 5));
        await writer.insertTransaction(_tx('t1', 7));
        await writer.softDeleteTransaction('t1');
        final j = await _journal();
        expect([for (final r in j) r['op']], ['create', 'update', 'delete']);
        for (final r in j) {
          expect(r['kind'], FinanceKinds.transaction);
          expect(r['owner_ref'], _owner());
          _plainColumnsClean(r);
        }
        expect(
          (await _rows('finance_transactions')).single['deleted_at'],
          isNotNull,
        );
      },
    );

    test('a foreign id is neither changed nor journaled', () async {
      _bind();
      await writer.insertTransaction(_tx('t1', 5));
      await AccountSwitchBarrier.switchTo('synthetic-b');
      await expectLater(
        writer.insertTransaction(_tx('t1', 999)),
        throwsA(isA<FinanceOwnerMutationDenied>()),
      );
      await writer.softDeleteTransaction('t1');
      final row = (await _rows('finance_transactions')).single;
      expect(row['amount'], 5);
      expect(row['deleted_at'], isNull);
      expect(await _journal(), hasLength(1));
    });
  });

  group('import run', () {
    List<FinanceTransaction> run(String batch, int n) => [
      for (var i = 0; i < n; i++) _tx(financeImportTxId(batch, i), 10.0 + i),
    ];

    for (final step in [
      TxStep.afterRead,
      TxStep.afterApply,
      TxStep.afterJournal,
    ]) {
      test('a cut at ${step.name} stores no row of the run', () async {
        _bind(
          cut: (s) {
            if (s == step) throw StateError('cut');
          },
        );
        await expectLater(
          writer.insertImportBatch('b1', run('b1', 3)),
          throwsA(isA<FinanceGateWriteFailed>()),
        );
        expect(await _rows('finance_transactions'), isEmpty);
        expect(await _journal(), isEmpty);
      });
    }

    test('a failing row inside the run stores no row of it (also without a '
        'gate)', () async {
      for (final gated in [true, false]) {
        JournaledWriters.current = null;
        if (gated) _bind();
        await AccountSwitchBarrier.switchTo('synthetic-b');
        await writer.insertTransaction(_tx(financeImportTxId('bx', 1), 1));
        await AccountSwitchBarrier.switchTo('synthetic-a');
        await expectLater(
          writer.insertImportBatch('bx', run('bx', 3)),
          throwsA(isA<FinanceTransactionConflict>()),
        );
        expect(
          await _rows(
            'finance_transactions',
            "WHERE owner_ref = 'acct:synthetic-a'",
          ),
          isEmpty,
        );
        await db.customStatement('DELETE FROM finance_transactions');
        await db.customStatement('DELETE FROM write_journals');
      }
    });

    test('one journal row for the run; twice gives one result; undo takes the '
        'whole run back; budget totals follow', () async {
      final gate = _bind();
      await writer.insertImportBatch('b2', run('b2', 3));
      await writer.insertImportBatch('b2', run('b2', 3));
      expect(await _rows('finance_transactions'), hasLength(3));
      final j = await _journal();
      expect(j, hasLength(1));
      expect(j.single['kind'], FinanceKinds.importBatch);
      expect(j.single['source'], 'import');
      expect(j.single['owner_ref'], _owner());
      _plainColumnsClean(j.single);
      expect((await planning.monthlyCategoryActuals('2026-12'))['food'], 33);

      expect(
        (await gate.undo(
          j.single['journal_id']! as String,
          ownerRef: 'acct:synthetic-b',
        )).status,
        UndoStatus.foreignOwner,
      );
      expect(await _rows('finance_transactions'), hasLength(3));
      expect(
        (await gate.undo(
          j.single['journal_id']! as String,
          ownerRef: _owner(),
        )).status,
        UndoStatus.undone,
      );
      expect(await _rows('finance_transactions'), isEmpty);
      expect(await planning.monthlyCategoryActuals('2026-12'), isEmpty);
    });
  });

  test('undo of a run never touches a run whose id starts the same', () async {
    final gate = _bind();
    await writer.insertImportBatch('ab', [_tx(financeImportTxId('ab', 0), 1)]);
    await writer.insertImportBatch('ab-1', [
      _tx(financeImportTxId('ab-1', 0), 2),
    ]);
    final first = (await _journal()).firstWhere(
      (r) => r['record_id'] == FinanceKinds.importId(_owner(), 'ab'),
    );
    expect(
      (await gate.undo(
        first['journal_id']! as String,
        ownerRef: _owner(),
      )).status,
      UndoStatus.undone,
    );
    expect(
      [for (final r in await _rows('finance_transactions')) r['id']],
      [financeImportTxId('ab-1', 0)],
    );
  });

  group('movements and budget totals after a cut between the stores', () {
    late Directory hiveDir;
    late FinanceRepository repo;
    late FinanceWriteRepositoryImpl guarded;

    setUp(() async {
      hiveDir = await Directory.systemTemp.createTemp('l2043-');
      Hive.init(hiveDir.path);
      for (final name in [
        FinanceRepository.entriesBoxName,
        FinanceRepository.assetsBoxName,
        FinanceRepository.snapshotsBoxName,
      ]) {
        await Hive.openBox<Map>(name);
      }
      repo = FinanceRepository();
      await repo.ensureBoxOpen();
      guarded = FinanceWriteRepositoryImpl(
        db,
        beforeTransactionDelete: repo.cancelManualBeforeDelete,
        beforeTransactionWrite: repo.guardManualTransaction,
      );
    });
    tearDown(() async {
      await Hive.close();
      await hiveDir.delete(recursive: true);
    });

    double movements(DateTime d) => repo
        .listEntriesByDate(d)
        .where((e) => e.type == 'expense')
        .fold(0, (s, e) => s + e.amount);

    Future<double> budget() async => (await planning.monthlyCategoryActuals(
      '2026-12',
    )).values.fold<double>(0, (s, v) => s + v);

    test('the app dies after the main database: the next reading of the day '
        'adds the missing movements, totals equal', () async {
      _bind();
      final day = DateTime(2026, 12, 1);
      final cutRepo = _CutRepo();
      await cutRepo.ensureBoxOpen();
      final service = FinanceEntryService.withManual(
        (_) async => fail('the movements go through the repository'),
        (_) async => fail('import must not use the single-row path'),
        coordinator: ManualFinanceCoordinator(cutRepo, guarded),
        importWriter: guarded,
      );
      final lines = [
        for (final (i, a) in [(0, 10.0), (1, 20.0), (2, 30.0)])
          (
            index: i,
            type: 'expense',
            amount: a,
            category: 'food',
            note: null,
            date: day,
          ),
      ];
      await expectLater(
        service.recordImportBatch('b3', lines),
        throwsA(isA<StateError>()),
      );
      expect(await budget(), 60);
      expect(movements(day), 10); // the cut

      final mirror = FinanceImportMirror(repo, guarded);
      expect(await mirror.mirrorDay(day), 2);
      expect(movements(day), await budget());
      expect(await mirror.mirrorDay(day), 0); // twice: one result

      // Running the same batch again stores nothing new in either store.
      cutRepo.cutOn = false;
      await service.recordImportBatch('b3', lines);
      expect(movements(day), 60);
      expect(await budget(), 60);
    });

    test('a cut before the main database leaves both untouched; an undone run '
        'leaves the movements list too', () async {
      final day = DateTime(2026, 12, 1);
      final gate = _bind(
        cut: (s) {
          if (s == TxStep.afterApply) throw StateError('cut');
        },
      );
      final service = FinanceEntryService.withManual(
        repo.addEntry,
        (_) async {},
        coordinator: ManualFinanceCoordinator(repo, guarded),
        importWriter: guarded,
      );
      final lines = [
        (
          index: 0,
          type: 'expense',
          amount: 5.0,
          category: 'food',
          note: null,
          date: day,
        ),
      ];
      await expectLater(
        service.recordImportBatch('b4', lines),
        throwsA(isA<FinanceGateWriteFailed>()),
      );
      expect(movements(day), 0);
      expect(await budget(), 0);

      _bind();
      await service.recordImportBatch('b4', lines);
      expect(movements(day), 5);
      final id = (await _journal()).single['journal_id']! as String;
      expect(gate, isNotNull);
      expect(
        (await (JournaledWriters.current!).undo(id, ownerRef: _owner())).status,
        UndoStatus.undone,
      );
      expect(await budget(), 0);
      expect(await FinanceImportMirror(repo, guarded).mirrorDay(day), 1);
      expect(movements(day), 0);
    });

    test('two accounts: the mirror of B never shows the rows A imported, and '
        'a switch during the import of A stops before B gets a row', () async {
      _bind();
      final day = DateTime(2026, 12, 1);
      await guarded.insertImportBatch('ba', [
        _tx(financeImportTxId('ba', 0), 8),
      ]);
      await AccountSwitchBarrier.switchTo('synthetic-b');
      expect(await FinanceImportMirror(repo, guarded).mirrorDay(day), 0);
      expect(repo.listEntriesByDate(day), isEmpty);

      await AccountSwitchBarrier.switchTo('synthetic-a');
      final service = FinanceEntryService.withManual(
        repo.addEntry,
        (_) async {},
        coordinator: ManualFinanceCoordinator(repo, guarded),
        importWriter: _SwitchAfterInsert(guarded),
      );
      await expectLater(
        service.recordImportBatch('bb', [
          (
            index: 0,
            type: 'expense',
            amount: 3.0,
            category: 'food',
            note: null,
            date: day,
          ),
        ]),
        throwsA(anything),
      );
      expect(ScopeService.currentScope(), 'synthetic-b');
      expect(repo.listEntriesByDate(day), isEmpty);
      final rows = await _rows('finance_transactions');
      expect({for (final r in rows) r['owner_ref']}, {'acct:synthetic-a'});
    });

    test(
      'a movement of a run is removed only after that run was undone',
      () async {
        _bind();
        final day = DateTime(2026, 12, 1);
        // An import id whose row is missing without an undo in the journal
        // (for example an older database put back): the movement is kept.
        await repo.addEntry(
          DailyFinanceEntry(
            id: financeImportTxId('lost', 0),
            date: day,
            type: 'expense',
            amount: 2,
          ),
        );
        expect(await FinanceImportMirror(repo, guarded).mirrorDay(day), 0);
        expect(repo.listEntriesByDate(day), hasLength(1));
      },
    );

    test(
      'an import whose finance unit fails writes nothing else either',
      () async {
        final sinks = _FailingBatchSinks();
        final service = ImportApplyService(sinks, _NoDup());
        final plan = await service.planImport([
          ImportRow(
            kind: ImportRowKind.financeExpense,
            date: DateTime(2026, 12, 1),
            sourceLine: 1,
            amount: 4,
          ),
          ImportRow(
            kind: ImportRowKind.mood,
            date: DateTime(2026, 12, 1),
            sourceLine: 2,
            mood: 3,
          ),
        ]);
        await expectLater(service.apply(plan), throwsA(isA<StateError>()));
        expect(sinks.other, isEmpty);
      },
    );
  });
}

class _FailingBatchSinks implements ImportSinks, ImportFinanceBatchSink {
  final other = <String>[];
  @override
  Future<void> addFinanceBatch(String batchId, List<ImportFinanceLine> l) =>
      throw StateError('unit failed');
  @override
  Future<void> addFinance(
    String t,
    double a,
    String? c,
    String? n,
    DateTime d,
  ) async => other.add('finance');
  @override
  Future<void> financeCell(double amount, DateTime date) async =>
      other.add('cell');
  @override
  Future<void> setMood(int mood, DateTime date, {String? note}) async =>
      other.add('mood');
  @override
  Future<void> addAssetRecord({
    required String assetId,
    required String type,
    double? amount,
    required DateTime date,
    double? odometerKm,
    String note = '',
  }) async => other.add('asset');
  @override
  Future<void> markRoutineDay(
    String routineId,
    DateTime day, {
    required bool done,
    String? note,
  }) async => other.add('routine');
}

class _NoDup implements ImportDedupSource {
  @override
  Future<bool> financeExists(
    DateTime d,
    double a, {
    required bool isExpense,
  }) async => false;
  @override
  Future<int> financeCount(
    DateTime d,
    double a, {
    required bool isExpense,
  }) async => 0;
  @override
  Future<bool> assetRecordExists(String id, DateTime d, double? a) async =>
      false;
  @override
  Future<bool> routineLogExists(String id, DateTime d) async => false;
}

/// Stores the run, then switches the account before the movements are written.
class _SwitchAfterInsert implements FinanceImportBatchWriter {
  _SwitchAfterInsert(this._inner);
  final FinanceWriteRepositoryImpl _inner;

  @override
  Future<void> insertImportBatch(String b, List<FinanceTransaction> t) async {
    await _inner.insertImportBatch(b, t);
    await AccountSwitchBarrier.switchTo('synthetic-b');
  }

  @override
  Future<List<FinanceTransaction>> importedOn(String day) =>
      _inner.importedOn(day);

  @override
  Future<Set<String>> importIdsTakenBack(Set<String> ids) =>
      _inner.importIdsTakenBack(ids);
}

/// Movements store that dies after its first write of a run.
class _CutRepo extends FinanceRepository {
  var cutOn = true;
  var added = 0;

  @override
  Future<DailyFinanceEntry> addEntryAs(
    DailyFinanceEntry entry,
    FinanceOwner owner,
  ) {
    if (cutOn && added == 1) throw StateError('cut between the stores');
    added++;
    return super.addEntryAs(entry, owner);
  }
}
