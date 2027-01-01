import 'package:meta/meta.dart' show visibleForTesting;
import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/brain/domain/insight_series_source.dart';

/// İki metrik arasında bulunan, dürüstçe derecelenmiş alanlar-arası içgörü.
/// ASLA nedensellik iddia etmez — yalnız "olası örüntü" + gözlem sayısı.
class CrossMetricInsight {
  final String metricA;
  final String metricB;
  final double r;
  final int n;
  final CorrelationVerdict verdict;

  /// Motor-içi açıklama (Edge.rationale gibi dahili kayıtlar için).
  /// UI bunu RENDER ETMEZ — görünür metin widget katmanında l10n ile kurulur
  /// (servisler görünür-metin döndürmez kuralı).
  final String note;

  /// Korelasyonun dayandığı ortak-gün penceresi (ilk/son gün). "Kaynak göster"
  /// şeffaflığının parçası; commonDays boşsa null.
  final DateTime? firstDay;
  final DateTime? lastDay;

  /// 0 = aynı gün; N (1–7) = [metricA] N gün ÖNCEKİ günün değeri, [metricB] o günün.
  final int lagDays;

  /// %95 güven aralığı (Fisher z); [BrainInsightService.scanV2] doldurur.
  final double? ciLow;
  final double? ciHigh;

  /// Sade açıklama (medyan bölmesi): [metricA] medyanın üstünde/altındayken
  /// [metricB]'nin ortalaması ve gün sayıları. Bölme kurulamazsa null.
  final double? meanBWhenAHigh;
  final double? meanBWhenALow;
  final int? highDays;
  final int? lowDays;

  /// Bir ucu finans, diğeri finans dışı (tasarım: finans × sağlık öne çıkar).
  final bool crossesFinance;

  /// LIFE-106: Spearman + BH-FDR güven sonucu (n = veri günü sayısı). Taramadaki
  /// tüm (çift × gecikme) testlerine göre düzeltilmiştir; null = hesaplanmadı.
  final LagTestResult? confidence;

  /// Güven çekirdeği "yetersiz veri" (n < [kMinConfidenceDays]) dediyse true:
  /// ekran güçlü ilişki iddiası kurmaz, yalnız "yetersiz veri (n gün)" der.
  bool get insufficientData =>
      confidence != null && confidence!.level == InsightConfidence.insufficient;

  /// Motor "güçlü" dedi, yeterli veri günü var VE güven düzeyi "belirsiz"
  /// değil (belirsiz güvende kart "güçlü" demez; r Pearson'dan, güven
  /// Spearman + BH-FDR'dan gelir).
  bool get isStrong =>
      verdict == CorrelationVerdict.strong &&
      !insufficientData &&
      confidence?.level != InsightConfidence.uncertain;

  const CrossMetricInsight({
    required this.metricA,
    required this.metricB,
    required this.r,
    required this.n,
    required this.verdict,
    required this.note,
    this.firstDay,
    this.lastDay,
    this.lagDays = 0,
    this.ciLow,
    this.ciHigh,
    this.meanBWhenAHigh,
    this.meanBWhenALow,
    this.highDays,
    this.lowDays,
    this.crossesFinance = false,
    this.confidence,
  });

  /// Gizleme/kimlik anahtarı; gecikmeli çift aynı-gün çiftinden ayrılır.
  String get key => lagDays == 0
      ? '${metricA}__$metricB'
      : '${metricA}__${metricB}__lag$lagDays';
}

/// Henüz yeterli ortak günü olmayan çift — "N gün daha" gösterimi için.
class PendingInsightPair {
  final String metricA;
  final String metricB;
  final int n;
  final int daysNeeded;

  const PendingInsightPair({
    required this.metricA,
    required this.metricB,
    required this.n,
    required this.daysNeeded,
  });
}

/// [BrainInsightService.scanV2] sonucu.
class InsightScan {
  final List<CrossMetricInsight> insights;

  /// En çok veriye sahip ilk birkaç bekleyen çift (n azalan).
  final List<PendingInsightPair> pending;

  const InsightScan({required this.insights, this.pending = const []});
}

/// Alanlar-arası içgörü motoru — beynin farklılaştığı yer: "X yaptığın günler Y"
/// örüntülerini, kullanıcının KENDİ verisinden, DÜRÜSTÇE (gözlem sayısı + güçle)
/// yüzeye çıkarır. Deterministik (saf istatistik); telefonda model yoktur (LIFE-093),
/// yorumlama gerekirse bulut geçidiyle ve açık rızayla yapılır.
class BrainInsightService {
  /// [series] is the reader of the daily series; by default the reader of
  /// today ([defaultInsightSeriesSource]).
  BrainInsightService(BrainRepository repo, {InsightSeriesSource? series})
    : _series = series ?? defaultInsightSeriesSource(repo);
  final InsightSeriesSource _series;

