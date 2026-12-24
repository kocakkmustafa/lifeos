import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';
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

  test(
    'E18: açık "olmadı" (absent) 0 olarak girer; kayıtsız gün dışlanır',
    () async {
      await _addMetric(repo, 'coffee', {
        1: 3,
        2: 2,
        3: 3,
        4: 1,
        5: 2,
      }); // 6. gün: olmadı
      final at = DateTime(2026, 5, 6, 21);
      await repo.upsertCell(
        Cell(
          id: 'coffee-6',
          family: CellFamily.measurement,
          domain: LifeDomain.health,
          kind: 'coffee',
          label: 'coffee',
          occurredAt: at,
          recordedAt: at,
          provenance: Provenance.userStated,
          data: {'absent': true},
        ),
      );
      // 7. gün: coffee kaydı yok (bahsedilmedi); mood var → dışlanır
      await _addMetric(repo, 'mood', {
        1: 5,
        2: 4,
        3: 6,
        4: 2,
        5: 4,
        6: 1,
        7: 9,
      });

      final out = await svc.scan(['coffee', 'mood'], minN: 6);
      expect(out, hasLength(1));
      expect(out.first.n, 6); // 5 değer + 1 "olmadı"; 7. gün girmez
      expect(out.first.r, greaterThan(0.85));

      // L2-098: scanV2 shows no card under 14 matched days; the same
      // pairing (absent = 0, day 7 left out) is visible in its pending pair.
      final v2 = await svc.scanV2(['coffee', 'mood'], minN: 6);
      expect(v2.insights, isEmpty);
      expect(v2.pending.single.n, 6);
      expect(v2.pending.single.daysNeeded, kMinConfidenceDays - 6);
    },
  );

  Future<void> putData(
    String kind,
    int day,
    int hour,
    Map<String, Object?> data,
  ) async {
    final at = DateTime(2026, 5, day, hour);
    await repo.upsertCell(
      Cell(
        id: '$kind-$day-$hour',
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: kind,
        label: kind,
        occurredAt: at,
        recordedAt: at,
        provenance: Provenance.userStated,
        data: data,
      ),
    );
  }

  test('E18: aynı gün değerden sonra boş kayıt değeri silmez', () async {
    await _addMetric(repo, 'coffee', {1: 3, 2: 2, 3: 3, 4: 1, 5: 2, 6: 4});
    await putData('coffee', 6, 22, {}); // ne value ne absent → bahsedilmedi
    await _addMetric(repo, 'mood', {1: 5, 2: 4, 3: 6, 4: 2, 5: 4, 6: 7});
    final out = await svc.scan(['coffee', 'mood'], minN: 6);
    expect(out, hasLength(1));
    expect(out.first.n, 6);
  });

  test(
    'E18: aynı gün değerden sonra absent:true → son kayıt kazanır (0)',
    () async {
      await _addMetric(repo, 'coffee', {1: 3, 2: 2, 3: 3, 4: 1, 5: 2, 6: 4});
      await putData('coffee', 6, 22, {'absent': true});
      await _addMetric(repo, 'mood', {1: 5, 2: 4, 3: 6, 4: 2, 5: 4, 6: 1});
      final out = await svc.scan(['coffee', 'mood'], minN: 6);
      expect(out, hasLength(1));
      expect(out.first.n, 6);
      expect(
        out.first.r,
        greaterThan(0.85),
      ); // 6. gün x=0 ile (4 olsaydı düşerdi)
    },
  );

  test('E18: hepsi bahsedilmemiş → içgörü yok', () async {
    for (var d = 1; d <= 6; d++) {
      await putData('coffee', d, 21, {});
      await putData('mood', d, 21, {});
    }
    expect(await svc.scan(['coffee', 'mood'], minN: 10), isEmpty);
    // minN: 10 → bahsedilmemiş günler 0 sayılsaydı n=6 pending'e düşerdi.
    final v2 = await svc.scanV2(['coffee', 'mood'], minN: 10);
    expect(v2.insights, isEmpty);
    expect(v2.pending, isEmpty);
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
