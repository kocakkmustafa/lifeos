import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';

/// GraphRAG ile toplanan, LLM'e bağlam olarak verilecek alt-grafik.
class RetrievedContext {
  /// Re-rank edilmiş + sınırlanmış hücreler (en ilgiliden aza).
  final List<Cell> cells;

  /// Tohum hücreler + semantic skorları (şeffaflık/debug).
  final List<ScoredId> seeds;

  const RetrievedContext({required this.cells, required this.seeds});

  bool get isEmpty => cells.isEmpty;
}

/// GraphRAG retrieval — beynin "kişiye özgü" cevap üretmesinin kalbi.
///
/// Akış (Stage-1 araştırma): **tohum** (top-K anlamsal, HNSW) → **komşuluk**
/// (1-hop, ≤maxCells) → **deterministik re-rank** (tohum-skoru komşulara
/// sönümlenerek yayılır) → üst katman bunu kısa bir bağlama çevirir
/// (bağlamı bir modele vermek ASLA tüm beyin değildir; telefonda model yok). Saf mantık → InMemory* ile testli.
class GraphRagRetriever {
  GraphRagRetriever(this._repo, this._index, {this.neighborDecay = 0.6});

  final BrainRepository _repo;
  final SemanticIndex _index;

  /// Komşu hücrelerin devraldığı tohum-skoru çarpanı (uzaklıkla ilgi azalır).
  final double neighborDecay;

  Future<RetrievedContext> retrieve({
    required List<double> queryVector,
    int seedK = 8,
    int hops = 1,
    int maxCells = 40,
  }) async {
    final seeds = await _index.nearest(queryVector, k: seedK);
    if (seeds.isEmpty) {
      return const RetrievedContext(cells: [], seeds: []);
    }

    // id → ilgi skoru. Tohumlar kendi semantic skorlarını alır; komşular
    // tohum-skorunun sönümlenmiş halini (en yükseğini) devralır.
    final relevance = <String, double>{};
    for (final s in seeds) {
      relevance[s.id] = s.score;
    }
    for (final s in seeds) {
      final neighbors = await _repo.neighbors(s.id, hops: hops);
      final inherited = s.score * neighborDecay;
      for (final n in neighbors) {
        final existing = relevance[n.id];
        if (existing == null || inherited > existing) {
          relevance[n.id] = inherited;
        }
      }
    }

    // Hücreleri çöz, skora göre (eşitlikte recency) sırala, maxCells'e kırp.
    final entries = <({Cell cell, double score})>[];
    for (final id in relevance.keys) {
      final cell = await _repo.cellById(id);
      if (cell != null) entries.add((cell: cell, score: relevance[id]!));
    }
    entries.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return b.cell.occurredAt.compareTo(a.cell.occurredAt);
    });

    return RetrievedContext(
      cells: entries.take(maxCells).map((e) => e.cell).toList(),
      seeds: seeds,
    );
  }
}
