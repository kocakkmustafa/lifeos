import 'dart:convert';

import 'package:crypto/crypto.dart' as hashes;
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class SyncDeviceKeyStorageDriver {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

final class FlutterSyncDeviceKeyStorageDriver
    implements SyncDeviceKeyStorageDriver {
  FlutterSyncDeviceKeyStorageDriver(this._storage);

  static const androidOptions = AndroidOptions(
    resetOnError: false,
    storageNamespace: SyncDeviceKeyService.androidStorageNamespace,
  );
  static const iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
    synchronizable: false,
  );

  factory FlutterSyncDeviceKeyStorageDriver.platform() =>
      FlutterSyncDeviceKeyStorageDriver(
        const FlutterSecureStorage(
          aOptions: androidOptions,
          iOptions: iosOptions,
        ),
      );

  final FlutterSecureStorage _storage;

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);
}

final class SyncDeviceKeyUnavailable implements Exception {
  const SyncDeviceKeyUnavailable();

  @override
  String toString() => 'SyncDeviceKeyUnavailable';
}

/// Device-scoped X25519 key material for local Option C pairing.
///
/// This abstraction deliberately makes no hardware-backed/non-exportable
/// claim. Platform attestation belongs to a later, native/device-evidenced
/// phase. The persisted representation is protected by Keychain/Keystore and
/// never synchronized through iCloud Keychain.
final class SyncDeviceKeyService {
  SyncDeviceKeyService({required SyncDeviceKeyStorageDriver driver})
    : _driver = driver;

  static const androidStorageNamespace = 'lifeos.sync_recovery.device_key.v1';
  static const androidResetOnError = false;
  static const iosAccessibility = 'first_unlock_this_device';
  static const claimsHardwareBacked = false;

  final SyncDeviceKeyStorageDriver _driver;
  final X25519 _algorithm = X25519();

  String storageKey({
    required String accountBinding,
    required String deviceId,
    required int generation,
  }) {
    final binding = hashes.sha256.convert(
      utf8.encode('$accountBinding\u0000$deviceId\u0000$generation'),
    );
    return 'lifeos.sync_recovery.device_key.v1.$binding';
  }

  Future<SimpleKeyPair> create({
    required String accountBinding,
    required String deviceId,
    required int generation,
  }) async {
    if (generation < 1) throw const SyncDeviceKeyUnavailable();
    final key = storageKey(
      accountBinding: accountBinding,
      deviceId: deviceId,
      generation: generation,
    );
    try {
      if (await _driver.read(key) != null) {
        throw const SyncDeviceKeyUnavailable();
      }
      final pair = await _algorithm.newKeyPair();
      final privateBytes = await pair.extractPrivateKeyBytes();
      final publicKey = await pair.extractPublicKey();
      await _driver.write(
        key,
        jsonEncode({
          'private': base64Encode(privateBytes),
          'public': base64Encode(publicKey.bytes),
        }),
      );
      final readBack = await _driver.read(key);
      if (readBack == null) throw const SyncDeviceKeyUnavailable();
      return _decode(readBack);
    } on SyncDeviceKeyUnavailable {
      rethrow;
    } catch (_) {
      throw const SyncDeviceKeyUnavailable();
    }
  }

  Future<SimpleKeyPair> load({
    required String accountBinding,
    required String deviceId,
    required int generation,
  }) async {
    try {
      final raw = await _driver.read(
        storageKey(
          accountBinding: accountBinding,
          deviceId: deviceId,
          generation: generation,
        ),
      );
      if (raw == null) throw const SyncDeviceKeyUnavailable();
      return _decode(raw);
    } on SyncDeviceKeyUnavailable {
      rethrow;
    } catch (_) {
      throw const SyncDeviceKeyUnavailable();
    }
  }

  Future<SecretKey> sharedSecret({
    required SimpleKeyPair localKeyPair,
    required SimplePublicKey remotePublicKey,
  }) => _algorithm.sharedSecretKey(
    keyPair: localKeyPair,
    remotePublicKey: remotePublicKey,
  );

  SimpleKeyPair _decode(String raw) {
    try {
      final value = jsonDecode(raw) as Map<String, dynamic>;
      final privateBytes = base64Decode(value['private'] as String);
      final publicBytes = base64Decode(value['public'] as String);
      if (privateBytes.length != 32 || publicBytes.length != 32) {
        throw const FormatException();
      }
      return SimpleKeyPairData(
        privateBytes,
        publicKey: SimplePublicKey(publicBytes, type: KeyPairType.x25519),
        type: KeyPairType.x25519,
      );
    } catch (_) {
      throw const SyncDeviceKeyUnavailable();
    }
  }
}
