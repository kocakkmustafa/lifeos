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

/// L2-124: a start over is not for this device: it holds the newest root of
/// the account ([holdsRoot]; a new root is [SyncRootGate.newRoot]), or the
/// account has no root claim to start over from.
final class SyncRootStartOverNotAllowed implements Exception {
  const SyncRootStartOverNotAllowed({required this.holdsRoot});

  final bool holdsRoot;

  @override
  String toString() => 'SyncRootStartOverNotAllowed';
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

/// The server refused a request. Only the SQLSTATE or HTTP code is kept: the
/// text of the server (which can name ids or values) never travels further.
final class SyncServerRefused implements Exception {
  SyncServerRefused(String? code) : code = _plainCode(code);

  final String code;

  static String _plainCode(String? code) =>
      code != null && RegExp(r'^[A-Z0-9]{1,10}$').hasMatch(code) ? code : '';

  @override
  String toString() => 'SyncServerRefused($code)';
}

/// Runs one server call and turns a [PostgrestException] into its code.
Future<T> syncServerCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on PostgrestException catch (error) {
    throw SyncServerRefused(error.code);
  }
}

/// L2-124: a root key of this device and the version the server knows it by.
final class SyncRoot {
  const SyncRoot(this.key, this.version);

  final SecretKey key;
  final int version;
}

/// L2-124: the newest claim of an account: its version and check value.
/// [afterRestart]: the claim is a start over or a next root on top of one, so
/// a device that holds the newest root before it may take the account back
/// (migration 20261224800000).
final class SyncRootClaim {
  const SyncRootClaim(this.version, this.check, {this.afterRestart = false});

  final int version;
  final String check;
  final bool afterRestart;
}

/// L2-124: what a claim carries of the root it proves: that root ([version])
/// closed under the root of the claim ([sealed], [syncRootSealPrevious]). The
/// version below a next root, the proven one for a take-back.
final class SyncRootLink {
  const SyncRootLink(this.sealed, this.version);

  final String sealed;
  final int version;
}

/// What the server says about the root key of one account.
abstract interface class SyncRootServer {
  /// The check value of the claimed root key, or null when there is none.
  Future<String?> readClaim(String userId, int keyVersion);

  /// The claim of the highest version, or null when the account has none.
  Future<SyncRootClaim?> readCurrentClaim(String userId);

  /// Whether any encrypted record or recovery wrapper of the account exists.
  Future<bool> hasEncryptedState(String userId);

  /// One encrypted record of the account under [keyVersion], or null.
  Future<Map<String, dynamic>?> readOneRecord(String userId, int keyVersion);

  /// L2-124: the root the claim of [keyVersion] carries ([SyncRootLink]);
  /// null when that claim carries none (a first root, a start over).
  Future<SyncRootLink?> readPreviousLink(String userId, int keyVersion);

  /// L2-124: when the newest start over above [aboveVersion] was made, or
  /// null when there is none or a take-back came after it (migration
  /// 20261224800000).
  Future<DateTime?> readStartedOver(String userId, int aboveVersion);

  /// Inserts the one claim of [keyVersion]. Throws [SyncRootClaimTaken] when
  /// that claim exists and [SyncRootStateExists] when a new root is refused.
  /// [nextVerifier] lets a later root prove this one; [previousProof] proves
  /// the root before a version above 1 (migration 20261224400000);
  /// [previousSealed] carries that root closed under the new one, so that a
  /// device holding only the new root gets the older keys back (migration
  /// 20261224410000; a version above 1 is refused without it).
  /// [startOver] sends a version above 1 as a start over: no proof and no
  /// root before it, a fresh sign-in only (migration 20261224800000).
  /// [takeBack] sends it as a take-back after a start over: [previousProof]
  /// and [previousSealed] are of the newest root not from a start over.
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
  });
}

/// Where the root key of this device is kept (production: [SyncKeyService]).
abstract interface class SyncRootKeyStore {
  Future<SecretKey?> readActive(String userId);

  /// The version of the active key, or null without one.
  Future<int?> readActiveVersion(String userId);

  /// Makes [key] the active key of [toVersion] after [fromVersion]; the older
  /// keys stay (see [SyncKeyService.promote]).
  Future<void> promote(
    String userId,
    int fromVersion,
    int toVersion,
    SecretKey key,
  );
  Future<SecretKey?> readHeld(String userId, int version);
  Future<SecretKey?> readPending(String userId, int version);
  Future<SecretKey> pending(String userId, int version);

  /// Keeps [key] as the pending key (a key received from a paired device,
  /// before its request is used up). Read back before it returns.
  Future<void> keepPending(String userId, int version, SecretKey key);

