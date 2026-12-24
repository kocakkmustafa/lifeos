import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database_factory.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.documents, this.cache, this.support);
  final Directory documents;
  final Directory cache;
  final Directory support;
  @override
  Future<String?> getApplicationDocumentsPath() async => documents.path;
  @override
  Future<String?> getTemporaryPath() async => cache.path;
  @override
  Future<String?> getApplicationSupportPath() async => support.path;
}

// LIFE-142 wiring: the real open paths (main DB factory, brain factory that
// runs in main() BEFORE the boot screen, HiveService.init) must pass the
// "encrypted data is on disk" fact to the key code. Unit tests on the key
// classes alone would stay green if one of these call sites lost the flag.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory root;
  late Directory documents;
  late Directory support;
  late PathProviderPlatform previous;
  late Map<String, String> data;
  late List<String> calls;

  // Not a real database: only its existence and size matter, and the test
  // asserts it is byte-for-byte untouched.
  final fakeEncrypted = Uint8List.fromList(List.generate(4096, (i) => i % 251));

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    HiveEncryptionService.disableDevFallbackForTesting = true;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    root = Directory.systemTemp.createTempSync('lifeos_wiring_');
    documents = Directory('${root.path}/documents')..createSync();
    support = Directory('${root.path}/support')..createSync();
    final cache = Directory('${root.path}/cache')..createSync();
    previous = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(documents, cache, support);
    data = {};
    calls = [];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      final args = Map<Object?, Object?>.from(call.arguments as Map);
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          return data[key];
        case 'write':
          data[key!] = args['value'] as String;
          return null;
        case 'readAll':
          return Map.of(data);
        default:
          return null;
      }
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    PathProviderPlatform.instance = previous;
    debugDefaultTargetPlatformOverride = null;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    HiveEncryptionService.disableDevFallbackForTesting = false;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    root.deleteSync(recursive: true);
  });

  File place(Directory dir, String name, List<int> bytes) =>
      File('${dir.path}/$name')..writeAsBytesSync(bytes);

  test(
    'main DB factory: encrypted file + no key → no key written, file intact',
    () async {
      final file = place(documents, 'lifeos_encrypted.sqlite', fakeEncrypted);
      final db = AppDatabase.forTesting(
        createAppDatabase(registration: DbInstanceRegistration()),
      );
      await expectLater(
        db.customSelect('SELECT 1').get(),
        throwsA(isA<LocalDataKeyMissingException>()),
      );
      expect(calls, everyElement('read'));
      expect(data, isEmpty);
      expect(file.readAsBytesSync(), fakeEncrypted);
    },
  );

  test('brain factory (runs before the boot screen): no key minted, in-memory '
      'fallback, file intact', () async {
    final file = place(documents, 'lifeos_encrypted.sqlite', fakeEncrypted);
    final result = await openEncryptedBrainDatabase();
    expect(result.mode, BrainStorageMode.inMemoryFallback);
    expect(calls, everyElement('read'));
    expect(data, isEmpty);
    expect(file.readAsBytesSync(), fakeEncrypted);
    await result.db.close();
  });

  test('brain factory: its own non-empty brain.sqlite also counts', () async {
    final file = place(documents, 'brain.sqlite', fakeEncrypted);
    final result = await openEncryptedBrainDatabase();
    expect(result.mode, BrainStorageMode.inMemoryFallback);
    expect(data, isEmpty);
    expect(file.readAsBytesSync(), fakeEncrypted);
    await result.db.close();
  });

  test('HiveService.init: marker + non-empty sensitive box + no key → refuses, '
      'no key written, box intact', () async {
    place(support, 'hive_encryption_migration.hive', [1, 2, 3, 4]);
    final box = place(support, 'lifeos.hive', fakeEncrypted);
    await expectLater(
      HiveService.init(),
      throwsA(isA<LocalDataKeyMissingException>()),
    );
    expect(calls, everyElement('read'));
    expect(data, isEmpty);
    expect(box.readAsBytesSync(), fakeEncrypted);
  });

  test(
    'full device reset really removes the marker, so a fresh start mints',
    () async {
      place(support, 'hive_encryption_migration.hive', [1, 2, 3, 4]);
      place(support, 'lifeos.hive', fakeEncrypted);
      expect(HiveService.encryptedBoxDataPresent(support.path), isTrue);
      await HiveService.wipeAllDeviceBoxes(supportDir: support);
      expect(
        support.listSync().whereType<File>().where(
          (f) => f.path.endsWith('.hive'),
        ),
        isEmpty,
      );
      expect(HiveService.encryptedBoxDataPresent(support.path), isFalse);
    },
  );
}
