import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';

/// F3.1 — mentör hafızası: onaylı kayıtlardan (beyin hücreleri) hesaplanan
/// içgörülerden profil olgusu türetir. Saf ve deterministik; AI kullanmaz.
///
/// Kurallar (docs/design/anlati-alan-mentor.md §6):
/// - Yalnız FDR + gecikme kapısından geçen içgörüden olgu türetilir
///   ([confidenceWeight] null değilse); güven o düzeyin ağırlığıdır.
/// - Her olgu kaynağına bağlıdır ([MemoryFact.sourceRefs] = metrik türleri).
///   Kaynak kayıtlar silinip içgörü kaybolunca olgu da silinir; bunu
///   [MemoryFactsService.syncDerived] türetilen kümenin dışında kalan olguları
///   kaldırarak yapar.
/// - Hassas kategoriler (sağlık, finans) varsayılan açıktır (K3); kapalı
///   kategoriye dokunan içgörüden olgu türetilmez.
/// - [MemoryFact.content] modele giden kanonik İngilizce cümledir; ekran
///   kendi dilinde cümleyi [MemoryFact.lagDays] / [MemoryFact.positive]
///   alanlarından kurar.
const int kMaxDerivedFacts = 20;

/// Kategori anahtarları (tercih ve [MemoryFact.sensitive] için ortak).
abstract final class MemorySensitive {
  static const health = 'health';
  static const finance = 'finance';
  static const relationships = 'relationships';
  static const all = [health, finance, relationships];
}

/// Bir metriğin hassas kategorisi; null = hassas değil.
String? sensitiveOfDomain(LifeDomain? domain) => switch (domain) {
  LifeDomain.health => MemorySensitive.health,
  LifeDomain.finance => MemorySensitive.finance,
  _ => null,
};

List<MemoryFact> deriveInsightFacts(
  List<CrossMetricInsight> insights, {
  required Map<String, LifeDomain> domains,
  required Set<String> enabledSensitive,
  required DateTime now,
  int max = kMaxDerivedFacts,
}) {
  final out = <MemoryFact>[];
  for (final ins in insights) {
    if (out.length >= max) break;
    // FDR + gecikme kapısından geçmeyen (ya da güveni hesaplanmamış) ilişki
    // olgu olmaz: hafızaya, isteme ve mentör bildirimine girmez. Önceden
    // türetilmiş olgusu syncDerived'da kümenin dışında kaldığı için silinir.
    final confidence = confidenceWeight(ins.confidence);
    if (confidence == null) continue;
    final cats = {
      sensitiveOfDomain(domains[ins.metricA]),
      sensitiveOfDomain(domains[ins.metricB]),
    }.whereType<String>().toSet();
    if (!enabledSensitive.containsAll(cats)) continue;
    final primary = cats.contains(MemorySensitive.finance)
        ? MemorySensitive.finance
        : (cats.isEmpty ? null : cats.first);
    final when = switch (ins.lagDays) {
      <= 0 => '',
      1 => ', the next day',
      final n => ', $n days later',
    };
    final dir = ins.r >= 0 ? 'higher' : 'lower';
    out.add(
      MemoryFact(
        id: derivedFactId(ins.key),
        content:
            'Pattern from confirmed records: when "${ins.metricA}" is '
            'higher$when "${ins.metricB}" tends to be $dir '
            '(n=${ins.n}, r=${ins.r.toStringAsFixed(2)}). '
            'Correlation, not causation.',
        category: 'insight',
        confidence: confidence,
        addedAt: now.toIso8601String(),
        derivedKey: ins.key,
        sourceRefs: [ins.metricA, ins.metricB],
        sensitive: primary,
        lagDays: ins.lagDays,
        positive: ins.r >= 0,
      ),
    );
  }
  return out;
}

String derivedFactId(String key) => 'derived:$key';