  /// L2-124: stores [key] under [version], below the active one, without
  /// moving the marker; a different key stored there is never replaced.
  Future<void> keepOlder(String userId, int version, SecretKey key);
  Future<void> deletePending(String userId, int version);
  Future<void> activate(String userId, int version, SecretKey key);
  Future<String?> readConfirmed(String userId, int version);
  Future<void> writeConfirmed(String userId, int version, String check);

  /// L2-124: takes the key of [version] out of use and keeps it aside (see
  /// [SyncKeyService.setAsideKey]); nothing else is touched.
  Future<void> setAside(String userId, int version);

  /// L2-124: the versions of the keys set aside, so that a set aside cut in
  /// the middle is finished ([SyncRootGate.setAsideConflict]).
  Future<List<int>> asideVersions(String userId);
}

final class SecureSyncRootKeyStore implements SyncRootKeyStore {
  const SecureSyncRootKeyStore();

  @override
  Future<SecretKey?> readActive(String userId) async {
    if (!await SyncKeyService.hasActiveKey(userId)) return null;
    return SyncKeyService.getOrCreateActiveKey(userId, createIfAbsent: false);
  }

  @override
  Future<int?> readActiveVersion(String userId) =>
      SyncKeyService.readActiveVersion(userId);

  @override
  Future<void> promote(
    String userId,
    int fromVersion,
    int toVersion,
    SecretKey key,
  ) => SyncKeyService.promote(userId, fromVersion, toVersion, key);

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
  Future<void> keepPending(String userId, int version, SecretKey key) =>
      SyncKeyService.keepPendingKey(userId, version, key);

  @override
  Future<void> keepOlder(String userId, int version, SecretKey key) =>
      SyncKeyService.keepOlderKey(userId, version, key);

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

  @override
  Future<void> setAside(String userId, int version) =>
      SyncKeyService.setAsideKey(userId, version);

  @override
  Future<List<int>> asideVersions(String userId) =>
      SyncKeyService.asideVersions(userId);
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

/// L2-124: the secret that proves [key] as the root of [keyVersion] when the
/// next root is claimed. Only the holder of the key can make it; the server
/// sees it once, then, and never stores it.
Future<String> syncRootNextProof(
  SecretKey key, {
  required String userId,
  required int keyVersion,
}) async {
  final mac = await Hmac.sha256().calculateMac(
    utf8.encode('lifeos.sync-root.next.v1\u0000$userId\u0000$keyVersion'),
    secretKey: key,
  );
  return base64Url.encode(mac.bytes).replaceAll('=', '');
}

/// The SHA-256 of [syncRootNextProof], stored with the claim of [keyVersion]
/// so that the server can compare the proof later without learning it before.
Future<String> syncRootNextVerifier(
  SecretKey key, {
  required String userId,
  required int keyVersion,
}) async {
  final proof = await syncRootNextProof(
    key,
    userId: userId,
    keyVersion: keyVersion,
  );
  final digest = await Sha256().hash([
    ...utf8.encode('lifeos.sync-root.next-verifier.v1'),
    0,
    ...base64Url.decode(base64Url.normalize(proof)),
  ]);
  return base64Url.encode(digest.bytes).replaceAll('=', '');
}

/// L2-124: [previous], the root of [keyVersion] - 1, closed under [key], the
/// root of [keyVersion] (AES-256-GCM, key by HKDF, bound to account and
/// version). It travels with the claim of [keyVersion]: whoever holds the
/// newest root opens every older one, step by step, and nobody else.
Future<String> syncRootSealPrevious(
  SecretKey key,
  SecretKey previous, {
  required String userId,
  required int keyVersion,
}) async {
  final bytes = await previous.extractBytes();
  if (bytes.length != 32) throw const SyncKeyUnavailableException();
  final box = await AesGcm.with256bits().encrypt(
    bytes,
    secretKey: await _chainKey(key, userId, keyVersion),
    aad: _chainLabel(userId, keyVersion),
  );
  return base64Url.encode(box.concatenation()).replaceAll('=', '');
}

/// L2-124: opens [sealed] of [syncRootSealPrevious]; a changed value, another
/// key, account or version throws [SecretBoxAuthenticationError].
Future<SecretKey> syncRootOpenPrevious(
  SecretKey key,
  String sealed, {
  required String userId,
  required int keyVersion,
}) async {
  final List<int> raw;
  try {
    raw = base64Url.decode(base64Url.normalize(sealed));
  } on FormatException {
    throw SecretBoxAuthenticationError();
  }
  if (raw.length != _sealedLength) throw SecretBoxAuthenticationError();
  final clear = await AesGcm.with256bits().decrypt(
    SecretBox.fromConcatenation(raw, nonceLength: 12, macLength: 16),
    secretKey: await _chainKey(key, userId, keyVersion),
    aad: _chainLabel(userId, keyVersion),
  );
  return SecretKey(clear);
}

const int _sealedLength = 12 + 32 + 16;

List<int> _chainLabel(String userId, int keyVersion) =>
    utf8.encode('lifeos.sync-root.chain.v1\u0000$userId\u0000$keyVersion');

Future<SecretKey> _chainKey(SecretKey key, String userId, int keyVersion) =>
    Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(
      secretKey: key,
      nonce: utf8.encode('lifeos.sync-root.chain.v1'),
      info: _chainLabel(userId, keyVersion),
    );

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
/// - [checkCurrent] runs before every write to the key store: an account
///   that was signed out or switched while the server answered gets nothing.
///   [runWrite] (production: the sync lifetime's local step) runs each write,
///   so that a wipe of the device waits for a write that already started.
final class SyncRootGate {
  SyncRootGate({
    required this._server,
    this._store = const SecureSyncRootKeyStore(),
    this.checkCurrent,
    this.runWrite,
  });

