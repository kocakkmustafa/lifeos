// L2-160 — the Monarch transactions export in the strip: minus out, each
// row its own account, transfers counted and never written, one run per
// file, re-import known, a movement of the bank statement already saved is
// a conflict and is not written a second time. The sample is made up after
// the public description of the export's columns; no real export is used.
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/adapters/adapters_160.dart';
import 'package:lifeos/application/sources/monarch_adapter.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart';
import 'package:lifeos/application/sources/bank_statement_run.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/finance_import_run_store.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/data/sources/saved_movements.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/compute/import_parsers/bank_statement_parser.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart'
    show DuplicateVerdict;
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

class _Keys implements SourceRowKeys {
  final asked = <String>[];
  @override
  Future<List<int>> keyFor(String ownerRef) async {
    asked.add(ownerRef);
    return List<int>.generate(32, (i) => ownerRef.codeUnits.last + i);
  }
}

/// Movements saved by another path (a typed story), per owner and day.
class _Movements implements ExpenseMovementPort {
  final saved = <(String, String), List<ExistingRecord>>{};

  /// The real reader of the finance store, when a test sets it.
  Future<List<ExistingRecord>> Function(String, String)? store;
  @override
  Future<List<ExistingRecord>> movementsOn(String ownerRef, String day) async =>
      store != null
      ? store!(ownerRef, day)
      : saved[(ownerRef, day)] ?? const [];
  @override
  Future<WriteResult> writeMovement(
    KindWriteContext c, {
    required Money amount,
    required String day,
    required bool income,
    required String note,
  }) async => throw UnimplementedError('a statement writes through its run');
  @override
  Future<void> settle(String ownerRef, String day) async {}
  @override
  Future<Map<String, num>> spend(
    String ownerRef,
    String day,
    TotalPeriod p,
  ) async => const {};
}

const _options = {BankOption.currency: 'USD'};

/// Monarch's export columns as its help describes them; made-up rows.
const _monarchHead =
    'Date,Merchant,Category,Account,Original Statement,Notes,Amount,Tags\n';
const _monarch =
    '$_monarchHead'
    '2026-12-02,Corner Market,Groceries,Checking,CORNER MKT 1,,-42.10,\n'
    '2026-12-03,Corner Market,Groceries,Checking,CORNER MKT 1,returned,10.50,\n'
    '2026-12-04,Transfer,Transfer,Checking,TO SAVINGS,,-500.00,\n'
    '2026-12-04,Card,Credit Card Payment,Checking,CARD PAYMENT,,-120.00,\n'
    '2026-12-05,Bank Fee,Fees,Checking,MONTHLY FEE,,-5.00,\n'
    '2026-12-05,Bank Fee,Fees,Savings,MONTHLY FEE,,-5.00,\n'
    '2026-12-06,Employer Inc,Paychecks,Checking,PAYROLL,,2500.00,\n';

SourceFile _csv(String text, {Map<String, String> options = _options}) =>
    SourceFile(
      name: 'transactions.csv',
      bytes: Uint8List.fromList(utf8.encode(text)),
      options: options,
    );

late AppDatabase db;

Future<List<Map<String, Object?>>> _tx() async => [
  for (final r
      in await db
          .customSelect(
            'SELECT id, owner_ref, type, amount, note, date FROM '
            'finance_transactions WHERE deleted_at IS NULL ORDER BY date, id',
          )
          .get())
    r.data,
];

