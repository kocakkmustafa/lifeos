// v2 L8 — drivvo_parser.dart sözleşme testleri.
//
// Golden'lar 3 GERÇEK Drivvo dışa aktarım dosyasından birebir alınmış satır/
// başlık örnekleridir (İtalyanca 24-kolon nesil, İngilizce/ABD mil birimi
// 2025, Danca 21-kolon eski nesil 2018-21) — bkz. drivvo_parser.dart doc
// yorumu. Tail (istasyon/sürücü/ödeme) kolonları örnek dosyalarda "..." ile
// gösterildiği için burada nötr dolgu değerleriyle tamamlandı; parser bu
// kolonlara zaten bakmıyor (yapısal çekirdek eşleme, tail-index yok).
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/import_parsers/drivvo_parser.dart';

void main() {
  group('parseDrivvo — İtalyanca 24-kolon (Refuelling + Expense + Service)', () {
    // ## Refuelling: 24 kolon (Distance/Driver/PaymentMethod eklenmiş yeni
    // nesil), çekirdek kolonlar (0-5 + son) dışındaki 16 tail kolonu boş.
    const content =
        '"##Refuelling"\n'
        '"Contachilometri (km)","Data","Carburante","Prezzo / kg","Costo totale","Volume","Pieno","Extra7","Extra8","Extra9","Extra10","Extra11","Extra12","Extra13","Extra14","Extra15","Extra16","Extra17","Extra18","Extra19","Extra20","Extra21","Extra22","Note"\n'
        '"123100.0","2026-06-22 12:23:01","Metano","1.5","21.15","14.1","Sì","","","","","","","","","","","","","","","","",""\n'
        '"##Expense"\n'
        '"Contachilometri (km)","Data","Costo totale","Tipo","Luogo","Extra5","Extra6","Extra7","Note"\n'
        '"119100.0","2026-03-20 20:00:26","437.85","Assicurazione","","","","","Prima assicurazioni"\n'
        '"116468.0","2026-01-07 09:30:20","208.98","Bollo","","","","",""\n'
        '"##Service"\n'
        '"Contachilometri (km)","Data","Costo","Tipo","Luogo","Note"\n'
        '"125000.0","2026-05-15 10:00:00","48","Cambio olio","Meccanico",""\n'
        '"125000.0","2026-05-15 10:00:00","10","Filtro abitacolo","Meccanico",""';

    final report = parseDrivvo(content);

    test('format alanı drivvo', () {
      expect(report.format, 'drivvo');
    });

    test(
      'hata yok, 3 bölümden toplam 5 satır (1 fuel + 2 expense + 2 service)',
      () {
        expect(report.errors, isEmpty);
        expect(report.rows.length, 5);
      },
    );

    test(
      'Refuelling → fuelRecord: km birimi (çevrimsiz), Total, kaynak satırı',
      () {
        final fuel = report.rows.firstWhere(
          (r) => r.kind == ImportRowKind.fuelRecord,
        );
        expect(fuel.recordType, 'fuel');
        expect(fuel.date, DateTime(2026, 6, 22));
        expect(fuel.sourceLine, 3);
        expect(fuel.amount, 21.15);
        expect(fuel.odometerKm, 123100.0); // (km) başlığı → çevrimsiz
        expect(fuel.note, 'Metano, 14.1 L');
      },
    );

    test(
      'Expense "Assicurazione" → insurance, kaynak satırı, Notes korunur',
      () {
        final ins = report.rows.singleWhere(
          (r) =>
              r.kind == ImportRowKind.costRecord && r.recordType == 'insurance',
        );
        expect(ins.sourceLine, 6);
        expect(ins.amount, 437.85);
        expect(ins.odometerKm, 119100.0);
        expect(ins.note, 'Assicurazione, Prima assicurazioni');
      },
    );

    test('Expense "Bollo" → tax, kaynak satırı', () {
      final tax = report.rows.singleWhere(
        (r) => r.kind == ImportRowKind.costRecord && r.recordType == 'tax',
      );
      expect(tax.sourceLine, 7);
      expect(tax.amount, 208.98);
      expect(tax.note, 'Bollo');
    });

    test('Service: aynı odo+tarihli 2 satır AYRI costRecord (gruplanmaz)', () {
      final serviceRows = report.rows
          .where(
            (r) =>
                r.kind == ImportRowKind.costRecord && r.recordType == 'service',
          )
          .toList();
      expect(serviceRows.length, 2);
      expect(serviceRows.every((r) => r.odometerKm == 125000.0), isTrue);
      expect(serviceRows.every((r) => r.date == DateTime(2026, 5, 15)), isTrue);
      final amounts = serviceRows.map((r) => r.amount).toList();
      expect(amounts, containsAll(<double>[48.0, 10.0]));
      final notes = serviceRows.map((r) => r.note).toList();
      expect(
        notes,
        containsAll(<String>[
          'Cambio olio, Meccanico',
          'Filtro abitacolo, Meccanico',
        ]),
      );
      expect(
        serviceRows.map((r) => r.sourceLine).toList(),
        containsAll(<int>[10, 11]),
      );
    });
  });

  group('parseDrivvo — İngilizce mil birimi, yalnız-Service, çok-satırlı Notes', () {
    // Refuelling bölümü YOK — yalnız-Service dosya da bağımsız çalışmalı.
    const content =
        '"##Service"\n'
        '"Odometer (mi)","Date","Total cost","Type of service","Local service","Driver","Payment method","Notes"\n'
        '"64044.0","2025-12-22 13:02:01","40","Replace Tire","Discount Tire","","","Nail in sidewall\nReplace tire"';

    final report = parseDrivvo(content);

    test('hata yok, tek costRecord', () {
      expect(report.errors, isEmpty);
      expect(report.rows.length, 1);
    });

    test('mi→km çevrimi + çok-satırlı Notes korunur + varsayılan service', () {
      final row = report.rows.single;
      expect(row.kind, ImportRowKind.costRecord);
      expect(
        row.recordType,
        'service',
      ); // "Replace Tire" bilinen anahtar değil → bölüm varsayılanı
      expect(row.date, DateTime(2025, 12, 22));
      expect(row.sourceLine, 3);
      expect(row.amount, 40.0);
      expect(row.odometerKm, closeTo(64044.0 * 1.60934, 0.01));
      expect(
        row.note,
        'Replace Tire, Discount Tire, 64044.0 mi \u2192 km, Nail in sidewall\nReplace tire',
      );
    });
  });

  group('parseDrivvo — Danca 21-kolon eski nesil', () {
    const content =
        '"##Refuelling"\n'
        '"Kilometertal (km)","Dato","Brændstoftype","Pris pr. liter","Omkostning i alt","Mængde","Fuld tank","Breddegrad","Længdegrad","By","Brugerdefineret1","Brugerdefineret2","Reserveret1","Reserveret2","Reserveret3","Reserveret4","Reserveret5","Reserveret6","Tankstation","Betalingsmetode","Note"\n'
        '"88675","2021-05-31 16:40:00","Diesel","9.89","354.95","35.89","Ja","","","","","","","","","","","","Shell","",""';

    final report = parseDrivvo(content);

    test('21-kolon eski nesil fuelRecord amount 354.95, km çevrimsiz', () {
      expect(report.errors, isEmpty);
      expect(report.rows.length, 1);
      final row = report.rows.single;
      expect(row.kind, ImportRowKind.fuelRecord);
      expect(row.date, DateTime(2021, 5, 31));
      expect(row.sourceLine, 3);
      expect(row.amount, 354.95);
      expect(row.odometerKm, 88675.0);
      expect(row.note, 'Diesel, 35.89 L');
    });
  });

  group('parseDrivvo — kenar vakalar', () {
    test('Refuelling: Total boş → Price×Volume fallback', () {
      const content =
          '"##Refuelling"\n'
          '"Odometer (km)","Date","FuelType","Price","Total","Volume","Notes"\n'
          '"50000","2022-03-01","Gasoline","1.85","","20",""';
      final report = parseDrivvo(content);
      expect(report.errors, isEmpty);
      expect(report.rows.length, 1);
      expect(report.rows.single.amount, closeTo(1.85 * 20, 0.0001));
    });

    test('badDate → satır reddedilir, hata raporlanır', () {
      const content =
          '"##Refuelling"\n'
          '"Odometer (km)","Date","FuelType","Price","Total","Volume","Notes"\n'
          '"50000","not-a-date","Gasoline","1.85","40","20","note"';
      final report = parseDrivvo(content);
      expect(report.rows, isEmpty);
      expect(report.errors.length, 1);
      expect(report.errors.single.reason, 'badDate');
      expect(report.errors.single.line, 3);
    });

    test(
      'Expense/Service: dolu ama sayısal olmayan Cost → badNumber, satır atlanır',
      () {
        const content =
            '"##Expense"\n'
            '"Odometer (km)","Date","Cost","Type","Location","Notes"\n'
            '"10000","2022-01-01","abc","Repair","Shop","note"';
        final report = parseDrivvo(content);
        expect(report.rows, isEmpty);
        expect(report.errors.length, 1);
        expect(report.errors.single.reason, 'badNumber');
        expect(report.errors.single.line, 3);
      },
    );

    test('tek-# İspanyolca bölüm başlığı (#Reabastecimiento) tanınır', () {
      const content =
          '"#Reabastecimiento"\n'
          '"Odometer (km)","Date","FuelType","Price","Total","Volume","Notes"\n'
          '"30000","2022-05-05","Gasolina","1.5","30","20","nota"';
      final report = parseDrivvo(content);
      expect(report.errors, isEmpty);
      expect(report.rows.length, 1);
      expect(report.rows.single.kind, ImportRowKind.fuelRecord);
      expect(report.rows.single.amount, 30.0);
    });

    test(
      'bilinmeyen bölüm (##Vehicle) → drivvoUnknownSection uyarısı, atlanır, diğer bölüm okunur',
      () {
        const content =
            '"##Vehicle"\n'
            '"Name"\n'
            '"Car"\n'
            '"##Refuelling"\n'
            '"Odometer (km)","Date","FuelType","Price","Total","Volume","Notes"\n'
            '"30000","2022-05-05","Gasoline","1.5","30","20","note"';
        final report = parseDrivvo(content);
        expect(report.warnings, contains('drivvoUnknownSection'));
        expect(report.errors, isEmpty);
        expect(report.rows.length, 1);
      },
    );

    test(
      'tutarsız varyant (kolon sayısı<5) → tooFewColumns hatası + drivvoUnverifiedVariant',
      () {
        const content =
            '"##Refuelling"\n'
            '"Odo","Date","Total"\n'
            '"1000","2022-01-01","50"';
        final report = parseDrivvo(content);
        expect(report.rows, isEmpty);
        expect(report.errors.length, 1);
        expect(report.errors.single.reason, 'tooFewColumns');
        expect(report.warnings, contains('drivvoUnverifiedVariant'));
      },
    );

    test(
      'hiç bölüm işaretleyicisi yok → drivvoUnverifiedVariant, dosya reddedilmez',
      () {
        const content =
            '"just","some","random","csv","content"\n"1","2","3","4","5"';
        final report = parseDrivvo(content);
        expect(report.format, 'drivvo');
        expect(report.rows, isEmpty);
        expect(report.errors, isEmpty);
        expect(report.warnings, ['drivvoUnverifiedVariant']);
      },
    );

    // Mühür P2-2: Refuelling'de dolu-ama-parse-edilemez Total, fallback da
    // üretilemiyorsa SESSİZCE amount=null geçmez — badNumber verir
    // (Expense/Service simetrisi).
    test('Refuelling: virgül-ondalıklı Total + fallback yok → badNumber', () {
      const content =
          '##Refuelling\n'
          '"Odometer (km)","Date","Fuel","Price","Total cost","Volume",'
          '"Full","Notes"\n'
          '"1000","2024-05-01 10:00:00","Diesel","","21,15","","Yes",""';
      final report = parseDrivvo(content);
      expect(report.rows, isEmpty);
      expect(report.errors, hasLength(1));
      expect(report.errors.single.reason, 'badNumber');
      expect(report.errors.single.detail, '21,15');
    });
  });
}
