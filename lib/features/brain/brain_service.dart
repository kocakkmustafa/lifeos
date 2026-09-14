import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/edge_builder.dart';
import 'package:lifeos/features/brain/domain/graph_rag.dart';
import 'package:lifeos/features/brain/domain/reconciliation.dart';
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

/// Beynin tek orkestrasyon kapısı (facade): yakalama → mutabakat → hücre →
/// embed+indeks → kenar-kurma → GraphRAG → Gemma öneri. Üst katman (UI/diğer
/// feature'lar) yalnız bunu kullanır; iç bileşenleri bilmez.
class BrainService {
  BrainService({
    required this.repo,
    required this.index,
    required this.ai,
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

  /// Z-raporunu UÇTAN UCA işler: çıkar → mutabakat → ölçüm hücreleri → her
  /// hücreyi embed et + indeksle + anlamsal kenarlarını kur.
  Future<ZReportResult> ingestZReport(
    String transcript, {
    required DateTime day,
    Map<String, List<MetricObservation>> priorByMetric = const {},
  }) async {
    _checkCurrent();
    final pipeline = ZReportPipeline(repo, (t) async {
      _checkCurrent();
      final raw = await ai.extractStructured(t, _zSchema);
      _checkCurrent();
      return parseExtractedMetrics(raw);
    });
    final result = await pipeline.process(
      transcript,
      day: day,
      priorByMetric: priorByMetric,
    );
    for (final cell in result.cells) {
      await indexAndLink(cell);
    }
    _checkCurrent();
    return result;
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
  Future<BrainAnswer> answer(String query, {int maxTokens = 4096}) async {
    _checkCurrent();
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
    checkCurrent: ref.watch(brainSessionProvider).checkCurrent,
  );
});
