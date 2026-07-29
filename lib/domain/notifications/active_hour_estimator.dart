/// v2 bağlamsal hatırlatma (araştırma turu 2026-07-29) — SAF hesap katmanı.
///
/// Kullanıcı araştırmasının bildirim bulgusu net: *"birden çok hatırlatma
/// bildirim yorgunluğu yaratıp kapatılıyor; jenerik hatırlatmalar görmezden
/// geliniyor; imkânsız saatteki hatırlatmalar suçluluk üretiyor."* Rakiplerin
/// tamamı kaba sabit-saat kullanıyor.
///
/// Buradaki yaklaşım bilinçli olarak **dayatma değil ÖNERİ**:
///   • Kullanıcının GERÇEKTEN kayıt girdiği saatlerden bir "aktif saat"
///     türetilir (cihazda, hiçbir yere gönderilmeden).
///   • Sonuç, hatırlatma saati seçerken tek dokunuşluk bir öneri olarak
///     sunulur. Bildirim saatini uygulama kendiliğinden DEĞİŞTİRMEZ —
///     kullanıcı sabit saat bekliyorsa onu bulur.
///   • Veri yetersizse öneri ÜRETİLMEZ (`null`). Üç kayıttan "senin saatin
///     şu" demek, tam da avladığımız uydurma-içgörü sınıfı olurdu.
///
/// Katman kuralı: `lib/domain` saf kalır — Hive/Drift import etmez, girdi
/// olarak yalnız zaman damgası listesi alır.
class ActiveHourEstimator {
  const ActiveHourEstimator._();

  /// Öneri üretmek için gereken en az kayıt sayısı. Altında `null` döner.
  static const int minimumSamples = 12;

  /// [timestamps] içindeki saatlerin en yoğunlaştığı 3 saatlik pencerenin
  /// ORTA saati; yetersiz/dağınık veride `null`.
  ///
  /// Neden pencere: tek bir saate bakmak (mod) 08:59 ile 09:01 girişlerini
  /// farklı kovalara atıyor. Dairesel 3 saatlik pencere gerçek alışkanlık
  /// bandını yakalar ve gece yarısını da doğru sarar (23-00-01).
  ///
  /// Neden eşik: en yoğun pencere tüm kayıtların en az [_dominanceRatio]'unu
  /// içermiyorsa kullanıcının belirgin bir saati YOKTUR; öneri üretmek
  /// uydurma olur.
  static int? estimateHour(List<DateTime> timestamps) {
    if (timestamps.length < minimumSamples) return null;

    final counts = List<int>.filled(24, 0);
    for (final t in timestamps) {
      counts[t.hour]++;
    }

    var bestCenter = 0;
    var bestWindow = -1;
    var bestCenterCount = -1;
    for (var h = 0; h < 24; h++) {
      final window =
          counts[(h + 23) % 24] + counts[h] + counts[(h + 1) % 24];
      // Eşit pencerelerde MERKEZİN kendi yoğunluğu belirler. Bu olmadan,
      // tüm kayıtları saat 07'de olan kullanıcıya 06:00 öneriliyordu:
      // 06-07-08 ve 07-08-09 pencereleri eşit çıkıp ilki kazanıyordu
      // (testin yakaladığı gerçek kusur).
      if (window > bestWindow ||
          (window == bestWindow && counts[h] > bestCenterCount)) {
        bestWindow = window;
        bestCenter = h;
        bestCenterCount = counts[h];
      }
    }

    if (bestWindow / timestamps.length < _dominanceRatio) return null;
    return bestCenter;
  }

  /// Yoğun pencerenin toplam kayıtların en az bu kadarını içermesi gerekir.
  /// 3/24 saat = %12.5 rastgele beklenti; %30 belirgin bir bandı gösterir.
  static const double _dominanceRatio = 0.30;

  /// `HH:mm` biçiminde öneri — hatırlatma alanının beklediği format.
  /// Dakika bilinçli olarak 00: dakika hassasiyeti iddia etmiyoruz.
  static String? suggestReminderTime(List<DateTime> timestamps) {
    final hour = estimateHour(timestamps);
    if (hour == null) return null;
    return '${hour.toString().padLeft(2, '0')}:00';
  }
}
