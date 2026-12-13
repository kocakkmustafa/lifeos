import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/correlation_candidate.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';

Future<void> _addMetric(
  InMemoryBrainRepository repo,
  String kind,
  Map<int, double> dayToValue, // ayın günü → değer
) async {
  for (final e in dayToValue.entries) {
    final at = DateTime(2026, 5, e.key, 21);
    await repo.upsertCell(
      Cell(
        id: '$kind-${e.key}',
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: kind,
        label: kind,
        occurredAt: at,
        recordedAt: at,
        provenance: Provenance.aiInferred,
        data: {'value': e.value},
      ),
    );
  }
}

void main() {
  late InMemoryBrainRepository repo;
  late BrainInsightService svc;
  setUp(() {
    repo = InMemoryBrainRepository();
    svc = BrainInsightService(repo);
  });

  test(
    'güçlü pozitif örüntü bulunur (dürüst, nedensellik-değil notu)',
    () async {
      // uyku ve ruh hali aynı yönde, 6 ortak gün
      await _addMetric(repo, 'sleep', {1: 6, 2: 7, 3: 8, 4: 5, 5: 9, 6: 7});
      await _addMetric(repo, 'mood', {1: 3, 2: 4, 3: 5, 4: 2, 5: 6, 6: 4});

      final out = await svc.scan(['sleep', 'mood']);
      expect(out, isNotEmpty);
      final ins = out.first;
      expect({ins.metricA, ins.metricB}, {'sleep', 'mood'});
      expect(ins.r, greaterThan(0.85)); // güçlü pozitif
      expect(ins.verdict, CorrelationVerdict.strong);
      expect(ins.note.toLowerCase(), contains('nedensellik'));
    },
  );

  test('yalnız ORTAK günler hizalanır', () async {
    // steps yalnız 1-3, water yalnız 2-6 → ortak yalnız 2,3 (n=2 < minN) → içgörü yok
    await _addMetric(repo, 'steps', {1: 8000, 2: 9000, 3: 7000});
    await _addMetric(repo, 'water', {2: 2, 3: 3, 4: 2, 5: 3, 6: 2});
    final out = await svc.scan(['steps', 'water']);
    expect(out, isEmpty); // yetersiz ortak gün
  });

  test('zayıf korelasyon içgörü üretmez', () async {
    await _addMetric(repo, 'a', {1: 1, 2: 9, 3: 2, 4: 8, 5: 3, 6: 7});
    await _addMetric(repo, 'b', {1: 5, 2: 5, 3: 6, 4: 4, 5: 5, 6: 5});
    final out = await svc.scan(['a', 'b']);
    expect(out, isEmpty);
  });

  test('birden çok metrik: tüm çiftler taranır', () async {
    await _addMetric(repo, 'x', {1: 1, 2: 2, 3: 3, 4: 4, 5: 5, 6: 6});
    await _addMetric(repo, 'y', {
      1: 2,
      2: 4,
      3: 6,
      4: 8,
      5: 10,
      6: 12,
    }); // x ile mükemmel
    await _addMetric(repo, 'z', {
      1: 9,
      2: 9,
      3: 9,
      4: 9,
      5: 9,
      6: 9,
    }); // sabit → korelasyon yok
    final out = await svc.scan(['x', 'y', 'z']);
    // x-y güçlü; x-z ve y-z sabit-seri (insufficient) → yalnız x-y
    expect(out.length, 1);
    expect({out.first.metricA, out.first.metricB}, {'x', 'y'});
  });
}
