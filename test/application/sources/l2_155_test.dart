// L2-155 — bank statements (CSV, PDF) in the strip: read only, counts with
// reasons, refunds and signs, re-import without doubles, one run per file
// through the real journal and the finance import run store, undo as one,
// owners apart, broken files change nothing. Samples are made up.
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/bank_statement_binding.dart';
import 'package:lifeos/application/sources/adapters/adapters_155.dart';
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
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/compute/import_parsers/bank_statement_parser.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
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
import 'package:lifeos/features/import/domain/pdf_text_extraction.dart';

class _Reader implements PdfPageTextReader {
  _Reader({this.pages = const [], this.fails});
  final List<String> pages;
  final PdfExtractFailure? fails;
  @override
  Future<List<String>> readPages(
    Uint8List bytes, {
    required int maxPages,
  }) async {
    if (fails != null) throw PdfTextExtractionFailure(fails!, 'x');
    return pages;
  }
}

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
  @override
  Future<List<ExistingRecord>> movementsOn(String ownerRef, String day) async =>
      saved[(ownerRef, day)] ?? const [];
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

class _Pdf implements StatementTextPort {
  String? rows;
  String? fails;
  @override
  Future<String> pdfText(Uint8List bytes) async {
    if (fails != null) throw StatementTextFailure(fails!);
    return rows!;
  }
}

const _options = {
  BankOption.sign: 'negative_out',
  BankOption.currency: 'TRY',
  BankOption.account: 'checking',
};

/// An account statement: five movements (two equal coffees), five rows that
/// are no movement, each with its own reason.
const _statement =
    'Tarih;Açıklama;Tutar;Bakiye\n'
    '01.12.2026;MARKET;-125,50;874,50\n'
    '02.12.2026;MAAS;15.000,00;15.874,50\n'
    '02.12.2026;KAHVE;-45,00;15.829,50\n'
    '02.12.2026;KAHVE;-45,00;15.784,50\n'
    '03.12.2026;IADE MARKET;25,50;15.810,00\n'
    '04.12.2026;BOZUK;abc;0\n'
    '31.11.2026;TARIH;-1,00;0\n'
    '05.12.2026;SIFIR;0,00;0\n'
    '06.12.2026;BELIRSIZ;-1.500;0\n'
    '20.12.2026;SONRA;-10,00;0\n';

