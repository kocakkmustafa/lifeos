import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/reconciliation.dart';
import 'package:lifeos/features/brain/domain/z_report_pipeline.dart';

void main() {
  final day = DateTime(2026, 10, 16);
  ExtractedMetric water(double value, String unit) => ExtractedMetric(
    metricKind: 'water',
    domain: LifeDomain.health,
    value: value,
    kind: ObservationKind.increment,
    unit: unit,
  );
  test(
    'processing only previews; no measurement is stored before consent',
    () async {
      final repo = InMemoryBrainRepository();
      final preview = await ZReportPipeline(
        repo,
        (_) async => [water(500, 'ml')],
      ).process('SYNTHETIC', day: day);
      expect(preview.cells, hasLength(1));
      expect(await repo.cellCount(), 0);
    },
  );
  test(
    'separate equal increments remain separate events in report sum',
    () async {
      final preview = await ZReportPipeline(
        InMemoryBrainRepository(),
        (_) async => [water(500, 'ml'), water(500, 'ml')],
      ).process('SYNTHETIC500 at9and500 at10', day: day);
      expect(preview.cells.single.data['value'], 1000);
    },
  );
  test('compatible mixed water units normalize before combining', () async {
    final preview = await ZReportPipeline(
      InMemoryBrainRepository(),
      (_) async => [water(2, 'L'), water(500, 'ml')],
    ).process('SYNTHETIC', day: day);
    expect(preview.cells.single.data['value'], 2500);
    expect(preview.cells.single.data['unit'], 'ml');
  });
  test(
    'nonfinite measurement cannot become a preview or stored record',
    () async {
      final repo = InMemoryBrainRepository();
      final preview = await ZReportPipeline(
        repo,
        (_) async => [water(double.infinity, 'ml')],
      ).process('SYNTHETIC', day: day);
      expect(preview.cells, isEmpty);
      expect(await repo.cellCount(), 0);
    },
  );
  test('finite amounts outside exact display range are not proposed', () async {
    final preview = await ZReportPipeline(
      InMemoryBrainRepository(),
      (_) async => [water(1e100, 'ml')],
    ).process('SYNTHETIC', day: day);
    expect(preview.cells, isEmpty);
  });
  for (final example in [
    ('sleep', 90.0, 'min', 1.5, 'saat'),
    ('workout', 1.5, 'h', 90.0, 'dk'),
    ('caffeine', 2.0, 'cups', 2.0, 'adet'),
    ('steps', 8000.0, 'steps', 8000.0, 'adım'),
  ]) {
    test(
      'known ${example.$1} unit contract matches recorded daily quantities',
      () async {
        final preview = await ZReportPipeline(
          InMemoryBrainRepository(),
          (_) async => [
            ExtractedMetric(
              metricKind: example.$1,
              domain: LifeDomain.health,
              value: example.$2,
              kind: ObservationKind.total,
              unit: example.$3,
            ),
          ],
        ).process('SYNTHETIC', day: day);
        expect(preview.cells.single.data['value'], example.$4);
        expect(preview.cells.single.data['unit'], example.$5);
      },
    );
  }
}
