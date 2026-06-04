import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/brain_digest_service.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';

class _FakeAi implements LocalAiService {
  _FakeAi();
  final String gen = 'günlük özet';
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<AiModelInfo> activeModel() async => AiModelInfo.none;
  @override
  Future<String> generate(String prompt,
          {int maxTokens = 1024, double temperature = 0.7}) async =>
      gen;
  @override
  Future<List<double>> embed(String text) async => const [1.0, 0.0];
  @override
  Future<Map<String, Object?>> extractStructured(
          String prompt, Map<String, Object?> jsonSchema) async =>
      const {};
  @override
  Future<String> transcribe(String audioPath, {String locale = 'tr-TR'}) async =>
      '';
  @override
  Future<String> describeImage(String imagePath, String prompt) async => '';
}

Future<void> _addMeasure(
    InMemoryBrainRepository repo, String kind, int day, double value) async {
  final at = DateTime(2026, 6, day, 21);
  await repo.upsertCell(Cell(
    id: '$kind-$day',
    family: CellFamily.measurement,
    domain: LifeDomain.health,
    kind: kind,
    label: kind,
    occurredAt: at,
    recordedAt: at,
    provenance: Provenance.aiInferred,
    data: {'value': value},
  ));
}

void main() {
  late InMemoryBrainRepository repo;
  late InMemorySemanticIndex index;

  setUp(() {
    repo = InMemoryBrainRepository();
    index = InMemorySemanticIndex();
  });

  test('buildDigest: bugünkü hücre sayısı + alanlar-arası içgörü + AI özeti',
      () async {
    // uyku & ruh hali 6 günde aynı yönde (güçlü korelasyon)
    for (var d = 1; d <= 6; d++) {
      await _addMeasure(repo, 'sleep', d, 5.0 + d);
      await _addMeasure(repo, 'mood', d, 2.0 + d);
    }
    final brain = BrainService(repo: repo, index: index, ai: _FakeAi());
    // 6. günün hücrelerini indeksle → AI özeti grounded olsun
    for (final c in await repo.queryCells(since: DateTime(2026, 6, 6), until: DateTime(2026, 6, 7))) {
      await brain.indexAndLink(c);
    }

    final digest = BrainDigestService(repo, brain);
    final out = await digest.buildDigest(
      day: DateTime(2026, 6, 6),
      trackedMetrics: ['sleep', 'mood'],
    );

    expect(out.cellsToday, 2); // 6 Haziran: 1 sleep + 1 mood
    expect(out.hasInsights, isTrue);
    expect({out.insights.first.metricA, out.insights.first.metricB},
        {'sleep', 'mood'});
    expect(out.aiGrounded, isTrue);
    expect(out.narrative, 'günlük özet');
  });

  test('model yokken (stub): özet boş ama akış patlamaz', () async {
    await _addMeasure(repo, 'water', 6, 3);
    final brain =
        BrainService(repo: repo, index: index, ai: const LocalAiServiceStub());
    final out = await BrainDigestService(repo, brain).buildDigest(
      day: DateTime(2026, 6, 6),
      trackedMetrics: ['water'],
    );
    expect(out.cellsToday, 1);
    expect(out.aiGrounded, isFalse);
    expect(out.narrative, isEmpty);
  });
}
