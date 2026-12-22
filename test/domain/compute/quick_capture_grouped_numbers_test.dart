// Binlik ayraçlı miktarlar: "1.500 TL" bin beş yüzdür; iki türlü okunan sorulur.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';

void main() {
  CapturedEntry one(String s, String? lang) =>
      parseQuickCapture(s, languageCode: lang).single;

  group('okunan miktar', () {
    for (final (lang, text, type, amount)
        in <(String?, String, CaptureType, double)>[
          (null, 'market 1.500 TL', CaptureType.expense, 1500),
          (null, '12.500 lira', CaptureType.expense, 12500),
          (null, '₺1.500 market', CaptureType.expense, 1500),
          (null, '1.250,50 TL', CaptureType.expense, 1250.5),
          (null, '1,250.50 TL', CaptureType.expense, 1250.5),
          (null, '1.250.000 TL', CaptureType.expense, 1250000),
          (null, r'1,250.50 usd', CaptureType.expense, 1250.5),
          (null, r'rent $1,500', CaptureType.expense, 1500),
          (null, '2.000 TL 3 taksit', CaptureType.expense, 2000),
          ('en', 'spent 1,500 TL', CaptureType.expense, 1500),
          ('en', 'income 1,500 eur', CaptureType.income, 1500),
          ('de', 'Miete 1.500 EUR', CaptureType.expense, 1500),
          ('es', 'alquiler 1.500 EUR', CaptureType.expense, 1500),
          ('it', 'affitto 1.500 €', CaptureType.expense, 1500),
          ('id', 'sewa 1.500 EUR', CaptureType.expense, 1500),
          ('pt', 'aluguel 1.500 EUR', CaptureType.expense, 1500),
          ('tr', 'maaş 85.000', CaptureType.income, 85000),
          ('tr', 'maaş 85.000 TL', CaptureType.income, 85000),
          (null, '2.000 adım', CaptureType.steps, 2000),
          (null, 'adım 12.500', CaptureType.steps, 12500),
          (null, '5.200 km 7.000 adım yürüdüm', CaptureType.steps, 7000),
          (null, '7.000 adım 5.200 km yürüdüm', CaptureType.steps, 7000),
          (null, '5,2 km yürüdüm adım: 7.000', CaptureType.steps, 7000),
          (null, 'walked 3.100 miles 7,000 steps', CaptureType.steps, 7000),
          (null, '40 dakikada 5000 adım', CaptureType.steps, 5000),
          (null, 'bugünkü adım sayım 8.000', CaptureType.steps, 8000),
          (null, '2,000 steps', CaptureType.steps, 2000),
          (null, '1.500 ml su', CaptureType.water, 1500),
          (null, 'su 1.500 ml', CaptureType.water, 1500),
          // Ondalık okuma değişmez.
          (null, '1.5 litre su', CaptureType.water, 1500),
          (null, '1.500 litre su', CaptureType.water, 1500),
          (null, 'kahve 12.50 TL', CaptureType.expense, 12.5),
          (null, 'market 85,50 TL', CaptureType.expense, 85.5),
          (null, 'çikolata 0.750 TL', CaptureType.expense, 0.75),
          (null, '1.500 kg elma 30 TL', CaptureType.expense, 30),
          (null, '2.500 km yol 40 TL', CaptureType.expense, 40),
        ]) {
      test('[${lang ?? '-'}] $text', () {
        final e = one(text, lang);
        expect((e.type, e.amount), (type, amount));
        expect(e.raw, text);
      });
    }
  });

  group('iki okuma da olası: miktar boş kalır', () {
    for (final (lang, text, type) in <(String?, String, CaptureType)>[
      (null, '1.500 EUR market', CaptureType.expense),
      ('en', '1.500 EUR rent', CaptureType.expense),
      ('fr', 'loyer 1.500 EUR', CaptureType.expense),
      ('tr', 'market 1,500 TL', CaptureType.expense),
      ('en', 'rent 1.500 usd', CaptureType.expense),
      ('de', 'Miete 1,500 EUR', CaptureType.expense),
      (null, 'maaş 85.000', CaptureType.income),
      (null, 'su 1.500', CaptureType.water),
    ]) {
      test('[${lang ?? '-'}] $text', () {
        final e = one(text, lang);
        expect((e.type, e.amount), (type, null));
        expect(e.confident, isFalse);
      });
    }

    test('adım sözcüğü ölçü biriminin sayısını almaz', () {
      expect(one('5.200 km adım attım', 'tr').type, CaptureType.unknown);
    });

    test('"1.500 kg", "2.500 km" miktara çevrilmez', () {
      for (final s in ['1.500 kg elma', '2.500 km']) {
        expect(one(s, 'tr').type, CaptureType.unknown);
      }
    });
  });
}
