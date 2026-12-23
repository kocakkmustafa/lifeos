import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:lifeos/data/repositories/write/brain_rows.dart';

import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';

/// Kalıcı [SemanticIndex] — AYRI [Vectors] tablosu ile destekli (hücreden
/// BAĞIMSIZ: {cellId, vektör}). Cosine brute-force; gerçek HNSW ileride aynı
/// arayüzü uygular → GraphRagRetriever hiç değişmez.
///
/// [put] o cellId'nin vektörünü upsert eder; hafif bir hücre OLUŞTURMAZ.
/// [nearest] tüm vektörleri yükler, [cosineSimilarity] ile skorlar, azalan
/// sıralar ve ilk [k]'yı döndürür.
class DriftSemanticIndex implements SemanticIndex, EnumerableSemanticIndex {
  DriftSemanticIndex(this._db);

  final BrainDatabase _db;

  /// The database the vectors live in (the gate's brain rows bind to it).
  GeneratedDatabase get database => _db;

  @override
  Future<void> put(String cellId, List<double> vector) =>
      BrainRows(_db).put('vectors', vectorRow(cellId, vector));

  static Map<String, Object?> vectorRow(String cellId, List<double> vector) => {
    'cell_id': cellId,
    'vector_json': jsonEncode(vector),
  };

  @override
  Future<void> remove(String cellId) =>
      BrainRows(_db).deleteIn('vectors', 'cell_id', [cellId]);

  @override
  Future<List<String>> vectorIds() async {
    final query = _db.selectOnly(_db.vectors)..addColumns([_db.vectors.cellId]);
    return [for (final row in await query.get()) row.read(_db.vectors.cellId)!];
  }

  @override
  Future<int> size() async {
    final countExp = _db.vectors.cellId.count();
    final query = _db.selectOnly(_db.vectors)..addColumns([countExp]);
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  @override
  Future<List<ScoredId>> nearest(List<double> query, {int k = 8}) async {
    if (k <= 0 || !isUsableEmbeddingVector(query)) return const [];
    final rows = await _db.select(_db.vectors).get();
    final scored = <ScoredId>[];
    for (final row in rows) {
      final vector = _decode(row.vectorJson);
      if (!isUsableEmbeddingVector(vector, dimension: query.length)) continue;
      scored.add(ScoredId(row.cellId, cosineSimilarity(query, vector)));
    }
    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.take(k).toList();
  }

  List<double> _decode(String json) {
    try {
      final decoded = jsonDecode(json);
      if (decoded is! List || decoded.any((value) => value is! num)) {
        return const [];
      }
      return decoded.cast<num>().map((value) => value.toDouble()).toList();
    } on FormatException {
      return const [];
    }
  }
}
