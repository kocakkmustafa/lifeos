/// LifeOS v2 "beyin" — korelasyon adayı motoru (alanlar-arası içgörü).
///
/// SAF Dart: yalnız dart:core + dart:math. İki eşleşik günlük seri arasında
/// DÜRÜST bir Pearson korelasyon adayı üretir. Bu motor ASLA nedensellik
/// iddia etmez; yalnızca "birlikte hareket etme" sinyali verir. Üretilen note
/// her zaman "korelasyon ≠ nedensellik" uyarısını taşır.
///
/// Tipik kullanım: su tüketimi ↔ uyku saati, adım ↔ ruh hali gibi iki ölçüm
/// hücresinin (measurement) günlük serileri verilir; çıktı zayıf/aday/güçlü
/// olarak sınıflanır ve AI-çıkarım kenarı (EdgeType.inferred) için sinyal olur.
library;

import 'dart:math' as math;

/// Korelasyon adayının gücü.
enum CorrelationVerdict {
  /// |r| ≥ 0.85 — güçlü birlikte hareket (yine de nedensellik DEĞİL).
  strong,

  /// 0.6 ≤ |r| < 0.85 — incelemeye değer aday.
  candidate,

  /// |r| < 0.6 — anlamlı birlikte hareket yok.
  weak,

  /// Yetersiz/uyumsuz veri — karar verilemez (r=0).
  insufficient,
}

/// Pearson korelasyon adayı sonucu (değişmez).
class CorrelationResult {
  /// Pearson korelasyon katsayısı (-1..1). insufficient'te 0.
  final double r;

  /// Eşleşik gözlem sayısı (örneklem büyüklüğü).
  final int n;

  final CorrelationVerdict verdict;

  /// Türkçe, dürüst açıklama — "korelasyon ≠ nedensellik" uyarısı içerir.
  final String note;

  const CorrelationResult({
    required this.r,
    required this.n,
    required this.verdict,
    required this.note,
  });
}

/// İki eşleşik günlük seri arasında Pearson korelasyon adayı hesaplar.
///
/// [xs] ve [ys] aynı uzunlukta ve gün-gün hizalanmış olmalıdır (i. eleman
/// aynı güne aittir). Uzunluklar farklıysa veya n < [minN] ise sonuç
/// CorrelationVerdict.insufficient (r=0) olur. Serilerden birinin standart
/// sapması 0 ise (tüm değerler sabit) korelasyon tanımsızdır → insufficient.
///
/// Eşik kuralı: |r| ≥ 0.85 → strong; 0.6 ≤ |r| < 0.85 → candidate;
/// |r| < 0.6 → weak.
///
/// Bu sonuç bir NEDENSELLİK kanıtı DEĞİLDİR; yalnızca birlikte hareket
/// sinyalidir. İçgörü olarak sunulurken daima bu sınır vurgulanmalıdır.
CorrelationResult pearson(List<double> xs, List<double> ys, {int minN = 5}) {
  // Uyumsuz uzunluk → karar verilemez.
  if (xs.length != ys.length) {
    return const CorrelationResult(
      r: 0,
      n: 0,
      verdict: CorrelationVerdict.insufficient,
      note:
          'Seriler farklı uzunlukta; eşleşik gün yok, korelasyon '
          'hesaplanamaz. Not: korelasyon ≠ nedensellik.',
    );
  }

  final n = xs.length;

  // Çok az gözlem → istatistiksel olarak güvenilmez.
  if (n < minN) {
    return CorrelationResult(
      r: 0,
      n: n,
      verdict: CorrelationVerdict.insufficient,
      note:
          'Yetersiz veri: $n gözlem (en az $minN gerekli). Korelasyon '
          'adayı üretmek için daha çok eşleşik gün gerekiyor. '
          'Not: korelasyon ≠ nedensellik.',
    );
  }

  // Ortalamalar.
  var sumX = 0.0;
  var sumY = 0.0;
  for (var i = 0; i < n; i++) {
    sumX += xs[i];
    sumY += ys[i];
  }
  final meanX = sumX / n;
  final meanY = sumY / n;

  // Kovaryans payı + her serinin kareler toplamı (std-sapma için).
  var covSum = 0.0;
  var varXSum = 0.0;
  var varYSum = 0.0;
  for (var i = 0; i < n; i++) {
    final dx = xs[i] - meanX;
    final dy = ys[i] - meanY;
    covSum += dx * dy;
    varXSum += dx * dx;
    varYSum += dy * dy;
  }

  // Bir seri sabitse (std-sapma 0) Pearson tanımsız → karar verilemez.
  if (varXSum == 0 || varYSum == 0) {
    return CorrelationResult(
      r: 0,
      n: n,
      verdict: CorrelationVerdict.insufficient,
      note:
          'Serilerden biri sabit (değişim yok); korelasyon tanımsız. '
          'Not: korelasyon ≠ nedensellik.',
    );
  }

  // Pearson r = cov / (sx * sy). n'ler sadeleştiği için kareler toplamı
  // doğrudan kullanılabilir.
  var r = covSum / math.sqrt(varXSum * varYSum);

  // Kayan nokta hatalarına karşı [-1, 1] aralığına sıkıştır.
  if (r > 1.0) r = 1.0;
  if (r < -1.0) r = -1.0;

  final absR = r.abs();
  final CorrelationVerdict verdict;
  final String strength;
  if (absR >= 0.85) {
    verdict = CorrelationVerdict.strong;
    strength = 'güçlü';
  } else if (absR >= 0.6) {
    verdict = CorrelationVerdict.candidate;
    strength = 'aday düzeyinde';
  } else {
    verdict = CorrelationVerdict.weak;
    strength = 'zayıf';
  }

  final direction = r >= 0 ? 'aynı yönde' : 'ters yönde';
  final rStr = r.toStringAsFixed(2);

  return CorrelationResult(
    r: r,
    n: n,
    verdict: verdict,
    note:
        'İki seri $direction $strength birlikte hareket ediyor '
        '(r=$rStr, n=$n). Bu yalnızca bir ipucudur; '
        'korelasyon ≠ nedensellik.',
  );
}

/// Pearson r için %95 güven aralığı (Fisher z dönüşümü). n ≤ 3 için aralık
/// tanımsızdır → null. |r| = 1 sonsuz z verir; uçlar sıkıştırılır.
///
/// İçgörü motoru bunu "dürüstlük kapısı" olarak kullanır: aralık 0'ı
/// kesiyorsa yön bile belirsizdir ve örüntü aday sayılmaz.
({double low, double high})? fisherInterval95(double r, int n) {
  if (n <= 3 || !r.isFinite) return null;
  final clamped = r.clamp(-0.999999, 0.999999).toDouble();
  final z = 0.5 * math.log((1 + clamped) / (1 - clamped));
  final se = 1 / math.sqrt(n - 3);
  double back(double v) {
    final e = math.exp(2 * v);
    return (e - 1) / (e + 1);
  }

  return (low: back(z - 1.96 * se), high: back(z + 1.96 * se));
}

/// Aralık 0'ı dışarıda bırakıyorsa (yön belirli) true.
bool intervalExcludesZero(({double low, double high})? ci) =>
    ci != null && (ci.low > 0 || ci.high < 0);
