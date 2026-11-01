import 'package:flutter_gemma/flutter_gemma.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/integrations/flutter_gemma_local_ai_service.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';

class _Embedder extends EmbeddingModel {
  final calls = <({String text, TaskType type})>[];
  bool fail = false;
  @override
  Future<List<double>> generateEmbedding(
    String text, {
    TaskType taskType = TaskType.retrievalQuery,
  }) async {
    calls.add((text: text, type: taskType));
    if (fail) throw StateError('SYNTHETIC_EMBEDDING_FAILURE');
    return [0.25, 0.75];
  }

  @override
  Future<void> close() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unconfigured native call');
}

void main() {
  FlutterGemmaLocalAiService service({
    _Embedder? embedder,
    bool enabled = true,
  }) => FlutterGemmaLocalAiService(
    credentialResolver: (_) async => throw StateError(
      'Credential lookup is forbidden in passive embedding tests',
    ),
    loadedEmbedder: embedder,
    embeddingEnabled: enabled,
  );

  test(
    'legacy embed remains document indexing; explicit query uses query task',
    () async {
      final backend = _Embedder();
      final ai = service(embedder: backend);
      expect(await ai.embed('SYNTHETIC DOCUMENT'), [0.25, 0.75]);
      expect(
        await ai.embedFor(
          'SYNTHETIC QUESTION',
          purpose: EmbeddingPurpose.query,
        ),
        [0.25, 0.75],
      );
      expect(backend.calls.map((v) => v.type), [
        TaskType.retrievalDocument,
        TaskType.retrievalQuery,
      ]);
      expect(backend.calls.map((v) => v.text), [
        'SYNTHETIC DOCUMENT',
        'SYNTHETIC QUESTION',
      ], reason: 'SDK adds the prefix exactly once.');
      expect(backend.calls.first.type.prefix, 'title: none | text: ');
      expect(backend.calls.last.type.prefix, 'task: search result | query: ');
      await ai.dispose();
    },
  );
  test('explicit document task matches existing document behavior', () async {
    final backend = _Embedder();
    final ai = service(embedder: backend);
    await ai.embedFor('SYNTHETIC', purpose: EmbeddingPurpose.document);
    expect(backend.calls.single.type, TaskType.retrievalDocument);
    await ai.dispose();
  });
  test(
    'missing or disabled embedder performs no download or credential lookup',
    () async {
      final missing = service();
      expect(
        await missing.embedFor('SYNTHETIC', purpose: EmbeddingPurpose.query),
        isEmpty,
      );
      final backend = _Embedder();
      final disabled = service(embedder: backend, enabled: false);
      expect(
        await disabled.embedFor('SYNTHETIC', purpose: EmbeddingPurpose.query),
        isEmpty,
      );
      expect(backend.calls, isEmpty);
      await missing.dispose();
      await disabled.dispose();
    },
  );
  test('query and document failures remain unavailable', () async {
    final backend = _Embedder()..fail = true;
    final ai = service(embedder: backend);
    expect(await ai.embed('SYNTHETIC'), isEmpty);
    expect(
      await ai.embedFor('SYNTHETIC', purpose: EmbeddingPurpose.query),
      isEmpty,
    );
    await ai.dispose();
  });
}