void main() {
  late DriftJournaledWriter gate;
  late FinanceImportRunStore runs;
  late _Keys keys;
  late _Movements movements;
  late MemorySourceStatusStore store;
  late SourceStrip strip;
  late BankStatementRun run;
  void Function(TxStep)? cut;
  var profile = 'USD';

  String owner() => FinanceOwner.capture().ref;

  setUp(() {
    AccountSwitchBarrier.debugReset();
    ScopeService.setCurrentUserId('synthetic-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    cut = null;
    profile = 'USD';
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
    keys = _Keys();
    movements = _Movements();
    store = MemorySourceStatusStore();
    final kinds = StoryKinds.forTest([ExpenseKind(port: movements)]);
    strip = SourceStrip(
      sources: Sources.forTest([
        MonarchAdapter(keys: keys),
        BankStatementAdapter(sourceId: kBankCsvSourceId, keys: keys),
      ]),
      kinds: kinds,
      status: store,
      commit: StoryCommit(
        kinds: kinds,
        gate: () => gate,
        activeOwner: owner,
        isUndone: (j) async =>
            (await db
                    .customSelect(
                      'SELECT 1 FROM write_journals WHERE journal_id = ?',
                      variables: [Variable.withString('j-undo-$j')],
                    )
                    .get())
                .isNotEmpty,
      ),
      memory: RunHeldSourceMemory(
        JournalSourceMemory(db),
        runs,
        status: store,
        undone: (o, ids) => undoneJournalIds(db, o, ids),
      ),
      keys: keys,
    );
    run = BankStatementRun(
      writer: runs,
      keys: keys,
      profileCurrency: (_) async => profile,
      status: store,
      clock: () => DateTime.utc(2026, 12, 20, 9),
    );
  });
  tearDown(() async {
    JournaledWriters.current = null;
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  SourceReadRequest req(SourceFile f, {String? as}) => SourceReadRequest(
    ownerRef: as ?? owner(),
    types: const {kBankMovement},
    from: DateTime(2026, 12, 1),
    to: DateTime(2026, 12, 19),
    file: f,
  );

  Future<SourceBatch> read(
    SourceFile f, {
    String id = kMonarchSourceId,
    String? as,
    SourceCancel? cancel,
  }) => strip.read(id, req(f, as: as), cancel ?? SourceCancelFlag());

  ExpenseProposal prop(StripItem i) => i.proposal as ExpenseProposal;

  group('Monarch', () {
    test('minus is out, plus is in; each row keeps its own account, so the '
        'same fee of two accounts on one day is two items; transfers and '
        'card payments are counted, never offered', () async {
      final b = await read(_csv(_monarch));
      expect(
        [
          for (final i in b.items)
            (prop(i).note.value, prop(i).money!.minor, prop(i).income),
        ],
        [
          ('Corner Market', 4210, false),
          ('Corner Market', 1050, true),
          ('Bank Fee', 500, false),
          ('Bank Fee', 500, false),
          ('Employer Inc', 250000, true),
        ],
      );
      expect(
        [for (final r in b.rejects) (r.line, r.reason)],
        [(4, kRejectTransfer), (5, kRejectTransfer)],
      );
      expect([b.status.newCount, b.status.rejectCount], [5, 2]);
      expect(await _tx(), isEmpty);
    });

    test('chosen as one run; the same export again is known; a newer export '
        'offers only its new rows', () async {
      final f = _csv(_monarch);
      final c = await run.choose(await read(f), f, ownerRefNow: owner());
      expect({for (final i in c.items) i.state}, {StripItemState.saved});
      expect({for (final i in c.items) i.journalId}, hasLength(1));
      expect(await _tx(), hasLength(5));
      final again = await read(f);
      expect([again.items.length, again.known], [0, 5]);
      final newer = _csv(
        '$_monarch'
        '2026-12-09,Pharmacy,Medical,Checking,PHARMACY 22,,-18.40,\n',
      );
      final n = await read(newer);
      expect([n.items.length, n.known], [1, 5]);
    });

    test('a movement of the bank statement already saved is one conflict: '
        'the default writes nothing, never the same movement twice', () async {
      movements.saved[(owner(), '2026-12-02')] = [
        const ExistingRecord(
          recordId: 'from-statement',
          kindId: ExpenseKind.kindId,
          summary: 'expense 4210 USD 2026-12-02',
        ),
      ];
      final f = _csv(_monarch);
      final b = await read(f);
      final market = b.items.firstWhere(
        (i) => prop(i).note.value == 'Corner Market' && !prop(i).income,
      );
      expect(market.duplicate, DuplicateVerdict.likely);
      final c = await run.choose(b, f, ownerRefNow: owner());
      expect(
        c.items.firstWhere((i) => i.itemId == market.itemId).state,
        StripItemState.open,
      );
      expect(await _tx(), hasLength(4));
    });

    test('the real flow: a bank statement written first through its run into '
        'the finance store; then the Monarch export: its movement of that '
        'statement is a conflict read from the store, the default writes '
        'nothing; another owner\'s saved movement is never met', () async {
      movements.store = SavedMovementsOn(db, currency: (_) async => 'USD').call;
      final statement = _csv(
        'Date,Description,Amount\n'
        '2026-12-02,CORNER MKT 1 NYC,-42.10\n',
        options: const {
          BankOption.currency: 'USD',
          BankOption.sign: 'negative_out',
          BankOption.account: 'TR-checking',
        },
      );
      final s = await read(statement, id: kBankCsvSourceId);
      await run.choose(s, statement, ownerRefNow: owner());
      expect(await _tx(), hasLength(1));

      final f = _csv(_monarch);
      final b = await read(f);
      final market = b.items.firstWhere(
        (i) => prop(i).note.value == 'Corner Market' && !prop(i).income,
      );
      expect(market.duplicate, DuplicateVerdict.likely);
      expect(market.existing!.recordId, (await _tx()).single['id']);
      final c = await run.choose(b, f, ownerRefNow: owner());
      expect(
        c.items.firstWhere((i) => i.itemId == market.itemId).state,
        StripItemState.open,
      );
      expect(
        (await _tx()).where((t) => t['amount'] == 42.1),
        hasLength(1),
        reason: 'the movement is in the store once',
      );

      ScopeService.setCurrentUserId('synthetic-b');
      final other = await read(f, as: owner());
      expect(
        other.items.where((i) => i.duplicate == DuplicateVerdict.likely),
        isEmpty,
      );
    });

    test('the export names no currency: the read asks; a row without its '
        'account asks; another CSV is the wrong format; nothing is '
        'written', () async {
      final noCurrency = await read(_csv(_monarch, options: const {}));
      expect(noCurrency.status.errorCode, BankReadError.currencyNeeded);
      final noAccount = await read(
        _csv(
          '$_monarchHead'
          '2026-12-02,Corner Market,Groceries,,CORNER MKT 1,,-42.10,\n',
        ),
      );
      expect(noAccount.status.errorCode, BankReadError.accountNeeded);
      final other = await read(
        _csv('Date,Description,Amount\n2026-12-02,X,-1.00\n'),
      );
      expect(other.status.errorCode, BankReadError.wrongFormat);
      expect(await _tx(), isEmpty);
    });

    test('owners: each owner has its own keyed ids; another owner at choose '
        'writes nothing', () async {
      final f = _csv(_monarch);
      final b = await read(f);
      final foreign = await run.choose(b, f, ownerRefNow: 'acct:other');
      expect({for (final i in foreign.items) i.note}, {StripNote.foreignOwner});
      expect(await _tx(), isEmpty);
      ScopeService.setCurrentUserId('synthetic-b');
      final other = await read(f, as: owner());
      expect(
        other.items
            .map((i) => i.itemId)
            .toSet()
            .intersection(b.items.map((i) => i.itemId).toSet()),
        isEmpty,
      );
    });
  });

  test('off: the list file holds the Monarch adapter with release off; the '
      'live registry gives none while the switch is off', () {
    expect([for (final a in adapters160) a.sourceId], [kMonarchSourceId]);
    expect(adapters160.single.release, KindRelease.off);
    expect(Sources.live().byId(kMonarchSourceId), isNull);
  });
}