  final SyncRootServer _server;
  final SyncRootKeyStore _store;
  final void Function()? checkCurrent;
  final Future<T> Function<T>(Future<T> Function() write)? runWrite;

  Future<T> _write<T>(Future<T> Function() write) {
    Future<T> guarded() async {
      checkCurrent?.call();
      return write();
    }

    final run = runWrite;
    return run == null ? guarded() : run<T>(guarded);
  }

  /// One decision per account at a time on one device (one key store).
  static final Expando<Map<String, Future<void>>> _turnsOf = Expando();

  /// Runs [body] in the turn of [userId] on [store]: no root decision and no
  /// other pairing step of that account runs on this device meanwhile.
  static Future<T> inTurn<T>(
    SyncRootKeyStore store,
    String userId,
    Future<T> Function() body,
  ) async {
    final turns = _turnsOf[store] ??= <String, Future<void>>{};
    final before = turns[userId];
    final turn = Completer<void>();
    turns[userId] = turn.future;
    try {
      if (before != null) await before;
      return await body();
    } finally {
      turn.complete();
      if (identical(turns[userId], turn.future)) turns.remove(userId);
    }
  }

  /// L2-124: removes every sync key of [userId] on this device (account
  /// deletion) in the turn of the root gate: a root decision or a pairing
  /// step of that account that runs meanwhile finishes first, so that it
  /// cannot write a key after the erase. A step that takes its turn after the
  /// erase is stopped only by its own `checkCurrent`: whoever wires pairing to
  /// a screen gives it one that also fails while a wipe runs
  /// (`BackupLifecycle.isWiping`) and after the account is gone.
  static Future<void> deleteAllKeys(String userId) => inTurn(
    const SecureSyncRootKeyStore(),
    userId,
    () => SyncKeyService.deleteAllKeys(userId),
  );

  static const int keyVersion = SyncKeyService.currentKeyVersion;

  /// The root key for [userId]; throws [SyncRootNeedsPairing],
  /// [SyncRootConflict], or the error of the server or the key store.
  Future<SecretKey> rootKey(String userId) async => (await root(userId)).key;

  /// L2-124: the root key of the newest root of the account and its version.
  /// The server is asked once which root is the newest, so that a device
  /// learns of a new root made elsewhere: it never writes under an older one.
  /// A newer root this device does not hold: [SyncRootNeedsPairing]; its older
  /// keys stay for the records written under them.
  /// A device that holds only the newest root (paired after a new root, or
  /// opened by the recovery code) gets the older keys back from the chain of
  /// the claims, so that records under them stay readable.
  Future<SyncRoot> root(String userId) =>
      inTurn(_store, userId, () => _decideAndFill(userId));

  /// L2-124: before a pull. When this device's active root is the newest root
  /// of the account and was confirmed, the older keys it lacks are fetched
  /// from the chain of the claims, so records under them are read at this
  /// pull. It only reads the server: no claim, no new key, no install; any
  /// other state is left to [root] at the push.
  Future<void> fillOlderBeforePull(String userId) =>
      inTurn(_store, userId, () async {
        final active = await _store.readActiveVersion(userId);
        if (active == null || active <= keyVersion) return;
        final current = await _server.readCurrentClaim(userId);
        if (current == null || current.version != active) return;
        final held = await _store.readHeld(userId, active);
        if (held == null) return;
        final check = await _check(held, userId, active);
        if (check != current.check ||
            await _store.readConfirmed(userId, active) != check) {
          return;
        }
        await _fillOlderQuietly(userId, SyncRoot(held, active));
      });

