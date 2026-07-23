// v2 L6 WP1 — csv_reader.dart RFC4180 sözleşme testleri (T14).
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/import_parsers/csv_reader.dart';

void main() {
  group('readCsv', () {
    test('tırnaksız basit satırlar', () {
      final rows = readCsv('a,b,c\n1,2,3');
      expect(rows, [
        ['a', 'b', 'c'],
        ['1', '2', '3'],
      ]);
    });

    test('tırnaklı alan içinde virgül korunur', () {
      final rows = readCsv('"a,b",c\n1,2');
      expect(rows[0], ['a,b', 'c']);
    });

    test('tırnaklı alan içinde gömülü newline korunur', () {
      final rows = readCsv('"line1\nline2",b');
      expect(rows.length, 1);
      expect(rows[0][0], 'line1\nline2');
      expect(rows[0][1], 'b');
    });

    test('"" kaçışlı tırnak tek tırnağa çözülür', () {
      final rows = readCsv('"""Vacation"""');
      expect(rows[0], ['"Vacation"']);
    });

    test('\\r\\n satır sonu desteklenir', () {
      final rows = readCsv('a,b\r\nc,d');
      expect(rows, [
        ['a', 'b'],
        ['c', 'd'],
      ]);
    });

    test('yalnız \\n satır sonu desteklenir', () {
      final rows = readCsv('a,b\nc,d');
      expect(rows, [
        ['a', 'b'],
        ['c', 'd'],
      ]);
    });

    test('baştaki UTF-8 BOM soyulur', () {
      final content = '﻿a,b\n1,2';
      final rows = readCsv(content);
      expect(rows[0][0], 'a'); // BOM ilk hücreye karışmamalı
    });

    test('trailing virgül boş son hücre üretir (silinmez)', () {
      final rows = readCsv('a,b,\n1,2,');
      expect(rows[0], ['a', 'b', '']);
      expect(rows[1], ['1', '2', '']);
    });

    test('boş içerik → boş liste', () {
      expect(readCsv(''), <List<String>>[]);
    });

    test('trailing newline olmadan biten son satır yakalanır', () {
      final rows = readCsv('a,b\nc,d'); // son satırda \n yok
      expect(rows.length, 2);
      expect(rows[1], ['c', 'd']);
    });
  });

  group('readCsvRows', () {
    test('satır numaraları 1-tabanlı ve doğru', () {
      final rows = readCsvRows('a,b\nc,d\ne,f');
      expect(rows[0].line, 1);
      expect(rows[1].line, 2);
      expect(rows[2].line, 3);
    });

    test('gömülü newline sonraki satırların numarasını doğru kaydırır', () {
      final rows = readCsvRows('"x\ny",a\nb,c');
      expect(rows[0].line, 1); // ilk satır 1'de başladı (içinde \n var)
      expect(rows[1].line, 3); // ikinci fiziksel satır: 1 + gömülü 1 + 1
      expect(rows[1].cells, ['b', 'c']);
    });

    test('Fuelio golden bloğu satır satır doğru ayrıştırılır', () {
      const content =
          '"## Vehicle"\n'
          '"Name","Description","DistUnit","FuelUnit","ConsumptionUnit","ImportCSVDateFormat","VIN","Insurance","Plate","Make","Model","Year","TankCount","Tank1Type","Tank2Type"\n'
          '"Car","Description","1","1","1","yyyy-MM-dd","","","","","",,"1","100","0"\n'
          '"## Log"\n';
      final rows = readCsvRows(content);
      expect(rows[0].cells, ['## Vehicle']);
      expect(rows[0].line, 1);
      expect(rows[3].cells, ['## Log']);
      expect(rows[3].line, 4);
    });
  });
}
