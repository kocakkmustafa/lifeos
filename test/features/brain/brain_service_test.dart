import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/reconciliation.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';

/// Konfigüre edilebilir sahte cihaz-içi AI (model olmadan akışı test etmek için).
class _FakeAi implements LocalAiService {
  _FakeAi({this.extracted = const {}, this.gen = 'kişiye özgü öneri'});
  final List<double> embedVec = const [1.0, 0.0];
  final Map<String, Object?> extracted;
  final String gen;

  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<AiModelInfo> activeModel() async => AiModelInfo.none;
  @override
  Future<String> generate(
    String prompt, {
    int maxTokens = 1024,
    double temperature = 0.7,
  }) async => gen;
  @override
  Future<List<double>> embed(String text) async => embedVec;
  @override
  Future<Map<String, Object?>> extractStructured(
    String prompt,
    Map<String, Object?> jsonSchema,
  ) async => extracted;
  @override
  Future<String> transcribe(
    String audioPath, {
    String locale = 'tr-TR',
  }) async => '';
  @override
  Future<String> describeImage(String imagePath, String prompt) async => '';
}

Map<String, Object?> _metrics(List<Map<String, Object?>> m) => {'metrics': m};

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
    test('metrics yoksa boş', () {
      expect(parseExtractedMetrics(const {}), isEmpty);
    });
  });

  group('BrainService — uçtan uca (sahte AI)', () {
    test('ingestZReport: çıkar→mutabakat→hücre→indeksle (2L+3L→3L)', () async {
      final repo = InMemoryBrainRepository();
      final index = InMemorySemanticIndex();
      final ai = _FakeAi(
        extracted: _metrics([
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
      );
      final svc = BrainService(repo: repo, index: index, ai: ai);

      final res = await svc.ingestZReport('akşam raporu', day: day);

      expect(res.cells.length, 1); // tek water metriği
      expect(res.cells.single.data['value'], 3000); // 2+3=5 DEĞİL — mutabakat
      expect(res.needsConfirmation, isEmpty);
      expect(await repo.cellCount(), 0);
      expect(await index.size(), 0);
      await svc.confirmZReport(res, res.cells.map((c) => c.id).toSet());
      expect(await repo.cellCount(), 1);
      expect(await index.size(), 1);
    });

    test('answer: sorgu→embed→GraphRAG bağlam→Gemma (grounded)', () async {
      final repo = InMemoryBrainRepository();
      final index = InMemorySemanticIndex();
      final ai = _FakeAi(
        extracted: _metrics([
          {
            'metricKind': 'sleep',
            'domain': 'health',
            'value': 7,
            'kind': 'total',
            'unit': 'saat',
          },
        ]),
        gen: 'uykunu düzenli tut',
      );
      final svc = BrainService(repo: repo, index: index, ai: ai);
      final preview = await svc.ingestZReport('uyudum', day: day);
      await svc.confirmZReport(preview, preview.cells.map((c) => c.id).toSet());

      final ans = await svc.answer('nasıl uyuyorum?');
      expect(ans.grounded, isTrue);
      expect(ans.text, 'uykunu düzenli tut');
      expect(ans.usedCells, isNotEmpty);
    });

    test(
      'model yokken (stub) güvenli: answer grounded=false, akış patlamaz',
      () async {
        final repo = InMemoryBrainRepository();
        final index = InMemorySemanticIndex();
        final svc = BrainService(
          repo: repo,
          index: index,
          ai: const LocalAiServiceStub(),
        );
        // extractStructured boş döner → hücre yok; embed boş → indeks yok.
        final res = await svc.ingestZReport('rapor', day: day);
        expect(res.cells, isEmpty);

        final ans = await svc.answer('soru');
        expect(ans.grounded, isFalse);
        expect(ans.text, isEmpty);
      },
    );
  });
}
