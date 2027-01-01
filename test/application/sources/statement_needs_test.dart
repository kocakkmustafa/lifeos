// L2-155, L2-160 — what only the person can say about a statement is asked
// all at once, before its preview; the account the file names is only a
// suggestion; which file goes to which source. Samples are made up.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart';
import 'package:lifeos/application/sources/monarch_adapter.dart';
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';

class _Pdf implements StatementTextPort {
  _Pdf(this.text);
  final String text;
  @override
  Future<String> pdfText(Uint8List bytes) async => text;
}

Uint8List _bytes(String s) => Uint8List.fromList(utf8.encode(s));

List<String> _asked(StatementNeeds n) => [
  if (n.sign) BankOption.sign,
  if (n.dateOrder) BankOption.monthFirst,
  if (n.currency) BankOption.currency,
  if (n.decimal) BankOption.decimal,
  if (n.account) BankOption.account,
];

const _monarch =
    'Date,Merchant,Category,Account,Original Statement,Notes,Amount,Tags\n'
    '2026-12-02,Corner Market,Groceries,Checking,CORNER MKT 1,,-42.10,\n';

void main() {
  group('the questions of a statement', () {
    test('every open question at once, none for what the file says', () {
      expect(
        _asked(
          statementNeeds(
            'Date,Description,Amount\n'
            '03/04/2026,Market,-1.500\n'
            '05/04/2026,Cafe,-4.50\n',
            const {},
          ),
        ),
        [
          BankOption.sign,
          BankOption.monthFirst,
          BankOption.currency,
          BankOption.decimal,
          BankOption.account,
        ],
      );
      final said = statementNeeds(
        'Date,Description,Debit,Credit,Currency\n'
        '2026-12-01,Market,12.50,,USD\n',
        const {},
      );
      expect(_asked(said), [BankOption.account]);
      expect(said.accountMark, isNull);
    });

    test('the account is asked also when the file names one: its mark is the '
        'suggestion; two marks suggest none; an answer ends the question', () {
      const one =
          'Date,Description,Debit,Credit,Currency,Account\n'
          '2026-12-01,Market,12.50,,USD,TR11 0001\n';
      final n = statementNeeds(one, const {});
      expect(_asked(n), [BankOption.account]);
      expect(n.accountMark, 'TR11 0001');
      final two = statementNeeds(
        '${one}2026-12-02,Cafe,4.50,,USD,TR22 0002\n',
        const {},
      );
      expect(_asked(two), [BankOption.account]);
      expect(two.accountMark, isNull);
      expect(
        statementNeeds(one, const {BankOption.account: 'checking'}).isEmpty,
        isTrue,
      );
    });

    test('a sign rule the file contradicts is asked again; a text that is no '
        'statement asks nothing', () {
      expect(
        _asked(
          statementNeeds(
            'Date,Description,Amount\n2026-12-01,Market,12.50\n',
            const {
              BankOption.sign: 'negative_out',
              BankOption.currency: 'USD',
              BankOption.account: 'card',
            },
          ),
        ),
        [BankOption.sign],
      );
      expect(statementNeeds('when,what\n1,tea\n', const {}).isEmpty, isTrue);
      expect(statementNeeds('', const {}).isEmpty, isTrue);
    });

    test('L2-241: "all of it came in" ends the question for a file without a '
        'minus and is asked again for one with a minus', () {
      const answers = {
        BankOption.sign: 'all_in',
        BankOption.currency: 'USD',
        BankOption.account: 'checking',
      };
      const incoming = 'Date,Description,Amount\n2026-12-01,Salary,1500.00\n';
      expect(statementNeeds(incoming, answers).isEmpty, isTrue);
      expect(
        _asked(
          statementNeeds('${incoming}2026-12-02,Market,-12.50\n', answers),
        ),
        [BankOption.sign],
      );
    });

    test('a PDF asks by its text rows', () async {
      final n = await BankStatementAdapter(
        sourceId: kBankPdfSourceId,
        pdf: _Pdf(
          'IBAN: TR11 0001 0002\n'
          '01.12.2026 MARKET -125,50 TL\n',
        ),
      ).needs(SourceFile(name: 's.pdf', bytes: _bytes('%PDF-1.7 x')));
      expect(_asked(n), [BankOption.sign, BankOption.account]);
      expect(n.accountMark, 'TR11 0001 0002');
    });

    test('Monarch: only the currency, for the format says the rest; a row '
        'without its account asks the account, and the answer is taken for '
        'that row only', () async {
      const adapter = MonarchAdapter();
      SourceFile f(String t, [Map<String, String> o = const {}]) =>
          SourceFile(name: 't.csv', bytes: _bytes(t), options: o);
      expect(_asked(await adapter.needs(f(_monarch))), [BankOption.currency]);
      const gap = '${_monarch}2026-12-03,Cafe,Dining,,CAFE 2,,-3.00,\n';
      final n = await adapter.needs(f(gap));
      expect(_asked(n), [BankOption.currency, BankOption.account]);
      expect(n.accountMark, isNull);
      expect(
        (await adapter.needs(
          f(gap, const {
            BankOption.currency: 'USD',
            BankOption.account: 'Savings',
          }),
        )).isEmpty,
        isTrue,
      );
      expect((await adapter.needs(f('a,b\n1,2\n'))).isEmpty, isTrue);
    });
  });

  test('a PDF is a statement only while that source is offered; a Monarch '
      'export is recognised by its columns; another money table is asked', () {
    final pdf = _bytes('%PDF-1.7');
    expect(recogniseSourceFile('s.pdf', pdf).guess, FileGuess.legacy);
    expect(
      recogniseSourceFile(
        's.pdf',
        pdf,
        offered: const [kBankCsvSourceId],
      ).guess,
      FileGuess.legacy,
    );
    final on = recogniseSourceFile(
      's.bin',
      pdf,
      offered: const [kBankPdfSourceId],
    );
    expect((on.guess, on.sourceId), (FileGuess.source, kBankPdfSourceId));
    expect(
      recogniseSourceFile('transactions.csv', _bytes(_monarch)).sourceId,
      kMonarchSourceId,
    );
    expect(
      recogniseSourceFile(
        'statement.csv',
        _bytes('Date,Description,Amount\n2026-12-01,Market,-1.00\n'),
        offered: kFileImportSources,
      ).guess,
      FileGuess.ask,
    );
  });
}
