// L2-058 — yazıyla ve parça parça söylenen sayılar, cümlenin iddiası.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/quick_capture_claim.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_spelled.dart';

void main() {
  group('yazıyla sayı rakama çevrilir', () {
    for (final (text, want) in [
      ('beş bin 250 TL', '5250 TL'),
      (r'$5k', r'$5000'),
      ('5 lira 50 kuruş', '5.50 lira'),
      ('bir buçuk saat', '1.5 saat'),
      ('an hour and a half', '1.5 hour'),
      ('a liter and a half of water', '1.5 liter of water'),
      ('two thousand five hundred dollars', '2500 dollars'),
    ]) {
      test(text, () {
        final r = readSpelledNumbers(text);
        expect(r.text, want);
        expect(r.unclear, isFalse);
      });
    }

    test('eklenemeyen sayılar uydurulmaz', () {
      expect(readSpelledNumbers('fifty 5 dollars').unclear, isTrue);
    });

    test('miktar olmayan sözcük olduğu gibi kalır', () {
      for (final s in ['on the way', 'bir arkadaş geldi', r'coffee 10 A$']) {
        expect(readSpelledNumbers(s).text, s);
      }
    });
  });

  group('cümlenin iddiası', () {
    for (final (text, want) in [
      ('50 TL harcadım', CaptureClaim.made),
      ('yarın 50 lira harcayacağım', CaptureClaim.planned),
      ('su içmedim', CaptureClaim.notMine),
      ('my wife spent 40 dollars', CaptureClaim.notMine),
      ('my wife and I spent 40 dollars', CaptureClaim.made),
      ('fatura no 778 ödedim', CaptureClaim.made),
      ('market akşam 50 TL', CaptureClaim.made),
    ]) {
      test(text, () => expect(captureClaimOf(text), want));
    }
  });

  group('emin olunmayan para sözü hazır kayıt sayılmaz', () {
    for (final text in [
      'put 150 dollars aside',
      'concert ticket is 95 dollars',
      '80 dolar aldım',
      '350 TL',
      'refund 40 dollars',
    ]) {
      test(text, () {
        final e = parseQuickCapture(text).single;
        expect(e.confident && e.type != CaptureType.unknown, isFalse);
      });
    }
  });
}
