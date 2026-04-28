import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/utils/date_keys.dart';

void main() {
  group('dateKeyFromDate', () {
    test('formats a typical date as yyyy-MM-dd with zero-padded parts', () {
      expect(dateKeyFromDate(DateTime(2026, 4, 28)), '2026-04-28');
    });

    test('zero-pads single-digit months and days', () {
      expect(dateKeyFromDate(DateTime(2026, 1, 5)), '2026-01-05');
      expect(dateKeyFromDate(DateTime(2026, 9, 9)), '2026-09-09');
    });

    test('keeps double-digit months and days unchanged', () {
      expect(dateKeyFromDate(DateTime(2026, 12, 31)), '2026-12-31');
    });

    test('ignores time-of-day components', () {
      final earlyMorning = DateTime(2026, 4, 28, 0, 0, 0);
      final lateEvening = DateTime(2026, 4, 28, 23, 59, 59, 999);
      expect(dateKeyFromDate(earlyMorning), '2026-04-28');
      expect(dateKeyFromDate(lateEvening), '2026-04-28');
    });

    test('handles years beyond four digits without truncating', () {
      expect(dateKeyFromDate(DateTime(10000, 1, 1)), '10000-01-01');
    });
  });

  group('dateFromKey', () {
    test('parses a valid yyyy-MM-dd key into a midnight DateTime', () {
      final dt = dateFromKey('2026-04-28');
      expect(dt.year, 2026);
      expect(dt.month, 4);
      expect(dt.day, 28);
      expect(dt.hour, 0);
      expect(dt.minute, 0);
      expect(dt.second, 0);
    });

    test('parses zero-padded single-digit month and day', () {
      final dt = dateFromKey('2026-01-05');
      expect(dt, DateTime(2026, 1, 5));
    });

    test('round-trips with dateKeyFromDate for representative dates', () {
      final samples = <DateTime>[
        DateTime(2020, 2, 29),
        DateTime(2024, 2, 29),
        DateTime(2026, 4, 28),
        DateTime(2099, 12, 31),
      ];
      for (final dt in samples) {
        final key = dateKeyFromDate(dt);
        final parsed = dateFromKey(key);
        expect(parsed, dt, reason: 'round-trip failed for $dt');
      }
    });

    test('throws on a malformed key (non-numeric component)', () {
      expect(() => dateFromKey('abcd-04-28'), throwsFormatException);
    });
  });
}
