import 'dart:math' as math;

/// Anlamsal (vektör) arama soyutlaması — beynin "benzer hücreleri bul" yetisi.
///
/// Gerçek implementasyon **ObjectBox 4.x HNSW** (M=30, efConstruction≥200,
/// Cosine) olacak; şimdilik `InMemorySemanticIndex` ile GraphRAG mantığı gerçek
/// DB olmadan doğrulanır. Vektörler [BrainEmbedder]dan gelir (bugün boş; LIFE-103a); PII İÇERMEZ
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

/// Numerical validity only; it cannot prove model/tokenizer/space identity.
bool isUsableEmbeddingVector(List<double> vector, {int? dimension}) =>
    vector.isNotEmpty &&
    (dimension == null || vector.length == dimension) &&
    vector.every((value) => value.isFinite) &&
    vector.any((value) => value != 0);

/// Stable cosine for finite nonzero vectors. Invalid/incompatible inputs → 0.
double cosineSimilarity(List<double> a, List<double> b) {
  if (!isUsableEmbeddingVector(a) ||
      !isUsableEmbeddingVector(b, dimension: a.length)) {
    return 0;
  }
  // Scaling before products avoids overflow/underflow on finite legacy rows.
  final scaleA = a.fold<double>(
    0,
    (scale, value) => math.max(scale, value.abs()),
  );
  final scaleB = b.fold<double>(
    0,
    (scale, value) => math.max(scale, value.abs()),
  );
  var dot = 0.0;
  var na = 0.0;
  var nb = 0.0;
  for (var i = 0; i < a.length; i++) {
    final x = a[i] / scaleA;
    final y = b[i] / scaleB;
    dot += x * y;
    na += x * x;
    nb += y * y;
  }
  return (dot / (math.sqrt(na) * math.sqrt(nb))).clamp(-1.0, 1.0);
}
