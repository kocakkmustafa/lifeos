import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

void main() {
  test(
    'persistentBrainOverrides → DI kalıcı Drift yığınını kullanır',
    () async {
      final db = BrainDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final c = ProviderContainer(overrides: persistentBrainOverrides(db));
      addTearDown(c.dispose);

      // brainService aynı kalıcı repo'yu kullanır (üst katman değişmeden).
      expect(c.read(brainServiceProvider), isA<BrainService>());

      // Kalıcı round-trip: provider'dan okunan repo gerçekten yazar/okur.
      final repo = c.read(brainRepositoryProvider);
      await repo.upsertCell(
        Cell(
          id: 'p1',
          family: CellFamily.measurement,
          domain: LifeDomain.health,
          kind: 'water',
          label: 'su',
          occurredAt: DateTime(2026, 5, 31),
          recordedAt: DateTime(2026, 5, 31),
          provenance: Provenance.userStated,
          data: const {'value': 3},
        ),
      );
      expect(await repo.cellCount(), 1);
      expect((await repo.cellById('p1'))!.data['value'], 3);
      // Verify the actual underlying database, not the handle's runtime type.
      expect((await db.select(db.cells).get()).single.id, 'p1');
      await c.read(semanticIndexProvider).put('p1', [1, 0]);
      expect((await db.select(db.vectors).get()).single.cellId, 'p1');
    },
  );
}
