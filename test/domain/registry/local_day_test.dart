import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/registry/local_day.dart';

void main() {
  group('LocalDay', () {
    final midnightUtc = DateTime.utc(2026, 12, 13).millisecondsSinceEpoch;

    test('gece yarısı sınırı: ofset günü değiştirir', () {
      // 2026-12-13 23:30 UTC
      final t = midnightUtc + 23 * 3600000 + 30 * 60000;
      expect(LocalDay.fromUtc(t, 0).toString(), '2026-12-13');
      expect(LocalDay.fromUtc(t, 180).toString(), '2026-12-14'); // +03:00
      expect(LocalDay.fromUtc(t, -720).toString(), '2026-12-13');
      // 2026-12-13 00:00 UTC, -1 dk ofset → bir önceki gün
      expect(LocalDay.fromUtc(midnightUtc, -1).toString(), '2026-12-12');
      expect(LocalDay.fromUtc(midnightUtc, 0).toString(), '2026-12-13');
    });

    test('artık yıl ve geçersiz günler', () {
      expect(LocalDay.parse('2028-02-29').toString(), '2028-02-29');
      for (final bad in [
        '2027-02-29',
        '2026-13-01',
        '2026-00-10',
        '2026-1-1',
        '26-01-01',
        '2026/01/01',
        '',
      ]) {
        expect(LocalDay.tryParse(bad), isNull, reason: bad);
      }
    });

    test('ofset aralık dışı reddedilir', () {
      expect(() => LocalDay.fromUtc(0, 841), throwsFormatException);
      expect(() => LocalDay.fromUtc(0, -721), throwsFormatException);
    });
  });
}
