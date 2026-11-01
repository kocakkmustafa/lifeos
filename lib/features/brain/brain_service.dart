import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/features/brain/domain/reconciliation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/features/brain/domain/brain_review_batch.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/edge_builder.dart';
import 'package:lifeos/features/brain/domain/graph_rag.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';
import 'package:lifeos/features/brain/domain/z_report_pipeline.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';

/// Beynin kişiye-özgü bir cevabı + neye dayandığı (şeffaflık).
class BrainAnswer {
  final String text;

  /// Cevabın dayandığı hücreler (GraphRAG bağlamı) — şeffaflık/denetim.
  final List<Cell> usedCells;

  /// Beyne dayandı mı (false = model yok / bağlam boş → üst katman deterministik
  /// fallback göstermeli).
  final bool grounded;

  const BrainAnswer({
    required this.text,
    required this.usedCells,
    required this.grounded,
  });
}

/// `extractStructured` çıktısını [ExtractedMetric] listesine çeviren SAF parser.
///
/// Beklenen şema: `{'metrics': [{'metricKind':str, 'domain':str, 'value':num,
/// 'kind':'total'|'increment'|'unknown', 'unit':str?}, ...]}`. Bozuk/eksik
/// girdiler sessizce atlanır (hata kullanıcıyı boğmaz).
List<ExtractedMetric> parseExtractedMetrics(Map<String, Object?> raw) {
  final list = raw['metrics'];
  if (list is! List) return const [];
  final out = <ExtractedMetric>[];
  for (final item in list) {
    if (item is! Map) continue;
    final metricKind = item['metricKind'];
    final value = item['value'];
    if (metricKind is! String || value is! num) continue;
    final domain = _domainFrom(item['domain']);
    final kind = _kindFrom(item['kind']);
    final unit = item['unit'];
    out.add(
      ExtractedMetric(
        metricKind: metricKind,
        domain: domain,
        value: value.toDouble(),
        kind: kind,
        unit: unit is String ? unit : '',
      ),
    );
  }
  return out;
}

LifeDomain _domainFrom(Object? v) {
  switch (v) {
    case 'health':
      return LifeDomain.health;
    case 'education':
      return LifeDomain.education;
    case 'vehicle':
      return LifeDomain.vehicle;
    case 'finance':
      return LifeDomain.finance;
    default:
      return LifeDomain.life;
  }
}

ObservationKind _kindFrom(Object? v) {
  switch (v) {
    case 'total':
      return ObservationKind.total;
    case 'increment':
      return ObservationKind.increment;
    default:
      return ObservationKind.unknown;
  }
}

/// Undo is deliberately limited to a still-current session and unchanged data.
class ZReportCommit {
  ZReportCommit._(this.batch);
  final BrainReviewBatch batch;
  bool _undone = false;
  bool get undone => _undone;
}

/// Beynin tek orkestrasyon kapısı (facade): yakalama → mutabakat → hücre →
/// embed+indeks → kenar-kurma → GraphRAG → Gemma öneri. Üst katman (UI/diğer
/// feature'lar) yalnız bunu kullanır; iç bileşenleri bilmez.
class BrainService {
  BrainService({
    required this.repo,
    required this.index,
    required this.ai,
    this.gateway,
    EdgeBuilder? edgeBuilder,
    GraphRagRetriever? rag,
    void Function()? checkCurrent,
  }) : edgeBuilder = edgeBuilder ?? EdgeBuilder(repo, index),
       rag = rag ?? GraphRagRetriever(repo, index),
       _checkCurrent = checkCurrent ?? _unscoped;

  static void _unscoped() {}
  final void Function() _checkCurrent;

  final BrainRepository repo;
  final SemanticIndex index;
  final LocalAiService ai;
  final AiGatewayClient? gateway;
  final EdgeBuilder edgeBuilder;
  final GraphRagRetriever rag;

  static const Map<String, Object?> _zSchema = {
    'metrics': [
      {
        'metricKind': 'string',
        'domain': 'health|life|education|vehicle|finance',
        'value': 'number',
        'kind': 'total|increment|unknown',
        'unit': 'string',
      },
    ],
  };

  /// Read-only extraction/preview. Persistence requires [confirmZReport].
  Future<ZReportResult> ingestZReport(
    String transcript, {
    required DateTime day,
  }) => _ingestZReport(transcript, day: day);

  Future<ZReportResult> ingestZReportApproved(
    String transcript, {
    required DateTime day,
    required AiTextGrant sharing,
  }) => _ingestZReport(transcript, day: day, sharing: sharing);

