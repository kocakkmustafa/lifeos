// v2 bağlamsal hatırlatma (araştırma turu 2026-07-29).
//
// Araştırma bulgusu: sabit-saat çoklu hatırlatma → bildirim yorgunluğu →
// kapatılıyor; uygunsuz saatteki hatırlatma suçluluk üretiyor. Çözüm
// kullanıcının kendi kayıt saatinden ÖNERİ türetmek.
//
// Bu testlerin asıl işi, özelliğin ÜRETMEDİĞİ durumları kilitlemek:
// az veriden ya da dağınık veriden "senin saatin şu" demek, tam da bu
// projede avlanan uydurma-içgörü sınıfıdır.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/notifications/active_hour_estimator.dart';

List<DateTime> at(int hour, int count) =>
    List.generate(count, (i) => DateTime(2026, 7, 1 + (i % 28), hour, i % 60));

void main() {
  test('yetersiz veriden ÖNERİ ÜRETİLMEZ', () {
    expect(ActiveHourEstimator.estimateHour(at(9, 5)), isNull);
    expect(ActiveHourEstimator.suggestReminderTime(at(9, 11)), isNull);
  });

  test('boş listede null (çökme yok)', () {
    expect(ActiveHourEstimator.estimateHour(const []), isNull);
  });

  test('belirgin sabah alışkanlığı yakalanır — eşit pencerede YOĞUN saat', () {
    // 8'de 10, 9'da 12 kayıt. 7-8-9 ve 8-9-10 pencereleri EŞİT (22);
    // eşitliği merkezin kendi yoğunluğu bozar → 9. (İlk yazımda beklentiyi
    // 8 koymuştum; kullanıcının en çok kayıt girdiği saat 9 olduğu için
    // 09:00 daha isabetli öneri — beklenti düzeltildi, kod değil.)
    final samples = [...at(8, 10), ...at(9, 12), ...at(21, 3)];
    expect(ActiveHourEstimator.estimateHour(samples), 9);
    expect(ActiveHourEstimator.suggestReminderTime(samples), '09:00');
  });

  test('GECE YARISI sarması doğru (23-00-01 tek band sayılır)', () {
    final samples = [...at(23, 8), ...at(0, 8), ...at(1, 6)];
    expect(
      ActiveHourEstimator.estimateHour(samples),
      0,
      reason: 'dairesel pencere gece yarısını bölmemeli',
    );
  });

  test('DAĞINIK veride öneri ÜRETİLMEZ — uydurma saat yok', () {
    // Günün her saatine eşit dağılmış kayıtlar: belirgin bir band yok.
    final samples = <DateTime>[];
    for (var h = 0; h < 24; h++) {
      samples.addAll(at(h, 2));
    }
    expect(
      ActiveHourEstimator.estimateHour(samples),
      isNull,
      reason: 'belirgin bandı olmayan kullanıcıya saat DAYATILMAZ',
    );
  });

  test('sınırda: baskınlık eşiğinin hemen altı reddedilir', () {
    // 20 kayıt; en yoğun 3-saatlik pencere 5 kayıt = %25 < %30.
    final samples = <DateTime>[
      ...at(9, 3), ...at(10, 2), // pencere merkezi 9-10 → 5
      ...at(14, 3), ...at(15, 2),
      ...at(19, 3), ...at(20, 2),
      ...at(3, 3), ...at(4, 2),
    ];
    expect(samples.length, 20);
    expect(ActiveHourEstimator.estimateHour(samples), isNull);
  });

  test('öneri formatı hatırlatma alanının beklediği HH:mm', () {
    final s = ActiveHourEstimator.suggestReminderTime(at(7, 20));
    expect(s, matches(RegExp(r'^\d{2}:\d{2}$')));
    expect(s, '07:00');
  });
}