SourceFile _csv(String text, {Map<String, String> options = _options}) =>
    SourceFile(
      name: 'statement.csv',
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

Future<List<WriteJournalRow>> _journal() => db.select(db.writeJournals).get();

void main() {
  late DriftJournaledWriter gate;
  late FinanceImportRunStore runs;
  late _Keys keys;
  late _Movements movements;
  late _Pdf pdf;
  late MemorySourceStatusStore store;
  late SourceStrip strip;
  late BankStatementRun run;
  void Function(TxStep)? cut;
  var profile = 'TRY';

  String owner() => FinanceOwner.capture().ref;

  setUp(() {
    AccountSwitchBarrier.debugReset();
    ScopeService.setCurrentUserId('synthetic-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    cut = null;
    profile = 'TRY';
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
    pdf = _Pdf();
    store = MemorySourceStatusStore();
    final kinds = StoryKinds.forTest([ExpenseKind(port: movements)]);
    strip = SourceStrip(
      sources: Sources.forTest([
        BankStatementAdapter(sourceId: kBankCsvSourceId, keys: keys),
        BankStatementAdapter(sourceId: kBankPdfSourceId, keys: keys, pdf: pdf),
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
    String id = kBankCsvSourceId,
    String? as,
    SourceCancel? cancel,
  }) => strip.read(id, req(f, as: as), cancel ?? SourceCancelFlag());

  ExpenseProposal prop(StripItem i) => i.proposal as ExpenseProposal;

  group('read: counts, reasons, direction', () {
    test('new + known + conflicts + rejects = what the file gave; every '
        'reject has its reason; nothing is written by a read', () async {
      final b = await read(_csv(_statement));
      expect(b.items, hasLength(5), reason: 'two equal coffees stay two');
      expect(b.known, 0);
      expect(
        {for (final r in b.rejects) r.line: r.reason},
        {
          7: BankRowReject.badNumber,
          8: BankRowReject.badDate,
          9: BankRowReject.zeroAmount,
          10: BankRowReject.ambiguousNumber,
          11: kRejectOutsidePeriod,
        },
      );
      final s = b.status;
      expect(s.newCount + s.knownCount + s.conflictCount + s.rejectCount, 10);
      expect([s.newCount, s.rejectCount], [5, 5]);
      expect(s.state, SourceState.ok);
      expect(await _tx(), isEmpty);
      expect(await _journal(), isEmpty);
    });

    test('direction: salary and refund are money in, the rest out; amounts '
        'in minor units of the currency; the line is shown', () async {
      final b = await read(_csv(_statement));
      expect(
        [
          for (final i in b.items)
            (
              prop(i).note.value,
              prop(i).money!.minor,
              prop(i).money!.currency,
              prop(i).income,
              i.source!.line,
            ),
        ],
        [
          ('MARKET', 12550, 'TRY', false, 2),
          ('MAAS', 1500000, 'TRY', true, 3),
          ('KAHVE', 4500, 'TRY', false, 4),
          ('KAHVE', 4500, 'TRY', false, 5),
          ('IADE MARKET', 2550, 'TRY', true, 6),
        ],
      );
      expect({for (final i in b.items) i.source!.sourceId}, {kBankCsvSourceId});
      expect(b.items[2].itemId, isNot(b.items[3].itemId));
    });

    test(
      'a card statement with the card rule: a minus is a refund (in)',
      () async {
        final b = await read(
          _csv(
            'date,description,amount\n'
            '2026-12-01,SHOP,125.50\n'
            '2026-12-02,SHOP RETURN,-25.50\n',
            options: const {
              BankOption.sign: 'positive_out',
              BankOption.currency: 'EUR',
              BankOption.account: 'card',
            },
          ),
        );
        expect([for (final i in b.items) prop(i).income], [false, true]);
      },
    );

    test('without the sign rule or the currency the read asks and changes '
        'nothing', () async {
      final noSign = await read(
        _csv(_statement, options: const {BankOption.currency: 'TRY'}),
      );
      expect(noSign.items, isEmpty);
      expect(noSign.status.state, SourceState.error);
      expect(noSign.status.errorCode, BankReadError.signRuleNeeded);
      final noCurrency = await read(
        _csv(_statement, options: const {BankOption.sign: 'negative_out'}),
      );
      expect(noCurrency.status.errorCode, BankReadError.currencyNeeded);
      expect(await _tx(), isEmpty);
    });

    test('cancel gives no item and leaves the status cancelled', () async {
      final c = SourceCancelFlag()..cancelled = true;
      final b = await read(_csv(_statement), cancel: c);
      expect(b.items, isEmpty);
      expect(b.status.state, SourceState.cancelled);
    });
  });

  group('broken files change nothing and say why', () {
    test(
      'a PDF given as CSV, bytes that are no text, the wrong columns',
      () async {
        final asPdf = SourceFile(
          name: 'x.csv',
          bytes: Uint8List.fromList(utf8.encode('%PDF-1.7 ...')),
          options: _options,
        );
        expect((await read(asPdf)).status.errorCode, BankFileError.notText);
        final binary = SourceFile(
          name: 'x.csv',
          bytes: Uint8List.fromList([0xff, 0xfe, 0x00, 0x41]),
          options: _options,
        );
        expect((await read(binary)).status.errorCode, BankFileError.notText);
        final wrong = await read(_csv('name,value\nx,1\n'));
        expect(wrong.status.errorCode, BankReadError.wrongFormat);
        expect(wrong.items, isEmpty);
        expect(await _tx(), isEmpty);
      },
    );

    test(
      'an encrypted or unreadable PDF, and a file that is not a PDF',
      () async {
        final f = SourceFile(
          name: 'x.pdf',
          bytes: Uint8List.fromList(utf8.encode('%PDF-1.7 encrypted')),
          options: _options,
        );
        pdf.fails = BankFileError.encrypted;
        final enc = await read(f, id: kBankPdfSourceId);
        expect(enc.status.state, SourceState.error);
        expect(enc.status.errorCode, BankFileError.encrypted);
        pdf.fails = BankFileError.unreadable;
        expect(
          (await read(f, id: kBankPdfSourceId)).status.errorCode,
          BankFileError.unreadable,
        );
        final notPdf = await read(_csv(_statement), id: kBankPdfSourceId);
        expect(notPdf.status.errorCode, BankFileError.notPdf);
        expect(await _tx(), isEmpty);
      },
    );

    test(
      'an earlier good read keeps its time when a broken file comes',
      () async {
        final good = await read(_csv(_statement));
        final broken = await read(_csv('name,value\nx,1\n'));
        expect(
          broken.status.lastReadAt!.isAtSameMomentAs(good.status.lastReadAt!),
          isTrue,
        );
        expect(
          broken.status.newCount,
          0,
          reason: 'no counts of an unfinished read',
        );
        expect(broken.status.errorCode, BankReadError.wrongFormat);
      },
    );

    test('a PDF statement: its text rows read like a CSV', () async {
      pdf.rows =
          'HESAP OZETI\n'
          '01.12.2026 MARKET ALISVERIS -125,50 874,50\n'
          'Sayfa 1\n'
          '03.12.2026 IADE 25,50 900,00\n'
          '04.12.2026 AMAZON -25,00 USD 812,50 TL\n'
          '05.12.2026 KITAP -30,00 USD\n'
          '06.12.2026 OKUNMAZ SATIR\n';
      final f = SourceFile(
        name: 'x.pdf',
        bytes: Uint8List.fromList(utf8.encode('%PDF-1.7 sample')),
        options: _options,
      );
      final b = await read(f, id: kBankPdfSourceId);
      expect(
        [for (final i in b.items) (prop(i).money!.minor, prop(i).income)],
        [(12550, false), (2550, true), (3000, false)],
      );
      expect(prop(b.items[2]).money!.currency, 'USD');
      expect(
        {for (final r in b.rejects) r.line: r.reason},
        {5: kRejectTwoCurrencies, 7: kRejectUnreadableLine},
      );
    });
  });

  test('review round 2: a number of the words never joins the amount; a '
      'no-break thousands space does; a PDF without any dated line says '
      'wrong format', () async {
    final f = SourceFile(
      name: 'x.pdf',
      bytes: Uint8List.fromList(utf8.encode('%PDF-1.7 sample')),
      options: const {
        BankOption.sign: 'positive_out',
        BankOption.currency: 'TRY',
        BankOption.account: 'card',
      },
    );
    pdf.rows =
        '05.12.2026 TAKSIT 3 250,00\n'
        '05.12.2026 MIGROS SUBE 123 450,00 10.000,00\n'
        '06.12.2026 MARKET 1\u202F234,56\n';
    final b = await read(f, id: kBankPdfSourceId);
    expect(
      [for (final i in b.items) (prop(i).note.value, prop(i).money!.minor)],
      [('TAKSIT 3', 25000), ('MIGROS SUBE 123', 45000), ('MARKET', 123456)],
    );
    pdf.rows = 'HESAP OZETI\n01 Ara 2026 MARKET -125,50\n';
    final none = await read(f, id: kBankPdfSourceId);
    expect(none.status.errorCode, BankReadError.wrongFormat);
  });

  group('one run per file, re-import without doubles', () {
    test(
      'choose writes the movements as ONE journal row with signs kept; a '
      'second read knows every row; the same file again writes nothing',
      () async {
        final f = _csv(_statement);
        final b = await read(f);
        final c = await run.choose(b, f, ownerRefNow: owner());
        expect({for (final i in c.items) i.state}, {StripItemState.saved});
        expect({for (final i in c.items) i.journalId}, hasLength(1));
        final j = await _journal();
        expect(j.single.kind, FinanceImportRuns.kind);
        expect(j.single.source, 'import');
        expect(
          [for (final t in await _tx()) (t['type'], t['amount'], t['note'])],
          [
            ('expense', 125.5, 'MARKET'),
            ('income', 15000.0, 'MAAS'),
            ('expense', 45.0, 'KAHVE'),
            ('expense', 45.0, 'KAHVE'),
            ('income', 25.5, 'IADE MARKET'),
          ],
        );
        expect({for (final t in await _tx()) t['owner_ref']}, {owner()});

        final again = await read(f);
        expect(again.items, isEmpty);
        expect(again.known, 5);
        expect([again.status.newCount, again.status.knownCount], [0, 5]);
        final none = await run.choose(again, f, ownerRefNow: owner());
        expect(none.items, isEmpty);
        expect(await _tx(), hasLength(5));
        expect(await _journal(), hasLength(1));
      },
    );

    test('the same batch chosen twice: the second answers duplicate, never a '
        'second movement', () async {
      final f = _csv(_statement);
      final b = await read(f);
      await run.choose(b, f, ownerRefNow: owner());
      final twice = await run.choose(b, f, ownerRefNow: owner());
      expect({for (final i in twice.items) i.note}, {StripNote.duplicate});
      expect(await _tx(), hasLength(5));
    });

    test('a newer statement with old rows writes only the new rows', () async {
      final f = _csv(_statement);
      await run.choose(await read(f), f, ownerRefNow: owner());
      final newer = _csv(
        'Tarih;Açıklama;Tutar;Bakiye\n'
        '02.12.2026;MAAS;15.000,00;15.874,50\n'
        '03.12.2026;IADE MARKET;25,50;15.810,00\n'
        '07.12.2026;ECZANE;-80,00;15.730,00\n',
      );
      final b = await read(newer);
      expect([b.known, b.items.length], [2, 1]);
      final c = await run.choose(b, newer, ownerRefNow: owner());
      expect(c.items.single.state, StripItemState.saved);
      expect(await _tx(), hasLength(6));
      expect(await _journal(), hasLength(2));
    });

    test('a cut inside the run writes nothing; choosing again writes every '
        'row once', () async {
      final f = _csv(_statement);
      final b = await read(f);
      cut = (s) {
        if (s == TxStep.afterApply) throw StateError('cut');
      };
      await expectLater(
        run.choose(b, f, ownerRefNow: owner()),
        throwsA(anything),
      );
      expect(await _tx(), isEmpty);
      cut = null;
      final c = await run.choose(b, f, ownerRefNow: owner());
      expect({for (final i in c.items) i.state}, {StripItemState.saved});
      expect(await _tx(), hasLength(5));
    });

    test('undo of the run takes back every movement as one; the next read '
        'knows the rows as undone and counts them; asked, they come back '
        'and are written again once', () async {
      final f = _csv(_statement);
      final c = await run.choose(await read(f), f, ownerRefNow: owner());
      final u = await strip.undoAll(c, ownerRefNow: owner());
      expect({for (final i in u.items) i.state}, {StripItemState.undone});
      expect(await _tx(), isEmpty);
      final again = await read(f);
      expect(again.items, isEmpty);
      expect(again.known, 5);
      expect([again.status.knownCount, again.status.undoneCount], [5, 5]);

      final asked = await strip.read(
        kBankCsvSourceId,
        req(f),
        SourceCancelFlag(),
        offerUndone: true,
      );
      expect(asked.items, hasLength(5));
      final w = await run.choose(asked, f, ownerRefNow: owner());
      expect({for (final i in w.items) i.state}, {StripItemState.saved});
      expect(await _tx(), hasLength(5));
      final after = await read(f);
      expect(
        [after.items.length, after.known, after.status.undoneCount],
        [0, 5, 0],
      );
    });

    test('a newer statement that holds rows of an undone run: those rows '
        'are known as undone, only its own row is new', () async {
      final f = _csv(_statement);
      final c = await run.choose(await read(f), f, ownerRefNow: owner());
      await strip.undoAll(c, ownerRefNow: owner());
      final newer = _csv(
        'Tarih;Açıklama;Tutar;Bakiye\n'
        '02.12.2026;MAAS;15.000,00;15.874,50\n'
        '07.12.2026;ECZANE;-80,00;15.730,00\n',
      );
      final b = await read(newer);
      expect([b.items.length, b.known, b.status.undoneCount], [1, 1, 1]);
      expect(prop(b.items.single).note.value, 'ECZANE');
    });

    test('the run marks hold no value: only keyed marks per journal id, kept '
        'in the status row of the owner', () async {
      final f = _csv(_statement);
      final c = await run.choose(await read(f), f, ownerRefNow: owner());
      final st = (await store.get(owner(), kBankCsvSourceId))!;
      expect(st.runs.keys.single, c.items.first.journalId);
      expect(st.runs.values.single, hasLength(5));
      final json = sourceStatusToJson(st)['runs'].toString();
      for (final w in ['MARKET', 'KAHVE', '2026-12', 'checking']) {
        expect(json, isNot(contains(w)));
      }
      expect(sourceStatusFromJson(sourceStatusToJson(st))!.runs, st.runs);
      // A later read keeps the marks.
      await read(f);
      expect((await store.get(owner(), kBankCsvSourceId))!.runs, st.runs);
    });

    test(
      'a row in another currency than the profile is never written',
      () async {
        profile = 'EUR';
        final f = _csv(_statement);
        final c = await run.choose(await read(f), f, ownerRefNow: owner());
        expect({for (final i in c.items) i.state}, {StripItemState.refused});
        expect(await _tx(), isEmpty);
        expect(await _journal(), isEmpty);
      },
    );
  });

  group('accounts', () {
    test('the same fee on the same day in two accounts is two movements: '
        'the second account is never taken for a double', () async {
      const fee = 'Tarih;Açıklama;Tutar\n05.12.2026;HESAP ISLETIM;-15,00\n';
      final a = _csv(fee, options: {..._options, BankOption.account: 'A'});
      final ca = await run.choose(await read(a), a, ownerRefNow: owner());
      expect(ca.items.single.state, StripItemState.saved);
      final b = _csv(fee, options: {..._options, BankOption.account: 'B'});
      final rb = await read(b);
      expect([rb.items.length, rb.known], [1, 0]);
      final cb = await run.choose(rb, b, ownerRefNow: owner());
      expect(cb.items.single.state, StripItemState.saved);
      expect(await _tx(), hasLength(2));
      // The same account again is known, written once.
      final again = _csv(fee, options: {..._options, BankOption.account: 'a'});
      expect(
        [(await read(again)).items.length, (await read(again)).known],
        [0, 1],
      );
    });

    test('the person\'s choice wins; without one a file mark is taken only '
        'when it is one mark for the whole file; a column whose values '
        'differ (maybe the other side) or no mark at all asks and changes '
        'nothing', () async {
      const noChoice = {
        BankOption.sign: 'negative_out',
        BankOption.currency: 'TRY',
      };
      // The IBAN column may name the person to whom the money went.
      const twoSides =
          'Tarih;IBAN;Açıklama;Tutar\n'
          '05.12.2026;TR11 0001;KIRA;-100,00\n'
          '06.12.2026;TR22 0002;KIRA;-100,00\n';
      final asks = await read(_csv(twoSides, options: noChoice));
      expect(asks.status.errorCode, BankReadError.accountNeeded);
      expect(asks.items, isEmpty);

      // Two accounts send the same rent to the same IBAN on the same day:
      // the person's choice keeps them apart.
      const sameSide =
          'Tarih;IBAN;Açıklama;Tutar\n'
          '05.12.2026;TR99 0009;KIRA;-100,00\n';
      for (final acc in ['A', 'B']) {
        final f = _csv(
          sameSide,
          options: {...noChoice, BankOption.account: acc},
        );
        final b = await read(f);
        expect([b.items.length, b.known], [1, 0], reason: acc);
        await run.choose(b, f, ownerRefNow: owner());
      }
      expect(await _tx(), hasLength(2));

      // One mark for the whole file and no choice: the mark is the account.
      final marked = _csv(
        'Tarih;Hesap;Açıklama;Tutar\n'
        '07.12.2026;TR55 0005;AIDAT;-50,00\n'
        '08.12.2026;TR55 0005;AIDAT;-50,00\n',
        options: noChoice,
      );
      final m = await read(marked);
      expect(m.items, hasLength(2));

      final none = await read(_csv(_statement, options: noChoice));
      expect(none.status.errorCode, BankReadError.accountNeeded);
      expect(none.items, isEmpty);
      expect(await _tx(), hasLength(2));
    });

    test(
      'a PDF: a line that names the account marks the rows below it; a '
      'heading or a period is never a mark; two accounts in one file ask',
      () async {
        final f = SourceFile(
          name: 'x.pdf',
          bytes: Uint8List.fromList(utf8.encode('%PDF-1.7 sample')),
          options: const {
            BankOption.sign: 'negative_out',
            BankOption.currency: 'TRY',
          },
        );
        String marksOf(String text) => [
          for (final l in statementRowsFromText(
            text,
          ).csv.trim().split('\n').skip(1))
            l.split(',').last,
        ].join('|');
        const row = '05.12.2026 HESAP ISLETIM -15,00\n';
        for (final heading in [
          'Account summary',
          'Account Statement 01 Dec 2026 - 31 Dec 2026',
          'Kontoauszug 2026 Seite 2',
          'Account: 01.12.2026 - 31.12.2026',
          'Accounts 2026 1234',
          'Card benefits 2026 1234',
        ]) {
          expect(
            marksOf('IBAN: TR11 0001 0002\n$heading\n$row'),
            'TR11 0001 0002',
            reason: heading,
          );
          expect(marksOf('$heading\n$row'), '', reason: heading);
        }
        for (final label in [
          'IBAN TR11 0001 0002',
          'Hesap No: 9999-8888',
          'Hesap Numarası 9999 8888',
          'Card number 5555 **** **** 1234',
          'Account No. 12345678',
          'Kontonummer 1234 5678',
          'Konto: DE12 3456',
        ]) {
          expect(marksOf('$label\n$row'), isNotEmpty, reason: label);
        }

        pdf.rows = 'Account summary\nIBAN: TR11 0001 0002\n$row$row';
        final one = await read(f, id: kBankPdfSourceId);
        expect(one.items, hasLength(2));
        pdf.rows = 'IBAN: TR11 0001 0002\n${row}Hesap No: 9999-8888\n$row';
        final two = await read(f, id: kBankPdfSourceId);
        expect(two.status.errorCode, BankReadError.accountNeeded);
        pdf.rows = row;
        final unnamed = await read(f, id: kBankPdfSourceId);
        expect(unnamed.status.errorCode, BankReadError.accountNeeded);
      },
    );
  });

  group('doubles with a typed movement', () {
    test('the same movement typed before is one conflict; keep existing '
        '(default) writes nothing, keep both writes it', () async {
      movements.saved[(owner(), '2026-12-01')] = [
        const ExistingRecord(
          recordId: 'typed-1',
          kindId: ExpenseKind.kindId,
          summary: 'expense 12550 TRY 2026-12-01',
        ),
      ];
      final f = _csv(_statement);
      final b = await read(f);
      final market = b.items.firstWhere((i) => prop(i).note.value == 'MARKET');
      expect(market.duplicate, DuplicateVerdict.likely);
      expect(b.status.conflictCount, 1);
      final c = await run.choose(b, f, ownerRefNow: owner());
      expect(
        c.items.firstWhere((i) => i.itemId == market.itemId).state,
        StripItemState.open,
      );
      expect(await _tx(), hasLength(4));

      final both = await read(f);
      final m = both.items.single;
      final chosen = both.withItems([
        m.copyWith(conflict: ConflictChoice.keepBoth),
      ]);
      final c2 = await run.choose(chosen, f, ownerRefNow: owner());
      expect(c2.items.single.state, StripItemState.saved);
      expect(await _tx(), hasLength(5));
    });

    test('two equal rows and one typed movement: one conflict and one new '
        '(one saved movement answers one row)', () async {
      movements.saved[(owner(), '2026-12-02')] = [
        const ExistingRecord(
          recordId: 'typed-coffee',
          kindId: ExpenseKind.kindId,
          summary: 'expense 4500 TRY 2026-12-02',
        ),
      ];
      final b = await read(_csv(_statement));
      final coffees = [
        for (final i in b.items)
          if (prop(i).note.value == 'KAHVE') i.duplicate,
      ];
      expect(
        coffees,
        unorderedEquals([DuplicateVerdict.likely, DuplicateVerdict.none]),
      );
    });
  });

  group('owners', () {
    test('another owner at choose writes nothing; each owner has its own '
        'keyed ids and status row', () async {
      final f = _csv(_statement);
      final b = await read(f);
      final foreign = await run.choose(b, f, ownerRefNow: 'acct:other');
      expect({for (final i in foreign.items) i.note}, {StripNote.foreignOwner});
      expect(await _tx(), isEmpty);

      ScopeService.setCurrentUserId('synthetic-b');
      final other = await read(f, as: owner());
      expect(other.status.state, SourceState.ok);
      expect(other.items, hasLength(5));
      expect(keys.asked.toSet(), hasLength(2));
      expect(
        other.items
            .map((i) => i.itemId)
            .toSet()
            .intersection(b.items.map((i) => i.itemId).toSet()),
        isEmpty,
        reason: 'row ids are keyed per owner',
      );
      final b2 = owner();
      ScopeService.setCurrentUserId('synthetic-a');
      expect(b2, isNot(owner()));
      expect((await store.get(b2, kBankCsvSourceId))!.newCount, 5);
      expect((await store.get(owner(), kBankCsvSourceId))!.newCount, 5);
    });

    test('the run key and row ids are keyed: no amount, day or word of a '
        'row stands in them', () async {
      final f = _csv(_statement);
      final b = await read(f);
      await run.choose(b, f, ownerRefNow: owner());
      final j = (await _journal()).single;
      for (final s in [
        j.recordId,
        j.journalId,
        ...[for (final t in await _tx()) t['id'] as String],
      ]) {
        expect(s, isNot(contains('MARKET')));
        expect(s, isNot(contains('12550')));
        expect(s, isNot(contains('2026-12')));
      }
      expect(
        statementBatchId(f.bytes, await keys.keyFor('acct:x')),
        isNot(statementBatchId(f.bytes, await keys.keyFor('acct:y'))),
      );
    });
  });

  group('binding of the PDF port', () {
    tearDown(() {
      BankStatementPorts.pdf = null;
      BankStatementPorts.keys = null;
    });

    test('the text of the pages becomes the statement rows; each failure of '
        'the reader has its code', () async {
      final port = PdfStatementTextPort(
        PdfTextExtractionService(
          _Reader(pages: ['01.12.2026 MARKET -125,50 874,50']),
        ),
      );
      final text = await port.pdfText(Uint8List.fromList([1, 2, 3]));
      expect(text, contains('01.12.2026 MARKET -125,50'));
      final codes = <String>[];
      for (final f in PdfExtractFailure.values) {
        try {
          await PdfStatementTextPort(
            PdfTextExtractionService(_Reader(fails: f)),
          ).pdfText(Uint8List.fromList([1]));
        } on StatementTextFailure catch (e) {
          codes.add(e.code);
        }
      }
      expect(codes, hasLength(PdfExtractFailure.values.length));
      expect(codes, contains(BankFileError.encrypted));
      expect(codes, contains(BankFileError.noTextInPdf));
    });

    test('unbound ports: a PDF answers pdf_unavailable, a CSV '
        'key_unavailable; the binding fills both', () async {
      final r = req(_csv(_statement));
      final csv = await const BankStatementAdapter(
        sourceId: kBankCsvSourceId,
      ).read(r, SourceCancelFlag());
      expect(csv.error, BankFileError.keyUnavailable);
      final f = SourceFile(
        name: 'x.pdf',
        bytes: Uint8List.fromList(utf8.encode('%PDF-1.7')),
      );
      final p = await const BankStatementAdapter(
        sourceId: kBankPdfSourceId,
      ).read(req(f), SourceCancelFlag());
      expect(p.error, BankFileError.pdfUnavailable);
      bindBankStatementPorts(keys: keys, pdf: pdf);
      expect(BankStatementPorts.keys, same(keys));
      expect(BankStatementPorts.pdf, same(pdf));
    });
  });

  test('off: the list file holds both adapters with release off; the live '
      'registry gives none while the switch is off', () {
    expect(
      [for (final a in adapters155) a.sourceId],
      [kBankCsvSourceId, kBankPdfSourceId],
    );
    expect(adapters155.every((a) => a.release == KindRelease.off), isTrue);
    expect(Sources.live().byId(kBankCsvSourceId), isNull);
  });
}
