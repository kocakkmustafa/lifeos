import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/reconciliation.dart';

/// Akşam sesli Z-raporu hattı — LifeOS v2 beyninin "günü kapat" boru hattı.
///
/// Akış: serbest-metin Z-raporu → yapılandırılmış metrikler → mutabakat
/// (çift saymadan) → measurement (ölçüm) hücreleri.
///
/// Tasarım: LLM/Gemma çıkarımı [MetricExtractor] olarak DIŞARIDAN enjekte
/// edilir. Böylece bu boru hattı SAF Dart kalır ve LLM olmadan tam test edilir
/// (fake extractor ile). Çift-saymanın önlenmesi tamamen deterministik
/// [reconcileMetric] motoruna devredilir; aynı gün hem gün-içi (artımlı) hem
/// akşam (toplam) bildirimleri tek doğruya indirgenir.
///
/// SAF domain katmanı: yalnız dart:core + lifeos domain importları.

/// Bir Z-rapor transkriptini yapılandırılmış metriklere çeviren çıkarıcı.
///
/// Gerçekte Gemma 3 4B (cihaz-içi) sağlar; testte fake fonksiyon verilir.
typedef MetricExtractor = Future<List<ExtractedMetric>> Function(
    String transcript);

/// Transkriptten çıkarılan tek bir ham metrik bildirimi.
///
/// Henüz mutabakata girmemiş, kaynak-bazlı (her biri tek bir cümleden) bir
/// gözlemdir. Aynı [metricKind] birden çok kez gelebilir (örn. "2L içtim"
/// + "günü 3L ile bitirdim") → mutabakat motoru bunları çift saymadan tek
/// değere indirger.
class ExtractedMetric {
  /// Makine-okur metrik anahtarı: 'water', 'steps', 'calories'...
  final String metricKind;

  /// Metriğin ait olduğu yaşam alanı.
  final LifeDomain domain;

  /// Çıkarılan sayısal değer.
  final double value;

  /// Bu değer kümülatif (toplam) mı yoksa tek seferlik artış mı?
  final ObservationKind kind;

  /// Birim ('L', 'adım', 'kcal'...). İsteğe bağlı.
  final String unit;

  const ExtractedMetric({
    required this.metricKind,
    required this.domain,
    required this.value,
    required this.kind,
    this.unit = '',
  });
}

/// Z-rapor işleme sonucu: oluşturulan ölçüm hücreleri + onay isteyenler.
class ZReportResult {
  /// Mutabakattan geçip oluşturulan (ve upsert edilen) ölçüm hücreleri.
  final List<Cell> cells;

  /// Çift-sayma/çakışma şüphesi nedeniyle kullanıcı onayı bekleyen metrikler
  /// (metricKind listesi). Bunların hücreleri yine oluşturulur ama düşük
  /// güvenle (confidence 0.5) işaretlenir.
  final List<String> needsConfirmation;

  const ZReportResult({
    required this.cells,
    required this.needsConfirmation,
  });
}

/// Z-rapor boru hattı: transkripti ölçüm hücrelerine dönüştürür ve beyne yazar.
class ZReportPipeline {
  ZReportPipeline(this._repo, this._extract);

  final BrainRepository _repo;
  final MetricExtractor _extract;

  /// Transkripti işler: çıkar → metrik bazında grupla → (varsa önceki gün-içi
  /// gözlemlerle birlikte) mutabakat → ölçüm hücresi oluştur + upsert.
  ///
  /// [day] hücrelerin occurredAt/recordedAt değeri ve id'nin tarih parçasıdır.
  /// [priorByMetric] o gün daha önce kaydedilmiş gün-içi gözlemleri taşır
  /// (metricKind → gözlemler); Z-rapor bunlarla birleştirilerek çift sayma
  /// engellenir.
  Future<ZReportResult> process(
    String transcript, {
    required DateTime day,
    Map<String, List<MetricObservation>> priorByMetric = const {},
  }) async {
    final extracted = await _extract(transcript);

    // metricKind'e göre grupla (ekleme sırasını koru → deterministik çıktı).
    final groups = <String, List<ExtractedMetric>>{};
    for (final m in extracted) {
      groups.putIfAbsent(m.metricKind, () => <ExtractedMetric>[]).add(m);
    }

    final cells = <Cell>[];
    final needsConfirmation = <String>[];

    for (final entry in groups.entries) {
      final metricKind = entry.key;
      final members = entry.value;

      // Grubun domain'i ve birimi: ilk üyeden (grup içi tutarlı varsayılır).
      final domain = members.first.domain;
      final unit = members.first.unit;

      // Çıkarılan ham metrikleri AI-çıkarım gözlemlerine çevir.
      final obs = <MetricObservation>[
        for (final m in members)
          MetricObservation(
            value: m.value,
            kind: m.kind,
            provenance: Provenance.aiInferred,
            at: day,
          ),
        // O güne ait önceden kaydedilmiş gözlemler (varsa) — birleştir.
        ...?priorByMetric[metricKind],
      ];

      final result = reconcileMetric(obs);

      final cell = Cell(
        id: 'zr:${day.toIso8601String()}:$metricKind',
        family: CellFamily.measurement,
        domain: domain,
        kind: metricKind,
        label: metricKind,
        occurredAt: day,
        recordedAt: day,
        provenance: Provenance.aiInferred,
        confidence: result.needsConfirmation ? 0.5 : 0.8,
        data: <String, Object?>{
          'value': result.value,
          'unit': unit,
          'reasoning': result.reasoning,
        },
      );

      await _repo.upsertCell(cell);
      cells.add(cell);

      if (result.needsConfirmation) {
        needsConfirmation.add(metricKind);
      }
    }

    return ZReportResult(cells: cells, needsConfirmation: needsConfirmation);
  }
}
