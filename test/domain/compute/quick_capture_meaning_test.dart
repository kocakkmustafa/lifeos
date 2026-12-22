// L2-036 — examples that fix what a captured text MEANS: day at midnight and on
// clock-change days, negative, zero and missing values. Plain rows on purpose:
// another decision core must give the same answers for the same rows.
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';

CaptureDay _day(String text, DateTime now, {bool sleep = false}) =>
    captureDayOf(text, now: now, languageCode: 'tr', sleep: sleep);

void main() {
  setUpAll(initializeDateFormatting);

  group('midnight', () {
    // Text, clock, the calendar day it names (null: today, nothing to say).
    for (final (text, now, date) in <(String, DateTime, DateTime?)>[
      ('dün 50 lira', DateTime(2026, 12, 22), DateTime(2026, 12, 21)),
      (
        'dün 50 lira',
        DateTime(2026, 12, 22, 23, 59, 59, 999),
        DateTime(2026, 12, 21),
      ),
      ('dün 50 lira', DateTime(2027, 1, 1, 0, 0, 1), DateTime(2026, 12, 31)),
      ('dün 50 lira', DateTime(2028, 3, 1, 0, 5), DateTime(2028, 2, 29)),
      ('3 gün önce 50 lira', DateTime(2027, 1, 2), DateTime(2026, 12, 30)),
      ('50 lira', DateTime(2026, 12, 22), null),
      ('50 lira', DateTime(2026, 12, 22, 23, 59, 59), null),
    ]) {
      test('"$text" at $now', () {
        final d = _day(text, now);
        expect(d.open, isFalse);
        expect(d.date, date);
        expect(d.elsewhere, date != null);
      });
    }

    test(
      'last night belongs to the day of waking, also just after midnight',
      () {
        for (final now in [
          DateTime(2026, 12, 22, 0, 1),
          DateTime(2026, 12, 22, 23, 59),
        ]) {
          final d = _day('dün gece 7 saat uyudum', now, sleep: true);
          expect(d.date, DateTime(2026, 12, 22), reason: '$now');
          expect(d.elsewhere, isFalse, reason: '$now');
        }
      },
    );
  });

  // Runs in the time zone of the machine; meaningful with
  // TZ=Europe/Berlin, America/New_York and Africa/Cairo (there the clock
  // changes AT midnight, so one day has no 00:00).
  test('yesterday is the calendar day before, on every day of three years', () {
    for (var i = 0; i < 3 * 365; i++) {
      final want = DateTime.utc(2026, 1, i);
      final day = DateTime.utc(2026, 1, i + 1);
      for (final (h, m) in [(0, 0), (0, 30), (12, 0), (23, 59)]) {
        final now = DateTime(day.year, day.month, day.day, h, m);
        final got = _day('dün 50 lira', now).date!;
        expect(
          (got.year, got.month, got.day),
          (want.year, want.month, want.day),
          reason: '$now',
        );
      }
    }
  });

  group('a negative or zero value never becomes a positive record', () {
    for (final text in [
      '-50 TL market',
      'market −50 TL',
      'market 0 TL',
      'maaş -5000 TL',
      'su -500 ml',
      '0 ml su içtim',
      '-8 saat uyudum',
      '0 saat uyudum',
      '-500 adım',
      '-30 dk koşu',
      'mood -3',
      'mood 0',
      '-2 kahve',
    ]) {
      test(text, () {
        final e = parseQuickCapture(text, languageCode: 'tr').single;
        expect(e.type, CaptureType.unknown);
        expect(e.amount, isNull);
        expect(e.raw, text);
      });
    }
  });

  group('a missing value stays missing', () {
    for (final (text, type) in [
      ('su içtim', CaptureType.unknown),
      ('uyudum', CaptureType.unknown),
      ('koşu yaptım', CaptureType.unknown),
      ('market harcadım', CaptureType.unknown),
      ('maaş yattı', CaptureType.unknown),
      // Two amounts, or one split number: the kind is known, the amount asked.
      ('market 50 TL 70 TL', CaptureType.expense),
      ('market 1 250 TL', CaptureType.expense),
    ]) {
      test(text, () {
        final e = parseQuickCapture(text, languageCode: 'tr').single;
        expect(e.type, type);
        expect(e.amount, isNull);
      });
    }

    test('the one written default: a coffee without a number is one cup', () {
      final e = parseQuickCapture('kahve', languageCode: 'tr').single;
      expect((e.type, e.amount, e.unit), (CaptureType.caffeine, 1, 'adet'));
    });
  });

  test('the words for the day never change the value', () {
    for (final (dated, plain) in [
      ('dün 50 TL market', '50 TL market'),
      ('dün su 500 ml', 'su 500 ml'),
      ('dün -50 TL market', '-50 TL market'),
      ('dün su içtim', 'su içtim'),
    ]) {
      final a = parseQuickCapture(dated, languageCode: 'tr').single;
      final b = parseQuickCapture(plain, languageCode: 'tr').single;
      expect((a.type, a.amount, a.unit), (b.type, b.amount, b.unit));
    }
  });
}
