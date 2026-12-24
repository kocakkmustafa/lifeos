import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/reconciliation.dart';
import 'package:lifeos/features/brain/integrations/brain_embedder.dart';

/// Sabit vektör döndüren sahte gömme (indeks akışını model olmadan sınamak için).
class _FakeEmbedder implements BrainEmbedder {
  const _FakeEmbedder();
  @override
  Future<List<double>> embed(
    String text, {
    EmbeddingPurpose purpose = EmbeddingPurpose.document,
  }) async => const [1.0, 0.0];
}

Map<String, Object?> _metrics(List<Map<String, Object?>> m) => {'metrics': m};

MetricsExtractor _extractor(Map<String, Object?> extracted) =>
    (transcript) async => extracted;

void main() {
  final day = DateTime(2026, 5, 31);

  group('parseExtractedMetrics (saf)', () {
    test('geçerli metrikleri ayrıştırır, bozukları atlar', () {
      final parsed = parseExtractedMetrics(
        _metrics([
          {
            'metricKind': 'water',
            'domain': 'health',
            'value': 2,
            'kind': 'increment',
            'unit': 'L',
          },
          {'metricKind': 'bad'}, // value yok → atla
          {'value': 5}, // metricKind yok → atla
          {
            'metricKind': 'steps',
            'domain': 'health',
            'value': 8000,
            'kind': 'total',
          },
        ]),
      );
      expect(parsed.length, 2);
      expect(parsed.first.metricKind, 'water');
      expect(parsed.first.kind, ObservationKind.increment);
      expect(parsed.last.metricKind, 'steps');
    });
    test(
      'olmadı (absent:true, value yok) kabul; value+absent tutarsız atlanır',
      () {
        final parsed = parseExtractedMetrics(
          _metrics([
            {'metricKind': 'caffeine', 'domain': 'health', 'absent': true},
            {
              'metricKind': 'water',
              'domain': 'health',
              'absent': true,
              'value': 2,
            },
            {
              'metricKind': 'steps',
              'domain': 'health',
              'value': 5,
              'kind': 'total',
            },
          ]),
        );
        expect(parsed.map((m) => m.metricKind), ['caffeine', 'steps']);
        expect(parsed.first.absent, isTrue);
        expect(parsed.last.absent, isFalse);
        expect(parsed.last.value, 5);
      },
    );
    test('metrics yoksa boş', () {
      expect(parseExtractedMetrics(const {}), isEmpty);
    });
  });

  group('BrainService — uçtan uca (sahte çıkarıcı + sahte gömme)', () {
    test('ingestZReport: çıkar→mutabakat→hücre→indeksle (2L+3L→3L)', () async {
      final repo = InMemoryBrainRepository();
      final index = InMemorySemanticIndex();
      final svc = BrainService(
        repo: repo,
        index: index,
        embedder: const _FakeEmbedder(),
        extractor: _extractor(
          _metrics([
            {
              'metricKind': 'water',
              'domain': 'health',
              'value': 2,
              'kind': 'increment',
              'unit': 'L',
            },
            {
              'metricKind': 'water',
              'domain': 'health',
              'value': 3,
              'kind': 'total',
              'unit': 'L',
            },
          ]),
        ),
      );

      final res = await svc.ingestZReport(
        'akşam raporu, 2 litre su içtim, gün sonunda toplam 3 litre su',
        day: day,
      );

      expect(res.cells.length, 1); // tek water metriği
      expect(res.cells.single.data['value'], 3000); // 2+3=5 DEĞİL — mutabakat
      expect(res.needsConfirmation, isEmpty);
      expect(await repo.cellCount(), 0);
      expect(await index.size(), 0);
      await svc.confirmZReport(res, res.cells.map((c) => c.id).toSet());
      expect(await repo.cellCount(), 1);
      expect(await index.size(), 1);
    });

    test(
      'gömme yokken (NoBrainEmbedder) hücre yazılır, indeks boş kalır',
      () async {
        final repo = InMemoryBrainRepository();
        final index = InMemorySemanticIndex();
        final svc = BrainService(
          repo: repo,
          index: index,
          extractor: _extractor(
            _metrics([
              {
                'metricKind': 'sleep',
                'domain': 'health',
                'value': 7,
                'kind': 'total',
                'unit': 'saat',
              },
            ]),
          ),
        );
        final preview = await svc.ingestZReport('uyudum', day: day);
        await svc.confirmZReport(
          preview,
          preview.cells.map((c) => c.id).toSet(),
        );

        expect(await repo.cellCount(), 1); // deterministik akış etkilenmez
        expect(await index.size(), 0); // gömme yok → indeks yok, hata yok
      },
    );

    test('çıkarıcı boş dönerse hücre yok, akış patlamaz', () async {
      final repo = InMemoryBrainRepository();
      final index = InMemorySemanticIndex();
      final svc = BrainService(
        repo: repo,
        index: index,
        extractor: _extractor(const {}),
      );
      final res = await svc.ingestZReport('rapor', day: day);
      expect(res.cells, isEmpty);
      expect(await repo.cellCount(), 0);
      expect(await index.size(), 0);
    });

    test(
      'gateway de çıkarıcı da yoksa ingestZReport AiGatewayException(disabled) atar',
      () async {
        final repo = InMemoryBrainRepository();
        final index = InMemorySemanticIndex();
        final svc = BrainService(repo: repo, index: index);
        await expectLater(
          svc.ingestZReport('rapor', day: day),
          throwsA(
            isA<AiGatewayException>().having((e) => e.code, 'code', 'disabled'),
          ),
        );
        expect(await repo.cellCount(), 0);
        expect(await index.size(), 0);
      },
    );
  });
}
