// LIFE-093 (kaldırılan test → API yolu): eski `embedding_purpose_test.dart`
// FlutterGemmaLocalAiService'i ölçüyordu. Modelden BAĞIMSIZ olan sözleşme —
// belge/sorgu amaç ayrımı, "gömme yok = boş liste", "sağlayıcı hatası gömme
// yok sayılır" — bulut gömmenin (LIFE-103a) arkasına bağlanacağı
// `BrainEmbedder` dikişine taşındı. Yalnız modele ait olanlar (SDK
// `TaskType` önek dizgileri, kimlik bilgisi/indirme yok, "etkin" bayrağı)
// kodla birlikte gitti.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/integrations/brain_embedder.dart';

/// Aldığı amaç ve metni kaydeden sahte sağlayıcı; isteğe bağlı hata atar.
class _Recorder implements BrainEmbedder {
  _Recorder({this.fail = false});
  final bool fail;
  final calls = <({String text, EmbeddingPurpose purpose})>[];

  @override
  Future<List<double>> embed(
    String text, {
    EmbeddingPurpose purpose = EmbeddingPurpose.document,
  }) async {
    calls.add((text: text, purpose: purpose));
    if (fail) throw StateError('SYNTHETIC_EMBEDDING_FAILURE');
    return const [0.25, 0.75];
  }
}

Cell _cell(String id) => Cell(
  id: id,
  family: CellFamily.measurement,
  domain: LifeDomain.health,
  kind: 'water',
  label: 'SYNTHETIC LABEL',
  occurredAt: DateTime(2026, 12, 3),
  recordedAt: DateTime(2026, 12, 3),
  provenance: Provenance.userStated,
  data: const {'value': 500},
);

Map<String, Object?> _extracted() => {
  'metrics': [
    {
      'metricKind': 'water',
      'domain': 'health',
      'value': 2,
      'kind': 'increment',
      'unit': 'L',
    },
    {
      'metricKind': 'sleep',
      'domain': 'health',
      'value': 7,
      'kind': 'total',
      'unit': 'saat',
    },
  ],
};

void main() {
  test(
    'dizinleme DAİMA belge amacıyla gömer ve hücre metnini değiştirmeden geçirir',
    () async {
      final backend = _Recorder();
      final index = InMemorySemanticIndex();
      final brain = BrainService(
        repo: InMemoryBrainRepository(),
        index: index,
        embedder: backend,
      );
      final cell = _cell('c1');
      await brain.repo.upsertCell(cell);
      await brain.indexAndLink(cell);

      expect(backend.calls, hasLength(1));
      expect(backend.calls.single.purpose, EmbeddingPurpose.document);
      expect(backend.calls.single.text, contains('SYNTHETIC LABEL'));
      expect(await index.size(), 1);
    },
  );

  test(
    'Z-rapor önizleme yolu da yalnız belge amacıyla gömer (sorgu amacı sızmaz)',
    () async {
      final backend = _Recorder();
      final brain = BrainService(
        repo: InMemoryBrainRepository(),
        index: InMemorySemanticIndex(),
        embedder: backend,
        extractor: (transcript) async => _extracted(),
      );
      final preview = await brain.ingestZReport(
        'SYNTHETIC',
        day: DateTime(2026, 12, 3),
      );
      await brain.confirmZReport(
        preview,
        preview.cells.map((c) => c.id).toSet(),
      );

      expect(backend.calls, isNotEmpty);
      expect(backend.calls.map((c) => c.purpose).toSet(), {
        EmbeddingPurpose.document,
      });
    },
  );

  test(
    'gömme yok (NoBrainEmbedder): iki amaçta da boş, ağ ve hata yok',
    () async {
      const none = NoBrainEmbedder();
      expect(await none.embed('SYNTHETIC'), isEmpty);
      expect(
        await none.embed('SYNTHETIC', purpose: EmbeddingPurpose.query),
        isEmpty,
      );
    },
  );

  test(
    'sağlayıcı hatası gömme yok sayılır: hücre yazımı bozulmaz, indeks boş kalır',
    () async {
      final backend = _Recorder(fail: true);
      final repo = InMemoryBrainRepository();
      final index = InMemorySemanticIndex();
      final brain = BrainService(
        repo: repo,
        index: index,
        embedder: backend,
        extractor: (transcript) async => _extracted(),
      );
      // Z-rapor yolu: önizleme + onaylı yazım, sağlayıcı her seferinde atar.
      final preview = await brain.ingestZReport(
        'SYNTHETIC',
        day: DateTime(2026, 12, 3),
      );
      await brain.confirmZReport(
        preview,
        preview.cells.map((c) => c.id).toSet(),
      );
      final written = await repo.cellCount();
      expect(written, preview.cells.length);
      expect(written, greaterThan(0), reason: 'hücreler yazıldı');

      // Tek hücre yolu: indexAndLink atmaz, indeks boş kalır.
      final cell = _cell('c1');
      await repo.upsertCell(cell);
      await brain.indexAndLink(cell);

      expect(backend.calls, isNotEmpty, reason: 'sağlayıcı gerçekten çağrıldı');
      expect(await repo.cellCount(), written + 1);
      expect(await index.size(), 0, reason: 'gömme yok → indeks yok');
    },
  );
}
