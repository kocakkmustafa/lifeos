import 'dart:math' as math;

/// Anlamsal (vektör) arama soyutlaması — beynin "benzer hücreleri bul" yetisi.
///
/// Gerçek implementasyon **ObjectBox 4.x HNSW** (M=30, efConstruction≥200,
/// Cosine) olacak; şimdilik `InMemorySemanticIndex` ile GraphRAG mantığı gerçek
/// DB olmadan doğrulanır. Vektörler EmbeddingGemma 300M'den gelir; PII İÇERMEZ
/// (yalnız {cellId, vektör}), ham metin şifreli Drift'te kalır.
abstract class SemanticIndex {
  Future<void> put(String cellId, List<double> vector);
  Future<void> remove(String cellId);

  /// Sorgu vektörüne cosine olarak en yakın [k] hücre (skorla birlikte, azalan).
  Future<List<ScoredId>> nearest(List<double> query, {int k = 8});

  Future<int> size();
}

/// Bir hücre id'si + benzerlik skoru (cosine, tipik 0..1; teorik -1..1).
class ScoredId {
  final String id;
  final double score;
  const ScoredId(this.id, this.score);

  @override
  String toString() => 'ScoredId($id, ${score.toStringAsFixed(3)})';
}

/// İki vektör arası cosine benzerliği. Boş/uyumsuz/sıfır-norm → 0.
double cosineSimilarity(List<double> a, List<double> b) {
  if (a.isEmpty || a.length != b.length) return 0;
  var dot = 0.0;
  var na = 0.0;
  var nb = 0.0;
  for (var i = 0; i < a.length; i++) {
    dot += a[i] * b[i];
    na += a[i] * a[i];
    nb += b[i] * b[i];
  }
  if (na == 0 || nb == 0) return 0;
  return dot / (math.sqrt(na) * math.sqrt(nb));
}
