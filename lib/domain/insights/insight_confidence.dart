/// LIFE-106 — içgörü güven düzeyi çekirdeği (Spearman + gecikme + BH-FDR).
///
/// SAF Dart: yalnız dart:core + dart:math. Rust eşi: `rust/crate/src/insights/`.
/// İkisi `test/fixtures/insights/confidence_vectors.json` ile birebir eşit
/// çıkmak zorundadır (ρ için mutlak tolerans 1e-9; p ve q için GÖRELİ tolerans:
/// |a−b| ≤ 1e-9·max(|a|,|b|) + 1e-300 — p kuyrukta 1e-30 gibi değerlere iner,
/// orada mutlak 1e-9 her yanlış değeri geçirirdi; n, durum, güven düzeyi ve
/// işaret uyuşmazlığı birebir). Bu hesap YALNIZ bir ilişkinin ne kadar
/// güvenilir göründüğünü söyler; nedensellik iddia etmez ("ilişki, neden değil").
///
/// Kurallar (Rust ile aynı; tek doğruluk kaynağı bu sabitler ve açıklamalar):
/// - İki seri yerel gün anahtarıyla (`YYYY-MM-DD`) hizalanır. Gecikme
///   L ∈ {0,…,7}: x'in günü d ile y'nin günü d+L eşleşir; yalnız iki
///   seride de gözlem olan günler sayılır (n = eşleşen gün sayısı).
/// - n < [kMinConfidenceDays] → "yetersiz veri": ρ/p/q/güven YOK, yalnız n.
/// - Eşleşen serilerden biri sabitse (sıralar eşit) ρ tanımsızdır →
///   [LagTestStatus.constantSeries]; NaN üretilmez, p/q YOK. (Düzey
///   `insufficient` kalır; sıralar ancak değerler sabitse sabittir, bu durumda
///   Pearson da tanımsızdır ve içgörü kartı hiç üretilmez → ekranda "yetersiz
///   veri" yanlış okuması oluşmaz.)
/// - ρ: bağlı değerlerde ortalama sıralar üzerinde Pearson.
/// - İşaret uyuşmazlığı: ham değerlerdeki Pearson r ile ρ'nun işareti zıtsa
///   (kart cümlesi/r Pearson'dan, güven Spearman'dan gelir) [LagTestResult.signConflict]
///   true olur ve düzey en çok "belirsiz" olur.
/// - p: t = ρ·sqrt((n−2)/(1−ρ²)), df = n−2, iki yönlü Student-t; |ρ| = 1 → p = 0.
/// - q: aynı taramadaki tüm durumu "ok" olan (çift × gecikme) testlerin
///   p'lerine Benjamini–Hochberg (monoton, ≤ 1). Yetersiz/sabit testler m'ye girmez.
/// - Düzey: q < 0.01 ve n ≥ 28 → yüksek; q < 0.05 → orta; q < 0.10 → düşük;
///   aksi belirsiz.
library;

import 'dart:math' as math;
import 'dart:typed_data';

/// Bir ilişkinin gösterilebilmesi için en az eşleşen gün (E7).
const int kMinConfidenceDays = 14;

/// "Yüksek" düzey için en az eşleşen gün.
const int kHighConfidenceDays = 28;

/// Düzey eşikleri (q, kesin küçüktür).
const double kHighConfidenceQ = 0.01;
const double kMediumConfidenceQ = 0.05;
const double kLowConfidenceQ = 0.10;

/// Taranan gecikmeler (gün): aynı gün + 7 güne kadar (LIFE-119).
const List<int> kInsightLags = <int>[0, 1, 2, 3, 4, 5, 6, 7];

enum InsightConfidence {
  insufficient('insufficient'),
  uncertain('uncertain'),
  low('low'),
  medium('medium'),
  high('high');

  const InsightConfidence(this.wireName);

  /// Ortak vektörlerdeki ad.
  final String wireName;
}

