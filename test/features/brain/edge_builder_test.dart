import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/brain/domain/edge_builder.dart';

/// Test yardımcısı — verilen zamanda basit bir olay hücresi üretir.
Cell _cell(String id, {DateTime? at}) => Cell(
  id: id,
  family: CellFamily.event,
  domain: LifeDomain.health,
  kind: 'generic',
  label: id,
  occurredAt: at ?? DateTime(2026, 5, 31, 12),
  recordedAt: at ?? DateTime(2026, 5, 31, 12),
  provenance: Provenance.userStated,
);

String _day(int d) => '2026-03-${d.toString().padLeft(2, '0')}';

Map<String, double> _asMap(List<double> v) => {
  for (var i = 0; i < v.length; i++) _day(i + 1): v[i],
};

/// Üretimdeki yolla (assessLag + applyFdr) hesaplanmış tek testlik aile
/// sonucu; n ≥ 14 serilerde kapıdan geçen gerçek girdi.
LagTestResult _scanned(List<double> a, List<double> b) =>
    applyFdr([assessLag(_asMap(a), _asMap(b), 0)]).single;

/// Elle kurulmuş (status ok) test sonucu; yalnız kapının ret dallarını ve
/// düzey→ağırlık eşlemesini sınar. [n] seri uzunluğuyla eşleşmelidir.
LagTestResult _lag(InsightConfidence level, {int n = 6}) => LagTestResult(
  n: n,
  lag: 0,
  status: LagTestStatus.ok,
  rho: 0.7,
  p: 0.001,
  q: 0.001,
  level: level,
);

