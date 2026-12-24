// v2 L6 WP1 — fuelio_parser.dart sözleşme testleri (T14, resmi Fuelio örneği).
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/import_parsers/fuelio_parser.dart';

void main() {
  group('parseFuelio — resmi golden örnek', () {
    // Görev talimatındaki resmi Fuelio örneği BİREBİR.
    const content =
        '"## Vehicle"\n'
        '"Name","Description","DistUnit","FuelUnit","ConsumptionUnit","ImportCSVDateFormat","VIN","Insurance","Plate","Make","Model","Year","TankCount","Tank1Type","Tank2Type"\n'
        '"Car","Description","1","1","1","yyyy-MM-dd","","","","","",,"1","100","0"\n'
        '"## Log"\n'
        '"Data","Odo (mi)","Fuel (us gallons)","Full","Price (optional)","mpg (optional)","latitude (optional)","longitude (optional)","City (optional)","Notes (optional)","Missed","TankNumber","FuelType","VolumePrice","StationID (optional)"\n'
        '"2016-05-01","118902","11.36","1","23.5",,,,,"","0","1","0","2.069",\n'
        '"## CostCategories"\n'
        '"CostTypeID","Name","priority","color"\n'
        '"1","Service","0","#795548"\n'
        '"## Costs"\n'
        '"CostTitle","Date","Odo","CostTypeID","Notes","Cost","flag","idR","read","RemindOdo","RemindDate","isTemplate","RepeatOdo","RepeatMonths"\n'
        '"sample title","2017-04-04","0","1","","100","0","0","1","0","2011-01-01","0","0","0"';

    final report = parseFuelio(content);

    test('format alanı fuelio', () {
      expect(report.format, 'fuelio');
    });

    test('hata yok, tam olarak 1 fuelRecord + 1 costRecord üretilir', () {
      expect(report.errors, isEmpty);
      expect(report.rows.length, 2);
    });

    test('fuelRecord: mi→km çevrimi, Price tutarı, kaynak satırı', () {
      final fuel = report.rows.firstWhere(
        (r) => r.kind == ImportRowKind.fuelRecord,
      );
      expect(fuel.recordType, 'fuel');
      expect(fuel.date, DateTime(2016, 5, 1));
      expect(fuel.sourceLine, 6);
      expect(fuel.amount, 23.5); // Price (optional) dolu
      expect(fuel.odometerKm, closeTo(118902 * 1.60934, 0.001));
      expect(fuel.note, '11.36 gal, 118902 mi \u2192 km');
    });

    test('costRecord: Service kategorisi → service, kaynak satırı', () {
      final cost = report.rows.firstWhere(
        (r) => r.kind == ImportRowKind.costRecord,
      );
      expect(cost.recordType, 'service');
      expect(cost.date, DateTime(2017, 4, 4));
      expect(cost.sourceLine, 12);
      expect(cost.amount, 100.0);
      expect(cost.odometerKm, isNull); // Odo=0 → null
      expect(cost.note, 'sample title');
    });
  });

  group('parseFuelio — kenar vakalar', () {
    test('Odo (km) başlığında birim çevrimi yapılmaz', () {
      const content =
          '"## Log"\n'
          '"Data","Odo (km)","Fuel (litres)","Full","Price (optional)","VolumePrice","Notes (optional)"\n'
          '"2020-01-10","50000","40.5","1","","1.85","refuel A"';
      final report = parseFuelio(content);
      expect(report.rows.length, 1);
      final row = report.rows.single;
      expect(row.odometerKm, 50000.0);
      expect(
        row.amount,
        closeTo(40.5 * 1.85, 0.0001),
      ); // Price boş → Fuel×VolumePrice
      expect(row.note, '40.5 L, refuel A');
    });

    test('isTemplate=1 satırı sessizce atlanır', () {
      const content =
          '"## Costs"\n'
          '"CostTitle","Date","Odo","CostTypeID","Notes","Cost","isTemplate"\n'
          '"template row","2020-01-01","0","1","","50","1"\n'
          '"real row","2020-01-02","0","1","","75","0"';
      final report = parseFuelio(content);
      expect(report.errors, isEmpty);
      expect(report.rows.length, 1);
      expect(report.rows.single.note, 'real row');
      expect(report.rows.single.amount, 75.0);
      // CostCategories bölümü yok → varsayılan 'other'.
      expect(report.rows.single.recordType, 'other');
    });

    test('bilinmeyen/kayıp Log tarihi → badDate hatası', () {
      const content =
          '"## Log"\n'
          '"Data","Odo (km)","Fuel (litres)","Price (optional)","VolumePrice","Notes (optional)"\n'
          '"not-a-date","1000","10","20","","note"';
      final report = parseFuelio(content);
      expect(report.rows, isEmpty);
      expect(report.errors.length, 1);
      expect(report.errors.single.reason, 'badDate');
      expect(report.errors.single.line, 3);
    });

    test('CostCategories serbest-metin anahtar eşlemesi', () {
      const content =
          '"## CostCategories"\n'
          '"CostTypeID","Name","priority","color"\n'
          '"1","Sigorta","0","#000000"\n'
          '"2","Muayene","0","#000000"\n'
          '"3","Vergi","0","#000000"\n'
          '"4","Lastik","0","#000000"\n'
          '"## Costs"\n'
          '"CostTitle","Date","Odo","CostTypeID","Notes","Cost","isTemplate"\n'
          '"ins","2021-01-01","0","1","","10","0"\n'
          '"insp","2021-01-02","0","2","","10","0"\n'
          '"tax","2021-01-03","0","3","","10","0"\n'
          '"tire","2021-01-04","0","4","","10","0"';
      final report = parseFuelio(content);
      final types = report.rows.map((r) => r.recordType).toList();
      expect(types, ['insurance', 'inspection', 'tax', 'other']);
    });

    test('çok araçlı dosyada yalnız ilk araç okunur + warning', () {
      const content =
          '"## Vehicle"\n'
          '"Name"\n'
          '"Car1"\n'
          '"## Log"\n'
          '"Data","Odo (km)","Fuel (litres)","Price (optional)","VolumePrice","Notes (optional)"\n'
          '"2020-01-01","1000","10","20","","car1 fuel"\n'
          '"## Vehicle"\n'
          '"Name"\n'
          '"Car2"\n'
          '"## Log"\n'
          '"Data","Odo (km)","Fuel (litres)","Price (optional)","VolumePrice","Notes (optional)"\n'
          '"2020-02-01","2000","20","40","","car2 fuel"';
      final report = parseFuelio(content);
      expect(report.warnings, ['multiVehicleFirstOnly']);
      expect(report.rows.length, 1);
      expect(report.rows.single.note, contains('car1 fuel'));
      expect(report.rows.single.date, DateTime(2020, 1, 1));
    });

    test('mil dosyasında Costs.Odo da km\'ye çevrilir (mühür-öncesi fix)', () {
      const content =
          '"## Log"\n'
          '"Data","Odo (mi)","Fuel (us gallons)","Price (optional)",'
          '"VolumePrice","Notes (optional)"\n'
          '"2020-01-01","1000","10","20","",""\n'
          '"## Costs"\n'
          '"CostTitle","Date","Odo","CostTypeID","Notes","Cost","isTemplate"\n'
          '"Oil change","2020-03-01","1000","1","","150","0"';
      final report = parseFuelio(content);
      final cost = report.rows.singleWhere(
        (r) => r.kind == ImportRowKind.costRecord,
      );
      expect(cost.odometerKm, closeTo(1609.34, 0.01));
      expect(cost.note, contains('1000 mi \u2192 km'));
    });
  });
}