enum LagTestStatus {
  ok('ok'),
  insufficientDays('insufficient_days'),
  constantSeries('constant_series');

  const LagTestStatus(this.wireName);
  final String wireName;
}

/// Tek (çift × gecikme) testinin sonucu.
class LagTestResult {
  const LagTestResult({
    required this.n,
    required this.lag,
    required this.status,
    this.rho,
    this.p,
    this.q,
    this.level = InsightConfidence.insufficient,
    this.signConflict = false,
  });

  final int n;
  final int lag;
  final LagTestStatus status;
  final double? rho;
  final double? p;
  final double? q;
  final InsightConfidence level;

  /// Pearson r ile Spearman ρ zıt işaretli (aykırı değer etkisi şüphesi).
  final bool signConflict;

  LagTestResult _withQ(double q) {
    final base = classifyConfidence(q, n);
    return LagTestResult(
      n: n,
      lag: lag,
      status: status,
      rho: rho,
      p: p,
      q: q,
      level: signConflict ? InsightConfidence.uncertain : base,
      signConflict: signConflict,
    );
  }
}

/// Düzey sınıflandırması (yalnız durumu "ok" olan test için anlamlı).
InsightConfidence classifyConfidence(double q, int n) {
  if (q < kHighConfidenceQ && n >= kHighConfidenceDays) {
    return InsightConfidence.high;
  }
  if (q < kMediumConfidenceQ) return InsightConfidence.medium;
  if (q < kLowConfidenceQ) return InsightConfidence.low;
  return InsightConfidence.uncertain;
}

