// L2-124: a server that knows the roots of one account by version, with the
// rules of migration 20261224400000, and the key store of one device with the
// rules of SyncKeyService, both in memory.
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

import 'sync_root_fakes.dart' show sameBytes;

/// The claims of one account. [insertClaim] is atomic, as the primary key and
/// the claim lock of `sync_root_claims` make it.
class VersionedRootServer implements SyncRootServer {
  final Map<int, String> claims = {};
  final Map<int, String?> verifiers = {};

  /// The root before each version closed under it (migration 20261224410000).
  final Map<int, String?> sealed = {};

  /// The version of the root each claim proves and carries; a start over
  /// carries none (L2-124, 20261224800000).
  final Map<int, int?> proves = {};

  /// The claims of a start over and the next roots on top of one, and when
  /// each start over was made.
  final Set<int> afterRestart = {};
  final Map<int, DateTime> startedOverAt = {};

  /// How many claims took the account back after a start over.
  int takeBacks = 0;
  bool encryptedState = false;
  int inserts = 0;

  /// How often a new root ended the other sign-ins of the account.
  int endedOthers = 0;

  /// How many claims were a start over (L2-124).
  int startOvers = 0;

  /// Called before an answer leaves the fake: a test can wait, fail or lose it.
  Future<void> Function(String step)? before;
  Future<void> Function(String step)? after;

  @override
  Future<String?> readClaim(String userId, int keyVersion) async {
    await before?.call('readClaim');
    final value = claims[keyVersion];
    await after?.call('readClaim');
    return value;
  }

  @override
  Future<SyncRootClaim?> readCurrentClaim(String userId) async {
    await before?.call('readCurrentClaim');
    if (claims.isEmpty) return null;
    final version = claims.keys.reduce((a, b) => a > b ? a : b);
    final value = SyncRootClaim(
      version,
      claims[version]!,
      afterRestart: afterRestart.contains(version),
    );
    await after?.call('readCurrentClaim');
    return value;
  }

  @override
  Future<bool> hasEncryptedState(String userId) async {
    await before?.call('hasEncryptedState');
    return encryptedState;
  }

  @override
  Future<Map<String, dynamic>?> readOneRecord(
    String userId,
    int keyVersion,
  ) async => null;

  @override
  Future<SyncRootLink?> readPreviousLink(String userId, int keyVersion) async {
    await before?.call('readPreviousLink');
    final value = sealed[keyVersion];
    final version = proves[keyVersion] ?? keyVersion - 1;
    await after?.call('readPreviousLink');
    return value == null ? null : SyncRootLink(value, version);
  }

  @override
  Future<DateTime?> readStartedOver(String userId, int aboveVersion) async {
    await before?.call('readStartedOver');
    final above = startedOverAt.keys.where((v) => v > aboveVersion).toList()
      ..sort();
    if (above.isEmpty) return null;
    // A take-back after the newest start over: nothing to show.
    final newest = claims.keys.where(
      (v) => v > above.last && proves[v] != null && proves[v]! < above.last,
    );
    return newest.isEmpty ? startedOverAt[above.last] : null;
  }

  @override
  Future<void> insertClaim({
    required String userId,
    required int keyVersion,
    required String keyCheck,
    required bool newRoot,
    String? nextVerifier,
    String? previousProof,
    String? previousSealed,
    bool startOver = false,
    bool takeBack = false,
  }) async {
    await before?.call('insertClaim');
    // Everything that waits comes first: from here on the decision runs
    // without a pause, as one transaction under the claim lock.
    final proven = previousProof == null
        ? null
        : await verifierOfProof(previousProof);
    inserts++;
    if (claims.containsKey(keyVersion)) throw const SyncRootClaimTaken();
    final current = claims.isEmpty
        ? 0
        : claims.keys.reduce((a, b) => a > b ? a : b);
    var provenVersion = current;
    var onRestart = afterRestart.contains(current);
    if (takeBack) {
      // Only while the newest claim is from a start over, by the newest root
      // that is not.
      if (!afterRestart.contains(current) || nextVerifier == null) {
        throw SyncServerRefused('22023');
      }
      provenVersion = claims.keys
          .where((v) => !afterRestart.contains(v))
          .reduce((a, b) => a > b ? a : b);
      onRestart = false;
    }
    if (startOver) {
      // Migration 20261224800000: the next version, no proof, nothing
      // carried, a verifier; ends the other sign-ins.
      if (keyVersion == 1 || current == 0) throw SyncServerRefused('22023');
      if (keyVersion != current + 1) throw SyncServerRefused('55000');
      if (previousProof != null ||
          previousSealed != null ||
          nextVerifier == null) {
        throw SyncServerRefused('22023');
      }
      startOvers++;
      endedOthers++;
      onRestart = true;
      provenVersion = 0;
      startedOverAt[keyVersion] = DateTime.utc(2026, 12, 24, 22, keyVersion);
    } else if (keyVersion == 1) {
      if (previousProof != null) throw SyncServerRefused('22023');
      if (newRoot && encryptedState) throw const SyncRootStateExists();
    } else {
      if (keyVersion != current + 1) throw SyncServerRefused('55000');
      if (previousSealed == null ||
          !RegExp(r'^[A-Za-z0-9_-]{80}$').hasMatch(previousSealed)) {
        throw SyncServerRefused('22023');
      }
      final verifier = verifiers[provenVersion];
      if (verifier == null) throw SyncServerRefused('22023');
      if (proven == null || proven != verifier) {
        throw SyncServerRefused('28000');
      }
      endedOthers++;
    }
    if (takeBack) takeBacks++;
    claims[keyVersion] = keyCheck;
    verifiers[keyVersion] = nextVerifier;
    sealed[keyVersion] = previousSealed;
    proves[keyVersion] = keyVersion == 1 || provenVersion == 0
        ? null
        : provenVersion;
    if (onRestart) afterRestart.add(keyVersion);
    await after?.call('insertClaim');
  }
}

