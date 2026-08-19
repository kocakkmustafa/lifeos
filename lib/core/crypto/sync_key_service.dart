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
  const SyncKeyUnavailableException(this.message);

  final String message;

  @override
  String toString() => 'SyncKeyUnavailableException: $message';
}

/// Manages the root [SyncEnvelope] key — roadmap §6.2: a 256-bit random key
/// held in Secure Storage (Keychain/Keystore), never derived from a
/// password. Scoped per `(userId, keyVersion)` so different accounts on the
/// same device never share a key, and so a future key rotation can mint
/// version 2 while version 1 stays readable for previously-written rows.
///
/// Cross-device pairing/recovery is explicitly out of scope here — the
/// roadmap defers the recoverability-vs-zero-knowledge trade-off to a
/// founder decision. Losing the device without a Secure-Storage backup
/// means that device's key — and everything only it could decrypt — is
/// gone; this class does not paper over that with a fallback key.
class SyncKeyService {
  static const int currentKeyVersion = 1;

  static FlutterSecureStorage _storage = const FlutterSecureStorage();

  @visibleForTesting
  static void setStorage(FlutterSecureStorage storage) {
    _storage = storage;
  }

  static String _activeVersionKey(String userId) =>
      'lifeos_sync_key_active_version_$userId';

  static String _keyStorageKey(String userId, int version) =>
      'lifeos_sync_key_v${version}_$userId';

  /// Returns the current active key for [userId], generating and persisting
  /// one on first use. Idempotent: once a key has been recorded as active
  /// for this user, subsequent calls always return that same key — never a
  /// freshly generated one.
  static Future<SecretKey> getOrCreateActiveKey(String userId) async {
    final activeVersionRaw =
        await _storage.read(key: _activeVersionKey(userId));
    if (activeVersionRaw == null) {
      return _createAndActivate(userId, currentKeyVersion);
    }
    final activeVersion = int.tryParse(activeVersionRaw);
    if (activeVersion == null) {
      throw SyncKeyUnavailableException(
        'corrupt active key version marker for user $userId: "$activeVersionRaw"',
      );
    }
    return getKeyForVersion(userId, activeVersion);
  }

  /// Reads the key for a specific [version] — used to decrypt older rows
  /// after a future key rotation. Throws [SyncKeyUnavailableException]
  /// rather than fabricating a replacement when the key is missing.
  static Future<SecretKey> getKeyForVersion(String userId, int version) async {
    final stored = await _storage.read(key: _keyStorageKey(userId, version));
    if (stored == null) {
      throw SyncKeyUnavailableException(
        'no sync key stored for user $userId version $version',
      );
    }
    final List<int> bytes;
    try {
      bytes = base64Decode(stored);
    } on FormatException {
      throw SyncKeyUnavailableException(
        'stored sync key for user $userId version $version is not valid base64',
      );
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