void main() {
  late InMemoryBrainRepository repo;
  late InMemorySemanticIndex index;
  late EdgeBuilder builder;

  setUp(() {
    repo = InMemoryBrainRepository();
    index = InMemorySemanticIndex();
    builder = EdgeBuilder(repo, index);
  });

  group('buildSemanticEdges', () {
    test('eşik-üstü komşuya kenar kurar; self ATLANIR', () async {
      // seed ile birebir aynı vektör → cosine 1.0 (self, atlanmalı).
      await index.put('seed', [1, 0, 0]);
      // yakın komşu: küçük açı → cosine yüksek (>0.8).
      await index.put('near', [0.95, 0.1, 0]);
      // uzak komşu: dik vektör → cosine 0 (eşik-altı).
      await index.put('far', [0, 1, 0]);

      final edges = await builder.buildSemanticEdges('seed', [1, 0, 0]);

      // Yalnız 'near' kenarı; 'seed' (self) ve 'far' (eşik-altı) yok.
      expect(edges.map((e) => e.toCellId), ['near']);
      final e = edges.single;
      expect(e.id, 'sem:seed->near');
      expect(e.fromCellId, 'seed');
      expect(e.type, EdgeType.semantic);
      expect(e.provenance, Provenance.deterministic);
      // Ağırlık ve güven = benzerlik skoru (aynı, >=eşik).
      expect(e.weight, greaterThanOrEqualTo(0.8));
      expect(e.confidence, e.weight);
    });

    test('hiçbir kenar self değildir (tohum kendine bağlanmaz)', () async {
      await index.put('seed', [1, 0]);
      await index.put('other', [1, 0]); // o da cosine 1.0
      final edges = await builder.buildSemanticEdges('seed', [1, 0]);
      expect(edges.every((e) => e.toCellId != 'seed'), isTrue);
      expect(edges.map((e) => e.toCellId), ['other']);
    });

    test('eşik-altı tüm komşular elenir → boş liste, repo boş', () async {
      await index.put('seed', [1, 0, 0]);
      await index.put('a', [0, 1, 0]); // dik → 0
      await index.put('b', [0, 0, 1]); // dik → 0
      final edges = await builder.buildSemanticEdges('seed', [
        1,
        0,
        0,
      ], threshold: 0.8);
      expect(edges, isEmpty);
      // Repo'da hiç semantic kenar oluşmamalı.
      expect(await repo.edgesOf('seed'), isEmpty);
    });

    test('üretilen kenar repo üzerinden de görünür (upsert edildi)', () async {
      await index.put('seed', [1, 0]);
      await index.put('near', [0.99, 0.01]);
      await builder.buildSemanticEdges('seed', [1, 0]);

      final fromRepo = await repo.edgesOf('seed', type: EdgeType.semantic);
      expect(fromRepo.single.id, 'sem:seed->near');
      // Karşı uçtan da değer (edge yönlü ama edgesOf iki yönü de döner).
      expect((await repo.edgesOf('near')).single.toCellId, 'near');
    });

    test('threshold parametresi eşiği yükseltir', () async {
      await index.put('seed', [1, 0, 0]);
      await index.put('mid', [0.9, 0.4, 0]); // cosine ~0.91
      // 0.8 eşikte geçer, 0.95 eşikte elenir.
      final low = await builder.buildSemanticEdges('seed', [
        1,
        0,
        0,
      ], threshold: 0.8);
      expect(low.map((e) => e.toCellId), ['mid']);

      // Temiz repo/index ile yüksek eşik denemesi.
      final edges2 = await builder.buildSemanticEdges('seed', [
        1,
        0,
        0,
      ], threshold: 0.95);
      expect(edges2, isEmpty);
    });
  });

  group('buildTemporalEdges', () {
    test(
      'pencere-içi ardışık çiftleri bağlar, pencere-dışını bağlamaz',
      () async {
        final base = DateTime(2026, 5, 31, 8);
        final cells = <Cell>[
          _cell('a', at: base),
          _cell(
            'b',
            at: base.add(const Duration(hours: 2)),
          ), // a→b: 2s (içeride)
          _cell(
            'c',
            at: base.add(const Duration(hours: 3)),
          ), // b→c: 1s (içeride)
          _cell(
            'd',
            at: base.add(const Duration(hours: 20)),
          ), // c→d: 17s (DIŞARIDA)
        ];

        final edges = await builder.buildTemporalEdges(
          cells,
          window: const Duration(hours: 6),
        );

        // a->b ve b->c var; c->d yok.
        expect(edges.map((e) => e.id), ['tmp:a->b', 'tmp:b->c']);
        expect(edges.every((e) => e.type == EdgeType.temporal), isTrue);
        expect(edges.every((e) => e.weight == 1.0), isTrue);
        expect(
          edges.every((e) => e.provenance == Provenance.deterministic),
          isTrue,
        );
        // Repo'da da görünür.
        expect((await repo.edgesOf('b', type: EdgeType.temporal)).length, 2);
      },
    );

    test('sırasız giriş occurredAt ile sıralanır sonra bağlanır', () async {
      final base = DateTime(2026, 5, 31, 8);
      // Bilerek ters sırada veriyoruz.
      final cells = <Cell>[
        _cell('late', at: base.add(const Duration(hours: 1))),
        _cell('early', at: base),
      ];
      final edges = await builder.buildTemporalEdges(cells);
      // Sıralama sonrası early→late olmalı (girişe rağmen).
      expect(edges.single.id, 'tmp:early->late');
      expect(edges.single.fromCellId, 'early');
      expect(edges.single.toCellId, 'late');
    });

    test('tek hücre veya boş liste → kenar yok', () async {
      expect(await builder.buildTemporalEdges(const <Cell>[]), isEmpty);
      expect(await builder.buildTemporalEdges([_cell('solo')]), isEmpty);
    });
  });

  group('buildCorrelationEdge', () {
    test('strong korelasyon + gerçek kapı sonucu (n=30, high) → inferred kenar '
        '(weight≈|r|, confidence 0.9)', () async {
      // Tam pozitif lineer ilişki → r=1.0 (strong); high için ≥ 28 gün.
      final a = <double>[for (var i = 1; i <= 30; i++) i.toDouble()];
      final b = <double>[for (final v in a) 2 * v];
      final scanned = _scanned(a, b);
      expect(scanned.n, 30);
      expect(scanned.level, InsightConfidence.high);
      final edge = await builder.buildCorrelationEdge(
        fromCellId: 'x',
        toCellId: 'y',
        seriesA: a,
        seriesB: b,
        confidence: scanned,
      );
      expect(edge, isNotNull);
      expect(edge!.id, 'cor:x->y');
      expect(edge.type, EdgeType.inferred);
      expect(edge.provenance, Provenance.deterministic);
      expect(edge.confidence, 0.9);
      expect(edge.weight, closeTo(1.0, 1e-9)); // |r| ≈ 1
      expect(edge.rationale, isNotNull);
      expect(edge.rationale, contains('korelasyon ≠ nedensellik'));
      // Repo'ya yazıldı.
      expect(
        (await repo.edgesOf('x', type: EdgeType.inferred)).single.id,
        'cor:x->y',
      );
    });

    test('candidate korelasyon + gerçek kapı sonucu (n=14) → kenar güveni '
        'düzeyin ağırlığı', () async {
      // |r| 0.6..0.85 aralığında, gürültülü ama pozitif eğilimli 14 gün.
      final a = <double>[for (var i = 1; i <= 14; i++) i.toDouble()];
      final b = <double>[5, 1, 6, 2, 7, 3, 9, 4, 8, 12, 6, 10, 14, 9];
      final result = pearson(a, b); // verdict'i doğrulamak için
      expect(
        result.verdict,
        CorrelationVerdict.candidate,
        reason: 'fikstür candidate aralığında olmalı (|r| 0.6..0.85)',
      );
      final scanned = _scanned(a, b);
      expect(scanned.n, 14);
      expect(scanned.level, InsightConfidence.medium);

      final edge = await builder.buildCorrelationEdge(
        fromCellId: 'p',
        toCellId: 'q',
        seriesA: a,
        seriesB: b,
        confidence: scanned,
      );
      expect(edge, isNotNull);
      expect(edge!.confidence, 0.75);
      expect(edge.weight, closeTo(result.r.abs(), 1e-9));
    });

    test('weak korelasyon → null, repo dokunulmaz', () async {
      // Neredeyse ilişkisiz seri → |r| < 0.6 (weak).
      final a = <double>[1, 2, 3, 4, 5, 6];
      final b = <double>[5, 1, 6, 2, 5, 2];
      expect(
        pearson(a, b).verdict,
        CorrelationVerdict.weak,
        reason: 'fikstür weak olmalı',
      );
      final edge = await builder.buildCorrelationEdge(
        fromCellId: 'm',
        toCellId: 'n',
        seriesA: a,
        seriesB: b,
        confidence: _lag(InsightConfidence.high),
      );
      expect(edge, isNull);
      expect(await repo.edgesOf('m'), isEmpty);
    });

    test('insufficient (n < minN) → null', () async {
      // 3 gözlem, minN=5 varsayılan → insufficient.
      final a = <double>[1, 2, 3];
      final b = <double>[2, 4, 6];
      final edge = await builder.buildCorrelationEdge(
        fromCellId: 'u',
        toCellId: 'v',
        seriesA: a,
        seriesB: b,
        confidence: _lag(InsightConfidence.high),
      );
      expect(edge, isNull);
      expect(await repo.edgesOf('u'), isEmpty);
    });

    test('low düzey → confidence 0.6', () async {
      final edge = await builder.buildCorrelationEdge(
        fromCellId: 'l',
        toCellId: 'm',
        seriesA: <double>[1, 2, 3, 4, 5, 6],
        seriesB: <double>[2, 4, 6, 8, 10, 12],
        confidence: _lag(InsightConfidence.low),
      );
      expect(edge!.confidence, 0.6);
    });

    test('strong Pearson ama düzey uncertain → null, repo boş', () async {
      final edge = await builder.buildCorrelationEdge(
        fromCellId: 'x',
        toCellId: 'y',
        seriesA: <double>[1, 2, 3, 4, 5, 6],
        seriesB: <double>[2, 4, 6, 8, 10, 12],
        confidence: _lag(InsightConfidence.uncertain),
      );
      expect(edge, isNull);
      expect(await repo.edgesOf('x'), isEmpty);
    });

    test(
      'güvenin n değeri seri uzunluğuyla uyuşmazsa → null, repo boş',
      () async {
        final edge = await builder.buildCorrelationEdge(
          fromCellId: 'x',
          toCellId: 'y',
          seriesA: <double>[1, 2, 3, 4, 5, 6],
          seriesB: <double>[2, 4, 6, 8, 10, 12],
          confidence: _lag(InsightConfidence.high, n: 30),
        );
        expect(edge, isNull);
        expect(await repo.edgesOf('x'), isEmpty);
      },
    );

    test('insufficient düzey ya da null güven → null, repo boş', () async {
      for (final c in <LagTestResult?>[
        _lag(InsightConfidence.insufficient),
        const LagTestResult(
          n: 6,
          lag: 0,
          status: LagTestStatus.insufficientDays,
        ),
        null,
      ]) {
        final edge = await builder.buildCorrelationEdge(
          fromCellId: 'x',
          toCellId: 'y',
          seriesA: <double>[1, 2, 3, 4, 5, 6],
          seriesB: <double>[2, 4, 6, 8, 10, 12],
          confidence: c,
        );
        expect(edge, isNull);
      }
      expect(await repo.edgesOf('x'), isEmpty);
    });

    test('çoklu karşılaştırma: tek başına p<0.05 ama FDR sonrası uncertain '
        '→ kenar yok', () async {
      Map<String, double> asMap(List<double> v) => _asMap(v);
      // Hedef çift: Pearson candidate, n=14.
      final a = <double>[for (var i = 1; i <= 14; i++) i.toDouble()];
      final b = <double>[5, 1, 6, 2, 7, 3, 9, 4, 8, 12, 6, 10, 14, 9];
      expect(pearson(a, b).verdict, CorrelationVerdict.candidate);

      // 59 deterministik gürültü çifti (LCG) → 60 testlik aile.
      var seed = 12345;
      double next() {
        seed = (seed * 1103515245 + 12345) & 0x7fffffff;
        return seed / 0x7fffffff;
      }

      final family = <LagTestResult>[
        assessLag(asMap(a), asMap(b), 0),
        for (var k = 0; k < 59; k++)
          assessLag(
            asMap([for (var i = 0; i < 14; i++) next()]),
            asMap([for (var i = 0; i < 14; i++) next()]),
            0,
          ),
      ];
      final fdr = applyFdr(family);
      final target = fdr.first;
      expect(target.p, lessThan(0.05));
      expect(target.level, InsightConfidence.uncertain);

      final edge = await builder.buildCorrelationEdge(
        fromCellId: 'x',
        toCellId: 'y',
        seriesA: a,
        seriesB: b,
        confidence: target,
      );
      expect(edge, isNull);
      expect(await repo.edgesOf('x'), isEmpty);
    });
  });
}
