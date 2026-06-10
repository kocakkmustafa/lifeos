import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

void main() {
  test('persistentBrainOverrides → DI kalıcı Drift yığınını kullanır', () async {
    final db = BrainDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final c = ProviderContainer(overrides: persistentBrainOverrides(db));
    addTearDown(c.dispose);

    // Override'lar Drift impl'lerini takmış olmalı.
    expect(c.read(brainRepositoryProvider), isA<DriftBrainRepository>());
    expect(c.read(semanticIndexProvider), isA<DriftSemanticIndex>());

    // brainService aynı kalıcı repo'yu kullanır (üst katman değişmeden).
    expect(c.read(brainServiceProvider), isA<BrainService>());

    // Kalıcı round-trip: provider'dan okunan repo gerçekten yazar/okur.
    final repo = c.read(brainRepositoryProvider);
    await repo.upsertCell(Cell(
      id: 'p1',
      family: CellFamily.measurement,
      domain: LifeDomain.health,
      kind: 'water',
      label: 'su',
      occurredAt: DateTime(2026, 5, 31),
      recordedAt: DateTime(2026, 5, 31),
      provenance: Provenance.userStated,
      data: const {'value': 3},
    ));
    expect(await repo.cellCount(), 1);
    expect((await repo.cellById('p1'))!.data['value'], 3);
  });
}