  /// L2-124: replaces the account's root by a new key in one step that only
  /// one device can win. The key is made and kept as pending before its claim
  /// is sent, the claim proves the root before it, and only an accepted claim
  /// makes it active (one write of the marker); the older keys stay. A cut at
  /// any step leaves the old root active or the new one, and a later start
  /// goes on with the same key. Another device that won meanwhile:
  /// [SyncRootNeedsPairing]. The server ends the other sign-ins with it and
  /// wants a sign-in of the last ten minutes (its LS401 comes through).
  ///
  /// When the newest claim is from a start over and this device holds the
  /// newest root before it, the new root takes the account back: it proves
  /// and carries that root, so the chain leads past the start over. Records
  /// under the roots of the start over stay on the server. A device whose
  /// root is not that one: [SyncRootNeedsPairing].
  Future<SyncRoot> newRoot(String userId) =>
      inTurn(_store, userId, () => _next(userId));

  /// L2-124: the version of the newest root claim of the account, or null.
  Future<int?> newestVersion(String userId) async =>
      (await _server.readCurrentClaim(userId))?.version;

  /// L2-124: when the account was started over above the root this device
  /// uses (any start over when it uses none), or null. The screens show it
  /// before any pairing (L2-125); it only reads the server.
  /// The newest root version this device holds, or null when it holds none.
  /// Reads only this device.
  Future<int?> heldVersion(String userId) => _store.readActiveVersion(userId);

  Future<DateTime?> startedOverSince(String userId) async => _server
      .readStartedOver(userId, await _store.readActiveVersion(userId) ?? 0);

  /// L2-124: the way out of [SyncRootConflict], called only after the person
  /// agreed that the key of this device is not the account's. Every key of
  /// this device that the server does not know for its version (a key above
  /// the newest claim, or another key under the claim's version) is set aside,
  /// never deleted ([SyncRootKeyStore.setAside]); keys the claims name stay.
  /// Then pairing or the recovery code can bring the account's root. False
  /// when there is no conflict (nothing is touched).
  Future<bool> setAsideConflict(String userId) =>
      inTurn(_store, userId, () async {
        // A set aside that a cut stopped after the copy is finished first.
        final finished = await _finishSetAside(userId);
        try {
          await _decideAndFill(userId);
          return finished;
        } on SyncRootNeedsPairing {
          // No key left to conflict: pairing or the code comes next.
          return finished;
        } on SyncRootConflict {
          // Below: which keys the server does not know.
        }
        final current = await _server.readCurrentClaim(userId);
        final version = current?.version ?? keyVersion;
        final active = await _store.readActiveVersion(userId);
        if (active != null && active > version) {
          for (var above = active; above > version; above--) {
            await _write(() => _store.setAside(userId, above));
          }
          // The key under the claim's version may be the account's own.
          try {
            await _decideAndFill(userId);
            return true;
          } on SyncRootNeedsPairing {
            return true;
          } on SyncRootConflict {
            // That one is foreign too.
          }
        }
        final held = await _store.readHeld(userId, version);
        if (held != null &&
            (current == null ||
                await _check(held, userId, version) != current.check)) {
          await _write(() => _store.setAside(userId, version));
        }
        return true;
      });

  /// Every version that has a copy aside and still its key item: the set
  /// aside of it was cut after the copy, and is finished. True when any was.
  Future<bool> _finishSetAside(String userId) async {
    var any = false;
    for (final version in await _store.asideVersions(userId)) {
      if (await _store.readHeld(userId, version) == null) continue;
      await _write(() => _store.setAside(userId, version));
      any = true;
    }
    return any;
  }

  /// L2-124: the way out for an account whose newest root no device holds and
  /// whose person has no recovery code, called only after the person agreed
  /// in plain words that the data under the older roots stays closed to this
  /// device. A new root of the next version without proof
  /// ([SyncRootServer.insertClaim] with startOver); the server wants a sign-in
  /// of the last ten minutes and ends the other sign-ins with it. The older
  /// records stay on the server, and keys this device holds stay. Made and
  /// kept as pending before its claim, like [newRoot], so a start after a lost
  /// answer goes on with the same key. Not for a device that holds the newest
  /// root or for an account without a claim ([SyncRootStartOverNotAllowed]),
  /// nor while this device holds a conflicting key ([SyncRootConflict]); a
  /// device that won the version first: [SyncRootNeedsPairing].
  Future<SyncRoot> startOver(String userId) => inTurn(_store, userId, () async {
    await _finishSetAside(userId);
    final before = await _store.readActiveVersion(userId);
    try {
      final root = await _decideAndFill(userId);
      // A start over whose answer was lost was installed just now.
      if (before == null || root.version > before) return root;
      throw const SyncRootStartOverNotAllowed(holdsRoot: true);
    } on SyncRootNeedsPairing {
      // The case this is for.
    }
    final current = await _server.readCurrentClaim(userId);
    if (current == null) {
      throw const SyncRootStartOverNotAllowed(holdsRoot: false);
    }
    final next = current.version + 1;
    final SecretKey key =
        await _store.readPending(userId, next) ??
        await _write<SecretKey>(() => _store.pending(userId, next));
    final check = await _check(key, userId, next);
    try {
      await _server.insertClaim(
        userId: userId,
        keyVersion: next,
        keyCheck: check,
        newRoot: true,
        nextVerifier: await _verifier(key, userId, next),
        startOver: true,
      );
    } on SyncRootClaimTaken {
      final claim = await _server.readClaim(userId, next);
      if (claim == null) throw const SyncRootAnswerUnclear();
      if (claim != check) {
        await _write(() => _store.deletePending(userId, next));
        throw const SyncRootNeedsPairing();
      }
    }
    await _install(userId, key, check, version: next);
    return SyncRoot(key, next);
  });

