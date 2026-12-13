import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:lifeos/core/security/ios_simulator_keychain.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';

/// Thrown when a key that must already exist (an active key ID is recorded
/// in secure storage) cannot be read back — a real, unrecoverable read
/// failure, not "key was never created". [EncryptionKeyManager] must never
/// paper over this by minting and storing a replacement: that would
/// permanently orphan every row already encrypted under the lost key. See
/// DEFTER L-104 (the same pattern, found and fixed in this app's other key
/// chain) and L-143 (this fix).
class EncryptionKeyUnavailableException implements Exception {
  const EncryptionKeyUnavailableException(this.message);

  final String message;

  @override
  String toString() => 'EncryptionKeyUnavailableException: $message';
}

/// Manages the encryption key for the local database.
class EncryptionKeyManager {
  static const String _activeKeyIdName = 'lifeos_db_active_key_id';
  static const String _keyPrefix = 'lifeos_db_key_';

  /// Deterministic 32-byte base64Url key used ONLY on macOS desktop DEBUG
  /// builds where keychain access is unavailable. NOT SECURE — local UI
  /// testing only. Never reached in release builds (see [kDebugMode] gate in
  /// [getOrGenerateKey]).
  static const String _devMacosKey =
      'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8=';

  static FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
  );

  /// Test seam: the macOS / iOS-simulator DEBUG shortcuts below would hide the
  /// real storage path from tests that run on a macOS host.
  @visibleForTesting
  static bool disableDevFallbackForTesting = false;

  /// Sets a custom storage instance (for testing).
  @visibleForTesting
  static void setStorage(FlutterSecureStorage storage) {
    _storage = storage;
  }

  /// LIFE-228: true when secure storage records an active DB key id. Read-only
  /// (never mints). A read FAILURE propagates; callers decide fail-closed.
  static Future<bool> activeKeyIdRecorded() async {
    final id = await _storage.read(key: _activeKeyIdName);
    return id != null;
  }

  /// Gets the encryption key from secure storage, generating one if it doesn't exist.
  ///
  /// LIFE-142: [encryptedDataPresent] — the caller saw a non-empty encrypted
  /// database file on disk. When true and NO key was ever recorded, minting a
  /// replacement is forbidden ([LocalDataKeyMissingException]): the existing
  /// data could never be opened with it. Callers that cannot know (migration
  /// helpers that run only after a successful open) leave it false.
  static Future<String> getOrGenerateKey({
    bool encryptedDataPresent = false,
  }) async {
    // macOS desktop DEV/DEBUG fallback only — keychain requires an entitlement
    // we can't ship with ad-hoc signing. Gated behind [kDebugMode] so a RELEASE
    // macOS build never ships this source-visible key; release uses the real
    // secure-storage key-generation path below like every other platform.
    if (!disableDevFallbackForTesting && Platform.isMacOS && kDebugMode) {
      return _devMacosKey;
    }
    // iOS Simulator DEV/DEBUG fallback — unsigned simulator builds lack the
    // keychain-access-groups entitlement (-34018). Use a deterministic dev key
    // for screenshot/QA builds. Never reached in device or release builds.
    // LIFE-230: main'in simülatör denetimi (yalnız debug+iOS+simülatör+-34018,
    // ios_simulator_keychain.dart) + 1.6.x'in test bayrağı; ikisi birlikte.
    if (!disableDevFallbackForTesting &&
        await iosSimulatorKeychainUnavailable(_storage)) {
      return _devMacosKey; // Same dev key for simulator QA
    }
    return getOrGenerateKeyFromStorage(
      encryptedDataPresent: encryptedDataPresent,
    );
  }

  /// The real key-management logic, factored out so it can be tested
  /// directly — the platform dev-fallback branches above in
  /// [getOrGenerateKey] would otherwise short-circuit on any macOS/iOS
  /// test run regardless of what's in the injected [_storage], making the
  /// storage-read-failure path below unreachable from tests on this repo's
  /// primary dev machine.
  @visibleForTesting
  static Future<String> getOrGenerateKeyFromStorage({
    bool encryptedDataPresent = false,
  }) async {
    // A read FAILURE (e.g. iOS keychain locked: PlatformException -25308)
    // propagates from here untouched — it is never "no key".
    String? activeId = await _storage.read(key: _activeKeyIdName);

    if (activeId == null) {
      if (encryptedDataPresent) {
        // LIFE-142: data exists, key never recorded (phone change / restore
        // without keychain). Do NOT mint and persist a key that cannot open it.
        throw const LocalDataKeyMissingException('sqlcipher');
      }
      if (kDebugMode) {
        debugPrint('[Encryption] No active key ID found. Initializing v1...');
      }
      activeId = 'v1';
      final key = _generateKey();
      // LIFE-142: key BODY first, id last. An interruption between the two
      // writes then leaves "no id" (a clean first install, mint again) instead
      // of "id without key" (which would be misread as lost key material).
      await _storage.write(key: '$_keyPrefix$activeId', value: key);
      await _storage.write(key: _activeKeyIdName, value: activeId);
      return key;
    }

    final key = await _storage.read(key: '$_keyPrefix$activeId');
    if (key == null) {
      // A real read failure, not "never created" — activeId is already on
      // record. Minting a replacement here would silently overwrite the
      // slot and permanently orphan everything encrypted under the key
      // that just failed to read (DEFTER L-104 / L-143). Surface it.
      throw EncryptionKeyUnavailableException(
        'active key id "$activeId" is recorded but its key material is '
        'missing from secure storage',
      );
    }

    return key;
  }

  /// Gets the specific key for a given version.
  static Future<String?> getKeyForVersion(String version) async {
    return await _storage.read(key: '$_keyPrefix$version');
  }

  /// Rotates the key by generating a new one and making it active.
  /// NOTE: This does NOT re-encrypt existing data. It is for fresh setups after wipe.
  static Future<String> rotateKey() async {
    final currentId = await _storage.read(key: _activeKeyIdName) ?? 'v0';
    final currentNum = int.tryParse(currentId.replaceAll('v', '')) ?? 0;
    final nextId = 'v${currentNum + 1}';

    final newKey = _generateKey();
    await _storage.write(key: '$_keyPrefix$nextId', value: newKey);
    await _storage.write(key: _activeKeyIdName, value: nextId);

    if (kDebugMode) {
      debugPrint('[Encryption] Rotated to key version: $nextId');
    }
    return newKey;
  }

  /// Generates a random 32-byte key and returns it as a base64 string.
  static String _generateKey() {
    final values = Uint8List(32);
    final random = Random.secure();
    for (var i = 0; i < 32; i++) {
      values[i] = random.nextInt(256);
    }
    return base64Url.encode(values);
  }

  /// Alias for test compatibility.
  static Future<void> resetKey() => resetAllKeys();

  /// Clears ALL keys and ID from secure storage (DANGER: only for reset scenarios).
  static Future<void> resetAllKeys() async {
    final all = await _storage.readAll();
    for (final key in all.keys) {
      if (key.startsWith(_keyPrefix) || key == _activeKeyIdName) {
        await _storage.delete(key: key);
      }
    }
  }
}
