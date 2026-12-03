import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Thrown when a sync key that must already exist (an active-version marker
/// is recorded) cannot be read back from secure storage.
///
/// This must never be silently "healed" by generating a replacement key —
/// that would orphan every record already encrypted under the missing key,
/// unrecoverably. See DEFTER L-104: a sibling key manager
/// (`EncryptionKeyManager`) once regenerated-and-overwrote its key on a
/// single transient keychain read failure, silently wiping health/finance
/// data. [SyncKeyService] deliberately does not repeat that pattern.
class SyncKeyUnavailableException implements Exception {
  const SyncKeyUnavailableException([String? _]);

  /// Stable, non-secret diagnostic suitable for UI and audit boundaries.
  String get message => 'sync key unavailable';

  @override
  String toString() => 'SyncKeyUnavailableException: sync key unavailable';
}

/// Manages the root [SyncEnvelope] key — roadmap §6.2: a 256-bit random key
/// held in Secure Storage (Keychain/Keystore), never derived from a
/// password. Scoped per `(userId, keyVersion)` so different accounts on the
/// same device never share a key, and so a future key rotation can mint
/// version 2 while version 1 stays readable for previously-written rows.
///
/// The root key is DEVICE-SPECIFIC (shared decision LIFE-186 = A: zero-knowledge
/// with a recovery code / paired device). On iOS it uses the
/// `first_unlock_this_device` Keychain class and is never synchronized, so it
/// is not part of any backup: a phone restored from a backup comes back
/// WITHOUT the key and must go through the recovery code or a paired device.
/// Apple Platform Security, "Keychain data protection": `ThisDeviceOnly`
/// items "Aren’t backed up". Android keeps its secure-storage namespace
/// (the app's backup rules already exclude it), so existing keys stay readable.
///
/// Cross-device recovery is NOT done here; this class does not paper over a
/// missing key with a fallback key. A caller that knows the account already
/// has encrypted remote state must pass `createIfAbsent: false` so a device
/// without a key can never mint a replacement that cannot read that state.
class SyncKeyService {
  static const int currentKeyVersion = 1;

  /// iOS: device-only class, no iCloud Keychain synchronization.
  static const IOSOptions iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
    synchronizable: false,
  );

  /// Android: unchanged on purpose (no new namespace) so keys written before
  /// this class change remain readable; `resetOnError: false` keeps a read
  /// failure from deleting the key.
  static const AndroidOptions androidOptions = AndroidOptions(
    resetOnError: false,
  );

  static FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: androidOptions,
    iOptions: iosOptions,
  );

  @visibleForTesting
  static void setStorage(FlutterSecureStorage storage) {
    _storage = storage;
  }

  /// The storage currently in use (the production default unless a test
  /// replaced it with [setStorage]).
  @visibleForTesting
  static FlutterSecureStorage get storageInUse => _storage;

  static String _activeVersionKey(String userId) =>
      'lifeos_sync_key_active_version_$userId';

  static String _keyStorageKey(String userId, int version) =>
      'lifeos_sync_key_v${version}_$userId';

  /// Returns the current active key for [userId], generating and persisting
  /// one on first use. Idempotent: once a key has been recorded as active
  /// for this user, subsequent calls always return that same key — never a
  /// freshly generated one.
  ///
  /// With `createIfAbsent: false`, a missing active-version marker throws
  /// [SyncKeyUnavailableException] and writes NOTHING. Use it whenever the
  /// account already has encrypted remote state (a restored or new device):
  /// a freshly minted key would not decrypt that state and would hide the
  /// need for the recovery code / paired device.
  static Future<SecretKey> getOrCreateActiveKey(
    String userId, {
    bool createIfAbsent = true,
  }) async {
    final activeVersionRaw = await _storage.read(
      key: _activeVersionKey(userId),
    );
    if (activeVersionRaw == null) {
      if (!createIfAbsent) {
        throw const SyncKeyUnavailableException();
      }
      return _createAndActivate(userId, currentKeyVersion);
    }
    final activeVersion = int.tryParse(activeVersionRaw);
    if (activeVersion == null) {
      throw const SyncKeyUnavailableException();
    }
    return getKeyForVersion(userId, activeVersion);
  }

  /// Reads the key for a specific [version] — used to decrypt older rows
  /// after a future key rotation. Throws [SyncKeyUnavailableException]
  /// rather than fabricating a replacement when the key is missing.
  static Future<SecretKey> getKeyForVersion(String userId, int version) async {
    final stored = await _storage.read(key: _keyStorageKey(userId, version));
    if (stored == null) {
      throw const SyncKeyUnavailableException();
    }
    final List<int> bytes;
    try {
      bytes = base64Decode(stored);
    } on FormatException {
      throw const SyncKeyUnavailableException();
    }
    return SecretKey(bytes);
  }

  static Future<bool> hasActiveKey(String userId) async {
    return await _storage.read(key: _activeVersionKey(userId)) != null;
  }

  /// Deletes the active-version marker and every key version up to
  /// [upToVersion] for [userId] — part of the "delete my data" flow
  /// (LIFEOS-P0-03), never an automatic reaction to a read failure.
  static Future<void> deleteAllKeys(
    String userId, {
    int upToVersion = currentKeyVersion,
  }) async {
    await _storage.delete(key: _activeVersionKey(userId));
    for (var version = 1; version <= upToVersion; version++) {
      await _storage.delete(key: _keyStorageKey(userId, version));
    }
  }

  static Future<SecretKey> _createAndActivate(
    String userId,
    int version,
  ) async {
    final key = await AesGcm.with256bits().newSecretKey();
    final bytes = await key.extractBytes();
    await _storage.write(
      key: _keyStorageKey(userId, version),
      value: base64Encode(bytes),
    );
    await _storage.write(
      key: _activeVersionKey(userId),
      value: version.toString(),
    );
    return key;
  }
}