  /// L2-124: installs [key], the root of [version] that the person brought
  /// with the recovery code, when it is the claim of that version. Kept as
  /// pending first, like a paired key. A version below the active one is kept
  /// as an older key. Another key already stored under [version]:
  /// [SyncRootConflict]; a key the claim does not name: false, nothing kept.
  Future<bool> receive(String userId, int version, SecretKey key) =>
      inTurn(_store, userId, () async {
        final check = await _check(key, userId, version);
        final claim = await _server.readClaim(userId, version);
        if (claim == null || claim != check) return false;
        final held = await _store.readHeld(userId, version);
        if (held != null) {
          if (await _check(held, userId, version) != check) {
            throw const SyncRootConflict();
          }
          return true;
        }
        final active = await _store.readActiveVersion(userId);
        if (active != null && version < active) {
          await _write(() => _store.keepOlder(userId, version, key));
        } else {
          await _write(() => _store.keepPending(userId, version, key));
          await _install(userId, key, check, version: version);
        }
        // The roots below it come from the chain of the claims.
        await _fillOlderQuietly(userId, SyncRoot(key, version));
        return true;
      });

  /// Makes [key] the active root of [version] in [store]: a later version
  /// than the active one moves the marker, else the key is activated.
  static Future<void> place(
    SyncRootKeyStore store,
    String userId,
    int version,
    SecretKey key,
  ) async {
    final active = await store.readActiveVersion(userId);
    if (active != null && active < version) {
      await store.promote(userId, active, version, key);
    } else {
      await store.activate(userId, version, key);
    }
  }

  Future<String> _check(
    SecretKey key,
    String userId, [
    int version = keyVersion,
  ]) => syncRootKeyCheck(key, userId: userId, keyVersion: version);

  Future<String> _verifier(SecretKey key, String userId, int version) =>
      syncRootNextVerifier(key, userId: userId, keyVersion: version);

  Future<SyncRoot> _decideAndFill(String userId) async {
    final root = await _decide(userId);
    if (root.version > keyVersion) await _fillOlderQuietly(userId, root);
    return root;
  }

  Future<void> _fillOlderQuietly(String userId, SyncRoot root) async {
    try {
      await _fillOlder(userId, root);
    } on SyncKeyUnavailableException {
      // An older key item that cannot be read: the walk stops there.
    } on SyncRootAnswerUnclear {
      // A link of a form the app does not know: never stored.
    } on SyncServerRefused {
      // Asked again at the next start; new data goes on under the root.
    }
  }

  /// L2-124: every older key this device lacks is opened, from the newest
  /// down, from the claim after it, and kept only when its check is the claim
  /// of its version. A key already held is never replaced and opens the next
  /// one. A link that is missing, changed or names another key stops the walk
  /// and is never stored; the newest root stays usable.
  /// The links follow the claims: a take-back leads past the roots of the
  /// start over it took back to the root it proved; a start over carries none
  /// and ends the walk.
  Future<void> _fillOlder(String userId, SyncRoot root) async {
    var opener = root.key;
    var at = root.version;
    while (at > keyVersion) {
      final link = await _server.readPreviousLink(userId, at);
      if (link == null) return;
      final version = link.version;
      if (version >= at || version < keyVersion) return;
      final held = await _store.readHeld(userId, version);
      if (held != null) {
        opener = held;
        at = version;
        continue;
      }
      final claim = await _server.readClaim(userId, version);
      if (claim == null) return;
      final SecretKey key;
      try {
        key = await syncRootOpenPrevious(
          opener,
          link.sealed,
          userId: userId,
          keyVersion: at,
        );
      } on SecretBoxAuthenticationError {
        return;
      }
      if (await _check(key, userId, version) != claim) return;
      await _write(() => _store.keepOlder(userId, version, key));
      opener = key;
      at = version;
    }
  }

