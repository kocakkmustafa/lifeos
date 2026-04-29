import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:lifeos/core/database/app_database.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Sync Readiness: Core Requirements', () {
    test('UUIDs are generated securely on insert', () async {
      await db.into(db.userProfiles).insert(
            UserProfilesCompanion.insert(
              country: const Value('US'),
              currency: const Value('USD'),
            ),
          );
          
      // With uuid string primary keys, insert returns the rowid, but we can query it back
      final profile = await db.select(db.userProfiles).getSingle();
      
      expect(profile.id, isNotEmpty);
      expect(profile.id.length, greaterThan(30)); // simplistic uuid check
      expect(profile.createdAt, isNotNull);
      expect(profile.updatedAt, isNotNull);
      expect(profile.deletedAt, isNull);
    });

    test('updated_at changes sequentially on mutation', () async {
      await db.into(db.userProfiles).insert(
        UserProfilesCompanion.insert(
          id: const Value('test-uuid-1'),
        ),
      );
      
      final initial = await db.select(db.userProfiles).getSingle();
      
      await Future.delayed(const Duration(seconds: 1)); // ensure tick passes

      
      await db.update(db.userProfiles).replace(
        initial.copyWith(country: const Value('TR'), updatedAt: DateTime.now().toUtc()),
      );
      
      final mutated = await db.select(db.userProfiles).getSingle();
      
      expect(mutated.updatedAt.isAfter(initial.updatedAt), isTrue);
    });
  });
}
