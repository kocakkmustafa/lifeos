/// LifeOS v2 "beyin" — additive ramp goal (HeartSteps-tarzı adaptif hedef).
///
/// SAF Dart: yalnız dart:core + dart:math kullanılır, hiçbir data/Drift/impl
/// importu YOK (architecture_check uyumlu). Motor deterministiktir: aynı girdi
/// her zaman aynı [RampDecision] üretir.
///
/// Fikir: günlük bir hedefi (ör. aktif dakika) kullanıcı tutturdukça kademeli
/// artırırız (advance). Kaçırınca körlemesine düşürmek yerine son performansın
/// alt-orta persentiline çekeriz (percentileFloor) ya da hiç veri yoksa olduğu
/// yerde tutarız (hold). Sürekli kaçırma (stagnasyon) olursa hedefi parçalamak
/// gerektiğini işaret ederiz (breakdown → graded-task üretimi UI/üst katmanda).
library;

import 'dart:math' as math;

/// Adaptif hedef motorunun verebileceği kararlar.
enum RampAction {
  /// Başarı: hedefi bir adım artır (cap'e kadar).
  advance,

  /// Veri yok ve kaçırıldı: hedefi olduğu yerde tut.
  hold,

  /// Kaçırıldı ama geçmiş veri var: hedefi son performansın persentil tabanına çek.
  percentileFloor,

  /// Sürekli kaçırma: hedef fazla yüksek, parçalanması (graded-task) gerekiyor.
  breakdown,
}

/// Motorun tek adımlık çıktısı: yeni hedef + alınan aksiyon + Türkçe gerekçe.
class RampDecision {
  /// Bir sonraki dönem için önerilen hedef değeri.
  final double target;

  /// Bu hedefe nasıl varıldığını anlatan aksiyon.
  final RampAction action;

  /// İnsan-okur Türkçe açıklama (UI'da gösterilebilir / loglanabilir).
  final String note;

  const RampDecision({
    required this.target,
    required this.action,
    required this.note,
  });
}

/// Bir sonraki hedefi hesaplar (deterministik).
///
/// Parametreler:
/// - [current]: mevcut (bu döneme ait) hedef değeri.
/// - [achieved]: kullanıcı bu dönemki hedefi tutturdu mu?
/// - [cap]: hedefin asla aşamayacağı üst tavan (güvenli üst sınır).
/// - [step]: başarıda eklenecek artış miktarı (varsayılan 20).
/// - [recent]: son dönemlerin gerçekleşen değerleri (persentil tabanı için).
/// - [stagnationCount]: arka arkaya kaç dönemdir kaçırıldığı.
///
/// Karar mantığı (öncelik sırasıyla):
/// 1. [achieved] == true → `target = min(current + step, cap)`, aksiyon advance.
///    (cap'e ulaşıldıysa cap'te sabitlenir.)
/// 2. [achieved] == false & [stagnationCount] >= 2 → aksiyon breakdown,
///    `target = current` (hedef değişmez; parçalama üst katmanda yapılır).
/// 3. [achieved] == false & [recent] boş değil → `target` = recent'in ~60.
///    persentili (sıralı liste üzerinde ceil index), aksiyon percentileFloor.
/// 4. [achieved] == false & [recent] boş → `target = current`, aksiyon hold.
RampDecision nextTarget({
  required double current,
  required bool achieved,
  required double cap,
  double step = 20,
  List<double> recent = const [],
  int stagnationCount = 0,
}) {
  // 1) Başarı → ilerle (cap ile sınırlı).
  if (achieved) {
    final raw = current + step;
    final next = math.min(raw, cap);
    if (next >= cap && raw >= cap) {
      // Tavana ulaşıldı/aşıldı: cap'te sabitle.
      return RampDecision(
        target: cap,
        action: RampAction.advance,
        note:
            'Hedef tutturuldu; üst tavana (${_fmt(cap)}) ulaşıldı, burada sabitleniyor.',
      );
    }
    return RampDecision(
      target: next,
      action: RampAction.advance,
      note:
          'Hedef tutturuldu; ${_fmt(step)} artırılarak ${_fmt(next)} yapıldı.',
    );
  }

  // 2) Kaçırıldı + sürekli stagnasyon → parçala.
  if (stagnationCount >= 2) {
    return RampDecision(
      target: current,
      action: RampAction.breakdown,
      note:
          'Hedef $stagnationCount dönemdir kaçırıldı; çok yüksek görünüyor, '
          'parçalanması (graded-task) gerekiyor. Hedef ${_fmt(current)} korundu.',
    );
  }

  // 3) Kaçırıldı + geçmiş veri var → persentil tabanına çek (~60. persentil).
  if (recent.isNotEmpty) {
    final floor = _percentile(recent, 60);
    return RampDecision(
      target: floor,
      action: RampAction.percentileFloor,
      note:
          'Hedef kaçırıldı; son ${recent.length} dönemin 60. persentil tabanına '
          '(${_fmt(floor)}) çekildi.',
    );
  }

  // 4) Kaçırıldı + veri yok → olduğun yerde tut.
  return RampDecision(
    target: current,
    action: RampAction.hold,
    note:
        'Hedef kaçırıldı; karşılaştırılacak geçmiş veri yok, ${_fmt(current)} '
        'olduğu yerde tutuluyor.',
  );
}

/// [values] içindeki [p]. persentili döndürür (0..100).
///
/// Yöntem: değerler artan sıraya konur; ceil-index seçimi yapılır
/// (rank = ceil(p/100 * n), 1..n aralığına kırpılır, 0-tabanlı indekse çevrilir).
/// Boş liste 0 döner (çağıran taraf zaten boş-değil kontrolü yapıyor).
double _percentile(List<double> values, double p) {
  if (values.isEmpty) return 0;
  final sorted = List<double>.of(values)..sort();
  final n = sorted.length;
  // 1-tabanlı rank; en az 1, en çok n.
  var rank = (p / 100 * n).ceil();
  if (rank < 1) rank = 1;
  if (rank > n) rank = n;
  return sorted[rank - 1];
}

/// Sayıyı kısa, okunur biçimde yazar (tam sayıysa ondalıksız).
String _fmt(double v) {
  if (v == v.roundToDouble()) return v.toStringAsFixed(0);
  return v.toStringAsFixed(1);
}