  Future<SyncRoot> _decide(String userId) async {
    final activeVersion = await _store.readActiveVersion(userId);
    final current = await _server.readCurrentClaim(userId);
    final version = current?.version ?? keyVersion;
    if (version < keyVersion) throw const SyncRootAnswerUnclear();
    // The server does not know a root this device already moved to.
    if (activeVersion != null && activeVersion > version) {
      throw const SyncRootConflict();
    }
    if (version == keyVersion) {
      return SyncRoot(await _decideFirst(userId, current?.check), keyVersion);
    }
    return _decideLater(userId, activeVersion, current!);
  }

  /// The first root (version 1), as L2-123 decides it; [claim] is the check
  /// value the server holds for it, or null.
  Future<SecretKey> _decideFirst(String userId, String? claim) async {
    final active = await _store.readActive(userId);
    if (active != null) return _confirm(userId, active, claim);

    // A key without its marker (the marker was lost): it is confirmed like an
    // active one and never replaced.
    final held = await _store.readHeld(userId, keyVersion);
    if (held != null) return _confirm(userId, held, claim);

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
    final SecretKey key =
        pending ??
        await _write<SecretKey>(() => _store.pending(userId, keyVersion));
    final check = await _check(key, userId);
    try {
      await _server.insertClaim(
        userId: userId,
        keyVersion: keyVersion,
        keyCheck: check,
        newRoot: true,
        nextVerifier: await _verifier(key, userId, keyVersion),
      );
    } on SyncRootClaimTaken {
      return _afterTaken(userId, key, check);
    } on SyncRootStateExists {
      await _write(() => _store.deletePending(userId, keyVersion));
      throw const SyncRootNeedsPairing();
    }
    return _install(userId, key, check);
  }

  /// A root after the first one is the newest on the server. The device uses
  /// it when it holds that very key: active already, or kept after its claim
  /// or after a pairing (a start that ended in between goes on here).
  Future<SyncRoot> _decideLater(
    String userId,
    int? activeVersion,
    SyncRootClaim current,
  ) async {
    final version = current.version;
    final held = await _store.readHeld(userId, version);
    if (held != null) {
      // A key stored under this version is never replaced; another one there
      // is a conflict.
      final check = await _check(held, userId, version);
      if (check != current.check) throw const SyncRootConflict();
      if (activeVersion == version &&
          await _store.readConfirmed(userId, version) == check) {
        // A cut before the last step of the install left a pending copy.
        if (await _store.readPending(userId, version) != null) {
          await _write(() => _store.deletePending(userId, version));
        }
        return SyncRoot(held, version);
      }
      await _install(userId, held, check, version: version);
      return SyncRoot(held, version);
    }
    if (activeVersion == version) {
      // The marker names a key that is gone: never healed by another key.
      throw const SyncKeyUnavailableException();
    }
    final pending = await _store.readPending(userId, version);
    if (pending != null &&
        await _check(pending, userId, version) == current.check) {
      await _install(userId, pending, current.check, version: version);
      return SyncRoot(pending, version);
    }
    throw const SyncRootNeedsPairing();
  }

  Future<SyncRoot> _next(String userId) async {
    await _finishSetAside(userId);
    final before = await _store.readActiveVersion(userId);
    SyncRoot root;
    var next = 0;
    try {
      root = await _decideAndFill(userId);
    } on SyncRootNeedsPairing {
      final back = await _takeBackFrom(userId, before);
      if (back == null) rethrow;
      (root, next) = back;
    }
    // A start after a claim of this device whose answer was lost has just
    // installed that root: it is the new root asked for, not a reason for one
    // more.
    if (next == 0 && before != null && root.version > before) return root;
    final takeBack = next != 0;
    if (!takeBack) next = root.version + 1;
    final SecretKey key =
        await _store.readPending(userId, next) ??
        await _write<SecretKey>(() => _store.pending(userId, next));
    final check = await _check(key, userId, next);
    try {
      await _server.insertClaim(
        userId: userId,
        keyVersion: next,
        keyCheck: check,
        newRoot: true,
        nextVerifier: await _verifier(key, userId, next),
        previousProof: await syncRootNextProof(
          root.key,
          userId: userId,
          keyVersion: root.version,
        ),
        previousSealed: await syncRootSealPrevious(
          key,
          root.key,
          userId: userId,
          keyVersion: next,
        ),
        takeBack: takeBack,
      );
    } on SyncRootClaimTaken {
      final claim = await _server.readClaim(userId, next);
      if (claim == null) throw const SyncRootAnswerUnclear();
      if (claim != check) {
        // Another device won: its root is the account's, ours is never used.
        await _write(() => _store.deletePending(userId, next));
        throw const SyncRootNeedsPairing();
      }
    } on SyncServerRefused catch (refusal) {
      // A take-back by a root that is not the newest one before the start
      // over: the server refuses its proof, and this device needs pairing.
      if (!takeBack || refusal.code != '28000') rethrow;
      await _write(() => _store.deletePending(userId, next));
      throw const SyncRootNeedsPairing();
    }
    await _install(userId, key, check, version: next);
    return SyncRoot(key, next);
  }

