import 'dart:async';
import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';

/// L2-123: the server already knows encrypted data or a key of this account
/// that this device does not hold. Nothing was written; the device needs a
/// paired device or the recovery code. Never healed by making a key.
final class SyncRootNeedsPairing implements Exception {
  const SyncRootNeedsPairing();

  @override
  String toString() => 'SyncRootNeedsPairing';
}

/// L2-123: this device holds a root key that is not the one the server knows
/// for the account (a key made before this protection, or a lost race).
/// Nothing was written and the key stays where it is; sending stops.
final class SyncRootConflict implements Exception {
  const SyncRootConflict();

  @override
  String toString() => 'SyncRootConflict';
}

/// The server answered in a form the app does not know (half an answer).
final class SyncRootAnswerUnclear implements Exception {
  const SyncRootAnswerUnclear();

  @override
  String toString() => 'SyncRootAnswerUnclear';
}

/// The other device won the one claim of the account (unique key).
final class SyncRootClaimTaken implements Exception {
  const SyncRootClaimTaken();
}

/// The server refused a new root because the account already has encrypted
/// records or a recovery wrapper (migration 20261223234500).
final class SyncRootStateExists implements Exception {
  const SyncRootStateExists();
}

/// What the server says about the root key of one account.
abstract interface class SyncRootServer {
  /// The check value of the claimed root key, or null when there is none.
  Future<String?> readClaim(String userId, int keyVersion);

  /// Whether any encrypted record or recovery wrapper of the account exists.
  Future<bool> hasEncryptedState(String userId);

  /// Inserts the one claim of the account. Throws [SyncRootClaimTaken] when a
  /// claim exists and [SyncRootStateExists] when a new root is refused.
  Future<void> insertClaim({
    required String userId,
    required int keyVersion,
    required String keyCheck,
    required bool newRoot,
  });
}

/// Where the root key of this device is kept (production: [SyncKeyService]).
abstract interface class SyncRootKeyStore {
  Future<SecretKey?> readActive(String userId);
  Future<SecretKey?> readHeld(String userId, int version);
  Future<SecretKey?> readPending(String userId, int version);
  Future<SecretKey> pending(String userId, int version);
  Future<void> deletePending(String userId, int version);
  Future<void> activate(String userId, int version, SecretKey key);
  Future<String?> readConfirmed(String userId, int version);
  Future<void> writeConfirmed(String userId, int version, String check);
}

final class SecureSyncRootKeyStore implements SyncRootKeyStore {
  const SecureSyncRootKeyStore();

  @override
  Future<SecretKey?> readActive(String userId) async {
    if (!await SyncKeyService.hasActiveKey(userId)) return null;
    return SyncKeyService.getOrCreateActiveKey(userId, createIfAbsent: false);
  }

  @override
  Future<SecretKey?> readHeld(String userId, int version) =>
      SyncKeyService.readHeldKey(userId, version);

  @override
  Future<SecretKey?> readPending(String userId, int version) =>
      SyncKeyService.readPendingKey(userId, version);

  @override
  Future<SecretKey> pending(String userId, int version) =>
      SyncKeyService.pendingKey(userId, version);

  @override
  Future<void> deletePending(String userId, int version) =>
      SyncKeyService.deletePendingKey(userId, version);

  @override
  Future<void> activate(String userId, int version, SecretKey key) =>
      SyncKeyService.activate(userId, version, key);

  @override
  Future<String?> readConfirmed(String userId, int version) =>
      SyncKeyService.readConfirmedCheck(userId, version);

  @override
  Future<void> writeConfirmed(String userId, int version, String check) =>
      SyncKeyService.writeConfirmedCheck(userId, version, check);
}

/// The check value of a root key: HMAC-SHA256 under the key itself over the
/// account and the version. It shows whether two keys are the same and tells
/// nothing about the key.
Future<String> syncRootKeyCheck(
  SecretKey key, {
  required String userId,
  required int keyVersion,
}) async {
  final mac = await Hmac.sha256().calculateMac(
    utf8.encode('lifeos.sync-root.check.v1\u0000$userId\u0000$keyVersion'),
    secretKey: key,
  );
  return base64Url.encode(mac.bytes).replaceAll('=', '');
}

/// L2-123: the one way to the root key the sync encrypts with.
///
/// - A device that holds the key the server knows gets it.
/// - A device without a key gets a new one only when the server holds no
///   claim, no encrypted record and no recovery wrapper of the account, and
///   only when its claim is the one the server stored: of two devices at the
///   same moment one wins, the other one needs pairing.
/// - The key is made and kept as "pending" before the claim is sent, so a
///   start after a crash or a lost answer goes on with the same key.
/// - Every unclear answer, server error or missing network stops with the
///   error itself and writes nothing that could replace a key.
final class SyncRootGate {
  SyncRootGate({
    required this._server,
    this._store = const SecureSyncRootKeyStore(),
  });

  final SyncRootServer _server;
  final SyncRootKeyStore _store;

  /// One decision per account at a time on one device (one key store).
  static final Expando<Map<String, Future<void>>> _turnsOf = Expando();

  static const int keyVersion = SyncKeyService.currentKeyVersion;

  /// The root key for [userId]; throws [SyncRootNeedsPairing],
  /// [SyncRootConflict], or the error of the server or the key store.
  Future<SecretKey> rootKey(String userId) async {
    final turns = _turnsOf[_store] ??= <String, Future<void>>{};
    final before = turns[userId];
    final turn = Completer<void>();
    turns[userId] = turn.future;
    try {
      if (before != null) await before;
      return await _decide(userId);
    } finally {
      turn.complete();
      if (identical(turns[userId], turn.future)) turns.remove(userId);
    }
  }

