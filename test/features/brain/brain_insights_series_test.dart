import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';

/// E18 (#503): içgörü ekranı serisi "olmadı"yı 0, "bahsedilmedi"yi dışlar.
Future<BrainInsightsView> _view(
  List<(int day, int hour, Map<String, Object?> data)> rows,
) async {
  SharedPreferences.setMockInitialValues({});
  final repo = InMemoryBrainRepository();
  var i = 0;
  for (final r in rows) {
    final at = DateTime(2026, 5, r.$1, r.$2);
    await repo.upsertCell(
      Cell(
        id: 'x-${i++}',
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: 'workout',
        label: 'workout',
        occurredAt: at,
        recordedAt: at,
        provenance: Provenance.aiInferred,
        data: r.$3,
      ),
    );
  }
  final container = ProviderContainer(
    overrides: [brainRepositoryProvider.overrideWithValue(repo)],
  );
  addTearDown(container.dispose);
  return container.read(brainCrossMetricInsightsProvider.future);
}

void main() {
  test(
    'absent:true günü seride ve byKindDay\'de 0; kayıtsız gün yok',
    () async {
      final v = await _view([
        (1, 9, {'value': 5}),
        (2, 9, {'absent': true}),
        // 3. gün kayıtsız
        (4, 9, {'value': 7.5}),
      ]);
      expect(v.series['workout'], [5.0, 0.0, 7.5]);
      expect(v.byKindDay['workout'], {
        '2026-05-01': 5.0,
        '2026-05-02': 0.0,
        '2026-05-04': 7.5,
      });
      expect(v.byKindDay['workout']!.containsKey('2026-05-03'), isFalse);
    },
  );

  test(
    'aynı gün: value sonra absent → 0; absent sonra value → değer',
    () async {
      final v = await _view([
        (1, 8, {'value': 4}),
        (1, 20, {'absent': true}),
        (2, 8, {'absent': true}),
        (2, 20, {'value': 6}),
      ]);
      expect(v.byKindDay['workout'], {'2026-05-01': 0.0, '2026-05-02': 6.0});
      expect(v.series['workout'], [0.0, 6.0]);
    },
  );

  test('ne value ne absent: atlanır, önceki değeri ezmez', () async {
    final v = await _view([
      (1, 8, {'value': 4}),
      (1, 20, <String, Object?>{}),
      (2, 8, {'absent': true}),
      (2, 20, {'note': 'x'}),
      (3, 9, <String, Object?>{}), // yalnız bahsedilmedi → gün yok
    ]);
    expect(v.byKindDay['workout'], {'2026-05-01': 4.0, '2026-05-02': 0.0});
    expect(v.series['workout'], [4.0, 0.0]);
  });
}
