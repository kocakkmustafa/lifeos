import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/secure_local_storage.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';

// Keep the production FlutterSecureStorage objects and platform channel. Only
// the native endpoint is controlled: this reproduces the pinned Android
// read/delete/retry contract, not actual Android Keystore/device acceptance.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final bytes = List<int>.generate(32, (i) => i + 1);
  final hiveKey = base64Url.encode(bytes);
  late Map<String, String> data;
  late Map<String, String> before;
  late List<MethodCall> calls;
  late Directory fixture;
  String? failingKey;
  bool? firstReset;

  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    DeviceIdService.debugResetCacheForTesting();
    SharedPreferences.setMockInitialValues({});
    fixture = await Directory.systemTemp.createTemp('lifeos_key_preservation_');
    Hive.init(fixture.path);
    data = {
      'lifeos_hive_encryption_key': hiveKey,
      'lifeos_db_active_key_id': 'v1',
      'lifeos_db_key_v1': hiveKey,
      'lifeos_sync_key_active_version_fixture-owner': '1',
      'lifeos_sync_key_v1_fixture-owner': base64Encode(bytes),
      'lifeos_device_id': 'fixture-device',
      'supabase.auth.token': 'fixture-session',
      'gratitude_2026-10-05_l1': 'fixture-journal',
    };
    before = Map.of(data);
    calls = [];
    failingKey = null;
    firstReset = null;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      final args = Map<Object?, Object?>.from(call.arguments as Map);
      final options = Map<String, String>.from(args['options'] as Map);
      // Android's cached namespace keeps the first initialization's config.
      firstReset ??= options['resetOnError'] == 'true';
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          if (key == failingKey) {
            if (firstReset!) {
              data.remove(key); // native deletion and retry returns null
              return null;
            }
            throw PlatformException(
              code: 'Exception encountered',
              message: 'fixture unreadable storage',
            );
          }
          return data[key];
        case 'write':
          data[key!] = args['value'] as String;
          return null;
        case 'delete':
          data.remove(key);
          return null;
        case 'deleteAll':
          data.clear();
          return null;
        case 'readAll':
          return Map.of(data);
        default:
          throw StateError('Unexpected storage call ${call.method}');
      }
    });
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
    EncryptedBoxOpener.debugCipherProvider = null;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    DeviceIdService.debugResetCacheForTesting();
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
    await fixture.delete(recursive: true);
  });

  void expectPreserved() {
    expect(data, before);
    expect(calls.map((c) => c.method), everyElement('read'));
    final expected = const AndroidOptions().params..['resetOnError'] = 'false';
    for (final call in calls) {
      expect(
        (call.arguments as Map)['options'],
        expected,
        reason: 'Preserve namespace, cipher and migration defaults',
      );
    }
  }

  final readers = <String, Future<Object?> Function()>{
    'lifeos_hive_encryption_key':
        HiveEncryptionService.getEncryptionCipherFromStorage,
    'lifeos_db_active_key_id': EncryptionKeyManager.getOrGenerateKeyFromStorage,
    'lifeos_db_key_v1': EncryptionKeyManager.getOrGenerateKeyFromStorage,
    'lifeos_sync_key_active_version_fixture-owner': () =>
        SyncKeyService.getOrCreateActiveKey('fixture-owner'),
    'lifeos_sync_key_v1_fixture-owner': () =>
        SyncKeyService.getOrCreateActiveKey('fixture-owner'),
  };
  for (final reader in readers.entries) {
    test(
      'unreadable ${reader.key} never deletes or replaces existing keys',
      () async {
        failingKey = reader.key;
        await expectLater(reader.value(), throwsA(isA<Exception>()));
        expectPreserved();
      },
    );
  }

  test(
    'registered encrypted Hive box remains closed and byte-identical on read error',
    () async {
      final box = await Hive.openBox<String>(
        'preserved',
        encryptionCipher: HiveAesCipher(bytes),
        crashRecovery: false,
      );
      await box.put('entry', 'fixture-private-record');
      await box.close();
      await EncryptedBoxOpener.registerExternallyEncrypted(['preserved']);
      final file = File('${fixture.path}/preserved.hive');
      final original = await file.readAsBytes();
      failingKey = 'lifeos_hive_encryption_key';
      EncryptedBoxOpener.debugCipherProvider =
          HiveEncryptionService.getEncryptionCipherFromStorage;
      await expectLater(
        EncryptedBoxOpener.open<String>('preserved'),
        throwsStateError,
      );
      expect(Hive.isBoxOpen('preserved'), isFalse);
      expect(await file.readAsBytes(), original);
      expectPreserved();
      failingKey = null;
      final recovered = await EncryptedBoxOpener.open<String>('preserved');
      expect(recovered.get('entry'), 'fixture-private-record');
    },
  );

  test('genuinely absent keys still initialize once and then reuse', () async {
    data.clear();
    await HiveEncryptionService.getEncryptionCipherFromStorage();
    final firstHive = data['lifeos_hive_encryption_key'];
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    await HiveEncryptionService.getEncryptionCipherFromStorage();
    expect(data['lifeos_hive_encryption_key'], firstHive);
    final db = await EncryptionKeyManager.getOrGenerateKeyFromStorage();
    expect(await EncryptionKeyManager.getOrGenerateKeyFromStorage(), db);
    final sync = await SyncKeyService.getOrCreateActiveKey('fixture-owner');
    expect(
      await (await SyncKeyService.getOrCreateActiveKey(
        'fixture-owner',
      )).extractBytes(),
      await sync.extractBytes(),
    );
    expect(base64Url.decode(firstHive!), hasLength(32));
    expect(calls.where((c) => c.method == 'write'), hasLength(5));
  });

  test('existing keys remain usable without writes', () async {
    await HiveEncryptionService.getEncryptionCipherFromStorage();
    expect(await EncryptionKeyManager.getOrGenerateKeyFromStorage(), hiveKey);
    expect(
      await (await SyncKeyService.getOrCreateActiveKey(
        'fixture-owner',
      )).extractBytes(),
      bytes,
    );
    expectPreserved();
  });

  for (final sibling in <String, Future<Object?> Function()>{
    'session': () => const SecureLocalStorage().accessToken(),
    'journal': () => const GratitudeJournalStore().readDay('2026-10-05'),
    'device': DeviceIdService.getOrCreateDeviceId,
  }.entries) {
    test(
      '${sibling.key} initialization cannot enable key reset for cached shared namespace',
      () async {
        await sibling.value();
        expect(firstReset, isFalse);
        failingKey = 'lifeos_sync_key_active_version_fixture-owner';
        await expectLater(
          SyncKeyService.getOrCreateActiveKey('fixture-owner'),
          throwsA(isA<Exception>()),
        );
        expect(data, before);
      },
    );
  }

  test('explicit database and sync key deletion still works', () async {
    await EncryptionKeyManager.resetAllKeys();
    await SyncKeyService.deleteAllKeys('fixture-owner');
    expect(data.keys, isNot(contains('lifeos_db_key_v1')));
    expect(data.keys, isNot(contains('lifeos_sync_key_v1_fixture-owner')));
    expect(data['lifeos_hive_encryption_key'], hiveKey);
    expect(calls.where((c) => c.method == 'delete'), hasLength(4));
  });

  test(
    'explicit full-device fixture wipe remains available with reset disabled',
    () async {
      await HiveService.initForTesting(
        fixture.path,
        cipher: HiveAesCipher(bytes),
      );
      final documents = await Directory('${fixture.path}/documents').create();
      final cache = await Directory('${fixture.path}/cache').create();
      await SecureWipeService.wipeAllData(
        documentsDir: documents,
        tempDir: cache,
        supportDir: fixture,
      );
      expect(data, isEmpty);
      final deletion = calls.singleWhere((c) => c.method == 'deleteAll');
      expect(
        ((deletion.arguments as Map)['options'] as Map)['resetOnError'],
        'false',
      );
    },
  );
}
