import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/data/database/app_database.dart';

/// Slice 4 — negative/avoidance ("Bırakma") habit type.
///
/// An avoid routine reuses the existing completion model: each markCompleted
/// = "stayed clean today", so the streak counts clean days. The only new
/// persistence contract is metadata.type.kind == 'avoid' (no target),
/// which the Smart Builder writes and the detail screen reads to flip the
/// framing ("Temiz seri", "Bırakma" pill).
void main() {
  late AppDatabase db;
  late RoutineRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = RoutineRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'avoid routine persists metadata.type.kind == avoid (no target)',
    () async {
      final id = await repo.createCustom(
        name: 'Alkol yok',
        moduleType: 'health',
        frequency: 'Her gün',
        metadata: {
          'type': {'kind': 'avoid'},
        },
      );

      final meta = await repo.metadataFor(id);
      final type = meta['type'] as Map<String, dynamic>?;
      expect(type, isNotNull);
      expect(type!['kind'], 'avoid');
      expect(
        type.containsKey('target'),
        isFalse,
        reason: 'avoid needs no target value',
      );
    },
  );

  test('avoid completion reuses markCompleted as a "clean day"', () async {
    final id = await repo.createCustom(
      name: 'Doom-scroll yok',
      moduleType: 'life',
      frequency: 'Her gün',
      metadata: {
        'type': {'kind': 'avoid'},
      },
    );

    await repo.markCompleted(id, DateTime.parse('2026-05-29'));
    final logs = await repo.logsForRoutine(id);
    expect(
      logs.where((l) => l.completed).length,
      1,
      reason: 'a clean day is logged via the same completion path',
    );
  });
}
