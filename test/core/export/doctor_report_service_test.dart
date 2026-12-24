import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/export/doctor_report_service.dart';

void main() {
  group('DoctorReportService', () {
    test(
      'boş veriyle bile geçerli bir PDF üretir (Hive yok → güvenli boş)',
      () async {
        // Test ortamında Hive init edilmedi: readRecentHealthEntries [] döner,
        // identity okuması yutulur → rapor "no entries" gövdesiyle üretilmeli.
        final bytes = await const DoctorReportService().buildHealthReport(
          days: 30,
        );

        expect(bytes, isNotEmpty);
        // PDF magic header: %PDF
        expect(String.fromCharCodes(bytes.take(4)), '%PDF');
        // A4 tek sayfa bile binlerce bayt tutar — bariz-boş çıktıyı yakala.
        expect(bytes.length, greaterThan(1000));
      },
    );

    test('7/30/90 gün aralıklarının hepsi üretilebilir', () async {
      for (final days in [7, 30, 90]) {
        final bytes = await const DoctorReportService().buildHealthReport(
          days: days,
        );
        expect(
          String.fromCharCodes(bytes.take(4)),
          '%PDF',
          reason: 'days=$days',
        );
      }
    });
  });
}
