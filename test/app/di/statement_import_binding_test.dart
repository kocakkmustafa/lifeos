// L2-155, L2-160 — a bank or card statement and the Monarch export through
// the one way in of a file: the REAL start of the write gate, the real
// binding, the real finance store and journal. The account is always asked;
// one file is one run with one undo; the same movement is never written a
// second time unless the person says "keep both". All files are invented.
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/source_file_import_binding.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart';
import 'package:lifeos/application/sources/import_run_undo.dart';
import 'package:lifeos/application/sources/monarch_adapter.dart';
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/compute/import_parsers/bank_statement_parser.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'story_binding_harness.dart';

class _Keys implements SourceRowKeys {
  @override
  Future<List<int>> keyFor(String ownerRef) async =>
      List<int>.generate(32, (i) => ownerRef.codeUnits.last + i);
}

class _Pdf implements StatementTextPort {
  @override
  Future<String> pdfText(Uint8List bytes) async {
    // A sample with rows of its own gives them.
    final rows = utf8.decode(bytes).split('\n').skip(1).join('\n');
    return rows.isNotEmpty
        ? rows
        : '01.12.2026 MARKET -12.50 USD\n'
              '02.12.2026 SALARY 1500.00 USD\n'
              '03.12.2026 CAFE -4.50 USD\n';
  }
}

/// A gate whose undo is cut before it begins.
class _CutGate implements JournaledWriter {
  _CutGate(this._inner);
  final JournaledWriter _inner;

  @override
  Future<WriteResult> run(TxWrite w, Future<void> Function() apply) =>
      _inner.run(w, apply);

  @override
  Future<UndoResult> undo(String journalId, {required String ownerRef}) =>
      throw StateError('cut');
}

const _statement =
    'Date,Description,Amount,Currency\n'
    '2026-12-01,MARKET,-12.50,USD\n'
    '2026-12-02,SALARY,1500.00,USD\n'
    '2026-12-03,CAFE,-4.50,USD\n';

const _answers = {
  BankOption.sign: 'negative_out',
  BankOption.account: 'My checking',
};

const _monarch =
    'Date,Merchant,Category,Account,Original Statement,Notes,Amount,Tags\n'
    '2026-12-01,Market,Groceries,Checking,MARKET 1,,-12.50,\n'
    '2026-12-04,Transfer,Transfer,Checking,TO SAVINGS,,-100.00,\n'
    '2026-12-05,Book Shop,Shopping,Checking,BOOKS,,-20.00,\n';

