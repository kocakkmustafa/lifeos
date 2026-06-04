/// [mergeFacts] survivorship motoru testleri.
///
/// Mutabakatın TERSİ: toplama YOK, en yetkili/en güncel TEK gözlem kazanır.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/domain/cell.dart' show Provenance;
import 'package:lifeos/features/brain/domain/fact_merge.dart';

void main() {
  group('mergeFacts — survivorship (toplanamaz gerçekler)', () {
    test('boş liste → null döner', () {
      expect(mergeFacts(const []), isNull);
    });

    test('tek gözlem → kendisini döner', () {
      final tek = FactObservation(
        value: 82.5,
        provenance: Provenance.deterministic,
        at: DateTime(2026, 5, 1),
      );
      final sonuc = mergeFacts([tek]);
      expect(sonuc, same(tek));
      expect(sonuc!.value, 82.5);
    });

    test('manuel beyan, ses çıkarımını yener (yetki > tarih)', () {
      // Ses çıkarımı daha GÜNCEL olsa bile manuel beyan kazanmalı.
      final ses = FactObservation(
        value: 80.0,
        provenance: Provenance.aiInferred,
        at: DateTime(2026, 5, 30),
      );
      final manuel = FactObservation(
        value: 78.0,
        provenance: Provenance.userStated,
        at: DateTime(2026, 5, 10),
      );
      final sonuc = mergeFacts([ses, manuel]);
      expect(sonuc!.provenance, Provenance.userStated);
      expect(sonuc.value, 78.0);
    });

    test('eşit yetki → en GEÇ tarihli gözlem kazanır', () {
      // İkisi de manuel beyan (kilo): en güncel ölçüm geçerli olmalı.
      final eski = FactObservation(
        value: 85.0,
        provenance: Provenance.userStated,
        at: DateTime(2026, 1, 1),
      );
      final yeni = FactObservation(
        value: 81.0,
        provenance: Provenance.userStated,
        at: DateTime(2026, 5, 20),
      );
      final sonuc = mergeFacts([eski, yeni]);
      expect(sonuc!.value, 81.0);
      expect(sonuc.at, DateTime(2026, 5, 20));
    });

    test('deterministik vs API → API kazanır (yetki sırası)', () {
      // Deterministik tahmin daha güncel olsa da API barkod verisi galip gelir.
      final deterministik = FactObservation(
        value: 'A+',
        provenance: Provenance.deterministic,
        at: DateTime(2026, 5, 31),
      );
      final api = FactObservation(
        value: '0-',
        provenance: Provenance.apiFetched,
        at: DateTime(2026, 5, 1),
      );
      final sonuc = mergeFacts([deterministik, api]);
      expect(sonuc!.provenance, Provenance.apiFetched);
      expect(sonuc.value, '0-');
    });

    test('karışık üçlü: kan grubu — manuel > api > deterministik', () {
      final det = FactObservation(
        value: 'B+',
        provenance: Provenance.deterministic,
        at: DateTime(2026, 5, 31),
      );
      final api = FactObservation(
        value: 'AB+',
        provenance: Provenance.apiFetched,
        at: DateTime(2026, 5, 15),
      );
      final manuel = FactObservation(
        value: '0+',
        provenance: Provenance.userStated,
        at: DateTime(2026, 4, 1),
      );
      final sonuc = mergeFacts([det, api, manuel]);
      expect(sonuc!.provenance, Provenance.userStated);
      expect(sonuc.value, '0+');
    });

    test('eşit yetki + eşit tarih → ilk gelen korunur (kararlı)', () {
      final t = DateTime(2026, 5, 10);
      final ilk = FactObservation(
        value: 'düşük karbonhidrat',
        provenance: Provenance.userStated,
        at: t,
      );
      final ikinci = FactObservation(
        value: 'aralıklı oruç',
        provenance: Provenance.userStated,
        at: t,
      );
      final sonuc = mergeFacts([ilk, ikinci]);
      expect(sonuc, same(ilk));
      expect(sonuc!.value, 'düşük karbonhidrat');
    });
  });
}
