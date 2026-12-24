// v2 L6 WP1 — loop_parser.dart sözleşme testleri (T14, resmi fixture'lar).
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/import_parsers/loop_parser.dart';

void main() {
  group('parseLoop — wide format (kök Checkmarks.csv)', () {
    // Görevdeki resmi fixture BİREBİR.
    const content =
        'Date,Meditate,Wake up early,\n'
        '2015-01-25,UNKNOWN,YES_MANUAL,\n'
        '2015-01-24,UNKNOWN,NO,\n'
        '2015-01-23,UNKNOWN,YES_AUTO,';

    final report = parseLoop({'Checkmarks.csv': content});

    test('format alanı loopHabits', () {
      expect(report.format, 'loopHabits');
    });

    test('trailing boş kolon habit olarak eklenmez', () {
      expect(report.rows.any((r) => r.habitName == ''), isFalse);
    });

    test(
      '25 Ocak: Wake up early done (YES_MANUAL), Meditate UNKNOWN → üretilmez',
      () {
        final rows = report.rows.where((r) => r.date == DateTime(2015, 1, 25));
        expect(rows.length, 1);
        expect(rows.single.habitName, 'Wake up early');
        expect(rows.single.habitDone, true);
        expect(rows.single.sourceLine, 2);
      },
    );

    test('24 Ocak: NO → hiçbir satır üretilmez', () {
      expect(report.rows.any((r) => r.date == DateTime(2015, 1, 24)), isFalse);
    });

    test('23 Ocak: Wake up early done (YES_AUTO)', () {
      final rows = report.rows.where((r) => r.date == DateTime(2015, 1, 23));
      expect(rows.length, 1);
      expect(rows.single.habitDone, true);
      expect(rows.single.sourceLine, 4);
    });

    test('hata üretilmez', () {
      expect(report.errors, isEmpty);
    });
  });

  group('parseLoop — eski format (2025-06-26 öncesi ham int)', () {
    const content =
        'Date,Habit,\n'
        '2015-01-01,2,\n' // 2 → done
        '2015-01-02,1,\n' // 1 → done
        '2015-01-03,3,\n' // 3 → atlandı (skip)
        '2015-01-04,0,\n' // 0 → üretilmez
        '2015-01-05,-1,';
    // -1 → üretilmez

    final report = parseLoop({'Checkmarks.csv': content});

    test('2 ve 1 → done', () {
      final done = report.rows
          .where((r) => r.habitDone == true)
          .map((r) => r.date)
          .toList();
      expect(done, [DateTime(2015, 1, 1), DateTime(2015, 1, 2)]);
    });

    test('3 → atlandı (habitDone=false)', () {
      final skip = report.rows.where((r) => r.date == DateTime(2015, 1, 3));
      expect(skip.single.habitDone, false);
    });

    test('0 ve -1 → hiç satır üretilmez', () {
      expect(report.rows.any((r) => r.date == DateTime(2015, 1, 4)), isFalse);
      expect(report.rows.any((r) => r.date == DateTime(2015, 1, 5)), isFalse);
    });
  });

  group('parseLoop — long format (NNN <Ad>/Checkmarks.csv)', () {
    // Görevdeki resmi fixture BİREBİR.
    const content =
        'Date,Value,Notes\n'
        '2015-01-25,YES_MANUAL,\n'
        '2015-01-24,NO,Sick\n'
        '2015-01-23,YES_AUTO,"Forgot to do it, really"\n'
        '2015-01-19,YES_AUTO,"""Vacation"""';

    final report = parseLoop({'042 Wake up early/Checkmarks.csv': content});

    test('habitName "NNN " önekinden arındırılır', () {
      expect(report.rows.every((r) => r.habitName == 'Wake up early'), isTrue);
    });

    test('25 Ocak: done, not yok', () {
      final row = report.rows.firstWhere(
        (r) => r.date == DateTime(2015, 1, 25),
      );
      expect(row.habitDone, true);
      expect(row.note, isNull);
      expect(row.sourceLine, 2);
    });

    test('24 Ocak: NO → üretilmez', () {
      expect(report.rows.any((r) => r.date == DateTime(2015, 1, 24)), isFalse);
    });

    test('23 Ocak: done, gömülü virgüllü not korunur', () {
      final row = report.rows.firstWhere(
        (r) => r.date == DateTime(2015, 1, 23),
      );
      expect(row.habitDone, true);
      expect(row.note, 'Forgot to do it, really');
    });

    test('19 Ocak: "" kaçışlı tırnak → not içinde tırnak korunur', () {
      final row = report.rows.firstWhere(
        (r) => r.date == DateTime(2015, 1, 19),
      );
      expect(row.habitDone, true);
      expect(row.note, '"Vacation"');
    });

    test('yalnız 3 satır üretilir (25, 23, 19 → done olanlar)', () {
      expect(report.rows.length, 3);
    });
  });

  group('parseLoop — kenar vakalar', () {
    test(
      'kök yoksa alt-klasör long-format bulunur ve iç içe yol desteklenir',
      () {
        const content = 'Date,Value,Notes\n2015-02-01,YES_MANUAL,';
        final report = parseLoop({
          'Loop Backup/007 Read/Checkmarks.csv': content,
        });
        expect(report.rows.single.habitName, 'Read');
      },
    );

    test('long format tooFewColumns hatası', () {
      final report = parseLoop({
        '001 Foo/Checkmarks.csv': 'Date,Value,Notes\n2015-01-01',
      });
      expect(report.errors.single.reason, 'tooFewColumns');
    });

    test('badDate hatası (wide format)', () {
      final report = parseLoop({
        'Checkmarks.csv': 'Date,Foo,\nnot-a-date,YES_MANUAL,',
      });
      expect(report.errors.single.reason, 'badDate');
    });
  });
}
