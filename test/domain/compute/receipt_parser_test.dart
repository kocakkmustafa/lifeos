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

  group('a receipt total is compared with the payment lines', () {
    ReceiptReading read(List<String> lines) =>
        parseReceiptText(['SHOP', ...lines], today: today);
    void asked(List<String> lines, double total) {
      final r = read(lines);
      expect(r.total, total, reason: 'the amount is never replaced');
      expect(r.totalConfident, isFalse, reason: lines.join(' | '));
    }

    void certain(List<String> lines, double total) {
      final r = read(lines);
      expect(r.total, total);
      expect(r.totalConfident, isTrue, reason: lines.join(' | '));
    }

    test('a currency sign read as a digit is asked', () {
      asked(['TOPLAM 7188,41', 'KREDİ KARTI 188,41'], 7188.41);
      asked(['TOTAL 8188.41', 'VISA 188.41'], 8188.41);
      asked(['TOPLAM 7188,41', 'NAKİT 200,00', 'PARA ÜSTÜ 11,59'], 7188.41);
      asked(['TOPLAM 7188,41', 'NAKİT 200,00'], 7188.41);
    });

    test('a lost first digit is asked', () {
      asked(['TOTAL 896.92', 'CARD 2,896.92'], 896.92);
      asked(['TOTAL USD 896.92', 'CARD USD 2, 896.92'], 896.92);
      asked(['TOTAL 2, 896.92', 'CARD 2, 896.92'], 896.92);
      asked(['TOTAL 896.92', 'CASH 3,000.00', 'CHANGE 103.08'], 896.92);
      asked(['GRAND TOTAL 896.92', 'CARD 2,896.92'], 896.92);
    });

    test('an equal card line keeps the total certain', () {
      certain(['TOPLAM 188,41', 'KREDİ KARTI 188,41'], 188.41);
      certain(['TOTAL 1,185.20', 'CARD 1, 185.20'], 1185.20);
      certain(['TOTAL 50.00', 'VISA 50.00', 'CARD 50.00'], 50);
      // The payment line is unread, its amount stands alone below it.
      certain(['TOPLAM 188,41', 'KREDİ KARTI', '*188,41 TL'], 188.41);
      asked(['TOPLAM 7188,41', 'KREDİ KARTI', '*188,41 TL'], 7188.41);
    });

    test('cash minus change agrees', () {
      certain(['TOPLAM 245,90', 'NAKİT 250,00', 'PARA ÜSTÜ 4,10'], 245.90);
      certain(['TOTAL 12.00', 'CASH 12.00', 'CHANGE 0.00'], 12);
      asked(['TOPLAM 245,90', 'NAKİT 250,00', 'PARA ÜSTÜ 54,10'], 245.90);
      // The total was read from the cash line below its label.
      asked(['TOPLAM', 'NAKİT 250,00', 'PARA ÜSTÜ 4,10'], 250);
    });

    test('cash without a readable change line is no contradiction', () {
      certain(['TOPLAM 245,90', 'NAKİT 250,00'], 245.90);
      certain(['TOPLAM 245,90', 'NAKİT 250,00', 'PARA ÜSTÜ'], 245.90);
    });

    test('cash rounded to five cents agrees', () {
      certain(['TOTAL 10.02', 'CASH 20.00', 'CHANGE 10.00'], 10.02);
      asked(['TOTAL 10.02', 'CARD 10.00'], 10.02);
    });

    test('split payment agrees', () {
      certain(['TOPLAM 245,90', 'KREDİ KARTI 200,00', 'NAKİT 45,90'], 245.90);
      certain(['TOTAL 90.00', 'VISA 40.00', 'CARD 50.00'], 90);
      certain(['TOTAL 90.00', 'CARD 40.00', 'CASH 60.00', 'CHANGE 10.00'], 90);
      certain(['TOTAL 90.00', 'CARD 40.00', 'CASH 60.00'], 90);
      asked(['TOTAL 790.00', 'CARD 40.00', 'CASH 50.00'], 790);
      asked(['TOTAL 90.00', 'CARD 140.00', 'CASH 60.00'], 90);
    });

    test('cash back on a card agrees', () {
      certain(['TOTAL 50.00', 'DEBIT CARD 70.00', 'CASH BACK 20.00'], 50);
    });

    test('another amount paid than the total is asked (tip, discount)', () {
      asked(['TOTAL 50.00', 'TIP 10.00', 'VISA 60.00'], 50);
      asked(['TOPLAM 100,00', 'İNDİRİM 10,00', 'KREDİ KARTI 90,00'], 100);
    });

    test('no payment amount: as before', () {
      certain(['TOPLAM 188,41'], 188.41);
      certain(['TOPLAM 188,41', 'KREDİ KARTI'], 188.41);
      certain(['TOTAL 18.40', 'CARD ************1234'], 18.40);
      certain(['TOTAL 18.40', 'CASHIER 12', 'CARD NO 1234 5678'], 18.40);
    });

    test('lines that only name a card or cash are no payment', () {
      // Goods stand above the total.
      certain(['TEBRİK KARTI 25,00', 'KALEM 10,00', 'TOPLAM 35,00'], 35);
      certain(['CASHEW NUTS 5.99', 'SD CARD 9.01', 'TOTAL 15.00'], 15);
      certain(['TOTAL 15.00', 'LOYALTY CARD BALANCE 3.20'], 15);
      certain(['TOPLAM 15,00', 'KART PUAN 3,20'], 15);
      certain(['TOPLAM 300,00', 'KREDİ KARTI 3 TAKSİT 100,00'], 300);
      certain(['TOTAL 40.00', 'REFUND TO CARD 10.00'], 40);
    });

    test('a payment line between two totals counts', () {
      asked(['TOTAL 188.41', 'CARD 188.41', 'TOTAL PAID 7188.41'], 7188.41);
    });

    test('the words of the other languages', () {
      for (final (total, card, cash, change) in [
        ('SUMME', 'EC-Karte', 'BAR', 'RÜCKGELD'),
        ('TOTAL TTC', 'CARTE BANCAIRE', 'ESPÈCES', 'MONNAIE RENDUE'),
        ('IMPORTE', 'TARJETA', 'EFECTIVO', 'CAMBIO'),
        ('TOTALE', 'CARTA DI CREDITO', 'CONTANTI', 'RESTO'),
        ('TOTAL', 'CARTÃO', 'DINHEIRO', 'TROCO'),
        ('RAZEM', 'KARTA', 'GOTÓWKA', 'RESZTA'),
      ]) {
        certain(['$total 45,90', '$card 45,90'], 45.90);
        asked(['$total 745,90', '$card 45,90'], 745.90);
        certain(['$total 45,90', '$cash 50,00', '$change 4,10'], 45.90);
        asked(['$total 745,90', '$cash 50,00', '$change 4,10'], 745.90);
        asked(['$total 5,90', '$cash 50,00', '$change 4,10'], 5.90);
      }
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
