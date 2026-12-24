import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/data/database/app_database.dart';

/// Slice 2 — identity-sentence field (Atoms-inspired).
///
/// The Smart Builder packs an optional `identityStatement` into the routine's
/// existing `metadataJson` bag (no schema change). These tests assert the
/// persistence round-trip the UI relies on: create with identity, read it
/// back, update it without clobbering sibling keys, and the absent case.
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

  group('Identity-sentence persistence', () {
    test('createCustom persists identityStatement into metadataJson', () async {
      final id = await repo.createCustom(
        name: 'Sabah meditasyonu',
        moduleType: 'life',
        frequency: 'Her gün',
        metadata: {'identityStatement': 'Sakin ve odaklı biri olmak istiyorum'},
      );

      final meta = await repo.metadataFor(id);
      expect(meta['identityStatement'], 'Sakin ve odaklı biri olmak istiyorum');
    });

    test('update changes identity while preserving sibling keys', () async {
      final id = await repo.createCustom(
        name: 'Koşu',
        moduleType: 'health',
        frequency: 'Her gün',
        metadata: {
          'identityStatement': 'Koşucu olacağım',
          'reminderTime': '07:00',
        },
      );

      // Read-modify-write: change identity, keep reminderTime.
      final meta = await repo.metadataFor(id);
      meta['identityStatement'] = 'Maraton koşan biriyim';
      await repo.update(id, metadata: meta);

      final after = await repo.metadataFor(id);
      expect(after['identityStatement'], 'Maraton koşan biriyim');
      expect(
        after['reminderTime'],
        '07:00',
        reason: 'sibling metadata keys must survive a full-replace update',
      );
    });

    test('clearing identity removes the key (read-modify-write)', () async {
      final id = await repo.createCustom(
        name: 'Su iç',
        moduleType: 'health',
        frequency: 'Her gün',
        metadata: {'identityStatement': 'Hidrasyona önem veren biriyim'},
      );

      final meta = await repo.metadataFor(id);
      meta.remove('identityStatement');
      await repo.update(id, metadata: meta);

      final after = await repo.metadataFor(id);
      expect(after.containsKey('identityStatement'), isFalse);
    });

    test(
      'routine created without identity has no identityStatement key',
      () async {
        final id = await repo.createCustom(
          name: 'Esneme',
          moduleType: 'health',
          frequency: 'Her gün',
        );

        final meta = await repo.metadataFor(id);
        expect(meta.containsKey('identityStatement'), isFalse);
      },
    );
  });
}
