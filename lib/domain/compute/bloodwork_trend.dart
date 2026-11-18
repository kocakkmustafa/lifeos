/// LifeOS v2 "beyin" — Kan tahlili trend motoru (deterministik, saf Dart).
///
/// SAF domain katmanı: yalnız `dart:core` kullanılır (architecture_check
/// uyumlu). Hiçbir data/Drift/impl/flutter importu YOK.
///
/// Amaç: bir marker için zaman içindeki gerçek kayıtlardan (a) tarihe göre
/// artan sıralı bir seri, (b) basit bir yön (rising/falling/stable) ve
/// (c) KESİNLİKLE non-diagnostic bir "doktora danış" bayrağı üretmek. Bu
/// motor asla tanı koymaz, hastalık adı önermez; yalnızca kullanıcının kendi
/// verisinin kendi referans aralığına göre örüntüsünü özetler.
library;

/// Tek bir marker ölçümü — tarih + değer.
class MarkerPoint {
  final DateTime date;
  final double value;

  const MarkerPoint({required this.date, required this.value});
}

/// Bir markerin ham kayıtlarından, tarihe göre ARTAN sıralı seriyi üretir.
///
/// [entries]: her biri en az `markerId` (String) ve `value` (num) ve `date`
/// (ISO-8601 String) anahtarlarını taşıyan ham kayıt map'leri — ekranların
/// gerçek veri kaynağı olan `bloodworkEntriesProvider` /
/// `HealthWriteRepository.getBloodworkEntries()` çıktısıyla birebir aynı
/// şekil (bkz. `bloodwork_screen.dart`). Opsiyonel `savedAt` (ISO-8601
/// String) alanı, aynı takvim gününe düşen birden fazla kayıt arasında
/// hangisinin "son kaydedilen" olduğunu belirlemek için kullanılır.
///
/// [markerId]: hedef marker'ın katalog kimliği (`BloodMarker.id`) — eşleme
/// KESİNLİKLE tam eşitlik ile yapılır (bkz. `bloodwork_screen.dart`:
/// `m.id == markerId`); isim/kısaltma üzerinden bulanık eşleme YOK.
///
/// Aynı takvim gününe (yıl-ay-gün) birden fazla kayıt düşerse: `savedAt`
/// alanı ikisinde de varsa daha yeni olan kazanır; aksi halde (biri veya
/// ikisi eksikse) [entries] listesinde DAHA SONRA gelen kayıt kazanır — yani
/// "son kaydedilen" varsayılan olarak listedeki son kayıttır. `markerId`,
/// `value` veya `date` alanı eksik/parse edilemez olan satırlar sessizce
/// atlanır (uydurma veri üretmek yerine).
List<MarkerPoint> markerSeries(
  List<Map<String, dynamic>> entries, {
  required String markerId,
}) {
  final byDay = <String, ({DateTime date, double value, DateTime? savedAt})>{};

  for (final raw in entries) {
    if (raw['markerId'] != markerId) continue;
    final rawValue = raw['value'];
    if (rawValue is! num) continue;
    final dateStr = raw['date'];
    if (dateStr is! String) continue;
    final date = DateTime.tryParse(dateStr);
    if (date == null) continue;

    DateTime? savedAt;
    final savedAtRaw = raw['savedAt'];
    if (savedAtRaw is String) {
      savedAt = DateTime.tryParse(savedAtRaw);
    }

    final dayKey = '${date.year}-${date.month}-${date.day}';
    final existing = byDay[dayKey];

    bool shouldReplace;
    if (existing == null) {
      shouldReplace = true;
    } else if (savedAt != null && existing.savedAt != null) {
      shouldReplace = !savedAt.isBefore(existing.savedAt!);
    } else {
      // savedAt karşılaştırılamıyor (biri ya da ikisi eksik) → listede daha
      // sonra gelen kayıt "son kaydedilen" sayılır.
      shouldReplace = true;
    }

    if (shouldReplace) {
      byDay[dayKey] = (
        date: date,
        value: rawValue.toDouble(),
        savedAt: savedAt,
      );
    }
  }

  final points =
      byDay.values
          .map((e) => MarkerPoint(date: e.date, value: e.value))
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));
  return points;
}