  /// The root this device takes the account back with, and the version of
  /// the take-back: when the newest claim is from a start over above the
  /// active root, and that root is held and confirmed as its claim. Null
  /// otherwise. A take-back whose answer was lost is installed here
  /// ([_decideAndFill] then finds the pending key of the newest version).
  Future<(SyncRoot, int)?> _takeBackFrom(String userId, int? active) async {
    if (active == null) return null;
    final current = await _server.readCurrentClaim(userId);
    if (current == null || !current.afterRestart || current.version <= active) {
      return null;
    }
    final held = await _store.readHeld(userId, active);
    if (held == null) return null;
    final check = await _check(held, userId, active);
    if (await _store.readConfirmed(userId, active) != check ||
        await _server.readClaim(userId, active) != check) {
      return null;
    }
    return (SyncRoot(held, active), current.version + 1);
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
    await _write(() => _store.deletePending(userId, keyVersion));
    throw const SyncRootNeedsPairing();
  }

  Future<SecretKey> _install(
    String userId,
    SecretKey key,
    String check, {
    int version = keyVersion,
  }) async {
    await _write(() => place(_store, userId, version, key));
    await _write(() => _store.writeConfirmed(userId, version, check));
    await _write(() => _store.deletePending(userId, version));
    return key;
  }

  /// A key this device already holds: the server's claim ([claim]) must name
  /// it. With no claim yet (a key from before this protection) the claim is
  /// made for it, so that no other device can make a second one, but only
  /// after the key opened one encrypted record of the account. Records that
  /// it cannot open, or a recovery wrapper without any record, mean another
  /// key: conflict, no claim.
  Future<SecretKey> _confirm(
    String userId,
    SecretKey key,
    String? claim,
  ) async {
    final check = await _check(key, userId);
    // Confirmed before: used unless the server now names another key.
    if ((claim == null || claim == check) &&
        await _store.readConfirmed(userId, keyVersion) == check) {
      await _write(() => _store.activate(userId, keyVersion, key));
      return key;
    }
    if (claim == null) {
      final record = await _server.readOneRecord(userId, keyVersion);
      if (record != null) {
        if (!await _opens(record, userId, key)) throw const SyncRootConflict();
      } else if (await _server.hasEncryptedState(userId)) {
        throw const SyncRootConflict();
      }
      try {
        await _server.insertClaim(
          userId: userId,
          keyVersion: keyVersion,
          keyCheck: check,
          newRoot: false,
          nextVerifier: await _verifier(key, userId, keyVersion),
        );
        claim = check;
      } on SyncRootClaimTaken {
        claim = await _server.readClaim(userId, keyVersion);
        if (claim == null) throw const SyncRootAnswerUnclear();
      }
    }
    if (claim != check) throw const SyncRootConflict();
    await _write(() => _store.activate(userId, keyVersion, key));
    await _write(() => _store.writeConfirmed(userId, keyVersion, check));
    return key;
  }

  /// Whether [key] opens [record], a row of this account under [keyVersion].
  Future<bool> _opens(
    Map<String, dynamic> record,
    String userId,
    SecretKey key,
  ) async {
    if (record['user_id'] != userId || record['key_version'] != keyVersion) {
      return false;
    }
    try {
      await EncryptedSyncRowCodec.fromRow(
        row: record,
        keyResolver: (_, _) async => key,
      );
      return true;
    } catch (_) {
      // Any failure to open counts as another key; nothing is claimed.
      return false;
    }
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
    final rows = await syncServerCall(
      () => _client
          .from(kSyncRootClaimsTable)
          .select('key_check_b64')
          .eq('user_id', userId)
          .eq('key_version', keyVersion)
          .timeout(_timeout),
    );
    checkCurrent?.call();
    if (rows.length > 1) throw const SyncRootAnswerUnclear();
    if (rows.isEmpty) return null;
    final check = rows.single['key_check_b64'];
    if (check is! String || check.isEmpty) throw const SyncRootAnswerUnclear();
    return check;
  }