final RegExp _dayKeyShape = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// `YYYY-MM-DD` → takvim günü numarası (DST'den bağımsız); geçersizse null.
int? dayNumber(String key) {
  if (!_dayKeyShape.hasMatch(key)) return null;
  final y = int.parse(key.substring(0, 4));
  final m = int.parse(key.substring(5, 7));
  final d = int.parse(key.substring(8, 10));
  if (m < 1 || m > 12 || d < 1) return null;
  final leap = (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;
  const dim = <int>[31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
  final maxDay = (m == 2 && leap) ? 29 : dim[m - 1];
  if (d > maxDay) return null;
  // Howard Hinnant, days_from_civil.
  final yy = m <= 2 ? y - 1 : y;
  // Taban bölme (Rust div_euclid ile aynı): yy = -1 (yıl 0000, ay ≤ 2) için
  // `~/` sıfıra doğru keserdi.
  final era = (yy / 400).floor();
  final yoe = yy - era * 400;
  final doy = (153 * (m + (m > 2 ? -3 : 9)) + 2) ~/ 5 + d - 1;
  final doe = yoe * 365 + yoe ~/ 4 - yoe ~/ 100 + doy;
  return era * 146097 + doe - 719468;
}

/// Bağlı değerlere ortalama sıra verir (1 tabanlı).
///
/// L2-222: one sorted copy and one pass over groups of equal values (was: two
/// binary searches per value). A group at sorted places start..end gets
/// (start + end + 2) / 2, the same number the searches gave; equal means
/// `==`, so -0.0 and 0.0 tie as before.
List<double> averageRanks(List<double> values) {
  // NaN equals nothing, so it has no group; the scan never passes one (it
  // drops non-finite values), other callers keep the old searching rule.
  if (values.any((v) => v.isNaN)) return _averageRanksBySearch(values);
  final n = values.length;
  final sorted = Float64List.fromList(values)..sort();
  final rankOf = <double, double>{};
  var start = 0;
  while (start < n) {
    var end = start;
    final v = sorted[start];
    while (end + 1 < n && sorted[end + 1] == v) {
      end++;
    }
    rankOf[v] = (start + end + 2) / 2.0;
    start = end + 1;
  }
  return [for (final v in values) rankOf[v]!];
}

/// The earlier rule: two binary searches per value in a sorted copy.
List<double> _averageRanksBySearch(List<double> values) {
  final sorted = [...values]..sort();
  int bound(double v, bool inclusive) {
    var lo = 0;
    var hi = sorted.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      final s = sorted[mid];
      final goesLeft = inclusive ? s <= v : s < v;
      if (goesLeft) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return lo;
  }

  return [for (final v in values) (bound(v, false) + bound(v, true) + 1) / 2.0];
}

/// Spearman ρ (ortalama sıralar üzerinde Pearson). n < 2 ya da bir serinin
/// sıraları sabitse null (tanımsız). Sonuç [-1, 1]'e sıkıştırılır.
double? spearmanRho(List<double> xs, List<double> ys) {
  final n = xs.length;
  if (n != ys.length || n < 2) return null;
  final rx = averageRanks(xs);
  final ry = averageRanks(ys);
  var sx = 0.0;
  var sy = 0.0;
  for (var i = 0; i < n; i++) {
    sx += rx[i];
    sy += ry[i];
  }
  final mx = sx / n;
  final my = sy / n;
  var cov = 0.0;
  var vx = 0.0;
  var vy = 0.0;
  for (var i = 0; i < n; i++) {
    final dx = rx[i] - mx;
    final dy = ry[i] - my;
    cov += dx * dy;
    vx += dx * dx;
    vy += dy * dy;
  }
  if (vx == 0 || vy == 0) return null;
  final r = cov / math.sqrt(vx * vy);
  return r.clamp(-1.0, 1.0).toDouble();
}

/// Ham değerler üzerinde Pearson r; n < 2 ya da bir seri sabitse null.
double? pearsonR(List<double> xs, List<double> ys) {
  final n = xs.length;
  if (n != ys.length || n < 2) return null;
  var sx = 0.0;
  var sy = 0.0;
  for (var i = 0; i < n; i++) {
    sx += xs[i];
    sy += ys[i];
  }
  final mx = sx / n;
  final my = sy / n;
  var cov = 0.0;
  var vx = 0.0;
  var vy = 0.0;
  for (var i = 0; i < n; i++) {
    final dx = xs[i] - mx;
    final dy = ys[i] - my;
    cov += dx * dy;
    vx += dx * dx;
    vy += dy * dy;
  }
  if (vx == 0 || vy == 0) return null;
  return (cov / math.sqrt(vx * vy)).clamp(-1.0, 1.0).toDouble();
}

/// ln Γ(z), z ≥ 0.5 (Lanczos, g = 7, 9 katsayı).
double _lnGamma(double z) {
  const c = <double>[
    0.99999999999980993,
    676.5203681218851,
    -1259.1392167224028,
    771.32342877765313,
    -176.61502916214059,
    12.507343278686905,
    -0.13857109526572012,
    9.9843695780195716e-6,
    1.5056327351493116e-7,
  ];
  final zz = z - 1;
  var a = c[0];
  final t = zz + 7.5;
  for (var i = 1; i < 9; i++) {
    a += c[i] / (zz + i);
  }
  return 0.5 * math.log(2 * math.pi) +
      (zz + 0.5) * math.log(t) -
      t +
      math.log(a);
}

/// Sürekli kesir (değiştirilmiş Lentz) — düzenli tamamlanmamış beta için.
double _betaContinuedFraction(double x, double a, double b) {
  const maxIter = 1000;
  // Numerical Recipes betacf ile uyumlu: eps makine epsilon'u düzeyinde (2,2e-16
  // üstü; 1e-16 altı yalnız del == 1 ile sağlanırdı), tiny 1e-300 (NR FPMIN 1e-30'dan küçük; sonuç değişmez).
  const eps = 1e-15;
  const tiny = 1e-300;
  final qab = a + b;
  final qap = a + 1;
  final qam = a - 1;
  var c = 1.0;
  var d = 1 - qab * x / qap;
  if (d.abs() < tiny) d = tiny;
  d = 1 / d;
  var h = d;
  for (var m = 1; m <= maxIter; m++) {
    final m2 = 2 * m;
    var aa = m * (b - m) * x / ((qam + m2) * (a + m2));
    d = 1 + aa * d;
    if (d.abs() < tiny) d = tiny;
    c = 1 + aa / c;
    if (c.abs() < tiny) c = tiny;
    d = 1 / d;
    h *= d * c;
    aa = -(a + m) * (qab + m) * x / ((a + m2) * (qap + m2));
    d = 1 + aa * d;
    if (d.abs() < tiny) d = tiny;
    c = 1 + aa / c;
    if (c.abs() < tiny) c = tiny;
    d = 1 / d;
    final del = d * c;
    h *= del;
    if ((del - 1).abs() < eps) break;
  }
  return h;
}

/// Düzenli tamamlanmamış beta I_x(a, b), a,b > 0.
double regularizedIncompleteBeta(double x, double a, double b) {
  if (x <= 0) return 0;
  if (x >= 1) return 1;
  final lnBeta = _lnGamma(a + b) - _lnGamma(a) - _lnGamma(b);
  final bt = math.exp(lnBeta + a * math.log(x) + b * math.log(1 - x));
  if (x < (a + 1) / (a + b + 2)) {
    return bt * _betaContinuedFraction(x, a, b) / a;
  }
  return 1 - bt * _betaContinuedFraction(1 - x, b, a) / b;
}

/// İki yönlü Student-t p değeri: P(|T| ≥ |t|), df ≥ 1.
double studentTTwoSidedP(double t, int df) {
  final d = df.toDouble();
  final x = d / (d + t * t);
  final p = regularizedIncompleteBeta(x, d / 2, 0.5);
  return p.clamp(0.0, 1.0).toDouble();
}

/// Spearman ρ için iki yönlü p (t yaklaşımı). n ≥ 3 beklenir; |ρ| = 1 → 0.
double spearmanP(double rho, int n) {
  if (rho.abs() >= 1) return 0;
  final df = n - 2;
  final t = rho * math.sqrt(df / (1 - rho * rho));
  return studentTTwoSidedP(t, df);
}

/// Benjamini–Hochberg q değerleri (girdi sırasıyla). Monoton, ≤ 1.
List<double> benjaminiHochberg(List<double> pValues) {
  final m = pValues.length;
  final order = List<int>.generate(m, (i) => i)
    ..sort((i, j) {
      final c = pValues[i].compareTo(pValues[j]);
      return c != 0 ? c : i.compareTo(j);
    });
  final q = List<double>.filled(m, 0);
  var running = 1.0;
  for (var rank = m; rank >= 1; rank--) {
    final idx = order[rank - 1];
    final adj = pValues[idx] * m / rank;
    if (adj < running) running = adj;
    q[idx] = running;
  }
  return q;
}

/// L2-222: a daily series with its day keys read once (`YYYY-MM-DD` →
/// [dayNumber]); keys that are not a valid day are left out. A scan reads
/// every series in many tests, so the keys are not parsed again per test.
class DaySeries {
  DaySeries._(this.days, this.values, this.keys, this._byDay);

  factory DaySeries.of(Map<String, double> series) {
    final entries = <(int, double, String)>[];
    series.forEach((k, v) {
      final d = dayNumber(k);
      if (d != null) entries.add((d, v, k));
    });
    entries.sort((a, b) => a.$1.compareTo(b.$1));
    return DaySeries._(
      [for (final e in entries) e.$1],
      [for (final e in entries) e.$2],
      [for (final e in entries) e.$3],
      {for (final e in entries) e.$1: e.$2},
    );
  }

  /// Day numbers, ascending.
  final List<int> days;

  /// Values in the order of [days] (also non-finite ones, as recorded).
  final List<double> values;

  /// The original day keys in the order of [days].
  final List<String> keys;

  final Map<int, double> _byDay;

  /// The value of day number [day], or null without a record.
  double? at(int day) => _byDay[day];
}

/// x(gün d) ↔ y(gün d + [lag]) testi. q ve düzey [applyFdr] ile dolar.
LagTestResult assessLag(
  Map<String, double> x,
  Map<String, double> y,
  int lag,
) => assessLagDays(DaySeries.of(x), DaySeries.of(y), lag);

/// [assessLag] on series whose day keys are already read ([DaySeries]).
LagTestResult assessLagDays(DaySeries x, DaySeries y, int lag) {
  final xs = <double>[];
  final ys = <double>[];
  for (var i = 0; i < x.days.length; i++) {
    final xv = x.values[i];
    if (!xv.isFinite) continue;
    final yv = y.at(x.days[i] + lag);
    if (yv == null || !yv.isFinite) continue;
    xs.add(xv);
    ys.add(yv);
  }
  final n = xs.length;
  if (n < kMinConfidenceDays) {
    return LagTestResult(
      n: n,
      lag: lag,
      status: LagTestStatus.insufficientDays,
    );
  }
  final rho = spearmanRho(xs, ys);
  if (rho == null) {
    return LagTestResult(n: n, lag: lag, status: LagTestStatus.constantSeries);
  }
  final pr = pearsonR(xs, ys);
  final conflict = pr != null && ((pr > 0 && rho < 0) || (pr < 0 && rho > 0));
  return LagTestResult(
    n: n,
    lag: lag,
    status: LagTestStatus.ok,
    rho: rho,
    p: spearmanP(rho, n),
    signConflict: conflict,
  );
}

/// Aynı taramadaki testlere BH-FDR uygular; yeni liste döner (girdi sırası).
List<LagTestResult> applyFdr(List<LagTestResult> tests) {
  final okIdx = <int>[
    for (var i = 0; i < tests.length; i++)
      if (tests[i].status == LagTestStatus.ok) i,
  ];
  final qs = benjaminiHochberg([for (final i in okIdx) tests[i].p!]);
  final out = [...tests];
  for (var k = 0; k < okIdx.length; k++) {
    out[okIdx[k]] = tests[okIdx[k]]._withQ(qs[k]);
  }
  return out;
}

/// The tests of one scan over [series], BH-FDR over all of them: every pair
/// i != j (x = series i, y = series j) with every lag; at lag 0 a pair is
/// tested once (i < j). In the order of these loops.
typedef ConfidenceFamily =
    List<LagTestResult> Function(List<DaySeries> series, List<int> lags);

/// The [ConfidenceFamily] of this file. Rust twin: `confidence_family_days`.
List<LagTestResult> confidenceFamilyOf(List<DaySeries> series, List<int> lags) {
  final tests = <LagTestResult>[];
  for (var i = 0; i < series.length; i++) {
    for (var j = 0; j < series.length; j++) {
      if (i == j) continue;
      for (final lag in lags) {
        if (lag == 0 && i > j) continue;
        tests.add(assessLagDays(series[i], series[j], lag));
      }
    }
  }
  return applyFdr(tests);
}

/// [InsightConfidence.high] düzeyinin sayısal ağırlığı.
const double kHighConfidenceWeight = 0.9;

/// [InsightConfidence.medium] düzeyinin sayısal ağırlığı.
const double kMediumConfidenceWeight = 0.75;

/// [InsightConfidence.low] düzeyinin sayısal ağırlığı.
const double kLowConfidenceWeight = 0.6;

/// LIFE-106 düzeyinin sayısal ağırlığı; kenar ve hafıza olgusunun ortak
/// eşlemesi. null = ilişki FDR + gecikme kapısından geçmedi.
double? confidenceWeight(LagTestResult? result) {
  if (result == null || result.status != LagTestStatus.ok) return null;
  return switch (result.level) {
    InsightConfidence.high => kHighConfidenceWeight,
    InsightConfidence.medium => kMediumConfidenceWeight,
    InsightConfidence.low => kLowConfidenceWeight,
    InsightConfidence.uncertain || InsightConfidence.insufficient => null,
  };
}
