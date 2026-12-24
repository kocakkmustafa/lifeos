import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/data/database/app_database.dart';

/// Slice 7 — per-day notes.
///
/// The value check-in sheet records an optional free-text note (and numeric
/// value) with a completion; the detail screen now surfaces a NOTLAR list.
/// This guards the persistence contract that list relies on.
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
    'markCompleted persists a per-day note + value, readable via logs',
    () async {
      final id = await repo.createCustom(
        name: 'Su iç',
        moduleType: 'health',
        frequency: 'Her gün',
      );

      await repo.markCompleted(
        id,
        DateTime.parse('2026-05-29'),
        value: 8.0,
        note: 'Yoğun gün, yarım tamamladım',
      );

      final logs = await repo.logsForRoutine(id);
      expect(logs.length, 1);
      expect(logs.single.note, 'Yoğun gün, yarım tamamladım');
      expect(logs.single.value, 8.0);
    },
  );

  test('completion without a note leaves note null', () async {
    final id = await repo.createCustom(
      name: 'Esneme',
      moduleType: 'health',
      frequency: 'Her gün',
    );

    await repo.markCompleted(id, DateTime.parse('2026-05-29'));

    final logs = await repo.logsForRoutine(id);
    expect(logs.single.note, isNull);
  });
}
