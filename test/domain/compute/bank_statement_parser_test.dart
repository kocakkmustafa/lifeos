// L2-155 — the statement parser: direction, refunds, signs, separators,
// dates and currency, nothing guessed. Samples are made up for the test.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/import_parsers/bank_statement_parser.dart';

int _digits(String c) => c == 'JPY' ? 0 : 2;

BankStatementParse _p(
  String text, {
  BankSignRule? sign = BankSignRule.negativeIsOut,
  String? currency = 'TRY',
  BankDecimal decimal = BankDecimal.auto,
  bool? monthFirst,
}) => parseBankStatement(
  text,
  BankStatementOptions(
    sign: sign,
    currency: currency,
    decimal: decimal,
    monthFirst: monthFirst,
  ),
  digits: _digits,
);

List<(String, int, bool)> _moves(BankStatementParse p) => [
  for (final r in p.rows) (r.day, r.minor, r.income),
];

void main() {
  group('signs and direction', () {
    test(
      'account rule: minus is out, plus is in (a refund stays money in)',
      () {
        final p = _p(
          'Tarih;Açıklama;Tutar\n'
          '01.12.2026;MARKET;-125,50\n'
          '02.12.2026;MAAS;15.000,00\n'
          '03.12.2026;IADE MARKET;+25,50\n',
        );
        expect(p.error, isNull);
        expect(_moves(p), [
          ('2026-12-01', 12550, false),
          ('2026-12-02', 1500000, true),
          ('2026-12-03', 2550, true),
        ]);
        expect(p.rows.every((r) => !r.refund), isTrue);
      },
    );

    test('card rule: plus is a charge, minus a refund (in, marked refund)', () {
      final p = _p(
        'date,description,amount\n'
        '2026-12-01,SHOP,125.50\n'
        '2026-12-02,SHOP RETURN,-25.50\n',
        sign: BankSignRule.positiveIsOut,
      );
      expect(_moves(p), [
        ('2026-12-01', 12550, false),
        ('2026-12-02', 2550, true),
      ]);
      expect([for (final r in p.rows) r.refund], [false, true]);
    });

    test('trailing minus, brackets and the real minus sign are minus', () {
      final p = _p(
        'date;memo;amount\n'
        '2026-12-01;a;12,50-\n'
        '2026-12-01;b;(12,50)\n'
        '2026-12-01;c;−12,50\n'
        '2026-12-01;d;12,50+\n',
      );
      expect([for (final r in p.rows) r.income], [false, false, false, true]);
    });

    test('a single signed column without a chosen rule stops and asks', () {
      final p = _p('date,amount\n2026-12-01,-1.00\n', sign: null);
      expect(p.error, BankReadError.signRuleNeeded);
      expect(p.rows, isEmpty);
    });

    test('debit and credit columns decide without a rule; both or none is a '
        'reject', () {
      final p = _p(
        'Date,Details,Debit,Credit\n'
        '2026-12-01,coffee,4.50,\n'
        '2026-12-02,refund,,4.50\n'
        '2026-12-03,odd,1.00,2.00\n'
        '2026-12-04,empty,,\n',
        sign: null,
      );
      expect(_moves(p), [
        ('2026-12-01', 450, false),
        ('2026-12-02', 450, true),
      ]);
      expect(
        [for (final r in p.rejects) r.reason],
        [BankRowReject.bothSides, BankRowReject.noAmount],
      );
    });

    test('a type column decides; refund words are money in; an unknown word '
        'is a reject with the word', () {
      final p = _p(
        'Tarih,Tür,Tutar\n'
        '01.12.2026,Borç,10\n'
        '02.12.2026,Alacak,20\n'
        '03.12.2026,İade,5\n'
        '04.12.2026,Bilinmez,7\n',
        sign: null,
      );
      expect(_moves(p), [
        ('2026-12-01', 1000, false),
        ('2026-12-02', 2000, true),
        ('2026-12-03', 500, true),
      ]);
      expect(p.rows[2].refund, isTrue);
      expect(p.rejects.single.reason, BankRowReject.unknownType);
      expect(p.rejects.single.detail, 'Bilinmez');
    });
  });

  group('numbers', () {
    test('thousands and decimals in both conventions; one separator with '
        'three digits is ambiguous until chosen', () {
      const csv =
          'date;memo;amount\n'
          '2026-12-01;a;-1.234,56\n'
          '2026-12-01;b;-1,234.56\n'
          '2026-12-01;c;-1.500\n'
          "2026-12-01;d;-1'234.50\n"
          '2026-12-01;e;-1 234,50\n';
      final auto = _p(csv);
      expect(
        [for (final r in auto.rows) r.minor],
        [123456, 123456, 123450, 123450],
      );
      expect(auto.rejects.single.reason, BankRowReject.ambiguousNumber);
      expect(auto.rejects.single.detail, '-1.500');
      final comma = _p(csv, decimal: BankDecimal.comma);
      expect(comma.rows.firstWhere((r) => r.note == 'c').minor, 150000);
      final dot = _p(csv, decimal: BankDecimal.dot);
      expect(
        dot.rows.firstWhere((r) => r.note == 'c').minor,
        150,
        reason: '1.500 with a dot decimal is 1.50',
      );
    });

    test('bad numbers, bad groups and more digits than the currency are '
        'rejects, never rounded', () {
      final p = _p(
        'date;memo;amount\n'
        '2026-12-01;a;abc\n'
        '2026-12-01;b;-12,345,6\n'
        '2026-12-01;c;-1,005\n'
        '2026-12-01;d;-0,00\n'
        '2026-12-01;e;-1.2345,00\n',
        decimal: BankDecimal.comma,
      );
      expect(p.rows, isEmpty);
      expect(
        [for (final r in p.rejects) r.reason],
        [
          BankRowReject.badNumber,
          BankRowReject.badNumber,
          BankRowReject.badNumber,
          BankRowReject.zeroAmount,
          BankRowReject.badNumber,
        ],
      );
    });

    test('a currency without minor digits takes whole amounts', () {
      final p = _p('date,amount,currency\n2026-12-01,-1200,JPY\n');
      expect(p.rows.single.minor, 1200);
      expect(p.rows.single.currency, 'JPY');
    });
  });

  group('currency', () {
    test('column, symbol beside the amount, then the chosen currency', () {
      final p = _p(
        'date;memo;amount;currency\n'
        '2026-12-01;a;-1,00;eur\n'
        '2026-12-01;b;-1,00 ₺;\n'
        '2026-12-01;c;-1,00;\n'
        '2026-12-01;d;-1,00;XX1\n',
        currency: 'USD',
      );
      expect([for (final r in p.rows) r.currency], ['EUR', 'TRY', 'USD']);
      expect(p.rejects.single.reason, BankRowReject.badCurrency);
    });

    test('no currency anywhere: the whole read asks, the profile currency is '
        'never taken', () {
      final p = _p('date,amount\n2026-12-01,-1.00\n', currency: null);
      expect(p.error, BankReadError.currencyNeeded);
      expect(p.rows, isEmpty);
      final tl = _p('date,amount\n2026-12-01,-1.00 TL\n', currency: null);
      expect(tl.rows.single.currency, 'TRY');
    });
  });

  group('dates and rows', () {
    test('day first or month first as chosen; impossible days are '
        'rejects with the cell', () {
      const csv =
          'date,amount\n'
          '03/04/2026,-1.00\n'
          '2026/12/05 14:30,-1.00\n'
          '30.02.2026,-1.00\n'
          '12.2026,-1.00\n';
      final p = _p(csv, monthFirst: false);
      expect([for (final r in p.rows) r.day], ['2026-04-03', '2026-12-05']);
      expect(
        [for (final r in p.rejects) r.reason],
        [BankRowReject.badDate, BankRowReject.badDate],
      );
      expect(p.rejects.first.detail, '30.02.2026');
      expect(_p(csv, monthFirst: true).rows.first.day, '2026-03-04');
    });

    test('tab and quoted fields with the separator inside; BOM and blank '
        'lines; every column kept by its header; line numbers of the file', () {
      final p = _p(
        '﻿Date\tDescription\tAmount\tBalance\n'
        '\n'
        '2026-12-01\t"A, ""B"" C"\t-3.00\t97.00\n'
        '2026-12-02\tshort\n',
      );
      final r = p.rows.single;
      expect(r.note, 'A, "B" C');
      expect(r.line, 3);
      expect(r.cells['Balance'], '97.00');
      expect(p.rejects.single.reason, BankRowReject.tooFewColumns);
      expect(p.rejects.single.line, 4);
    });

    test('a file without a date or an amount column is the wrong format; an '
        'empty file is empty', () {
      expect(_p('name,value\nx,1\n').error, BankReadError.wrongFormat);
      expect(_p('date,memo\n2026-12-01,x\n').error, BankReadError.wrongFormat);
      expect(_p('   \n\n').error, BankReadError.empty);
    });

    test('the PDF rows (date,description,amount,extra) read like a CSV', () {
      final p = _p(
        'date,description,amount,extra\n'
        '05.11.2026,MARKET,-125.50,874.50\n',
      );
      expect(p.rows.single.note, 'MARKET');
      expect(p.rows.single.cells['extra'], '874.50');
    });
  });

  group('review round 1', () {
    test('slashed dates: the file shows the order, else the read asks', () {
      expect(
        _p('date,amount\n03/04/2026,-1.00\n').error,
        BankReadError.dateOrderNeeded,
      );
      final us = _p('date,amount\n03/04/2026,-1.00\n12/25/2026,-1.00\n');
      expect([for (final r in us.rows) r.day], ['2026-03-04', '2026-12-25']);
      final eu = _p('date,amount\n03/04/2026,-1.00\n25/12/2026,-1.00\n');
      expect(eu.rows.first.day, '2026-04-03');
      expect(
        _p('date,amount\n13/04/2026,-1.00\n04/13/2026,-1.00\n').error,
        BankReadError.dateOrderNeeded,
      );
      expect(
        _p('date,amount\n03.04.2026,-1.00\n', monthFirst: true).rows.single.day,
        '2026-04-03',
        reason: 'a dotted date is day first',
      );
    });

    test('the account rule over a column without any minus asks again', () {
      final p = _p('date,amount\n2026-12-01,125.50\n2026-12-02,15000.00\n');
      expect(p.error, BankReadError.directionUnknown);
      final card = _p(
        'date,amount\n2026-12-01,125.50\n',
        sign: BankSignRule.positiveIsOut,
      );
      expect(card.rows.single.income, isFalse);
    });

    test('L2-241: a column without any minus is income only by the answer '
        'that all of it came in', () {
      const text =
          'date,description,amount\n'
          '2026-12-01,SALARY,1500.00\n'
          '2026-12-02,GIFT,+50.00\n';
      expect(_p(text).error, BankReadError.directionUnknown);
      expect(_p(text, sign: null).error, BankReadError.signRuleNeeded);
      final p = _p(text, sign: BankSignRule.allIn);
      expect(p.error, isNull);
      expect(
        [for (final r in p.rows) (r.income, r.refund, r.minor)],
        [(true, false, 150000), (true, false, 5000)],
      );
    });

    test('L2-241: that answer over an amount with a minus asks again and '
        'takes no row; a minus on a zero is no money out', () {
      for (final minus in ['-12.50', '12.50-', '(12.50)', '\u221212.50']) {
        final p = _p(
          'date,amount\n2026-12-01,1500.00\n2026-12-02,$minus\n',
          sign: BankSignRule.allIn,
        );
        expect(p.error, BankReadError.directionUnknown, reason: minus);
        expect(p.rows, isEmpty, reason: minus);
      }
      final zero = _p(
        'date,amount\n2026-12-01,1500.00\n2026-12-02,-0.00\n',
        sign: BankSignRule.allIn,
      );
      expect(zero.rows.single.income, isTrue);
      expect(zero.rejects.single.reason, BankRowReject.zeroAmount);
    });

    test('L2-241: a file that names its directions keeps them whatever the '
        'answer is', () {
      final pair = _p(
        'date,debit,credit\n2026-12-01,12.50,\n2026-12-02,,1500.00\n',
        sign: BankSignRule.allIn,
      );
      expect([for (final r in pair.rows) r.income], [false, true]);
      final typed = _p(
        'date,type,amount\n2026-12-01,debit,-12.50\n'
        '2026-12-02,credit,1500.00\n',
        sign: BankSignRule.allIn,
      );
      expect([for (final r in typed.rows) r.income], [false, true]);
    });

    test('a short row without its last description is read; a row with more '
        'cells than the header is a reject, never shifted', () {
      final p = _p(
        'Date;Amount;Description\n'
        '2026-12-01;-12,50\n'
        '2026-12-02;-1,00;x;\n',
      );
      expect(p.rows.first.note, '');
      expect(p.rows, hasLength(2));
      final shifted = _p('date,memo,amount\n2026-12-01,SHOP,12,50\n');
      expect(shifted.rows, isEmpty);
      expect(shifted.rejects.single.reason, BankRowReject.tooManyColumns);
    });
  });

  group('account', () {
    test('an account, IBAN or card column names the row\'s account; the '
        'other side, an account name or type never does', () {
      final own = _p(
        'Tarih;Karşı Hesap;Hesap Türü;Hesap Bakiyesi;IBAN;Açıklama;Tutar\n'
        '01.12.2026;TR99;VADESIZ;10,00;TR11 0001;MARKET;-125,50\n'
        '02.12.2026;TR98;VADESIZ;20,00;;KIRA;-500,00\n',
      );
      expect([for (final r in own.rows) r.account], ['TR11 0001', null]);
      final none = _p(
        'Date;Account name;Counterparty account;Description;Amount\n'
        '2026-12-01;Main;DE00;SHOP;-1.00\n',
      );
      expect(none.rows.single.account, isNull);
      expect(none.rows.single.cells['Account name'], 'Main');
    });
  });
}
