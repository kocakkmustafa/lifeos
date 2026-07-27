// v2 L-046 — SESSİZ YAZMA KAYBI.
//
// `HiveService.writeBox` iki yerden birden susuyordu:
//   `if (!_initialized) return;`  → hiç yazmadan BAŞARI gibi dönüyordu
//   `catch (_) {}`                → gerçek hatayı yutuyordu
//
// Günlük kalıcılığı bu metodun ÜSTÜNDE duruyor. `JournalProvider.addEntry`
// zaten hatayı yakalayıp `state.error`'a yazacak şekilde yazılmıştı — ama
// aşağıdan hiçbir zaman istisna çıkmadığı için o dal HİÇ çalışmıyordu.
// Ekran da `addEntry`'yi await ETMEDEN "Günlüğe kaydedildi" gösteriyordu.
// Üç katman birlikte: kullanıcı başarı mesajı görüyor, metin kayboluyordu.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';

void main() {
  // Bu testte Hive KASITLI olarak init edilmez — üretimde de gerçekleşebilen
  // "kutu hazır değil" durumunu birebir taklit eder.

  test('init edilmemiş writeBox artık SESSİZCE başarılı dönmez', () async {
    expect(
      () => HiveService.writeBox('journal_entries', const []),
      throwsA(isA<StateError>()),
      reason: 'eskiden hiç yazmadan void dönüyordu — çağıran başarı sanıyordu',
    );
  });

  test('yazma başarısızlığı JournalProvider.state.error alanına ULAŞIR',
      () async {
    final provider = JournalProvider();

    await provider.addEntry(JournalEntry.create(
      date: DateTime(2026, 7, 27),
      title: 'Test',
      content: 'Kaybolmaması gereken metin',
    ));

    expect(provider.state.error, isNotNull,
        reason: 'ekran bu alana bakarak başarı mesajı gösterip '
            'göstermeyeceğine karar veriyor');
    provider.dispose();
  });

  test('L-067 — addEntry YAZMANIN sonucunu döndürür', () async {
    // Ekran eskiden `state.error`'a bakıyordu; yazma BAŞARILI olup liste
    // tazeleme hata atarsa da o alan doluyor ve kullanıcı kırmızı
    // "Kaydedilemedi" görüp tekrar deneyerek ÇİFT KAYIT oluşturuyordu.
    // Hive init edilmediği için burada yazma gerçekten başarısız olur.
    final provider = JournalProvider();

    final saved = await provider.addEntry(JournalEntry.create(
      date: DateTime(2026, 7, 27),
      title: 'Test',
      content: 'Metin',
    ));

    expect(saved, isFalse,
        reason: 'yazma başarısız → çağıran bunu dönüş değerinden bilmeli');
    provider.dispose();
  });
}