  /// Verilen ölçüm metriklerinin günlük serilerini hizalar (ortak günler),
  /// her çift için korelasyon adayı arar; yalnız strong/candidate olanları
  /// döndürür. Gün-içi birden çok kayıt varsa SON değer alınır (sıralı).
  Future<List<CrossMetricInsight>> scan(
    List<String> metricKinds, {
    int minN = 5,
  }) async {
    // metricKind → (günAnahtarı → değer)
    final seriesByKind = <String, Map<String, double>>{};
    for (final kind in metricKinds) {
      seriesByKind[kind] = await _series.dailySeries(kind);
    }

    final family = _confidenceFamily(metricKinds, seriesByKind);

    final insights = <CrossMetricInsight>[];
    for (var i = 0; i < metricKinds.length; i++) {
      for (var j = i + 1; j < metricKinds.length; j++) {
        final a = metricKinds[i];
        final b = metricKinds[j];
        final mapA = seriesByKind[a]!;
        final mapB = seriesByKind[b]!;

        // Yalnız İKİ metriğin de ölçüldüğü ortak günler (hizalama).
        final commonDays = mapA.keys.where(mapB.containsKey).toList()..sort();
        final xs = [for (final d in commonDays) mapA[d]!];
        final ys = [for (final d in commonDays) mapB[d]!];

        final res = pearson(xs, ys, minN: minN);
        if (res.verdict == CorrelationVerdict.strong ||
            res.verdict == CorrelationVerdict.candidate) {
          insights.add(
            CrossMetricInsight(
              metricA: a,
              metricB: b,
              r: res.r,
              n: res.n,
              verdict: res.verdict,
              note: res.note,
              firstDay: commonDays.isEmpty
                  ? null
                  : DateTime.parse(commonDays.first),
              lastDay: commonDays.isEmpty
                  ? null
                  : DateTime.parse(commonDays.last),
              confidence: family[_familyKey(a, b, 0)],
            ),
          );
        }
      }
    }

    // En güçlü örüntü önce.
    insights.sort((x, y) => y.r.abs().compareTo(x.r.abs()));
    return insights;
  }

  /// İlişki motoru v2 (docs/design/anlati-alan-mentor.md §5). [scan]'den
  /// farkları:
  /// - Aynı-gün çiftlerine ek olarak gecikmeli çiftler: dünkü A ↔ bugünkü B
  ///   (her iki yönde; bir metriğin kendisiyle gecikmesi taranmaz).
  /// - Dürüstlük kapısı: strong/candidate olsa bile %95 aralığı 0'ı kesiyorsa
  ///   içgörü verilmez.
  /// - L2-098: HER gecikmede (0 dahil) kart yalnız güven kapısından geçerse
  ///   çıkar: en az [kMinConfidenceDays] eşleşen gün ve BH-FDR sonrası düzey
  ///   düşük/orta/yüksek ([confidenceWeight] null değil). İnce veri susar.
  /// - L2-098: düze yakın seri susar: eşleşen günlerin [kMinVaryingShare]
  ///   kadarı bile en sık değerden farklı değilse (ör. hemen her gün aynı
  ///   değer, tek bir aykırı gün) kart çıkmaz; ilişki iddia edilmez.
  /// - Sade açıklama için medyan bölmesi (A yüksek/düşük günlerde B ortalaması).
  /// - n < [minN] (en az [kMinConfidenceDays]) olan ama en az 2 ortak günü
  ///   bulunan aynı-gün çiftleri [InsightScan.pending] olarak döner ("N gün
  ///   daha").
  /// - Sıralama: önce finans × finans-dışı çiftler ([domains] verilirse),
  ///   sonra |r|.
  Future<InsightScan> scanV2(
    List<String> metricKinds, {
    int minN = 5,
    Map<String, LifeDomain> domains = const {},
    int maxPending = 3,
  }) async {
    final seriesByKind = <String, Map<String, double>>{};
    for (final kind in metricKinds) {
      seriesByKind[kind] = await _series.dailySeries(kind);
    }
    return scanSeries(
      metricKinds,
      seriesByKind,
      minN: minN,
      domains: domains,
      maxPending: maxPending,
    );
  }

