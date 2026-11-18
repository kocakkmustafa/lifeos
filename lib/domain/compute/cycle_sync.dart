/// LifeOS v2 "beyin" — HealthKit/Health Connect adet-günü → döngü çapası.
///
/// SAF domain katmanı: yalnız `dart:core` kullanılır (architecture_check
/// uyumlu). Hiçbir data/Drift/impl/flutter importu YOK.
///
/// Amaç: platformdan gelen ham "adet günü" listesinden (bkz.
/// `HealthPlatformService.fetchMenstruationDays`), en son adet döneminin
/// BAŞLANGIÇ gününü deterministik olarak çıkarmak — kullanıcı onayıyla
/// döngü profilinin `lastPeriodStart` çapasını bu tarihe güncellemek için.
library;

/// [menstruationDays] içindeki günleri artan sıraya dizer, en sondaki
/// ARDIŞIK bloğu bulur ve o bloğun İLK gününü döner.
///
/// "Blok" = bir sonraki günün bir öncekinden tam 1 gün sonra olduğu
/// kesintisiz gün dizisi. Aralarda tek günlük bir boşluk bile olsa YENİ
/// blok sayılır — bilinçli bir seçim: tolerans eklemek "son adet ne zaman
/// başladı" sorusunu belirsizleştirir; basit ve deterministik kalması
/// tercih edilir.
///
/// [menstruationDays] boşsa `null` döner. Saat bileşeni yok sayılır (yalnız
/// yıl/ay/gün karşılaştırılır); tekrarlanan günler tekilleştirilir; giriş
/// sırası önemsizdir.
DateTime? latestPeriodStart(List<DateTime> menstruationDays) {
  if (menstruationDays.isEmpty) return null;

  final List<DateTime> days = <DateTime>{
    for (final DateTime d in menstruationDays) DateTime(d.year, d.month, d.day),
  }.toList()..sort();

  // Sondan geriye giderek son ardışık bloğun başlangıcını bul.
  //
  // DİKKAT (mühür P1-1): "bir önceki gün" TAKVİM aritmetiğiyle hesaplanır —
  // `subtract(Duration(days: 1))` MUTLAK-zaman çıkarır ve DST geçişi
  // kapsayan günlerde (23/25 saatlik gün) önceki gece-yarısına denk
  // gelmeyip bloğu erken kopartır (Europe/Berlin + America/New_York'ta
  // reprodüke edildi; test ortamı Türkiye DST'siz olduğundan kapılar
  // göremez). `DateTime(y, m, d - 1)` gün taşmasını takvimsel çözer.
  DateTime blockStart = days.last;
  for (int i = days.length - 2; i >= 0; i--) {
    final DateTime expectedPrevious = DateTime(
      blockStart.year,
      blockStart.month,
      blockStart.day - 1,
    );
    if (days[i] == expectedPrevious) {
      blockStart = days[i];
    } else {
      break;
    }
  }
  return blockStart;
}