SourceFile _file(
  String text, {
  String name = 'statement.csv',
  Map<String, String> options = _answers,
}) => SourceFile(
  name: name,
  bytes: Uint8List.fromList(utf8.encode(text)),
  options: options,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();

  setUp(h.setUp);
  tearDown(h.tearDown);

  SourceFileImport bindOn({StoryKinds? kinds}) {
    bindSourceFileImport(
      h.db,
      sources: Sources.forTest(const [
        BankStatementAdapter(
          sourceId: kBankCsvSourceId,
          release: KindRelease.on,
        ),
        BankStatementAdapter(
          sourceId: kBankPdfSourceId,
          release: KindRelease.on,
        ),
        MonarchAdapter(release: KindRelease.on),
      ]),
      kinds: kinds ?? StoryKinds.forTest([ExpenseKind()]),
      keys: _Keys(),
      pdf: _Pdf(),
      undoStore: MemoryRunUndoStore(),
      clock: () => h.now,
    );
    return SourceFileImports.current!;
  }

  Future<List<(String, String, double, String)>> movements() async => [
    for (final t in await h.db.select(h.db.financeTransactions).get())
      if (t.deletedAt == null)
        (t.date.substring(0, 10), t.type, t.amount, t.note),
  ]..sort((a, b) => '$a'.compareTo('$b'));

  Future<List<WriteJournalRow>> journal() =>
      h.db.select(h.db.writeJournals).get();

  /// A movement typed on the finance screens.
  Future<void> typed(String day, double amount) async {
    final at = DateTime.utc(2026, 12, 1);
    await h.db
        .into(h.db.financeTransactions)
        .insert(
          FinanceTransactionsCompanion.insert(
            id: 'typed-$day-$amount',
            ownerRef: const Value(storyBindingOwnerA),
            date: day,
            type: 'expense',
            amount: amount,
            category: 'food',
            createdAt: at,
            updatedAt: at,
          ),
        );
  }

  test('a statement is offered only while the expense kind and its finance '
      'store are bound: without them no saved movement could be met', () {
    expect(bindOn().offered, [
      kBankCsvSourceId,
      kBankPdfSourceId,
      kMonarchSourceId,
    ]);
    expect(bindOn(kinds: StoryKinds.forTest(const [])).offered, isEmpty);
    final port = ExpenseMovementPorts.current;
    expect(port, isNotNull);
    ExpenseMovementPorts.current = null;
    addTearDown(() => ExpenseMovementPorts.current = port);
    expect(bindOn().offered, isEmpty);
  });

  test('the account is always asked: a file that names its own is not read '
      'without the person\'s answer', () async {
    final imp = bindOn();
    const named =
        'Date,Description,Debit,Credit,Currency,Account\n'
        '2026-12-01,MARKET,12.50,,USD,TR11 0001\n';
    final f = _file(named, options: const {});
    final q = await imp.questions(kBankCsvSourceId, f);
    expect(q.isEmpty, isFalse);
    expect(q.statement.accountMark, 'TR11 0001');
    final p = await imp.preview(kBankCsvSourceId, f);
    expect(p.error, BankReadError.accountNeeded);
    expect(p.toAdd, 0);
    final said = await imp.preview(
      kBankCsvSourceId,
      _file(named, options: const {BankOption.account: 'TR11 0001'}),
    );
    expect(said.error, isNull);
    expect(said.toAdd, 1);
    // A file that is no statement says so, not that an account is missing.
    final none = await imp.preview(
      kBankCsvSourceId,
      _file('when,what\n1,tea\n', options: const {}),
    );
    expect(none.error, BankReadError.wrongFormat);
  });

  test('preview writes nothing; the yes writes the file as one journal row; a '
      'retry and the same file again write nothing; one undo takes all of it '
      'back, and asked again it can be written once more', () async {
    final imp = bindOn();
    final base = (await journal()).length;
    final f = _file(_statement);
    final p = await imp.preview(kBankCsvSourceId, f);
    expect(p.error, isNull);
    expect((p.toAdd, p.alreadyThere, p.maybeThere), (3, 0, 0));
    expect(
      [for (final i in p.newMovements) i.source!.line],
      [2, 3, 4],
      reason: 'shown in the order of the file',
    );
    expect(await movements(), isEmpty);
    expect((await journal()).length, base);

    final s = await imp.save(p);
    expect((s.saved, s.notSaved, s.otherOwner), (3, 0, false));
    const all = [
      ('2026-12-01', 'expense', 12.5, 'MARKET'),
      ('2026-12-02', 'income', 1500.0, 'SALARY'),
      ('2026-12-03', 'expense', 4.5, 'CAFE'),
    ];
    expect(await movements(), all);
    final rows = await journal();
    expect(rows.length, base + 1);
    expect(rows.last.kind, FinanceImportRuns.kind);

    final retry = await imp.save(p);
    expect((retry.saved, retry.notSaved), (0, 0));
    final again = await imp.preview(kBankCsvSourceId, f);
    expect((again.toAdd, again.alreadyThere, again.maybeThere), (0, 3, 0));
    expect(await movements(), all);

    final undo = await imp.undo(s);
    // One journal row, three movements: the person is told of three.
    expect((undo!.undone, undo.undoneNow, undo.finished), (3, 3, true));
    expect(await movements(), isEmpty);

    // The strip knows them as undone (run marks in the stored status row);
    // the person opened the file again, so they are offered again.
    final asked = await imp.preview(kBankCsvSourceId, f);
    expect((asked.toAdd, asked.alreadyThere), (3, 0));
    expect((await imp.save(asked)).saved, 3);
    expect(await movements(), all);
  });

  test('an undo that was cut is carried on by the resume of the start, once; '
      'a later press takes nothing back again', () async {
    final imp = bindOn();
    final s = await imp.save(
      await imp.preview(kBankCsvSourceId, _file(_statement)),
    );
    expect(s.saved, 3);
    final gate = JournaledWriters.current!;
    JournaledWriters.current = _CutGate(gate);
    await expectLater(imp.undo(s), throwsStateError);
    JournaledWriters.current = gate;
    expect(await movements(), hasLength(3));

    final done = await imp.undoer.resume(ownerRefNow: storyBindingOwnerA);
    expect((done.single.finished, done.single.undoneNow), (true, 1));
    expect(await movements(), isEmpty);
    final rows = (await journal()).length;
    final late = await imp.undo(s);
    expect((late!.undone, late.undoneNow), (3, 0));
    expect(await journal(), hasLength(rows));
  });

  test('an undone run is known to the strip as undone, not as new', () async {
    final imp = bindOn();
    final f = _file(_statement);
    final s = await imp.save(await imp.preview(kBankCsvSourceId, f));
    await imp.undo(s);
    final b = await imp.strip.read(
      kBankCsvSourceId,
      SourceReadRequest(
        ownerRef: storyBindingOwnerA,
        types: const {kBankMovement},
        from: DateTime(1970),
        to: h.now,
        file: f,
      ),
      SourceCancelFlag(),
    );
    expect(b.items, isEmpty);
    expect((b.known, b.status.undoneCount), (3, 3));
  });

  test('one account name, one mark: the PDF of the same account and month '
      'brings nothing new; another account is met as maybe there', () async {
    final imp = bindOn();
    await imp.save(await imp.preview(kBankCsvSourceId, _file(_statement)));
    SourceFile pdf(String account) => _file(
      '%PDF-1.7 made up',
      name: 'statement.pdf',
      options: {BankOption.sign: 'negative_out', BankOption.account: account},
    );
    final same = await imp.preview(kBankPdfSourceId, pdf('my-CHECKING'));
    expect(same.error, isNull);
    expect((same.toAdd, same.alreadyThere, same.maybeThere), (0, 3, 0));
    final other = await imp.preview(kBankPdfSourceId, pdf('Other account'));
    expect((other.toAdd, other.alreadyThere, other.maybeThere), (0, 0, 3));
    expect((await imp.save(other)).saved, 0);
    expect(await movements(), hasLength(3));
  });

  test('a movement typed before is asked: kept as it is by default, written '
      'beside it only when the person says keep both', () async {
    await typed('2026-12-01', 12.5);
    final imp = bindOn();
    final p = await imp.preview(kBankCsvSourceId, _file(_statement));
    expect((p.toAdd, p.maybeThere), (2, 1));
    final maybe = p.maybeMovements.single;
    final kept = await imp.save(p);
    expect((kept.saved, kept.notSaved), (2, 0));
    expect(await movements(), hasLength(3));
    expect((await imp.undo(kept))!.undone, 2);
    expect(await movements(), hasLength(1), reason: 'the typed one stays');

    final q = await imp.preview(kBankCsvSourceId, _file(_statement));
    final both = q.answered(maybe.itemId, keepBoth: true);
    expect((both.toAdd, both.maybeThere), (3, 0));
    // The answer can be taken back before the yes.
    expect(both.answered(maybe.itemId, keepBoth: false).toAdd, 2);
    // A new movement takes no such answer.
    final fresh = q.newMovements.first.itemId;
    expect(q.answered(fresh, keepBoth: true).toAdd, 2);
    expect((await imp.save(both)).saved, 3);
    expect(await movements(), hasLength(4));
  });

  test(
    'L2-241: a CSV and a PDF with only incoming money are saved as '
    'income by the answer that all of it came in; undo takes them back',
    () async {
      final imp = bindOn();
      for (final (id, name, text) in [
        (
          kBankCsvSourceId,
          'in.csv',
          'Date,Description,Amount,Currency\n'
              '2026-12-02,SALARY,1500.00,USD\n'
              '2026-12-05,GIFT,50.00,USD\n',
        ),
        (
          kBankPdfSourceId,
          'in.pdf',
          '%PDF-1.7\n'
              '02.12.2026 SALARY 1.500,00 USD\n'
              '05.12.2026 GIFT 50,00 USD\n',
        ),
      ]) {
        SourceFile f(String sign) => _file(
          text,
          name: name,
          options: {..._answers, BankOption.sign: sign},
        );
        // Without a minus the first answer says nothing: asked, not guessed.
        final open = await imp.preview(id, f('negative_out'));
        expect(open.error, BankReadError.directionUnknown, reason: name);
        expect(open.toAdd, 0, reason: name);
        final p = await imp.preview(id, f('all_in'));
        expect(p.error, isNull, reason: name);
        expect(p.toAdd, 2, reason: name);
        expect(await movements(), isEmpty, reason: 'nothing before the yes');
        final s = await imp.save(p);
        expect(await movements(), [
          ('2026-12-02', 'income', 1500.0, 'SALARY'),
          ('2026-12-05', 'income', 50.0, 'GIFT'),
        ], reason: name);
        expect((await imp.undo(s))!.undone, 2, reason: name);
        expect(await movements(), isEmpty, reason: name);
      }
    },
  );

  test('L2-241: mixed money with the answer that all of it came in saves '
      'nothing and asks again', () async {
    final imp = bindOn();
    final p = await imp.preview(
      kBankCsvSourceId,
      _file(_statement, options: {..._answers, BankOption.sign: 'all_in'}),
    );
    expect(p.error, BankReadError.directionUnknown);
    expect(p.toAdd, 0);
    expect(await movements(), isEmpty);
  });

  test('Monarch after the bank statement: the same movement is maybe there '
      'and not written, a transfer is counted, the rest is new; undo takes '
      'only its own', () async {
    final imp = bindOn();
    await imp.save(await imp.preview(kBankCsvSourceId, _file(_statement)));
    final f = _file(_monarch, options: const {BankOption.currency: 'USD'});
    expect((await imp.questions(kMonarchSourceId, f)).isEmpty, isTrue);
    final p = await imp.preview(kMonarchSourceId, f);
    expect((p.toAdd, p.maybeThere), (1, 1));
    expect(p.refused, {kRejectTransfer: 1});
    final s = await imp.save(p);
    expect(s.saved, 1);
    expect(await movements(), hasLength(4));
    expect((await imp.undo(s))!.undone, 1);
    expect(await movements(), hasLength(3));
  });

  test('a Monarch row without its account waits for the person\'s answer, '
      'which stands for that row only', () async {
    final imp = bindOn();
    SourceFile f(String account, [String? answer]) => _file(
      '${_monarch}2026-12-06,Cafe,Dining,$account,CAFE 2,,-3.00,\n',
      options: {BankOption.currency: 'USD', BankOption.account: ?answer},
    );
    final open = await imp.preview(kMonarchSourceId, f(''));
    expect(open.error, BankReadError.accountNeeded);
    final p = await imp.preview(kMonarchSourceId, f('', 'Savings'));
    expect(p.error, isNull);
    expect((await imp.save(p)).saved, 3);
    // The same rows with the account written in the file: all known, so the
    // answer was that row's account and the others kept their own.
    final named = await imp.preview(kMonarchSourceId, f('Savings'));
    expect((named.toAdd, named.alreadyThere, named.maybeThere), (0, 3, 0));
  });

  test('a movement in another currency than the profile\'s is counted before '
      'the yes and never written', () async {
    final imp = bindOn();
    final p = await imp.preview(
      kBankCsvSourceId,
      _file('${_statement}2026-12-04,HOTEL,-90.00,EUR\n'),
    );
    expect(p.toAdd, 3);
    expect(p.refused, {kRejectOtherCurrency: 1});
    expect(p.refusedCount, 1);
    final s = await imp.save(p);
    expect((s.saved, s.notSaved), (3, 0));
    expect([for (final m in await movements()) m.$4], isNot(contains('HOTEL')));
  });

  test('another account between the preview and the yes writes nothing, and '
      'the undo of another account takes nothing back', () async {
    final imp = bindOn();
    final p = await imp.preview(kBankCsvSourceId, _file(_statement));
    ScopeService.setCurrentUserId('user-b');
    final s = await imp.save(p);
    expect((s.saved, s.otherOwner), (0, true));
    expect(await movements(), isEmpty);
    ScopeService.setCurrentUserId('user-a');
    final mine = await imp.save(p);
    expect(mine.saved, 3);
    ScopeService.setCurrentUserId('user-b');
    final u = await imp.undo(mine);
    expect((u!.notOwner, u.undone), (true, 0));
    expect(await movements(), hasLength(3));
    // The other account reads the same file as its own: all new to it.
    final b = await imp.preview(kBankCsvSourceId, _file(_statement));
    expect((b.toAdd, b.alreadyThere, b.maybeThere), (3, 0, 0));
    ScopeService.setCurrentUserId('user-a');
  });

  test('a movement changed after the import keeps the whole run, and the '
      'person is told of all its movements', () async {
    final imp = bindOn();
    final s = await imp.save(
      await imp.preview(kBankCsvSourceId, _file(_statement)),
    );
    final row = (await h.db.select(h.db.financeTransactions).get()).first;
    await (h.db.update(h.db.financeTransactions)
          ..where((t) => t.id.equals(row.id)))
        .write(const FinanceTransactionsCompanion(note: Value('Mine')));
    final u = await imp.undo(s);
    expect((u!.undone, u.keptChanged), (0, 3));
    expect(await movements(), hasLength(3));
  });
}