  Future<ZReportResult> _ingestZReport(
    String transcript, {
    required DateTime day,
    AiTextGrant? sharing,
  }) async {
    _checkCurrent();
    final pipeline = ZReportPipeline(repo, (t) async {
      _checkCurrent();
      final remote = gateway;
      final Map<String, Object?> raw;
      if (remote != null) {
        if (sharing == null) throw const AiGatewayException('consent_required');
        final result = await remote.execute(
          sharing,
          AiTextTask.metricsExtract,
          t,
        );
        if (result is! Map<String, dynamic>) {
          throw const AiGatewayException('unavailable');
        }
        raw = result;
      } else {
        raw = await ai.extractStructured(t, _zSchema);
      }
      _checkCurrent();
      return parseExtractedMetrics(raw);
    });
    final result = await pipeline.process(transcript, day: day);
    _checkCurrent();
    _previews.add(result);
    return result;
  }

  final _previews = <ZReportResult>{};
  final _savedPreviews = <ZReportResult, ZReportCommit>{};
  void discardZReport(ZReportResult preview) {
    _previews.remove(preview);
  }

  final _saving = <ZReportResult, Future<ZReportCommit>>{};
  final _savingIds = <ZReportResult, Set<String>>{};
  final _commits = <ZReportCommit>{};
  final _undoing = <ZReportCommit, Future<void>>{};

  /// Explicit consent for selected NEW metrics; repeated taps share one save.
  Future<ZReportCommit> confirmZReport(
    ZReportResult preview,
    Set<String> selectedIds,
  ) {
    _checkCurrent();
    final saved = _savedPreviews[preview];
    if (saved != null && !saved.undone) {
      return saved.batch.ids.length == selectedIds.length &&
              saved.batch.ids.containsAll(selectedIds)
          ? Future.value(saved)
          : Future.error(const BrainReviewConflict());
    }
    final pending = _saving[preview];
    if (pending != null) {
      final requested = _savingIds[preview]!;
      return requested.length == selectedIds.length &&
              requested.containsAll(selectedIds)
          ? pending
          : Future.error(const BrainReviewConflict());
    }
    _savingIds[preview] = Set.unmodifiable(selectedIds);
    final future = _confirmZReport(preview, Set.of(selectedIds));
    _saving[preview] = future;
    return future.whenComplete(() {
      _saving.remove(preview);
      _savingIds.remove(preview);
    });
  }

  Future<ZReportCommit> _confirmZReport(
    ZReportResult preview,
    Set<String> selectedIds,
  ) async {
    void checkPreview() {
      _checkCurrent();
      if (!_previews.contains(preview)) throw const BrainReviewConflict();
    }

    checkPreview();
    if (!_previews.contains(preview) ||
        repo is! BrainReviewRepository ||
        selectedIds.isEmpty) {
      throw const BrainReviewConflict();
    }
    final selected = preview.cells
        .where((c) => selectedIds.contains(c.id))
        .toList();
    if (selected.length != selectedIds.length ||
        selected.any((c) => !preview.canSave(c))) {
      throw const BrainReviewConflict();
    }
    final token = const Uuid().v4();
    final now = DateTime.now();
    final cells = selected
        .map(
          (c) => Cell(
            id: c.id,
            family: c.family,
            domain: c.domain,
            kind: c.kind,
            label: c.label,
            occurredAt: c.occurredAt,
            recordedAt: now,
            provenance: Provenance.userStated,
            confidence: 1.0,
            data: Map.unmodifiable({
              ...c.data,
              'reasoning': 'User confirmed normalized daily summary.',
              'source': 'z_report_review',
              'reviewToken': token,
            }),
          ),
        )
        .toList();
    final vectors = <String, List<double>>{};
    final edges = <Edge>[];
    // All AI/search planning happens before any persistent mutation.
    for (final cell in cells) {
      final vector = await ai.embed(_cellText(cell));
      checkPreview();
      if (vector.isEmpty) continue;
      if (vector.any((v) => !v.isFinite)) throw const BrainReviewConflict();
      vectors[cell.id] = List.of(vector);
      for (final neighbor in await index.nearest(vector, k: 9)) {
        checkPreview();
        if (neighbor.id == cell.id ||
            !neighbor.score.isFinite ||
            neighbor.score < 0.8) {
          continue;
        }
        if (await repo.cellById(neighbor.id) == null) continue;
        edges.add(
          Edge(
            id: 'sem:${cell.id}->${neighbor.id}',
            fromCellId: cell.id,
            toCellId: neighbor.id,
            type: EdgeType.semantic,
            weight: neighbor.score,
            confidence: neighbor.score,
            provenance: Provenance.deterministic,
          ),
        );
      }
    }
    checkPreview();
    final batch = BrainReviewBatch(
      cells: cells,
      edges: edges,
      vectors: vectors,
    );
    final storage = repo as BrainReviewRepository;
    await storage.insertReview(batch, checkCurrent: checkPreview);
    _checkCurrent();
    final receipt = ZReportCommit._(batch);
    _previews.remove(preview);
    _commits.add(receipt);
    _savedPreviews[preview] = receipt;
    if (!storage.storesReviewVectors) {
      for (final entry in vectors.entries) {
        try {
          await index.put(entry.key, entry.value);
        } catch (_) {
          /* derived memory cache */
        }
        _checkCurrent();
      }
    }
    return receipt;
  }

