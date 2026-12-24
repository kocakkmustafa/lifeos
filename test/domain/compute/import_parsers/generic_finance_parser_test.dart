// v2 L6 WP1 — generic_finance_parser.dart sözleşme testleri (T14).
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/import_parsers/generic_finance_parser.dart';

void main() {
  group('parseGenericFinance — tarih formatları', () {
    test('ISO yyyy-MM-dd', () {
      const content = 'Date,Amount\n2024-03-05,100';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(dateCol: 0, amountCol: 1, hasHeader: true),
      );
      expect(report.rows.single.date, DateTime(2024, 3, 5));
    });

    test('dd.MM.yyyy (TR öncelikli)', () {
      const content = 'Date,Amount\n05.03.2024,100';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(dateCol: 0, amountCol: 1, hasHeader: true),
      );
      expect(report.rows.single.date, DateTime(2024, 3, 5));
    });

    test('dd/MM/yyyy — gün>12 olsa bile dd/MM yorumlanır', () {
      const content = 'Date,Amount\n25/03/2024,100';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(dateCol: 0, amountCol: 1, hasHeader: true),
      );
      expect(report.rows.single.date, DateTime(2024, 3, 25));
    });

    test('geçersiz tarih → badDate', () {
      const content = 'Date,Amount\n31.02.2024,100'; // Şubat 31 yok
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(dateCol: 0, amountCol: 1, hasHeader: true),
      );
      expect(report.errors.single.reason, 'badDate');
    });
  });

  group('parseGenericFinance — tutar formatları', () {
    test('düz nokta-ondalık: 1234.56', () {
      const content = 'Date,Amount\n2024-01-01,1234.56';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(dateCol: 0, amountCol: 1, hasHeader: true),
      );
      expect(report.rows.single.amount, 1234.56);
    });

    test('nokta-binlik/virgül-ondalık: 1.234,56', () {
      const content = 'Date,Amount\n2024-01-01,"1.234,56"';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(dateCol: 0, amountCol: 1, hasHeader: true),
      );
      expect(report.rows.single.amount, closeTo(1234.56, 0.0001));
    });

    test('yalnız virgül-ondalık (binlik yok): 1234,56', () {
      const content = 'Date,Amount\n2024-01-01,"1234,56"';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(dateCol: 0, amountCol: 1, hasHeader: true),
      );
      expect(report.rows.single.amount, closeTo(1234.56, 0.0001));
    });

    test('geçersiz tutar → badNumber', () {
      const content = 'Date,Amount\n2024-01-01,abc';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(dateCol: 0, amountCol: 1, hasHeader: true),
      );
      expect(report.errors.single.reason, 'badNumber');
    });
  });

  group('parseGenericFinance — mühür P1-3 ondalık ayracı belirsizliği', () {
    test('"1,500" auto → ambiguousNumber (detail ham değer)', () {
      const content = 'Date,Amount\n2024-01-01,"1,500"';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(dateCol: 0, amountCol: 1, hasHeader: true),
      );
      expect(report.errors.single.reason, 'ambiguousNumber');
      expect(report.errors.single.detail, '1,500');
      expect(report.rows, isEmpty);
    });

    test('"1,500" decimalSeparator=dot → 1500 (virgül binlik)', () {
      const content = 'Date,Amount\n2024-01-01,"1,500"';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(
          dateCol: 0,
          amountCol: 1,
          hasHeader: true,
          decimalSeparator: 'dot',
        ),
      );
      expect(report.errors, isEmpty);
      expect(report.rows.single.amount, 1500.0);
    });

    test('"1,500" decimalSeparator=comma → 1.5 (virgül ondalık)', () {
      const content = 'Date,Amount\n2024-01-01,"1,500"';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(
          dateCol: 0,
          amountCol: 1,
          hasHeader: true,
          decimalSeparator: 'comma',
        ),
      );
      expect(report.errors, isEmpty);
      expect(report.rows.single.amount, 1.5);
    });

    test('"1.500" auto → ambiguousNumber (simetrik)', () {
      const content = 'Date,Amount\n2024-01-01,1.500';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(dateCol: 0, amountCol: 1, hasHeader: true),
      );
      expect(report.errors.single.reason, 'ambiguousNumber');
    });

    test('"1.500" decimalSeparator=dot → 1.5 (nokta ondalık)', () {
      const content = 'Date,Amount\n2024-01-01,1.500';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(
          dateCol: 0,
          amountCol: 1,
          hasHeader: true,
          decimalSeparator: 'dot',
        ),
      );
      expect(report.errors, isEmpty);
      expect(report.rows.single.amount, 1.5);
    });

    test('"1.500" decimalSeparator=comma → 1500 (nokta binlik)', () {
      const content = 'Date,Amount\n2024-01-01,1.500';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(
          dateCol: 0,
          amountCol: 1,
          hasHeader: true,
          decimalSeparator: 'comma',
        ),
      );
      expect(report.errors, isEmpty);
      expect(report.rows.single.amount, 1500.0);
    });

    test(
      '4+ haneli tek-ayraçlı sayılar auto\'da belirsiz SAYILMAZ (binlik)',
      () {
        const content = 'Date,Amount\n2024-01-01,"12,3456"';
        final report = parseGenericFinance(
          content,
          const GenericFinanceMapping(
            dateCol: 0,
            amountCol: 1,
            hasHeader: true,
          ),
        );
        expect(report.errors, isEmpty);
        expect(report.rows.single.amount, closeTo(12.3456, 0.0001));
      },
    );
  });

  group('parseGenericFinance — tür (income/expense) kuralları', () {
    test('typeCol varsa: gelir/income/credit/+ → financeIncome', () {
      const content =
          'Date,Amount,Type\n'
          '2024-01-01,100,gelir\n'
          '2024-01-02,100,income\n'
          '2024-01-03,100,credit\n'
          '2024-01-04,100,+';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(
          dateCol: 0,
          amountCol: 1,
          typeCol: 2,
          hasHeader: true,
        ),
      );
      expect(
        report.rows.every((r) => r.kind == ImportRowKind.financeIncome),
        isTrue,
      );
    });

    test('typeCol varsa, aksi değer → financeExpense', () {
      const content = 'Date,Amount,Type\n2024-01-01,100,gider';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(
          dateCol: 0,
          amountCol: 1,
          typeCol: 2,
          hasHeader: true,
        ),
      );
      expect(report.rows.single.kind, ImportRowKind.financeExpense);
    });

    test('typeCol yoksa: negatif tutar da pozitif tutar da financeExpense', () {
      const content = 'Date,Amount\n2024-01-01,-50\n2024-01-02,50';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(dateCol: 0, amountCol: 1, hasHeader: true),
      );
      expect(
        report.rows.every((r) => r.kind == ImportRowKind.financeExpense),
        isTrue,
      );
      expect(report.rows[0].amount, 50.0); // abs alınır
      expect(report.rows[1].amount, 50.0);
    });
  });

  group('parseGenericFinance — kolon geçirme + kenar vakalar', () {
    test('category/note ham geçer (çeviri yok)', () {
      const content = 'Date,Amount,Cat,Note\n2024-01-01,100,Market,"kahve al"';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(
          dateCol: 0,
          amountCol: 1,
          categoryCol: 2,
          noteCol: 3,
          hasHeader: true,
        ),
      );
      final row = report.rows.single;
      expect(row.category, 'Market');
      expect(row.note, 'kahve al');
    });

    test('boş satır sessizce atlanır', () {
      const content = 'Date,Amount\n2024-01-01,100\n\n2024-01-02,200';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(dateCol: 0, amountCol: 1, hasHeader: true),
      );
      expect(report.errors, isEmpty);
      expect(report.rows.length, 2);
    });

    test('kolon sayısı yetersiz → tooFewColumns', () {
      const content = 'Date,Amount,Type\n2024-01-01';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(
          dateCol: 0,
          amountCol: 1,
          typeCol: 2,
          hasHeader: true,
        ),
      );
      expect(report.errors.single.reason, 'tooFewColumns');
    });

    test('hasHeader=false → ilk satır da veri sayılır', () {
      const content = '2024-01-01,100';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(dateCol: 0, amountCol: 1, hasHeader: false),
      );
      expect(report.rows.length, 1);
    });

    test('format alanı genericFinance', () {
      const content = 'Date,Amount\n2024-01-01,100';
      final report = parseGenericFinance(
        content,
        const GenericFinanceMapping(dateCol: 0, amountCol: 1, hasHeader: true),
      );
      expect(report.format, 'genericFinance');
    });
  });
}