  Future<String> _check(SecretKey key, String userId) =>
      syncRootKeyCheck(key, userId: userId, keyVersion: keyVersion);

  Future<SecretKey> _decide(String userId) async {
    final active = await _store.readActive(userId);
    if (active != null) return _confirm(userId, active);

    // A key without its marker (the marker was lost): it is confirmed like an
    // active one and never replaced.
    final held = await _store.readHeld(userId, keyVersion);
    if (held != null) return _confirm(userId, held);

    final claim = await _server.readClaim(userId, keyVersion);
    final pending = await _store.readPending(userId, keyVersion);
    if (claim != null) {
      // Our own claim from a start that ended before its answer came.
      if (pending != null && await _check(pending, userId) == claim) {
        return _install(userId, pending, claim);
      }
      throw const SyncRootNeedsPairing();
    }
    if (await _server.hasEncryptedState(userId)) {
      throw const SyncRootNeedsPairing();
    }
    final key = pending ?? await _store.pending(userId, keyVersion);
    final check = await _check(key, userId);
    try {
      await _server.insertClaim(
        userId: userId,
        keyVersion: keyVersion,
        keyCheck: check,
        newRoot: true,
      );
    } on SyncRootClaimTaken {
      return _afterTaken(userId, key, check);
    } on SyncRootStateExists {
      await _store.deletePending(userId, keyVersion);
      throw const SyncRootNeedsPairing();
    }
    return _install(userId, key, check);
  }

  /// A claim exists now: ours (an earlier answer was lost) or another one.
  Future<SecretKey> _afterTaken(
    String userId,
    SecretKey key,
    String check,
  ) async {
    final claim = await _server.readClaim(userId, keyVersion);
    if (claim == null) throw const SyncRootAnswerUnclear();
    if (claim == check) return _install(userId, key, check);
    await _store.deletePending(userId, keyVersion);
    throw const SyncRootNeedsPairing();
  }

  Future<SecretKey> _install(String userId, SecretKey key, String check) async {
    await _store.activate(userId, keyVersion, key);
    await _store.writeConfirmed(userId, keyVersion, check);
    await _store.deletePending(userId, keyVersion);
    return key;
  }

  /// A key this device already holds: the server's claim must name it. With
  /// no claim yet (a key from before this protection) the claim is made for
  /// it, so that no other device can make a second one.
  Future<SecretKey> _confirm(String userId, SecretKey key) async {
    final check = await _check(key, userId);
    if (await _store.readConfirmed(userId, keyVersion) == check) {
      await _store.activate(userId, keyVersion, key);
      return key;
    }
    var claim = await _server.readClaim(userId, keyVersion);
    if (claim == null) {
      try {
        await _server.insertClaim(
          userId: userId,
          keyVersion: keyVersion,
          keyCheck: check,
          newRoot: false,
        );
        claim = check;
      } on SyncRootClaimTaken {
        claim = await _server.readClaim(userId, keyVersion);
        if (claim == null) throw const SyncRootAnswerUnclear();
      }
    }
    if (claim != check) throw const SyncRootConflict();
    await _store.activate(userId, keyVersion, key);
    await _store.writeConfirmed(userId, keyVersion, check);
    return key;
  }
}

/// The table of migration 20261223234500.
const String kSyncRootClaimsTable = 'sync_root_claims';

/// SQLSTATE of the refusal of a new root while encrypted state exists.
const String kSyncRootStateExistsCode = 'LR001';

final class SupabaseSyncRootServer implements SyncRootServer {
  SupabaseSyncRootServer(this._client, {this.checkCurrent});

  final SupabaseClient _client;
  final void Function()? checkCurrent;

  static const Duration _timeout = Duration(seconds: 20);

  @override
  Future<String?> readClaim(String userId, int keyVersion) async {
    checkCurrent?.call();
    final rows = await _client
        .from(kSyncRootClaimsTable)
        .select('key_check_b64')
        .eq('user_id', userId)
        .eq('key_version', keyVersion)
        .timeout(_timeout);
    checkCurrent?.call();
    if (rows.length > 1) throw const SyncRootAnswerUnclear();
    if (rows.isEmpty) return null;
    final check = rows.single['key_check_b64'];
    if (check is! String || check.isEmpty) throw const SyncRootAnswerUnclear();
    return check;
  }

  @override
  Future<bool> hasEncryptedState(String userId) async {
    for (final table in const [kEncryptedSyncTable, 'sync_recovery_wrappers']) {
      checkCurrent?.call();
      final rows = await _client
          .from(table)
          .select('id')
          .eq('user_id', userId)
          .limit(1)
          .timeout(_timeout);
      checkCurrent?.call();
      if (rows.isNotEmpty) return true;
    }
    return false;
  }

  @override
  Future<void> insertClaim({
    required String userId,
    required int keyVersion,
    required String keyCheck,
    required bool newRoot,
  }) async {
    checkCurrent?.call();
    try {
      await _client
          .from(kSyncRootClaimsTable)
          .insert({
            'user_id': userId,
            'key_version': keyVersion,
            'key_check_b64': keyCheck,
            'origin': newRoot ? 'new' : 'kept',
          })
          .timeout(_timeout);
    } on PostgrestException catch (error) {
      if (error.code == '23505') throw const SyncRootClaimTaken();
      if (error.code == kSyncRootStateExistsCode) {
        throw const SyncRootStateExists();
      }
      rethrow;
    }
    checkCurrent?.call();
  }
}