/// KESİNLİKLE non-diagnostic bir "doktora danış" bayrağı.
///
/// Bu enum ASLA bir hastalık/tanı adı taşımaz — yalnızca kullanıcının kendi
/// referans aralığına göre örüntüsünü bayraklar.
enum ConsultFlag { none, persistentOutOfRange, severeOutOfRange }

/// [series] ve referans aralığından (`refLow`/`refHigh`) [ConsultFlag]
/// hesaplar. Bu fonksiyon ASLA bir hastalık/tanı adı üretmez; yalnızca
/// kullanıcının kendi referans aralığına göre örüntüsünü bayraklar.
///
/// Kurallar (sırayla değerlendirilir):
/// - [refLow] veya [refHigh] `null` ise değerlendirme yapılamaz → `none`.
/// - [series] boşsa → `none`.
/// - `severeOutOfRange`: SON değer, referans aralığının GENİŞLİĞİNİN
///   (`refHigh - refLow`) en az %50'si kadar aralığın dışındaysa (tek testte
///   bile) — üst sınırın üstünde ya da alt sınırın altında.
/// - `persistentOutOfRange`: [series] en az 2 nokta içeriyorsa VE SON İKİ
///   değer de AYNI YÖNDE (ikisi de düşük YA DA ikisi de yüksek) referans
///   aralığının dışındaysa.
/// - Aksi HER durumda (sağlıklı, tek-sınır-dışı, karışık yön, vb.) `none` —
///   alarm yorgunluğuna ve tanı imasına yol açmamak için, sağlıklı veya
///   tek-sınır-dışı bir değerde doktor önerisi ÜRETİLMEZ.
ConsultFlag consultFlag({
  required List<MarkerPoint> series,
  required double? refLow,
  required double? refHigh,
}) {
  if (refLow == null || refHigh == null) return ConsultFlag.none;
  if (series.isEmpty) return ConsultFlag.none;

  final span = refHigh - refLow;
  final last = series.last.value;
  final lastOutHigh = last > refHigh;
  final lastOutLow = last < refLow;

  if (span > 0 && (lastOutHigh || lastOutLow)) {
    final distance = lastOutHigh ? last - refHigh : refLow - last;
    if (distance >= span * 0.5) {
      return ConsultFlag.severeOutOfRange;
    }
  }

  if (series.length >= 2 && (lastOutHigh || lastOutLow)) {
    final prev = series[series.length - 2].value;
    final prevOutHigh = prev > refHigh;
    final prevOutLow = prev < refLow;
    if ((lastOutHigh && prevOutHigh) || (lastOutLow && prevOutLow)) {
      return ConsultFlag.persistentOutOfRange;
    }
  }

  return ConsultFlag.none;
}

/// Basit yön özeti — ASLA bir yorum/tavsiye taşımaz, yalnızca son verilerin
/// aritmetik eğilimini gösterir.
enum TrendDirection { rising, falling, stable }

/// Son EN FAZLA 3 noktanın basit eğimine göre [TrendDirection] belirler.
///
/// [series] 3'ten AZ nokta içeriyorsa (0, 1 ya da 2 nokta) güvenilir bir eğim
/// için yeterli veri yoktur → her zaman `stable` döner. 3 veya daha fazla
/// nokta varsa, son 3 noktanın ilki ile sonuncusu arasındaki fark
/// değerlendirilir.
///
/// Eşik: referans aralığının genişliğinin (`refHigh - refLow`) %5'i — bundan
/// küçük değişimler gürültü sayılır ve `stable` döner. [refLow]/[refHigh]
/// `null` ya da geçersizse (aralık yoksa) güvenilir bir eşik kurulamaz →
/// `stable` döner (yön iddia edilmez).
TrendDirection trendDirection({
  required List<MarkerPoint> series,
  required double? refLow,
  required double? refHigh,
}) {
  if (series.length < 3) return TrendDirection.stable;
  if (refLow == null || refHigh == null || refHigh <= refLow) {
    return TrendDirection.stable;
  }

  final window = series.sublist(series.length - 3);
  final delta = window.last.value - window.first.value;
  final threshold = (refHigh - refLow) * 0.05;

  if (delta > threshold) return TrendDirection.rising;
  if (delta < -threshold) return TrendDirection.falling;
  return TrendDirection.stable;
}
