import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/compute/receipt_parser.dart';

void main() {
  final today = DateTime(2026, 11, 1);

  group('parseReceiptText', () {
    test('Turkish market receipt: total, date, merchant, currency', () {
      final r = parseReceiptText([
        'MİGROS TİCARET A.Ş.',
        'ATATÜRK CAD. NO:12 KADIKÖY',
        'VKN: 1234567890',
        'TARİH: 28.10.2026  SAAT: 18:42',
        'FİŞ NO: 0042',
        'EKMEK            *12,50',
        'SÜT 2 X 34,95    *69,90',
        'ARA TOPLAM      *245,90',
        'TOPKDV           *37,51',
        'TOPLAM          *245,90',
        'NAKİT           *250,00',
        'PARA ÜSTÜ         *4,10',
      ], today: today);
      expect(r.total, 245.90);
      expect(r.totalConfident, isTrue);
      expect(r.date, DateTime(2026, 10, 28));
      expect(r.merchant, 'MİGROS TİCARET A.Ş.');
    });

    test('thousands separators in both conventions', () {
      expect(
        parseReceiptText(['GENEL TOPLAM 1.234,56 TL'], today: today).total,
        1234.56,
      );
      expect(
        parseReceiptText(['TOTAL \$1,234.56'], today: today).total,
        1234.56,
      );
    });

    test('grand total wins over a later plain total line', () {
      final r = parseReceiptText([
        'Grand Total 58.20',
        'Total items 3',
        'Total saved 4.00 savings',
      ], today: today);
      expect(r.total, 58.20);
      expect(r.totalConfident, isTrue);
    });

    test('amount on the line under the label', () {
      final r = parseReceiptText(['Cafe Luna', 'TOTAL', '18.40'], today: today);
      expect(r.total, 18.40);
      expect(r.totalConfident, isTrue);
    });

    test('no total line: largest amount is offered but not confident', () {
      final r = parseReceiptText([
        'Corner Shop',
        'Bread 2.40',
        'Coffee 4.10',
        'Paid by card 6.50',
      ], today: today);
      expect(r.total, 4.10);
      expect(r.totalConfident, isFalse);
    });

    test('dates, quantities and times are not amounts', () {
      final r = parseReceiptText([
        'Store',
        '28.10.2026 14:32',
        'Qty 3',
      ], today: today);
      expect(r.total, isNull);
    });

    test('ambiguous day/month is not guessed', () {
      final r = parseReceiptText([
        'Store',
        '03/04/2026',
        'TOTAL 9.99',
      ], today: today);
      expect(r.date, isNull);
      expect(r.total, 9.99);
    });

    test('unambiguous US date and ISO date are read', () {
      expect(
        parseReceiptText(['10/28/2026'], today: today).date,
        DateTime(2026, 10, 28),
      );
      expect(
        parseReceiptText(['2026-10-30 09:12'], today: today).date,
        DateTime(2026, 10, 30),
      );
      expect(
        parseReceiptText(['28.10.26'], today: today).date,
        DateTime(2026, 10, 28),
      );
    });

    test('future and over-a-year-old dates are rejected', () {
      expect(parseReceiptText(['20.11.2026'], today: today).date, isNull);
      expect(parseReceiptText(['15.10.2025'], today: today).date, isNull);
      // 02.11 is tomorrow; it must not be re-read as 11 February.
      expect(parseReceiptText(['02.11.2026'], today: today).date, isNull);
    });

    test('merchant skips noise and is capped', () {
      final r = parseReceiptText([
        'FİŞ',
        'www.example.com',
        'THE VERY LONG NAME OF A NEIGHBOURHOOD BAKERY AND CAFE',
      ], today: today);
      expect(r.merchant!.length, lessThanOrEqualTo(kReceiptMerchantMax));
      expect(r.merchant, startsWith('THE VERY LONG NAME'));
    });

    test('mixed currency markers give no marker', () {
      final r = parseReceiptText([
        'Shop',
        'Subtotal 10.00 EUR',
        'TOTAL 11.00 USD',
      ], today: today);
      // The total line's own marker wins.
      expect(r.currencyMarker, 'USD');
      expect(
        parseReceiptText([
          'Shop',
          'EUR accepted',
          'USD accepted',
          'TOTAL 4.00',
        ], today: today).currencyMarker,
        isNull,
      );
    });
  });

  group('receiptCaptureEntry', () {
    test('builds a confident expense carrying merchant and marker', () {
      final e = receiptCaptureEntry(
        const ReceiptReading(
          total: 245.9,
          totalConfident: true,
          merchant: 'Migros',
          currencyMarker: 'TL',
        ),
        fallbackLabel: 'Receipt',
      )!;
      expect(e.type, CaptureType.expense);
      expect(e.amount, 245.9);
      expect(e.raw, 'Migros TL');
      expect(e.confident, isTrue);
      // The existing confirm rule then enforces the profile currency.
      expect(captureCurrencyMatches(e, 'TRY'), isTrue);
      expect(captureCurrencyMatches(e, 'USD'), isFalse);
    });

    test(
      'without merchant or marker uses the fallback and profile currency',
      () {
        final e = receiptCaptureEntry(
          const ReceiptReading(total: 9.5),
          fallbackLabel: 'Receipt',
        )!;
        expect(e.raw, 'Receipt');
        expect(e.confident, isFalse);
        expect(captureNeedsCurrencyContext(e), isFalse);
      },
    );

    test('no total → nothing to confirm', () {
      expect(
        receiptCaptureEntry(const ReceiptReading(), fallbackLabel: 'R'),
        isNull,
      );
    });
  });
}