  Future<void> undoZReport(ZReportCommit receipt) {
    _checkCurrent();
    if (receipt._undone && _commits.contains(receipt)) return Future.value();
    final pending = _undoing[receipt];
    if (pending != null) return pending;
    final future = _undoZReport(receipt);
    _undoing[receipt] = future;
    return future.whenComplete(() {
      _undoing.remove(receipt);
    });
  }

  Future<void> _undoZReport(ZReportCommit receipt) async {
    _checkCurrent();
    if (!_commits.contains(receipt) || repo is! BrainReviewRepository) {
      throw const BrainReviewConflict();
    }
    final storage = repo as BrainReviewRepository;
    await storage.undoReview(receipt.batch, checkCurrent: _checkCurrent);
    _checkCurrent();
    receipt._undone = true;
    if (!storage.storesReviewVectors) {
      for (final id in receipt.batch.ids) {
        try {
          await index.remove(id);
        } catch (_) {
          /* derived memory cache */
        }
        _checkCurrent();
      }
    }
  }

  /// Tek bir hücreyi embed et → indeksle → anlamsal kenarlarını kur. Model yoksa
  /// (embed boş) sessizce atlar — deterministik akış (mutabakat/hücre) bozulmaz.
  Future<void> indexAndLink(Cell cell) async {
    _checkCurrent();
    final vec = await ai.embed(_cellText(cell));
    _checkCurrent();
    if (vec.isEmpty) return;
    await index.put(cell.id, vec);
    await edgeBuilder.buildSemanticEdges(cell.id, vec);
    _checkCurrent();
  }

  /// Kişiye-özgü öneri/analiz: sorgu → embed → GraphRAG bağlam → Gemma.
  /// Model/bağlam yoksa grounded=false döner (üst katman deterministik gösterir).
  Future<BrainAnswer> answerApproved(String query, AiTextGrant sharing) async {
    _checkCurrent();
    final remote = gateway;
    if (remote == null) throw const AiGatewayException('disabled');
    // First slice sends only the question explicitly reviewed by the user.
    // No automatic retrieval/export of local health, finance or other cells.
    final text = await remote.execute(sharing, AiTextTask.ask, query);
    _checkCurrent();
    if (text is! String || text.trim().isEmpty) {
      throw const AiGatewayException('unavailable');
    }
    return BrainAnswer(text: text, usedCells: const [], grounded: false);
  }

  Future<BrainAnswer> answer(String query, {int maxTokens = 4096}) async {
    _checkCurrent();
    if (gateway != null) throw const AiGatewayException('consent_required');
    final qv = await ai.embed(query);
    _checkCurrent();
    if (qv.isEmpty) {
      return const BrainAnswer(text: '', usedCells: [], grounded: false);
    }
    final ctx = await rag.retrieve(queryVector: qv);
    _checkCurrent();
    if (ctx.isEmpty) {
      return const BrainAnswer(text: '', usedCells: [], grounded: false);
    }
    final text = await ai.generate(
      _answerPrompt(query, ctx),
      maxTokens: maxTokens,
    );
    _checkCurrent();
    return BrainAnswer(text: text, usedCells: ctx.cells, grounded: true);
  }

  String _cellText(Cell c) => '${c.label} ${c.kind} ${c.data}';

  /// GraphRAG bağlamını + soruyu Türkçe prompt'a çevirir. GÜVENLİK ilkesi
  /// (D-etik): ASLA teşhis / al-sat tavsiyesi; sadece kullanıcının kendi
  /// verisine dayalı, dürüst, destekleyici öneri.
  String _answerPrompt(String query, RetrievedContext ctx) {
    final b = StringBuffer()
      ..writeln(
        'Kullanıcının kişisel yaşam verisine dayanarak Türkçe, kısa ve '
        'destekleyici bir cevap ver. KURAL: tıbbi teşhis koyma, ilaç/doz '
        'önerme, finansal al-sat tavsiyesi verme; gerekiyorsa uzmana yönlendir. '
        'Yalnız aşağıdaki bağlama dayan, uydurma.',
      )
      ..writeln('\n=== KULLANICI BAĞLAMI (hücreler) ===');
    for (final c in ctx.cells) {
      b.writeln('- [${c.domain.name}/${c.kind}] ${c.label}: ${c.data}');
    }
    b
      ..writeln('\n=== SORU ===')
      ..writeln(query);
    return b.toString();
  }
}

final brainServiceProvider = Provider<BrainService>((ref) {
  return BrainService(
    repo: ref.watch(brainRepositoryProvider),
    index: ref.watch(semanticIndexProvider),
    ai: ref.watch(localAiServiceProvider),
    gateway: ref.watch(aiGatewayClientProvider),
    checkCurrent: ref.watch(brainSessionProvider).checkCurrent,
  );
});