  /// L2-222: the calculation of [scanV2] alone, on series already read. Pure
  /// and without a repository, so it can run in a background isolate.
  /// [seriesByKind] holds a series for every kind of [metricKinds]. [family]
  /// calculates the statistical part; every one gives the same results.
  static InsightScan scanSeries(
    List<String> metricKinds,
    Map<String, Map<String, double>> seriesByKind, {
    int minN = 5,
    Map<String, LifeDomain> domains = const {},
    int maxPending = 3,
    ConfidenceFamily family = confidenceFamilyOf,
  }) {
    // L2-222: day keys are read once per series, not once per test.
    final daysByKind = {
      for (final e in seriesByKind.entries) e.key: DaySeries.of(e.value),
    };
    final tests = _confidenceFamilyDays(
      metricKinds,
      daysByKind,
      family: family,
    );
    final insights = <CrossMetricInsight>[];
    final pending = <PendingInsightPair>[];
    // L2-098: güven çekirdeğinin alt sınırından az günle kart yok.
    final need = minN < kMinConfidenceDays ? kMinConfidenceDays : minN;

    void consider(String a, String b, int lag) {
      final seriesA = daysByKind[a]!;
      final seriesB = daysByKind[b]!;
      // B'nin günü d; A'nın günü d - lag. Gün numaraları yerel takvimden.
      final days = <String>[];
      final xs = <double>[];
      final ys = <double>[];
      for (var k = 0; k < seriesB.days.length; k++) {
        final x = seriesA.at(seriesB.days[k] - lag);
        if (x == null) continue;
        days.add(seriesB.keys[k]);
        xs.add(x);
        ys.add(seriesB.values[k]);
      }
      if (xs.length < need) {
        if (lag == 0 && xs.length >= 2) {
          pending.add(
            PendingInsightPair(
              metricA: a,
              metricB: b,
              n: xs.length,
              daysNeeded: need - xs.length,
            ),
          );
        }
        return;
      }
      if (nearlyFlat(xs) || nearlyFlat(ys)) return;
      final res = pearson(xs, ys, minN: need);
      if (res.verdict != CorrelationVerdict.strong &&
          res.verdict != CorrelationVerdict.candidate) {
        return;
      }
      final ci = fisherInterval95(res.r, res.n);
      if (!intervalExcludesZero(ci)) return;
      // LIFE-119 + L2-098: her gecikmede kart yalnız BH-FDR kapısından geçen
      // güvenle çıkar (ayarsız Pearson yanlış pozitifi ekrana sızmasın). Aile
      // aynı eşleşmeyi saydığı için n'ler eşittir; değilse kart çıkmaz.
      final confidence = tests[_familyKey(a, b, lag)];
      if (confidenceWeight(confidence) == null) return;
      if (confidence!.n != res.n) return;
      final split = _medianSplit(xs, ys);
      final finA = domains[a] == LifeDomain.finance;
      final finB = domains[b] == LifeDomain.finance;
      insights.add(
        CrossMetricInsight(
          metricA: a,
          metricB: b,
          r: res.r,
          n: res.n,
          verdict: res.verdict,
          note: res.note,
          firstDay: DateTime.parse(days.first),
          lastDay: DateTime.parse(days.last),
          lagDays: lag,
          ciLow: ci!.low,
          ciHigh: ci.high,
          meanBWhenAHigh: split?.high,
          meanBWhenALow: split?.low,
          highDays: split?.highDays,
          lowDays: split?.lowDays,
          crossesFinance: finA != finB,
          confidence: confidence,
        ),
      );
    }

    for (var i = 0; i < metricKinds.length; i++) {
      for (var j = 0; j < metricKinds.length; j++) {
        if (i == j) continue;
        final a = metricKinds[i];
        final b = metricKinds[j];
        for (final lag in kInsightLags) {
          if (lag == 0 && i > j) continue;
          consider(a, b, lag);
        }
      }
    }

    dedupeLateLags(insights);

    insights.sort((x, y) {
      if (x.crossesFinance != y.crossesFinance) {
        return x.crossesFinance ? -1 : 1;
      }
      return y.r.abs().compareTo(x.r.abs());
    });
    pending.sort((x, y) => y.n.compareTo(x.n));
    return InsightScan(
      insights: insights,
      pending: pending.take(maxPending).toList(),
    );
  }

