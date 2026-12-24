import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;

import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/database/encrypted_db_migrator.dart';
import 'package:lifeos/data/database/app_database.dart';

// We'll use a simple Fake and rely on noSuchMethod to capture calls
class FakeSecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> _data = {};

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #read) {
      return Future.value(_data[invocation.namedArguments[#key]]);
    }
    if (invocation.memberName == #write) {
      _data[invocation.namedArguments[#key]] =
          invocation.namedArguments[#value];
      return Future.value();
    }
    if (invocation.memberName == #delete) {
      _data.remove(invocation.namedArguments[#key]);
      return Future.value();
    }
    if (invocation.memberName == #readAll) {
      return Future.value(Map<String, String>.from(_data));
    }
    if (invocation.memberName == #deleteAll) {
      _data.clear();
      return Future.value();
    }
    return super.noSuchMethod(invocation);
  }
}

void main() {
  late Directory tempDir;
  late FakeSecureStorage fakeStorage;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_encryption_test');
    fakeStorage = FakeSecureStorage();
    EncryptionKeyManager.setStorage(fakeStorage);
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  group('EncryptionKeyManager', () {
    test('generates and persists a key if none exists', () async {
      final key = await EncryptionKeyManager.getOrGenerateKey();
      expect(key, isNotEmpty);
      expect(key.length, greaterThan(30)); // base64 of 32 bytes

      final secondCall = await EncryptionKeyManager.getOrGenerateKey();
      expect(secondCall, equals(key), reason: 'Should return persisted key');
    });

    test(
      'resetKey clears the storage',
      () async {
        final key = await EncryptionKeyManager.getOrGenerateKey();
        await EncryptionKeyManager.resetKey();

        final newKey = await EncryptionKeyManager.getOrGenerateKey();
        expect(
          newKey,
          isNot(equals(key)),
          reason: 'Should have generated a new key after reset',
        );
      },
      // macOS dev builds return a fixed dev key (_devMacosKey) because the
      // macOS keychain is unreliable in dev/CI sandboxes, so resetKey is a
      // no-op there BY DESIGN. The test is valid on Linux CI / iOS / Android
      // (real random keys), where it passes. Skip only on macOS to keep the
      // local suite green without masking real platforms.
      skip: Platform.isMacOS
          ? 'macOS dev build uses a fixed dev key; reset is a no-op by design (passes on CI/devices)'
          : false,
    );

    // These exercise getOrGenerateKeyFromStorage() directly rather than
    // getOrGenerateKey() — the latter's macOS/iOS-simulator dev-fallback
    // branches would short-circuit before ever reaching the storage-read
    // path below, on exactly the platform these tests actually run on.
    group('getOrGenerateKeyFromStorage (storage-read-failure handling)', () {
      test('generates and persists a key if none exists', () async {
        final key = await EncryptionKeyManager.getOrGenerateKeyFromStorage();
        expect(key, isNotEmpty);

        final second = await EncryptionKeyManager.getOrGenerateKeyFromStorage();
        expect(second, equals(key), reason: 'should return the persisted key');
      });

      test('REGRESSION (DEFTER L-104 / L-143): an active key id whose key '
          'material is missing throws — it must NOT silently mint and store '
          'a replacement key, which would orphan every row already '
          'encrypted under the lost one', () async {
        // Simulates a real (if rare) partial keychain failure: the "which
        // version is active" marker survived, but the actual key material
        // read came back null. This is NOT "key was never created".
        fakeStorage._data['lifeos_db_active_key_id'] = 'v1';
        expect(fakeStorage._data.containsKey('lifeos_db_key_v1'), isFalse);

        expect(
          () => EncryptionKeyManager.getOrGenerateKeyFromStorage(),
          throwsA(isA<EncryptionKeyUnavailableException>()),
        );

        // The regression this guards against: no key silently minted and
        // written over the missing slot.
        expect(fakeStorage._data.containsKey('lifeos_db_key_v1'), isFalse);
      });
    });
  });

  group('EncryptedDbMigrator', () {
    test('migrates data table-by-table from plaintext to encrypted', () async {
      final plaintextFile = File(p.join(tempDir.path, 'plaintext.sqlite'));
      final encryptedFile = File(p.join(tempDir.path, 'encrypted.sqlite'));
      const key = 'test-key-123';

      // 1. Create plaintext DB and insert some data
      final sourceDb = AppDatabase.forTesting(NativeDatabase(plaintextFile));

      // Select a table to test (e.g. appSettings from core_tables)
      await sourceDb
          .into(sourceDb.appSettings)
          .insert(
            AppSettingsCompanion.insert(
              themeMode: const Value('dark'),
              onboardingCompleted: const Value(true),
            ),
          );

      final sourceRows = await sourceDb.select(sourceDb.appSettings).get();
      expect(sourceRows.length, 1);
      await sourceDb.close();

      // 2. Run migrator
      final migrator = EncryptedDbMigrator(
        plaintextFile: plaintextFile,
        encryptedFile: encryptedFile,
        encryptionKey: key,
      );
      await migrator.migrateIfNeeded();

      // 3. Verify encrypted DB
      expect(await encryptedFile.exists(), true);
      expect(
        await plaintextFile.exists(),
        false,
        reason: 'Original should be renamed',
      );
      expect(await File('${plaintextFile.path}.backup').exists(), true);

      // Read back with the SAME cipher config the app uses (sqlite3mc:
      // SQLCipher scheme + legacy v4 BEFORE the key). With the bundled
      // SQLite3MultipleCiphers the migrator now writes a genuinely encrypted
      // file, so the cipher pragmas are required to decrypt it on read-back.
      final targetDb = AppDatabase.forTesting(
        NativeDatabase(
          encryptedFile,
          setup: (db) {
            db.execute("PRAGMA cipher = 'sqlcipher'");
            db.execute('PRAGMA legacy = 4');
            db.execute("PRAGMA key = '$key'");
          },
        ),
      );

      final targetRows = await targetDb.select(targetDb.appSettings).get();
      expect(targetRows.length, 1);
      expect(targetRows.first.themeMode, 'dark');

      await targetDb.close();
    });

    test('skips migration if plaintext does not exist', () async {
      final plaintextFile = File(p.join(tempDir.path, 'non-existent.sqlite'));
      final encryptedFile = File(p.join(tempDir.path, 'encrypted.sqlite'));

      final migrator = EncryptedDbMigrator(
        plaintextFile: plaintextFile,
        encryptedFile: encryptedFile,
        encryptionKey: 'key',
      );

      await migrator.migrateIfNeeded();
      expect(await encryptedFile.exists(), false);
    });
  });
}
