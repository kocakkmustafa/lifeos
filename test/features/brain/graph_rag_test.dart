import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/graph_rag.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';

Cell _c(String id, DateTime at) => Cell(
  id: id,
  family: CellFamily.event,
  domain: LifeDomain.health,
  kind: 'k',
  label: id,
  occurredAt: at,
  recordedAt: at,
  provenance: Provenance.userStated,
);

Edge _e(String id, String from, String to) => Edge(
  id: id,
  fromCellId: from,
  toCellId: to,
  type: EdgeType.semantic,
  provenance: Provenance.deterministic,
);

void main() {
  group('cosineSimilarity', () {
    test('aynı yön = 1, zıt = -1, dik = 0', () {
      expect(cosineSimilarity([1, 0], [1, 0]), closeTo(1, 1e-9));
      expect(cosineSimilarity([1, 0], [-1, 0]), closeTo(-1, 1e-9));
      expect(cosineSimilarity([1, 0], [0, 1]), closeTo(0, 1e-9));
    });
    test('boş/uyumsuz/sıfır-norm → 0', () {
      expect(cosineSimilarity([], []), 0);
      expect(cosineSimilarity([1, 2], [1]), 0);
      expect(cosineSimilarity([0, 0], [1, 1]), 0);
    });
  });

  group('InMemorySemanticIndex', () {
    test('nearest skora göre azalan, k ile sınırlı', () async {
      final idx = InMemorySemanticIndex();
      await idx.put('yakın', [1.0, 0.0]);
      await idx.put('orta', [0.7, 0.7]);
      await idx.put('uzak', [0.0, 1.0]);
      final r = await idx.nearest([1.0, 0.0], k: 2);
      expect(r.map((s) => s.id), ['yakın', 'orta']); // uzak elendi
      expect(r.first.score, greaterThan(r.last.score));
    });
  });

  group('GraphRagRetriever', () {
    late InMemoryBrainRepository repo;
    late InMemorySemanticIndex idx;
    late GraphRagRetriever rag;

    setUp(() async {
      repo = InMemoryBrainRepository();
      idx = InMemorySemanticIndex();
      rag = GraphRagRetriever(repo, idx);

      final t = DateTime(2026, 5, 31, 12);
      // seed (vektörce sorguya yakın) — komşusu n1 var; alakasız far.
      for (final id in ['seed', 'n1', 'far']) {
        await repo.upsertCell(_c(id, t));
      }
      await repo.upsertEdge(_e('e1', 'seed', 'n1')); // seed↔n1
      await idx.put('seed', [1.0, 0.0]);
      await idx.put('far', [0.0, 1.0]);
    });

    test('tohum + komşuluk toplanır; komşu sönümlü skor devralır', () async {
      final ctx = await rag.retrieve(
        queryVector: [1.0, 0.0],
        seedK: 1,
        hops: 1,
      );
      final ids = ctx.cells.map((c) => c.id).toList();
      expect(ids, contains('seed')); // semantic tohum
      expect(ids, contains('n1')); // tohumun komşusu (graph genişlemesi)
      expect(ids, isNot(contains('far'))); // ne tohum ne komşu
      expect(ids.first, 'seed'); // tohum, sönümlü komşudan üstte sıralanır
      expect(ctx.seeds.single.id, 'seed');
    });

    test('maxCells bağlamı kırpar', () async {
      final ctx = await rag.retrieve(
        queryVector: [1.0, 0.0],
        seedK: 1,
        hops: 1,
        maxCells: 1,
      );
      expect(ctx.cells.length, 1);
      expect(ctx.cells.single.id, 'seed'); // en yüksek skorlu kalır
    });

    test('boş indeks → boş bağlam', () async {
      final empty = GraphRagRetriever(
        InMemoryBrainRepository(),
        InMemorySemanticIndex(),
      );
      final ctx = await empty.retrieve(queryVector: [1.0, 0.0]);
      expect(ctx.isEmpty, isTrue);
    });
  });
}
