/// LifeOS v2 "beyin" — kenar (sinaps) kurma motoru.
///
/// Beynin "ilişkileri kur" yetisi. Hücreler arasında üç tür bağ üretir ve
/// hepsini [BrainRepository]'ye upsert eder:
///   * **Anlamsal** ([EdgeType.semantic]) — embedding benzerliği (vektör).
///   * **Zamansal** ([EdgeType.temporal]) — aynı zaman penceresinde ardışıklık.
///   * **Çıkarım** ([EdgeType.inferred]) — iki seri arası Pearson korelasyon
///     adayı (ASLA nedensellik DEĞİL; yalnız birlikte hareket sinyali).
///
/// SAF domain katmanı: yalnız dart:core/dart:math + beyin domain importları.
/// Hiçbir data/Drift/impl importu YOK (architecture_check uyumlu). Tüm üretilen
/// kenarların kökeni [Provenance.deterministic]'tir (motor hesabı).
library;

import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';

/// Hücreler arası bağ (kenar) kuran motor.
///
/// [_repo] kenarların yazıldığı beyin grafiği; [_index] anlamsal komşuluk için
/// vektör arama soyutlamasıdır. Her iki bağımlılık da arayüz üzerinden alınır,
/// böylece bellek-içi (test) ve kalıcı (ObjectBox/Drift) implementasyonlar
/// motoru değiştirmeden takılabilir.
class EdgeBuilder {
  EdgeBuilder(this._repo, this._index);

  final BrainRepository _repo;
  final SemanticIndex _index;

  /// [cellId] hücresinden, anlamsal olarak yeterince yakın komşulara
  /// [EdgeType.semantic] kenarları kurar.
  ///
  /// [vector] tohum hücrenin embedding'idir. Endeksten en yakın
  /// `maxNeighbors + 1` komşu çekilir (kendi vektörü de endekste olabileceği
  /// için +1). Her komşu için:
  ///   * `id == cellId` (self) → ATLANIR; beyin kendine sinaps kurmaz.
  ///   * `score < threshold` → ATLANIR; zayıf benzerlik kenar üretmez.
  ///   * aksi → ağırlığı ve güveni benzerlik skoru olan bir kenar oluşturulur,
  ///     repo'ya upsert edilir ve sonuç listesine eklenir.
  ///
  /// Kenar id'si `'sem:$cellId->$id'` deterministiktir → tekrar çağrıda aynı
  /// çift için upsert (çoğaltma yok). Üretilen kenarlar listesi döndürülür.
  Future<List<Edge>> buildSemanticEdges(
    String cellId,
    List<double> vector, {
    double threshold = 0.8,
    int maxNeighbors = 8,
  }) async {
    // Self endekste olabileceğinden bir fazlasını iste; aşağıda kendimizi eleriz.
    final scored = await _index.nearest(vector, k: maxNeighbors + 1);
    final edges = <Edge>[];
    for (final s in scored) {
      if (s.id == cellId) continue; // self kenar yok
      if (s.score < threshold) continue; // eşik-altı benzerlik elenir
      final edge = Edge(
        id: 'sem:$cellId->${s.id}',
        fromCellId: cellId,
        toCellId: s.id,
        type: EdgeType.semantic,
        weight: s.score,
        confidence: s.score,
        provenance: Provenance.deterministic,
      );
      await _repo.upsertEdge(edge);
      edges.add(edge);
    }
    return edges;
  }

