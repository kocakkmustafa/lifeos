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
  Set<String> decided = const {},
}) {
  final out = <MemoryFact>[];
  // L2-099: [max] limits what is new; a relation the person already decided
  // on (kept, or said no to) is always let through, so new offers never
  // make a kept one look unsupported.
  var fresh = 0;
  for (final ins in insights) {
    final isDecided = decided.contains(derivedFactId(ins.key));
    if (!isDecided && fresh >= max) continue;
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
    if (!isDecided) fresh++;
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

/// L2-096: ids of derived facts whose insight touches a category the person
/// has not answered yet. Such a fact is not made new, and one stored before
/// is kept as it is (not removed, not rewritten) until the person answers.
/// An insight that also touches a category the person switched off is not
/// held: the off switch removes it.
Set<String> heldInsightFactIds(
  List<CrossMetricInsight> insights, {
  required Map<String, LifeDomain> domains,
  required Set<String> unanswered,
  required Set<String> enabledSensitive,
}) {
  final out = <String>{};
  if (unanswered.isEmpty) return out;
  for (final ins in insights) {
    final cats = {
      sensitiveOfDomain(domains[ins.metricA]),
      sensitiveOfDomain(domains[ins.metricB]),
    }.whereType<String>();
    if (cats.any(unanswered.contains) &&
        cats.every(
          (c) => unanswered.contains(c) || enabledSensitive.contains(c),
        )) {
      out.add(derivedFactId(ins.key));
    }
  }
  return out;
}

/// L2-096: whether a stored derived fact waits for the person's answer:
/// one of its categories (its mark and the domains of its source metrics) is
/// unanswered and none was answered no. Such a fact is kept as it is.
bool waitsForAnswer(
  MemoryFact fact, {
  required Map<String, LifeDomain> domains,
  required Set<String> unanswered,
  required Set<String> enabledSensitive,
}) {
  if (unanswered.isEmpty) return false;
  final cats = {
    ?fact.sensitive,
    for (final ref in fact.sourceRefs) ?sensitiveOfDomain(domains[ref]),
  };
  return cats.any(unanswered.contains) &&
      cats.every((c) => unanswered.contains(c) || enabledSensitive.contains(c));
}

/// L2-096: what one sync of the derived facts may do under the person's
/// answers. Null = all learning is off: nothing is derived and nothing
/// derived before is changed. Otherwise [derived] holds only facts of
/// answered-yes categories, and [hold] tells which stored derived facts wait
/// for an answer (kept as they are, also when their insight is gone).
({List<MemoryFact> derived, bool Function(MemoryFact) hold})? planInsightFacts(
  List<CrossMetricInsight> insights, {
  required Map<String, LifeDomain> domains,
  required bool learning,
  required Set<String> enabledSensitive,
  required Set<String> unanswered,
  required DateTime now,
  Set<String> decided = const {},
}) {
  if (!learning) return null;
  final heldIds = heldInsightFactIds(
    insights,
    domains: domains,
    unanswered: unanswered,
    enabledSensitive: enabledSensitive,
  );
  return (
    derived: deriveInsightFacts(
      insights,
      domains: domains,
      enabledSensitive: enabledSensitive,
      now: now,
      decided: decided,
    ),
    hold: (f) =>
        heldIds.contains(f.id) ||
        waitsForAnswer(
          f,
          domains: domains,
          unanswered: unanswered,
          enabledSensitive: enabledSensitive,
        ),
  );
}
