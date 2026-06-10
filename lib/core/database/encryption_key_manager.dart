import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';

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

  static FlutterSecureStorage _storage = const FlutterSecureStorage();

  /// Sets a custom storage instance (for testing).
  @visibleForTesting
  static void setStorage(FlutterSecureStorage storage) {
    _storage = storage;
  }

  /// Gets the encryption key from secure storage, generating one if it doesn't exist.
  static Future<String> getOrGenerateKey() async {
    // macOS desktop DEV/DEBUG fallback only — keychain requires an entitlement
    // we can't ship with ad-hoc signing. Gated behind [kDebugMode] so a RELEASE
    // macOS build never ships this source-visible key; release uses the real
    // secure-storage key-generation path below like every other platform.
    if (Platform.isMacOS && kDebugMode) {
      return _devMacosKey;
    }
    // iOS Simulator DEV/DEBUG fallback — unsigned simulator builds lack the
    // keychain-access-groups entitlement (-34018). Use a deterministic dev key
    // for screenshot/QA builds. Never reached in device or release builds.
    if (Platform.isIOS && kDebugMode) {
      // Check if running in simulator (no actual device entitlements)
      try {
        await _storage.read(key: 'lifeos_entitlement_check');
      } catch (e) {
        if (e.toString().contains('-34018') ||
            e.toString().contains('entitlement')) {
          return _devMacosKey; // Same dev key for simulator QA
        }
      }
    }
    String? activeId = await _storage.read(key: _activeKeyIdName);

    if (activeId == null) {
      if (kDebugMode) {
        debugPrint('[Encryption] No active key ID found. Initializing v1...');
      }
      activeId = 'v1';
      final key = _generateKey();
      await _storage.write(key: _activeKeyIdName, value: activeId);
      await _storage.write(key: '$_keyPrefix$activeId', value: key);
      return key;
    }

    final key = await _storage.read(key: '$_keyPrefix$activeId');
    if (key == null) {
      // Emergency: ID exists but key doesn't. Re-generate for this ID.
      final newKey = _generateKey();
      await _storage.write(key: '$_keyPrefix$activeId', value: newKey);
      return newKey;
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
    await _storage.write(key: _activeKeyIdName, value: nextId);
    await _storage.write(key: '$_keyPrefix$nextId', value: newKey);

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
