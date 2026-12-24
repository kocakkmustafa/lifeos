// v2 L6 WP1 — daylio_parser.dart sözleşme testleri (T14).
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/import_parsers/daylio_parser.dart';

void main() {
  const header = 'full_date,date,weekday,time,mood,activities,note_title,note';

  group('parseDaylio — resmi format örnekleri', () {
    // Görevdeki iki örnek: 12h "10:00 pm" + trailing-boşluklu "sad " ve
    // 24h "20:01"; time alanı kullanılmıyor ama satırlar birebir duruyor.
    const content =
        '$header\n'
        '2023-06-01,01.06.2023,Thursday,10:00 pm,sad ,,,\n'
        '2023-06-02,02.06.2023,Friday,20:01,average,,,\n'
        '2023-06-03,03.06.2023,Saturday,09:15 am,good,Exercise | Reading,Morning,Felt great\n'
        '2023-06-04,04.06.2023,Sunday,11:00 am,bad,,,\n'
        '\n'
        '2023-06-05,05.06.2023,Monday,12:00 pm,rad,,,';

    final report = parseDaylio(content);

    test('format alanı daylio', () {
      expect(report.format, 'daylio');
    });

    test(
      '"sad " (trim sonrası "sad") varsayılan haritada yok → unknownMood',
      () {
        final err = report.errors.firstWhere((e) => e.line == 2);
        expect(err.reason, 'unknownMood');
      },
    );

    test('"average" varsayılan haritada yok → unknownMood', () {
      final err = report.errors.firstWhere((e) => e.line == 3);
      expect(err.reason, 'unknownMood');
    });

    test('mühür P1-2 — unknownMood detail ham etikete (trim\'li) eşittir', () {
      final sadErr = report.errors.firstWhere((e) => e.line == 2);
      expect(sadErr.detail, 'sad'); // "sad " trim sonrası
      final avgErr = report.errors.firstWhere((e) => e.line == 3);
      expect(avgErr.detail, 'average');
    });

    test('"good" → mood 4, activities + note_title/note birleşimi', () {
      final row = report.rows.firstWhere((r) => r.sourceLine == 4);
      expect(row.kind, ImportRowKind.mood);
      expect(row.mood, 4);
      expect(row.date, DateTime(2023, 6, 3));
      expect(row.note, 'Morning Felt great, [Exercise, Reading]');
    });

    test('"bad" → mood 2, not/aktivite yoksa note null', () {
      final row = report.rows.firstWhere((r) => r.sourceLine == 5);
      expect(row.mood, 2);
      expect(row.note, isNull);
    });

    test('boş satır sessizce atlanır (hata üretilmez)', () {
      expect(report.errors.any((e) => e.line == 6), isFalse);
    });

    test('"rad" → mood 5', () {
      final row = report.rows.firstWhere((r) => r.sourceLine == 7);
      expect(row.mood, 5);
    });

    test('yalnız 2 hata (sad, average) + 3 geçerli satır (good/bad/rad)', () {
      expect(report.errors.length, 2);
      expect(report.rows.length, 3);
    });
  });

  group('parseDaylio — moodOverrides', () {
    test('override önce denenir, sonra varsayılan', () {
      const content =
          '$header\n2023-06-05,05.06.2023,Monday,12:00 pm,harika,,,';
      final report = parseDaylio(content, moodOverrides: const {'harika': 5});
      expect(report.errors, isEmpty);
      expect(report.rows.single.mood, 5);
    });

    test('override varsayılanı ezebilir (aynı anahtar farklı değer)', () {
      const content = '$header\n2023-06-05,05.06.2023,Monday,12:00 pm,good,,,';
      final report = parseDaylio(content, moodOverrides: const {'good': 1});
      expect(report.rows.single.mood, 1); // varsayılan 4 değil, override 1
    });
  });

  group('parseDaylio — mühür P2 aynı-gün çoklu mood', () {
    test('2 aynı-gün satır → 1 row + multiMoodDayCollapsed uyarısı', () {
      const content =
          '$header\n'
          '2023-06-01,01.06.2023,Thursday,08:00 am,good,,,\n'
          '2023-06-01,01.06.2023,Thursday,20:00 pm,bad,,,';
      final report = parseDaylio(content);

      expect(report.rows.length, 1);
      expect(report.warnings, contains('multiMoodDayCollapsed'));
      // Dosya sırasında SON görünen satır (bad, mood 2) kazanır.
      expect(report.rows.single.mood, 2);
    });

    test('farklı günler → collapse/uyarı YOK', () {
      const content =
          '$header\n'
          '2023-06-01,01.06.2023,Thursday,08:00 am,good,,,\n'
          '2023-06-02,02.06.2023,Friday,20:00 pm,bad,,,';
      final report = parseDaylio(content);

      expect(report.rows.length, 2);
      expect(report.warnings, isEmpty);
    });
  });

  group('parseDaylio — hatalı satırlar', () {
    test('8 kolondan az → tooFewColumns', () {
      const content = '$header\n2023-06-06,x,y';
      final report = parseDaylio(content);
      expect(report.errors.single.reason, 'tooFewColumns');
      expect(report.rows, isEmpty);
    });

    test('geçersiz full_date → badDate', () {
      const content = '$header\nnot-a-date,,,,good,,,';
      final report = parseDaylio(content);
      expect(report.errors.single.reason, 'badDate');
      expect(report.rows, isEmpty);
    });
  });
}