  @override
  Future<SyncRootClaim?> readCurrentClaim(String userId) async {
    checkCurrent?.call();
    final rows = await syncServerCall(
      () => _client
          .from(kSyncRootClaimsTable)
          .select('key_version, key_check_b64, after_restart')
          .eq('user_id', userId)
          .order('key_version', ascending: false)
          .limit(1)
          .timeout(_timeout),
    );
    checkCurrent?.call();
    if (rows.length > 1) throw const SyncRootAnswerUnclear();
    if (rows.isEmpty) return null;
    final version = rows.single['key_version'];
    final check = rows.single['key_check_b64'];
    // Absent means no start over: it only lets a take-back be tried, which
    // the server proves.
    final afterRestart = rows.single['after_restart'] ?? false;
    if (version is! int ||
        version < 1 ||
        check is! String ||
        check.isEmpty ||
        afterRestart is! bool) {
      throw const SyncRootAnswerUnclear();
    }
    return SyncRootClaim(version, check, afterRestart: afterRestart);
  }

  @override
  Future<DateTime?> readStartedOver(String userId, int aboveVersion) async {
    checkCurrent?.call();
    final rows = await syncServerCall(
      () => _client
          .from(kSyncRootClaimsTable)
          .select('origin, created_at')
          .eq('user_id', userId)
          .inFilter('origin', ['restart', 'back'])
          .gt('key_version', aboveVersion)
          .order('key_version', ascending: false)
          .limit(1)
          .timeout(_timeout),
    );
    checkCurrent?.call();
    if (rows.length > 1) throw const SyncRootAnswerUnclear();
    if (rows.isEmpty) return null;
    final origin = rows.single['origin'];
    if (origin == 'back') return null;
    if (origin != 'restart') throw const SyncRootAnswerUnclear();
    final at = rows.single['created_at'];
    final parsed = at is String ? DateTime.tryParse(at) : null;
    if (parsed == null) throw const SyncRootAnswerUnclear();
    return parsed;
  }

  @override
  Future<bool> hasEncryptedState(String userId) async {
    for (final table in const [kEncryptedSyncTable, 'sync_recovery_wrappers']) {
      checkCurrent?.call();
      final rows = await syncServerCall(
        () => _client
            .from(table)
            .select('id')
            .eq('user_id', userId)
            .limit(1)
            .timeout(_timeout),
      );
      checkCurrent?.call();
      if (rows.isNotEmpty) return true;
    }
    return false;
  }

  @override
  Future<Map<String, dynamic>?> readOneRecord(
    String userId,
    int keyVersion,
  ) async {
    checkCurrent?.call();
    final rows = await syncServerCall(
      () => _client
          .from(kEncryptedSyncTable)
          .select()
          .eq('user_id', userId)
          .eq('key_version', keyVersion)
          .order('id')
          .limit(1)
          .timeout(_timeout),
    );
    checkCurrent?.call();
    return rows.isEmpty ? null : rows.first;
  }

  @override
  Future<SyncRootLink?> readPreviousLink(String userId, int keyVersion) async {
    checkCurrent?.call();
    final rows = await syncServerCall(
      () => _client
          .from(kSyncRootClaimsTable)
          .select('prev_root_sealed_b64, prev_key_version')
          .eq('user_id', userId)
          .eq('key_version', keyVersion)
          .timeout(_timeout),
    );
    checkCurrent?.call();
    if (rows.length > 1) throw const SyncRootAnswerUnclear();
    if (rows.isEmpty) return null;
    final sealed = rows.single['prev_root_sealed_b64'];
    if (sealed == null) return null;
    // Absent means the version below (a next root); a wrong one fails the
    // check against the claim of that version.
    final version = rows.single['prev_key_version'] ?? keyVersion - 1;
    if (sealed is! String ||
        sealed.isEmpty ||
        version is! int ||
        version < SyncRootGate.keyVersion ||
        version >= keyVersion) {
      throw const SyncRootAnswerUnclear();
    }
    return SyncRootLink(sealed, version);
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
    checkCurrent?.call();
    try {
      await _client
          .from(kSyncRootClaimsTable)
          .insert({
            'user_id': userId,
            'key_version': keyVersion,
            'key_check_b64': keyCheck,
            'origin': keyVersion > SyncRootGate.keyVersion
                ? (startOver
                      ? 'restart'
                      : takeBack
                      ? 'back'
                      : 'next')
                : newRoot
                ? 'new'
                : 'kept',
            'next_verifier_b64': ?nextVerifier,
            'prev_proof_b64': ?previousProof,
            'prev_root_sealed_b64': ?previousSealed,
          })
          .timeout(_timeout);
    } on PostgrestException catch (error) {
      if (error.code == '23505') throw const SyncRootClaimTaken();
      if (error.code == kSyncRootStateExistsCode) {
        throw const SyncRootStateExists();
      }
      throw SyncServerRefused(error.code);
    }
    checkCurrent?.call();
  }
}
