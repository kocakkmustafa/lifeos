import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';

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

  const CrossMetricInsight({
    required this.metricA,
    required this.metricB,
    required this.r,
    required this.n,
    required this.verdict,
    required this.note,
    this.firstDay,
    this.lastDay,
  });
}

/// Alanlar-arası içgörü motoru — beynin farklılaştığı yer: "X yaptığın günler Y"
/// örüntülerini, kullanıcının KENDİ verisinden, DÜRÜSTÇE (gözlem sayısı + güçle)
/// yüzeye çıkarır. Deterministik (saf istatistik); Gemma yalnız bunları doğal
/// dile çevirmek/makullük süzmek için sonra devreye girer.
class BrainInsightService {
  BrainInsightService(this._repo);
  final BrainRepository _repo;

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
      final cells = await _repo.queryCells(kind: kind); // occurredAt ASC sıralı
      final byDay = <String, double>{};
      for (final c in cells) {
        final v = c.data['value'];
        if (v is num) byDay[_dayKey(c.occurredAt)] = v.toDouble(); // son kazanır
      }
      seriesByKind[kind] = byDay;
    }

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
          insights.add(CrossMetricInsight(
            metricA: a,
            metricB: b,
            r: res.r,
            n: res.n,
            verdict: res.verdict,
            note: res.note,
            firstDay:
                commonDays.isEmpty ? null : DateTime.parse(commonDays.first),
            lastDay:
                commonDays.isEmpty ? null : DateTime.parse(commonDays.last),
          ));
        }
      }
    }

    // En güçlü örüntü önce.
    insights.sort((x, y) => y.r.abs().compareTo(x.r.abs()));
    return insights;
  }

  String _dayKey(DateTime d) {
    // Daily capture uses the device's local calendar day. Drift returns UTC
    // instants; convert only at this daily grouping boundary, not in storage.
    // This follows the current device timezone, without recording a travel zone.
    final local = d.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
  }
}