  /// LIFE-119a: Gecikmeli (lag >= 2) kartlar aynı ilişkinin yankısı olmasın.
  /// Sıralı olmayan çiftte güven kapısından geçen (confidenceWeight != null)
  /// lag 0/1 kartı varsa o çiftin lag >= 2 kartları
  /// atılır (özilinti / haftalık döngü yankısı). Yoksa çift başına yalnız en
  /// düşük q'lu (eşitlikte en büyük |r|) tek lag >= 2 kartı kalır. Lag 0/1
  /// kartlarına dokunulmaz.
  @visibleForTesting
  static void dedupeLateLags(List<CrossMetricInsight> insights) {
    String pair(CrossMetricInsight i) =>
        ([i.metricA, i.metricB]..sort()).join('\u0000');
    final early = {
      for (final i in insights)
        // Yalnız kapıdan geçen erken kart bastırır; belirsiz lag 0/1 kartı
        // olgu üretmez, kapıdan geçmiş gecikmeli kartı da silmemeli.
        if (i.lagDays < 2 && confidenceWeight(i.confidence) != null) pair(i),
    };
    final best = <String, CrossMetricInsight>{};
    for (final i in insights) {
      if (i.lagDays < 2) continue;
      final k = pair(i);
      if (early.contains(k)) continue;
      final cur = best[k];
      if (cur == null) {
        best[k] = i;
        continue;
      }
      final qi = i.confidence?.q ?? double.infinity;
      final qc = cur.confidence?.q ?? double.infinity;
      if (qi < qc || (qi == qc && i.r.abs() > cur.r.abs())) best[k] = i;
    }
    final keep = best.values.toSet();
    insights.removeWhere((i) => i.lagDays >= 2 && !keep.contains(i));
  }

  static String _familyKey(String a, String b, int lag) =>
      '$a\u0000$b\u0000$lag';

  /// Testler için açık gecikme listesiyle aile (yalnız karşılaştırma testleri).
  @visibleForTesting
  static Map<String, LagTestResult> confidenceFamilyForLags(
    List<String> kinds,
    Map<String, Map<String, double>> seriesByKind,
    List<int> lags,
  ) => _confidenceFamily(kinds, seriesByKind, lags);

  /// LIFE-106: taramadaki TÜM (çift × gecikme 0–7) testlerine Spearman + BH-FDR
  /// uygular (çoklu karşılaştırma payı tek ailede). Aynı-gün çifti bir kez
  /// (i<j), gecikmeli çiftler iki yönde; x = [a] günü d, y = [b] günü d+lag.
  static Map<String, LagTestResult> _confidenceFamily(
    List<String> kinds,
    Map<String, Map<String, double>> seriesByKind, [
    List<int> lags = kInsightLags,
  ]) => _confidenceFamilyDays(kinds, {
    for (final k in kinds) k: DaySeries.of(seriesByKind[k]!),
  }, lags: lags);

  static Map<String, LagTestResult> _confidenceFamilyDays(
    List<String> kinds,
    Map<String, DaySeries> daysByKind, {
    List<int> lags = kInsightLags,
    ConfidenceFamily family = confidenceFamilyOf,
  }) {
    final tests = family([for (final k in kinds) daysByKind[k]!], lags);
    final keys = [
      for (var i = 0; i < kinds.length; i++)
        for (var j = 0; j < kinds.length; j++)
          if (i != j)
            for (final lag in lags)
              if (lag != 0 || i < j) _familyKey(kinds[i], kinds[j], lag),
    ];
    return {for (var k = 0; k < keys.length; k++) keys[k]: tests[k]};
  }

  /// L2-098: eşleşen günlerin en az bu payı en sık değerden farklı olmalı;
  /// yoksa seri düze yakındır ve ilişki kartı çıkmaz.
  static const double kMinVaryingShare = 0.2;

  /// Seri düze yakın mı: en sık değerden farklı gün sayısı, gün sayısının
  /// [kMinVaryingShare] payından az. Boş seri de düz sayılır.
  @visibleForTesting
  static bool nearlyFlat(List<double> values) {
    if (values.isEmpty) return true;
    final counts = <double, int>{};
    var mode = 0;
    for (final v in values) {
      final c = (counts[v] ?? 0) + 1;
      counts[v] = c;
      if (c > mode) mode = c;
    }
    return values.length - mode < kMinVaryingShare * values.length;
  }

  /// A'nın medyanına göre böl: A ≥ medyan "yüksek", A < medyan "düşük".
  /// Gruplardan biri boşsa (ör. A sabite yakın) null.
  static ({double high, double low, int highDays, int lowDays})? _medianSplit(
    List<double> xs,
    List<double> ys,
  ) {
    final sorted = [...xs]..sort();
    final mid = sorted.length ~/ 2;
    final median = sorted.length.isOdd
        ? sorted[mid]
        : (sorted[mid - 1] + sorted[mid]) / 2;
    var hiSum = 0.0, loSum = 0.0;
    var hiN = 0, loN = 0;
    for (var i = 0; i < xs.length; i++) {
      if (xs[i] >= median) {
        hiSum += ys[i];
        hiN++;
      } else {
        loSum += ys[i];
        loN++;
      }
    }
    if (hiN == 0 || loN == 0) return null;
    return (high: hiSum / hiN, low: loSum / loN, highDays: hiN, lowDays: loN);
  }

  /// 'YYYY-MM-DD' anahtarını takvim günü olarak kaydırır (DST'den bağımsız).
}