/// What the server computes from a proof (the SQL of the migration).
Future<String> verifierOfProof(String proof) async {
  final digest = await Sha256().hash([
    ...utf8.encode('lifeos.sync-root.next-verifier.v1'),
    0,
    ...base64Url.decode(base64Url.normalize(proof)),
  ]);
  return base64Url.encode(digest.bytes).replaceAll('=', '');
}

/// The key store of one device by version, with the rules of [SyncKeyService].
class VersionedKeyStore implements SyncRootKeyStore {
  final Map<int, List<int>> keys = {};
  final Map<int, List<int>> pendings = {};
  final Map<int, String> confirmed = {};
  int? marker;

  /// Called before each write: a test can cut the device off there.
  Future<void> Function(String step)? before;

  Future<void> _step(String step) async => before?.call(step);

  Map<String, Object?> snapshot() => {
    'keys': {for (final e in keys.entries) e.key: List.of(e.value)},
    'pendings': {for (final e in pendings.entries) e.key: List.of(e.value)},
    'confirmed': Map.of(confirmed),
    'marker': marker,
  };

  @override
  Future<SecretKey?> readActive(String userId) async {
    final version = marker;
    if (version == null) return null;
    final key = keys[version];
    if (key == null) throw const SyncKeyUnavailableException();
    return SecretKey(key);
  }

  @override
  Future<int?> readActiveVersion(String userId) async => marker;

  @override
  Future<void> promote(
    String userId,
    int fromVersion,
    int toVersion,
    SecretKey key,
  ) async {
    if (toVersion <= fromVersion) throw const SyncKeyUnavailableException();
    final bytes = await key.extractBytes();
    if (marker != fromVersion && marker != toVersion) {
      throw const SyncKeyUnavailableException();
    }
    final stored = keys[toVersion];
    if (stored == null) {
      await _step('promote.key');
      keys[toVersion] = bytes;
    } else if (!sameBytes(stored, bytes)) {
      throw const SyncKeyUnavailableException();
    }
    if (marker == toVersion) return;
    await _step('promote.marker');
    marker = toVersion;
  }

  /// Versions whose stored key cannot be read (a broken item).
  final Set<int> unreadable = {};

  @override
  Future<SecretKey?> readHeld(String userId, int version) async {
    if (unreadable.contains(version)) throw const SyncKeyUnavailableException();
    return keys[version] == null ? null : SecretKey(keys[version]!);
  }

  @override
  Future<SecretKey?> readPending(String userId, int version) async =>
      pendings[version] == null ? null : SecretKey(pendings[version]!);

  @override
  Future<SecretKey> pending(String userId, int version) async {
    final held = pendings[version];
    if (held != null) return SecretKey(held);
    await _step('pending');
    final bytes = await (await AesGcm.with256bits().newSecretKey())
        .extractBytes();
    pendings[version] = bytes;
    return SecretKey(bytes);
  }

  @override
  Future<void> keepPending(String userId, int version, SecretKey key) async {
    await _step('keepPending');
    pendings[version] = await key.extractBytes();
  }

  @override
  Future<void> keepOlder(String userId, int version, SecretKey key) async {
    final bytes = await key.extractBytes();
    final active = marker;
    if (active == null || version < 1 || version >= active) {
      throw const SyncKeyUnavailableException();
    }
    final stored = keys[version];
    if (stored != null) {
      if (sameBytes(stored, bytes)) return;
      throw const SyncKeyUnavailableException();
    }
    await _step('keepOlder');
    keys[version] = bytes;
  }

  @override
  Future<void> deletePending(String userId, int version) async {
    await _step('deletePending');
    pendings.remove(version);
  }

  @override
  Future<void> activate(String userId, int version, SecretKey key) async {
    final bytes = await key.extractBytes();
    final stored = keys[version];
    if (stored != null && !sameBytes(stored, bytes)) {
      throw const SyncKeyUnavailableException();
    }
    if (marker != null && marker != version) {
      throw const SyncKeyUnavailableException();
    }
    await _step('activate');
    keys[version] = bytes;
    marker = version;
  }

  @override
  Future<String?> readConfirmed(String userId, int version) async =>
      confirmed[version];

  @override
  Future<void> writeConfirmed(String userId, int version, String check) async {
    await _step('writeConfirmed');
    confirmed[version] = check;
  }

  /// Keys set aside by [setAside] (L2-124), by version.
  final Map<int, List<int>> aside = {};

  @override
  Future<List<int>> asideVersions(String userId) async =>
      aside.keys.toList()..sort();

  @override
  Future<void> setAside(String userId, int version) async {
    final key = keys[version];
    if (key == null) return;
    final before = aside[version];
    if (before != null && !sameBytes(before, key)) {
      throw const SyncKeyUnavailableException();
    }
    if (before == null) {
      await _step('setAside.copy');
      aside[version] = List.of(key);
    }
    await _step('setAside.confirmed');
    confirmed.remove(version);
    if (marker == version) {
      await _step('setAside.marker');
      marker = null;
    }
    await _step('setAside.key');
    keys.remove(version);
  }
}
