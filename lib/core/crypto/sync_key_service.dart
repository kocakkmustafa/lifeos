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
/// with a recovery code / paired device). On iOS and macOS it uses the
/// `first_unlock_this_device` Keychain class and is never synchronized: a
/// backup moved to ANOTHER device does not give that device a usable key, so
/// it must go through the recovery code or a paired device.
///
/// What Apple says (Platform Security, "Keychain data protection"): the
/// "This device only" classes are "always protected with the UID when being
/// copied from the device during a backup", and for the iCloud backup keychain
/// "This allows the database to be restored only to the same device from which
/// it originated". So a wipe-and-restore onto the SAME phone may bring the key
/// back; only a move to a different device is guaranteed not to. Real device
/// behaviour is verified only by an H1 device test, not by this code.
///
/// Android keeps its secure-storage namespace (the app's backup rules already
/// exclude it), so existing keys stay readable.
///
/// Only keys CREATED by this version or later are device-specific on iOS and
/// macOS. A key (and its active-version marker) written before this change
/// sits under the older `unlocked` class; it is read as before but is never
/// rewritten here while its marker exists, so it is NOT device-specific.
/// Migrating it is tracked in
/// LIFE-200. Any future code that overwrites an existing marker or key must
/// write the new value under a new name and verify it first: the class change
/// is delete + add, and a failed add after the delete loses that item. Lost
/// marker: the default `createIfAbsent: true` mints a fresh v1 key over the
/// old one, and data encrypted under the old v1 key can no longer be read. Lost key (marker kept): [SyncKeyUnavailableException], and data
/// already encrypted under that version can no longer be read.
///
/// Rewriting an existing key name under the new class moves that item to the
/// new class (the darwin plugin falls back to delete + add, which is not
/// atomic); today the only writer runs while no active-version marker exists.
/// Reading an item written under an older class needs flutter_secure_storage_darwin
/// >= 0.4.3 (cross-accessibility read fallback); a test pins that version.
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

  /// macOS: same class as iOS (the default would be `unlocked`, which is not a
  /// device-only class).
  static const MacOsOptions macOsOptions = MacOsOptions(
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
    mOptions: macOsOptions,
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

  /// L2-124: the key to READ records of [version] with: the key held for it,
  /// else the key of it that [setAsideKey] kept, so that a record written
  /// under a set-aside key still opens. Never a key to write with: writes take
  /// [getOrCreateActiveKey] or the root of the gate, which never name a key
  /// set aside. Throws [SyncKeyUnavailableException] when there is neither.
  static Future<SecretKey> getReadKeyForVersion(
    String userId,
    int version,
  ) async {
    if (await _storage.read(key: _keyStorageKey(userId, version)) != null) {
      return getKeyForVersion(userId, version);
    }
    final aside = await readAsideKey(userId, version);
    if (aside == null) throw const SyncKeyUnavailableException();
    return aside;
  }

  static String _pendingStorageKey(String userId, int version) =>
      'lifeos_sync_key_pending_v${version}_$userId';

  static String _confirmedStorageKey(String userId, int version) =>
      'lifeos_sync_key_confirmed_v${version}_$userId';

  static Future<SecretKey?> _readKeyItem(String name) async {
    final stored = await _storage.read(key: name);
    if (stored == null) return null;
    try {
      final bytes = base64Decode(stored);
      if (bytes.length != 32) throw const FormatException();
      return SecretKey(bytes);
    } on FormatException {
      throw const SyncKeyUnavailableException();
    }
  }

  /// L2-123: the key stored for [version], with or without its active marker;
  /// null when none is stored. Used by [SyncRootGate] only.
  static Future<SecretKey?> readHeldKey(String userId, int version) =>
      _readKeyItem(_keyStorageKey(userId, version));

  /// L2-123: a root key made on this device that the server has not accepted
  /// yet. It is never used to encrypt anything.
  static Future<SecretKey?> readPendingKey(String userId, int version) =>
      _readKeyItem(_pendingStorageKey(userId, version));

  /// Returns the pending key, making and storing one first when there is none.
  /// The stored value is read back before it is returned.
  static Future<SecretKey> pendingKey(String userId, int version) async {
    final held = await readPendingKey(userId, version);
    if (held != null) return held;
    final bytes = await (await AesGcm.with256bits().newSecretKey())
        .extractBytes();
    final encoded = base64Encode(bytes);
    await _storage.write(
      key: _pendingStorageKey(userId, version),
      value: encoded,
    );
    if (await _storage.read(key: _pendingStorageKey(userId, version)) !=
        encoded) {
      throw const SyncKeyUnavailableException();
    }
    return SecretKey(bytes);
  }

  /// L2-123: keeps [key], received from a paired device, as the pending key
  /// before its request is used up, so that a start after a crash finds it
  /// ([SyncRootGate] installs it when it matches the account's claim). A
  /// pending key never encrypts anything, so the one there is replaced.
  static Future<void> keepPendingKey(
    String userId,
    int version,
    SecretKey key,
  ) async {
    final bytes = await key.extractBytes();
    if (bytes.length != 32) throw const SyncKeyUnavailableException();
    final encoded = base64Encode(bytes);
    final name = _pendingStorageKey(userId, version);
    await _storage.write(key: name, value: encoded);
    if (await _storage.read(key: name) != encoded) {
      throw const SyncKeyUnavailableException();
    }
  }

  /// L2-124: stores [key] as the key of [version], an older root opened from
  /// the chain of the claims. Only below the active version and never over a
  /// different key; the marker is never touched. Read back before it counts.
  static Future<void> keepOlderKey(
    String userId,
    int version,
    SecretKey key,
  ) async {
    final bytes = await key.extractBytes();
    if (bytes.length != 32) throw const SyncKeyUnavailableException();
    final active = await readActiveVersion(userId);
    if (version < 1 || active == null || version >= active) {
      throw const SyncKeyUnavailableException();
    }
    final encoded = base64Encode(bytes);
    final name = _keyStorageKey(userId, version);
    final stored = await _storage.read(key: name);
    if (stored == encoded) return;
    if (stored != null) throw const SyncKeyUnavailableException();
    await _storage.write(key: name, value: encoded);
    if (await _storage.read(key: name) != encoded) {
      throw const SyncKeyUnavailableException();
    }
  }

  static Future<void> deletePendingKey(String userId, int version) =>
      _storage.delete(key: _pendingStorageKey(userId, version));

  /// L2-123: makes [key] the active key of [version]. A different key that is
  /// already stored under that version is never overwritten
  /// ([SyncKeyUnavailableException]); the same key only gets its marker back.
  static Future<void> activate(
    String userId,
    int version,
    SecretKey key,
  ) async {
    final bytes = await key.extractBytes();
    if (bytes.length != 32) throw const SyncKeyUnavailableException();
    final encoded = base64Encode(bytes);
    final name = _keyStorageKey(userId, version);
    final stored = await _storage.read(key: name);
    if (stored == null) {
      await _storage.write(key: name, value: encoded);
      if (await _storage.read(key: name) != encoded) {
        throw const SyncKeyUnavailableException();
      }
    } else if (stored != encoded) {
      throw const SyncKeyUnavailableException();
    }
    final marker = await _storage.read(key: _activeVersionKey(userId));
    if (marker == null) {
      await _storage.write(
        key: _activeVersionKey(userId),
        value: version.toString(),
      );
    } else if (marker != version.toString()) {
      throw const SyncKeyUnavailableException();
    }
  }

  /// L2-124: the version the active-version marker names; null without a
  /// marker. A marker that is not a version is never guessed at.
  static Future<int?> readActiveVersion(String userId) async {
    final raw = await _storage.read(key: _activeVersionKey(userId));
    if (raw == null) return null;
    final version = int.tryParse(raw);
    if (version == null || version < 1) {
      throw const SyncKeyUnavailableException();
    }
    return version;
  }

  /// L2-124: makes [key], the root the server accepted after [fromVersion],
  /// the active key of [toVersion]. The key is stored and read back first;
  /// only then the marker moves, in one write, so a cut leaves the old root
  /// active or the new one, and every older key stays for older records. A
  /// different key under [toVersion], or a marker that names neither
  /// version, is never overwritten.
  static Future<void> promote(
    String userId,
    int fromVersion,
    int toVersion,
    SecretKey key,
  ) async {
    if (toVersion <= fromVersion) throw const SyncKeyUnavailableException();
    final bytes = await key.extractBytes();
    if (bytes.length != 32) throw const SyncKeyUnavailableException();
    final encoded = base64Encode(bytes);
    final marker = await readActiveVersion(userId);
    if (marker != fromVersion && marker != toVersion) {
      throw const SyncKeyUnavailableException();
    }
    final name = _keyStorageKey(userId, toVersion);
    final stored = await _storage.read(key: name);
    if (stored == null) {
      await _storage.write(key: name, value: encoded);
      if (await _storage.read(key: name) != encoded) {
        throw const SyncKeyUnavailableException();
      }
    } else if (stored != encoded) {
      throw const SyncKeyUnavailableException();
    }
    if (marker == toVersion) return;
    await _storage.write(
      key: _activeVersionKey(userId),
      value: toVersion.toString(),
    );
    if (await readActiveVersion(userId) != toVersion) {
      throw const SyncKeyUnavailableException();
    }
  }

  /// The check value of the key the server confirmed for [version] (L2-123),
  /// so that a later start does not ask the server again.
  static Future<String?> readConfirmedCheck(String userId, int version) =>
      _storage.read(key: _confirmedStorageKey(userId, version));

  static Future<void> writeConfirmedCheck(
    String userId,
    int version,
    String check,
  ) => _storage.write(key: _confirmedStorageKey(userId, version), value: check);

  /// L2-124: small, non-secret marks of the recovery code of [userId]
  /// (`written`, `owed`), kept beside the keys. The code is never kept.
  static Future<String?> readRecoveryMark(String name, String userId) =>
      _storage.read(key: _recoveryMarkKey(name, userId));

  static Future<void> writeRecoveryMark(
    String name,
    String userId,
    String? value,
  ) => value == null
      ? _storage.delete(key: _recoveryMarkKey(name, userId))
      : _storage.write(key: _recoveryMarkKey(name, userId), value: value);

  static String _recoveryMarkKey(String name, String userId) =>
      'lifeos_recovery_${name}_$userId';

  static String _asideStorageKey(String userId) =>
      'lifeos_sync_key_aside_$userId';

  /// L2-124: the keys of [userId] set aside by [setAsideKey], by version.
  static Future<Map<int, String>> _readAside(String userId) async {
    final raw = await _storage.read(key: _asideStorageKey(userId));
    if (raw == null) return {};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return {for (final e in map.entries) int.parse(e.key): e.value as String};
    } catch (_) {
      // Never guessed at, never overwritten.
      throw const SyncKeyUnavailableException();
    }
  }

  /// L2-124: the versions of the keys [setAsideKey] kept.
  static Future<List<int>> asideVersions(String userId) async =>
      (await _readAside(userId)).keys.toList()..sort();

  /// L2-124: the key of [version] that [setAsideKey] kept, or null.
  static Future<SecretKey?> readAsideKey(String userId, int version) async {
    final stored = (await _readAside(userId))[version];
    if (stored == null) return null;
    try {
      final bytes = base64Decode(stored);
      if (bytes.length != 32) throw const FormatException();
      return SecretKey(bytes);
    } on FormatException {
      throw const SyncKeyUnavailableException();
    }
  }

  /// L2-124: takes the key of [version] out of use, after the person agreed
  /// that it is not the account's key (root_conflict). It is copied aside and
  /// read back first, so nothing is lost; then its confirmed mark goes, the
  /// marker when it names [version], and the key item last. A cut anywhere
  /// leaves the key in use or aside, and a retry finishes. A different key
  /// already aside under [version] is never overwritten.
  static Future<void> setAsideKey(String userId, int version) async {
    final name = _keyStorageKey(userId, version);
    final stored = await _storage.read(key: name);
    if (stored == null) return;
    final aside = await _readAside(userId);
    final before = aside[version];
    if (before != null && before != stored) {
      throw const SyncKeyUnavailableException();
    }
    if (before == null) {
      aside[version] = stored;
      final encoded = jsonEncode({
        for (final e in aside.entries) '${e.key}': e.value,
      });
      await _storage.write(key: _asideStorageKey(userId), value: encoded);
      if ((await _readAside(userId))[version] != stored) {
        throw const SyncKeyUnavailableException();
      }
    }
    await _storage.delete(key: _confirmedStorageKey(userId, version));
    if (await _storage.read(key: _activeVersionKey(userId)) ==
        version.toString()) {
      await _storage.delete(key: _activeVersionKey(userId));
    }
    await _storage.delete(key: name);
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
    // L2-124: after a new root the marker names a later version; every key up
    // to it goes, and the pending key of the version after it.
    int? marker;
    try {
      marker = await readActiveVersion(userId);
    } catch (_) {
      marker = null;
    }
    var last = marker != null && marker > upToVersion ? marker : upToVersion;
    // L2-124: a key set aside took the marker with it; the versions aside
    // tell how far the keys went.
    try {
      for (final version in (await _readAside(userId)).keys) {
        if (version > last) last = version;
      }
    } catch (_) {
      // An aside item of another form is removed below all the same.
    }
    // The marker goes last: a delete cut in the middle keeps it, so that a
    // retry still knows how far the versions go.
    // Past that, versions are looked at until three in a row hold nothing (a
    // pending key of a new root or a start over cut before its claim).
    var empty = 0;
    for (var version = 1; version <= last + 1 || empty < 3; version++) {
      if (version > upToVersion) {
        var found = false;
        // Only where they exist, so the delete flow of a device that never
        // had a later root is unchanged.
        for (final name in [
          _keyStorageKey(userId, version),
          _pendingStorageKey(userId, version),
          _confirmedStorageKey(userId, version),
        ]) {
          bool present;
          try {
            present = await _storage.read(key: name) != null;
          } catch (_) {
            present = true;
          }
          if (present) {
            found = true;
            await _storage.delete(key: name);
          }
        }
        empty = found || version <= last + 1 ? 0 : empty + 1;
        continue;
      }
      await _storage.delete(key: _keyStorageKey(userId, version));
      // L2-123 items are removed only where they exist, so the delete flow
      // of a device without them is unchanged.
      for (final name in [
        _pendingStorageKey(userId, version),
        _confirmedStorageKey(userId, version),
      ]) {
        bool present;
        try {
          present = await _storage.read(key: name) != null;
        } catch (_) {
          // An item that cannot be read is still removed.
          present = true;
        }
        if (present) await _storage.delete(key: name);
      }
    }
    // L2-124: the keys set aside and the marks of the recovery code go with
    // the keys, only where they exist.
    for (final name in [
      _asideStorageKey(userId),
      _recoveryMarkKey('written', userId),
      _recoveryMarkKey('owed', userId),
    ]) {
      bool present;
      try {
        present = await _storage.read(key: name) != null;
      } catch (_) {
        present = true;
      }
      if (present) await _storage.delete(key: name);
    }
    await _storage.delete(key: _activeVersionKey(userId));
  }

  static Future<SecretKey> _createAndActivate(
    String userId,
    int version,
  ) async {
    // L2-123: a key that is still there without its marker is never
    // overwritten; the marker comes back only through [SyncRootGate].
    if (await _storage.read(key: _keyStorageKey(userId, version)) != null) {
      throw const SyncKeyUnavailableException();
    }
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
