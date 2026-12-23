import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/integrity/recovery_orchestrator.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/security/hive_key_cross_guard.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';
import 'package:lifeos/core/storage/hive_service.dart';

// LIFE-142: "encrypted data on disk + key never recorded" must never mint and
// persist a replacement key; every other state keeps its old behaviour.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Map<String, String> data;
  late List<String> calls;
  bool readFails = false;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    EncryptionKeyManager.setStorage(
      const FlutterSecureStorage(aOptions: AndroidOptions(resetOnError: false)),
    );
    data = {};
    calls = [];
    readFails = false;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      final args = Map<Object?, Object?>.from(call.arguments as Map);
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          if (readFails) {
            // iOS locked device: errSecInteractionNotAllowed (-25308) surfaces
            // as a PlatformException, never as null.
            throw PlatformException(
              code: 'Unexpected security result code',
              message: 'Code: -25308',
            );
          }
          return data[key];
        case 'write':
          data[key!] = args['value'] as String;
          return null;
        case 'delete':
          data.remove(key);
          return null;
        case 'readAll':
          return Map.of(data);
        default:
          throw StateError('Unexpected storage call ${call.method}');
      }
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
  });

  group('SQLCipher key (EncryptionKeyManager)', () {
    test('data present + no key: refuses to mint, writes nothing', () async {
      await expectLater(
        EncryptionKeyManager.getOrGenerateKeyFromStorage(
          encryptedDataPresent: true,
        ),
        throwsA(isA<LocalDataKeyMissingException>()),
      );
      expect(data, isEmpty);
      expect(calls, isNot(contains('write')));
    });

    test('clean first install (no file, no key): key is minted', () async {
      final key = await EncryptionKeyManager.getOrGenerateKeyFromStorage();
      expect(base64Url.decode(key), hasLength(32));
      expect(data['lifeos_db_active_key_id'], 'v1');
      expect(data['lifeos_db_key_v1'], key);
    });

    test('key present, file absent (delete + reinstall): key reused', () async {
      data['lifeos_db_active_key_id'] = 'v1';
      data['lifeos_db_key_v1'] = 'existing-key';
      final key = await EncryptionKeyManager.getOrGenerateKeyFromStorage();
      expect(key, 'existing-key');
      expect(calls, everyElement('read'));
    });

    test('key present and data present: key reused, nothing written', () async {
      data['lifeos_db_active_key_id'] = 'v1';
      data['lifeos_db_key_v1'] = 'existing-key';
      final key = await EncryptionKeyManager.getOrGenerateKeyFromStorage(
        encryptedDataPresent: true,
      );
      expect(key, 'existing-key');
      expect(calls, everyElement('read'));
    });

    test('read FAILURE is not "no key": rethrown, nothing written', () async {
      readFails = true;
      await expectLater(
        EncryptionKeyManager.getOrGenerateKeyFromStorage(
          encryptedDataPresent: true,
        ),
        throwsA(isA<PlatformException>()),
      );
      await expectLater(
        EncryptionKeyManager.getOrGenerateKeyFromStorage(),
        throwsA(isA<PlatformException>()),
      );
      expect(calls, everyElement('read'));
      expect(data, isEmpty);
    });

    test('id recorded but key body missing: still refuses to mint', () async {
      data['lifeos_db_active_key_id'] = 'v1';
      await expectLater(
        EncryptionKeyManager.getOrGenerateKeyFromStorage(),
        throwsA(isA<EncryptionKeyUnavailableException>()),
      );
      expect(data, {'lifeos_db_active_key_id': 'v1'});
      expect(calls, everyElement('read'));
    });
  });

  group('Hive key (HiveEncryptionService)', () {
    test('data present + no key: refuses to mint, writes nothing', () async {
      await expectLater(
        HiveEncryptionService.getEncryptionCipherFromStorage(
          encryptedDataPresent: true,
        ),
        throwsA(isA<LocalDataKeyMissingException>()),
      );
      expect(data, isEmpty);
      expect(calls, isNot(contains('write')));
    });

    test('clean first install: key is minted and persisted', () async {
      await HiveEncryptionService.getEncryptionCipherFromStorage();
      final stored = data['lifeos_hive_encryption_key'];
      expect(stored, isNotNull);
      expect(base64Url.decode(stored!), hasLength(32));
    });

    test('key present, no data: key reused', () async {
      final bytes = List<int>.generate(32, (i) => i + 1);
      data['lifeos_hive_encryption_key'] = base64Url.encode(bytes);
      await HiveEncryptionService.getEncryptionCipherFromStorage();
      expect(calls, everyElement('read'));
    });

    test(
      'read FAILURE stays HiveKeyUnavailableException, not "no key"',
      () async {
        readFails = true;
        await expectLater(
          HiveEncryptionService.getEncryptionCipherFromStorage(
            encryptedDataPresent: true,
          ),
          throwsA(isA<HiveKeyUnavailableException>()),
        );
        expect(data, isEmpty);
        expect(calls, everyElement('read'));
      },
    );
  });

  group('HiveService.encryptedBoxDataPresent (narrow trigger)', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('lifeos_hive_flag_'));
    tearDown(() => dir.deleteSync(recursive: true));

    void touch(String name, {int bytes = 0}) =>
        File('${dir.path}/$name').writeAsBytesSync(List.filled(bytes, 7));

    test('empty folder (clean install): false', () {
      expect(HiveService.encryptedBoxDataPresent(dir.path), isFalse);
    });

    test('marker + non-empty sensitive box (restored phone): true', () {
      touch('hive_encryption_migration.hive', bytes: 20);
      touch('lifeos.hive', bytes: 64);
      expect(HiveService.encryptedBoxDataPresent(dir.path), isTrue);
    });

    test('box without marker (pre-encryption upgrade): false', () {
      touch('lifeos.hive', bytes: 64);
      expect(HiveService.encryptedBoxDataPresent(dir.path), isFalse);
    });

    test('marker but only empty box files: false', () {
      touch('hive_encryption_migration.hive', bytes: 20);
      touch('lifeos.hive');
      expect(HiveService.encryptedBoxDataPresent(dir.path), isFalse);
    });

    test('after full reset (every .hive file deleted): false', () {
      touch('hive_encryption_migration.hive', bytes: 20);
      touch('lifeos.hive', bytes: 64);
      for (final f in dir.listSync().whereType<File>()) {
        f.deleteSync();
      }
      expect(HiveService.encryptedBoxDataPresent(dir.path), isFalse);
    });

    for (final file in [
      'bloodwork_entries.hive', // opened only by the encrypted opener
      'user_profile.hivec', // left by an interrupted compaction
      'finance_prefs__enc.hive', // staging copy of an unfinished migration
    ]) {
      test('marker + only $file filled: true', () {
        touch('hive_encryption_migration.hive', bytes: 20);
        touch(file, bytes: 64);
        expect(HiveService.encryptedBoxDataPresent(dir.path), isTrue);
      });
    }

    test('plain boxes alone do not trigger', () {
      for (final name in HiveKeyCrossGuard.plainBoxNames) {
        touch('$name.hive', bytes: 64);
      }
      expect(HiveService.encryptedBoxDataPresent(dir.path), isFalse);
    });

    test('only the diagnostics log is filled: no user data to lose', () {
      touch('hive_encryption_migration.hive', bytes: 20);
      touch('app_health_logs.hive', bytes: 64);
      expect(HiveService.encryptedBoxDataPresent(dir.path), isFalse);
    });

    test('old box still in plain text: no key was lost; one encrypted box '
        'next to it: lost', () async {
      touch('hive_encryption_migration.hive', bytes: 20);
      Hive.init(dir.path);
      final plain = await Hive.openBox<Map>('lifeos_categories');
      await plain.put('a', {'title': 'x'});
      await plain.close();
      expect(HiveService.encryptedBoxDataPresent(dir.path), isFalse);

      final encrypted = await Hive.openBox<Map>(
        'bloodwork_entries',
        encryptionCipher: HiveAesCipher(List<int>.generate(32, (i) => i)),
      );
      await encrypted.put('a', {'value': 1});
      await encrypted.close();
      expect(HiveService.encryptedBoxDataPresent(dir.path), isTrue);
    });

    test('non-sensitive box alone does not trigger', () {
      touch('hive_encryption_migration.hive', bytes: 20);
      touch('lifeos_events.hive', bytes: 64);
      expect(HiveService.encryptedBoxDataPresent(dir.path), isFalse);
    });
  });

  group('RecoveryOrchestrator.isLocalDataKeyMissing', () {
    test('recognizes typed and serialized failures', () {
      expect(
        RecoveryOrchestrator.isLocalDataKeyMissing(
          const LocalDataKeyMissingException('hive'),
        ),
        isTrue,
      );
      expect(
        RecoveryOrchestrator.isLocalDataKeyMissing(
          const EncryptionKeyUnavailableException('x'),
        ),
        isTrue,
      );
      expect(
        RecoveryOrchestrator.isLocalDataKeyMissing(
          'LocalDataKeyMissingException: sqlcipher',
        ),
        isTrue,
      );
    });

    test('does not swallow other failures', () {
      expect(RecoveryOrchestrator.isLocalDataKeyMissing(null), isFalse);
      expect(
        RecoveryOrchestrator.isLocalDataKeyMissing(
          const HiveKeyUnavailableException('secure storage read failed'),
        ),
        isFalse,
      );
      expect(
        RecoveryOrchestrator.isLocalDataKeyMissing(
          StateError('file is not a database'),
        ),
        isFalse,
      );
    });

    test('instruction never leaks the raw exception text', () {
      final text = RecoveryOrchestrator.getInstruction(
        const LocalDataKeyMissingException('sqlcipher'),
      );
      expect(text.toLowerCase(), isNot(contains('exception')));
      expect(text.toLowerCase(), isNot(contains('sqlcipher')));
    });
  });
}
