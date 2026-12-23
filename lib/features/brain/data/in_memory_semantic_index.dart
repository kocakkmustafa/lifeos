import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';

/// Saf bellek-içi [SemanticIndex] (cosine brute-force) — test + GraphRAG
/// mantığını ObjectBox-HNSW olmadan doğrulamak için. ObjectBox impl'i AYNI
/// arayüzü uygular → GraphRagRetriever hiç değişmez.
class InMemorySemanticIndex implements SemanticIndex, EnumerableSemanticIndex {
  final Map<String, List<double>> _vectors = {};

  @override
  Future<List<String>> vectorIds() async => _vectors.keys.toList();

  void clear() => _vectors.clear();

  /// Synchronous part of an owner move: [renamed] maps old to new cell ids.
  void applyOwnerMove(Map<String, String> renamed, Iterable<String> removed) {
    removed.forEach(_vectors.remove);
    for (final entry in renamed.entries) {
      _vectors.remove(entry.value); // left over from an earlier cell
      final vector = _vectors.remove(entry.key);
      if (vector != null) _vectors[entry.value] = vector;
    }
  }

  @override
  Future<void> put(String cellId, List<double> vector) async {
    _vectors[cellId] = vector;
  }

  @override
  Future<void> remove(String cellId) async {
    _vectors.remove(cellId);
  }

  @override
  Future<int> size() async => _vectors.length;

  @override
  Future<List<ScoredId>> nearest(List<double> query, {int k = 8}) async {
    if (k <= 0 || !isUsableEmbeddingVector(query)) return const [];
    final scored =
        _vectors.entries
            .where(
              (entry) =>
                  isUsableEmbeddingVector(entry.value, dimension: query.length),
            )
            .map(
              (entry) =>
                  ScoredId(entry.key, cosineSimilarity(query, entry.value)),
            )
            .toList()
          ..sort((a, b) => b.score.compareTo(a.score));
    return scored.take(k).toList();
  }
}