  /// [cells] hücrelerini `occurredAt`'e göre sıralar ve birbirini izleyen
  /// (kronolojik ardışık) çiftler arasında, zaman farkı [window] içindeyse
  /// [EdgeType.temporal] kenarı kurar.
  ///
  /// Yalnız ardışık çiftlere bakılır: sıralı listede `cells[i]` → `cells[i+1]`.
  /// Fark `<= window` ise kenar `'tmp:$a->$b'` id'siyle oluşturulur, repo'ya
  /// upsert edilir ve listeye eklenir. Pencere-dışı ardışık çiftler bağlanmaz.
  /// Üretilen kenarlar (kronolojik) döndürülür.
  Future<List<Edge>> buildTemporalEdges(
    List<Cell> cells, {
    Duration window = const Duration(hours: 6),
  }) async {
    // Girişi mutasyona uğratmamak için kopyala, sonra zamana göre sırala.
    final sorted = List<Cell>.from(cells)
      ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    final edges = <Edge>[];
    for (var i = 0; i + 1 < sorted.length; i++) {
      final a = sorted[i];
      final b = sorted[i + 1];
      final gap = b.occurredAt.difference(a.occurredAt);
      if (gap <= window) {
        final edge = Edge(
          id: 'tmp:${a.id}->${b.id}',
          fromCellId: a.id,
          toCellId: b.id,
          type: EdgeType.temporal,
          provenance: Provenance.deterministic,
        );
        await _repo.upsertEdge(edge);
        edges.add(edge);
      }
    }
    return edges;
  }

  /// İki eşleşik günlük seri arasında Pearson korelasyon adayı hesaplar; sonuç
  /// yeterince güçlüyse [EdgeType.inferred] (çıkarım) kenarı kurar.
  ///
  /// [seriesA]/[seriesB] gün-gün hizalı olmalıdır (bkz. [pearson]). Karar:
  ///   * [CorrelationVerdict.strong] veya [CorrelationVerdict.candidate] →
  ///     kenar `'cor:$fromCellId->$toCellId'` id'siyle kurulur; ağırlığı
  ///     `|r|`, güveni LIFE-106 düzeyinin ağırlığıdır ([confidenceWeight]),
  ///     açıklaması (rationale) korelasyon note'udur (her zaman "korelasyon ≠
  ///     nedensellik" uyarısı taşır). Kenar repo'ya upsert edilir ve döndürülür.
  ///   * [CorrelationVerdict.weak] veya [CorrelationVerdict.insufficient]
  ///     (örn. n < [minN]) → kenar KURULMAZ, `null` döner.
  ///   * [confidence] FDR + gecikme kapısından geçmediyse (null, yetersiz ya da
  ///     belirsiz) → kenar KURULMAZ, repo'ya yazılmaz, `null` döner.
  ///
  ///   * [confidence].n, [seriesA] uzunluğuna eşit değilse (sonuç bu serilerle
  ///     aynı eşleşmeden gelmiyor) → kenar KURULMAZ, `null` döner.
  ///
  /// [confidence]: taramadaki aile sonucu (BrainInsightService ailesindeki
  /// [LagTestResult]); çağıran verir.
  Future<Edge?> buildCorrelationEdge({
    required String fromCellId,
    required String toCellId,
    required List<double> seriesA,
    required List<double> seriesB,
    required LagTestResult? confidence,
    int minN = 5,
  }) async {
    final r = pearson(seriesA, seriesB, minN: minN);
    final isStrong = r.verdict == CorrelationVerdict.strong;
    final isCandidate = r.verdict == CorrelationVerdict.candidate;
    if (!isStrong && !isCandidate) {
      // weak / insufficient → çıkarım kenarı üretmeye değmez.
      return null;
    }
    // Çağıranın verdiği sonuç bu serilerle aynı eşleşmeden gelmiyorsa güvenme.
    if (confidence != null && confidence.n != seriesA.length) return null;
    final w = confidenceWeight(confidence);
    if (w == null) return null;
    final edge = Edge(
      id: 'cor:$fromCellId->$toCellId',
      fromCellId: fromCellId,
      toCellId: toCellId,
      type: EdgeType.inferred,
      weight: r.r.abs(),
      confidence: w,
      provenance: Provenance.deterministic,
      rationale: r.note,
    );
    await _repo.upsertEdge(edge);
    return edge;
  }
}
