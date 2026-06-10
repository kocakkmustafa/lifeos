import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/reconciliation.dart';
import 'package:lifeos/features/brain/domain/z_report_pipeline.dart';

void main() {
  final day = DateTime(2026, 5, 31);

  /// Sabit çıktı veren fake extractor üretir (LLM yerine).
  MetricExtractor fakeExtractor(List<ExtractedMetric> out) =>
      (_) async => out;

  group('ZReportPipeline.process — mutabakat + ölçüm hücresi', () {
    test(
        'KANONİK: water [increment 2, total 3] → tek hücre value=3 (5 DEĞİL), '
        'onay yok', () async {
      final repo = InMemoryBrainRepository();
      final pipeline = ZReportPipeline(
        repo,
        fakeExtractor(const [
          ExtractedMetric(
            metricKind: 'water',
            domain: LifeDomain.health,
            value: 2,
            kind: ObservationKind.increment,
            unit: 'L',
          ),
          ExtractedMetric(
            metricKind: 'water',
            domain: LifeDomain.health,
            value: 3,
            kind: ObservationKind.total,
            unit: 'L',
          ),
        ]),
      );

      final r = await pipeline.process('akşam raporu', day: day);

      expect(r.cells, hasLength(1));
      expect(r.needsConfirmation, isEmpty);

      final cell = r.cells.single;
      expect(cell.kind, 'water');
      expect(cell.family, CellFamily.measurement);
      expect(cell.domain, LifeDomain.health);
      expect(cell.data['value'], 3); // toplam esas; 2+3=5 DEĞİL
      expect(cell.data['unit'], 'L');
      expect(cell.confidence, 0.8); // onay gerekmedi → yüksek güven
      expect(cell.id, 'zr:${day.toIso8601String()}:water');

      // Beyne gerçekten upsert edildi mi?
      final stored = await repo.cellById('zr:${day.toIso8601String()}:water');
      expect(stored, isNotNull);
      expect(stored!.data['value'], 3);
      expect(await repo.cellCount(), 1);
    });

    test('çakışma: increment 3 + total 2 → needsConfirmation içinde water',
        () async {
      final repo = InMemoryBrainRepository();
      final pipeline = ZReportPipeline(
        repo,
        fakeExtractor(const [
          ExtractedMetric(
            metricKind: 'water',
            domain: LifeDomain.health,
            value: 3,
            kind: ObservationKind.increment,
            unit: 'L',
          ),
          ExtractedMetric(
            metricKind: 'water',
            domain: LifeDomain.health,
            value: 2,
            kind: ObservationKind.total,
            unit: 'L',
          ),
        ]),
      );

      final r = await pipeline.process('çelişkili rapor', day: day);

      expect(r.needsConfirmation, contains('water'));
      // Hücre yine oluşturulur ama düşük güvenle işaretlenir.
      expect(r.cells, hasLength(1));
      expect(r.cells.single.confidence, 0.5);
    });

    test('çoklu metrik: water + steps → 2 hücre', () async {
      final repo = InMemoryBrainRepository();
      final pipeline = ZReportPipeline(
        repo,
        fakeExtractor(const [
          ExtractedMetric(
            metricKind: 'water',
            domain: LifeDomain.health,
            value: 3,
            kind: ObservationKind.total,
            unit: 'L',
          ),
          ExtractedMetric(
            metricKind: 'steps',
            domain: LifeDomain.health,
            value: 8000,
            kind: ObservationKind.total,
            unit: 'adım',
          ),
        ]),
      );

      final r = await pipeline.process('su ve adım', day: day);

      expect(r.cells, hasLength(2));
      expect(r.needsConfirmation, isEmpty);

      final kinds = r.cells.map((c) => c.kind).toSet();
      expect(kinds, {'water', 'steps'});
      expect(await repo.cellCount(), 2);

      final steps = r.cells.firstWhere((c) => c.kind == 'steps');
      expect(steps.data['value'], 8000);
      expect(steps.data['unit'], 'adım');
    });

    test('boş transkript (extractor boş) → boş sonuç, hiç hücre yok', () async {
      final repo = InMemoryBrainRepository();
      final pipeline = ZReportPipeline(repo, fakeExtractor(const []));

      final r = await pipeline.process('', day: day);

      expect(r.cells, isEmpty);
      expect(r.needsConfirmation, isEmpty);
      expect(await repo.cellCount(), 0);
    });

    test(
        'priorByMetric ile birleştirme: gün-içi 2 (artımlı, önceki) + '
        'Z-rapor 5 (toplam) → 5, çift sayma yok', () async {
      final repo = InMemoryBrainRepository();
      final pipeline = ZReportPipeline(
        repo,
        fakeExtractor(const [
          ExtractedMetric(
            metricKind: 'water',
            domain: LifeDomain.health,
            value: 5,
            kind: ObservationKind.total,
            unit: 'L',
          ),
        ]),
      );

      final r = await pipeline.process(
        'günü 5L ile bitirdim',
        day: day,
        priorByMetric: {
          'water': [
            MetricObservation(
              value: 2,
              kind: ObservationKind.increment,
              provenance: Provenance.userStated,
              at: day,
            ),
          ],
        },
      );

      expect(r.cells, hasLength(1));
      expect(r.needsConfirmation, isEmpty);
      expect(r.cells.single.data['value'], 5); // 2+5=7 DEĞİL; toplam esas
    });

    test(
        'priorByMetric çakışması: önceki artımlı 9 + Z-rapor toplam 4 → '
        'onay ister', () async {
      final repo = InMemoryBrainRepository();
      final pipeline = ZReportPipeline(
        repo,
        fakeExtractor(const [
          ExtractedMetric(
            metricKind: 'water',
            domain: LifeDomain.health,
            value: 4,
            kind: ObservationKind.total,
            unit: 'L',
          ),
        ]),
      );

      final r = await pipeline.process(
        'günü 4L ile bitirdim',
        day: day,
        priorByMetric: {
          'water': [
            MetricObservation(
              value: 9,
              kind: ObservationKind.increment,
              provenance: Provenance.userStated,
              at: day,
            ),
          ],
        },
      );

      expect(r.needsConfirmation, contains('water'));
      expect(r.cells.single.confidence, 0.5);
    });

    test('reasoning ve audit izi data alanına yansır (şeffaflık)', () async {
      final repo = InMemoryBrainRepository();
      final pipeline = ZReportPipeline(
        repo,
        fakeExtractor(const [
          ExtractedMetric(
            metricKind: 'water',
            domain: LifeDomain.health,
            value: 2,
            kind: ObservationKind.increment,
            unit: 'L',
          ),
          ExtractedMetric(
            metricKind: 'water',
            domain: LifeDomain.health,
            value: 3,
            kind: ObservationKind.total,
            unit: 'L',
          ),
        ]),
      );

      final r = await pipeline.process('rapor', day: day);
      final reasoning = r.cells.single.data['reasoning'];
      expect(reasoning, isA<String>());
      expect(reasoning as String, isNotEmpty);
    });
  });
}
