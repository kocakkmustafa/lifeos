import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/crypto/sync_recovery_kit.dart';
import 'package:lifeos/core/crypto/sync_recovery_protocol.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

/// L2-124: the recovery code of the encrypted sync and its wrapper.
///
/// A code is made on this device, shown once to the person and written to the
/// server only as a wrapper: the root key closed under the code
/// (docs/crypto/rk1-tc1-formats.md, section 2). The code itself is never
/// stored, never logged and never part of an error text.
///
/// Until the person has confirmed that the code was seen, nothing is written:
/// the wrapper of the code before stays, so the old way back keeps working.
/// An older wrapper goes only after a newer one exists, and only when the
/// server allows it (policy `sync_recovery_wrappers_delete_superseded`: seven
/// days after the newer one).

/// The end of a wrapper whose code a person keeps (section 2 of the paper):
/// such a code is ended by removing its wrapper, never by a date.
final DateTime kRecoveryWrapperEnd = DateTime.utc(9999, 12, 31, 23, 59, 59);

/// The table of migration 20261203100000.
const String kSyncRecoveryWrappersTable = 'sync_recovery_wrappers';

/// The receiver of a kept code is any later device of the account: no device
/// id and no public key are known when the code is made.
const String kRecoveryAnyDevice = 'any-device';
const String kRecoveryNoDeviceKey = 'none';

/// The code was not confirmed as seen: nothing was written.
final class SyncRecoveryCodeNotConfirmed implements Exception {
  const SyncRecoveryCodeNotConfirmed();

  @override
  String toString() => 'SyncRecoveryCodeNotConfirmed';
}

/// Another wrapper was written at the same moment (another device, or a new
/// root in between). Nothing of this code was written; the same code can be
/// written again with [SyncRecoveryCodes.write].
final class SyncRecoveryCodeRaced implements Exception {
  const SyncRecoveryCodeRaced();

  @override
  String toString() => 'SyncRecoveryCodeRaced';
}

/// A new code, held in memory only, until it is written.
final class PendingRecoveryCode {
  PendingRecoveryCode._(this._kit);

  final SyncRecoveryKit _kit;
  bool _seen = false;

  /// The text shown to the person. Never put it into a log, an error or a
  /// stored value.
  String get text => _kit.encoded;

  /// Whether the person confirmed that the code was seen (written down).
  bool get seen => _seen;

  /// The person confirmed that the code was seen.
  void confirmSeen() => _seen = true;

  @override
  String toString() => 'PendingRecoveryCode(<redacted>)';
}

/// The newest wrapper of an account as the server lists it.
final class SyncRecoveryWrapperHead {
  const SyncRecoveryWrapperHead(this.generation, this.locator);

  final int generation;
  final String locator;
}

/// One row of `sync_recovery_wrappers` as this app writes it.
final class SyncRecoveryWrapperRow {
  const SyncRecoveryWrapperRow({
    required this.userId,
    required this.generation,
    required this.keyVersion,
    required this.locator,
    required this.wrapper,
    required this.rotationVerifier,
  });

  final String userId;
  final int generation;
  final int keyVersion;
  final String locator;

  /// [SyncRecoveryWrapperBlob.encode] of the closed root key.
  final String wrapper;
  final String rotationVerifier;

  static const int wrapperVersion = 1;
}

/// What the server knows of the recovery wrappers of an account.
abstract interface class SyncRecoveryWrapperServer {
  /// The wrapper of the highest generation, or null without one.
  Future<SyncRecoveryWrapperHead?> readNewest(String userId);

  /// Inserts [row]. Throws [SyncRecoveryCodeRaced] when its generation or
  /// locator is taken or the root moved meanwhile, [SyncServerRefused] for any
  /// other refusal (LS401: a sign-in of the last ten minutes is needed).
  Future<void> insert(SyncRecoveryWrapperRow row);

  /// Asks the server to remove every wrapper below [generation]; the server
  /// removes only those it allows.
  Future<void> deleteBelow(String userId, int generation);
}

/// The wrapper with the values of its additional data, readable beside it: a
/// new device cannot know them. Account, generation and key version are never
/// taken from here: they come from the sign-in and the server.
final class SyncRecoveryWrapperBlob {
  const SyncRecoveryWrapperBlob._();

  static const int _version = 1;

  static String encode(SyncRecoveryWrapper wrapper) {
    final c = wrapper.context;
    final json = jsonEncode({
      'v': _version,
      'sourceDeviceId': c.sourceDeviceId,
      'recipientDeviceId': c.recipientDeviceId,
      'sessionId': c.sessionId,
      'recipientPublicKeyDigest': c.recipientPublicKeyDigest,
      'expiresAt': c.expiresAt.toUtc().toIso8601String(),
      'nonce': _b64(wrapper.nonce),
      'cipherText': _b64(wrapper.cipherText),
      'mac': _b64(wrapper.mac),
    });
    return _b64(utf8.encode(json));
  }

  /// Reads [blob] for [userId], [generation] and [keyVersion]; throws
  /// [SyncRecoveryRejected] for any other form.
  static SyncRecoveryWrapper decode(
    String blob, {
    required String userId,
    required int generation,
    required int keyVersion,
  }) {
    try {
      final map = jsonDecode(utf8.decode(_unb64(blob))) as Map<String, dynamic>;
      if (map['v'] != _version) throw const FormatException();
      return SyncRecoveryWrapper(
        context: SyncRecoveryContext(
          accountBinding: userId,
          sourceDeviceId: map['sourceDeviceId'] as String,
          recipientDeviceId: map['recipientDeviceId'] as String,
          generation: generation,
          keyVersion: keyVersion,
          sessionId: map['sessionId'] as String,
          recipientPublicKeyDigest: map['recipientPublicKeyDigest'] as String,
          expiresAt: DateTime.parse(map['expiresAt'] as String).toUtc(),
        ),
        proofKind: SyncRecoveryProofKind.offlineKit,
        nonce: _unb64(map['nonce'] as String),
        cipherText: _unb64(map['cipherText'] as String),
        mac: _unb64(map['mac'] as String),
      );
    } catch (_) {
      throw const SyncRecoveryRejected();
    }
  }

  static String _b64(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');

  static List<int> _unb64(String text) =>
      base64Url.decode(base64Url.normalize(text));
}

/// Makes, writes and retires recovery codes of one account.
final class SyncRecoveryCodes {
  SyncRecoveryCodes({
    required this._gate,
    required this._server,
    required this._deviceId,
    DateTime Function()? now,
    String Function()? newSessionId,
  }) : _now = now ?? DateTime.now,
       _newSessionId = newSessionId ?? _randomSessionId;

  final SyncRootGate _gate;
  final SyncRecoveryWrapperServer _server;
  final String _deviceId;
  final DateTime Function() _now;
  final String Function() _newSessionId;
  final SyncRecoveryProtocol _protocol = SyncRecoveryProtocol();

  /// A new code. Nothing is written until [write] or [writeAfterSeen].
  PendingRecoveryCode make() =>
      PendingRecoveryCode._(SyncRecoveryKit.generateCode());

  /// Writes the wrapper of [code] for the newest root of the account, as the
  /// next generation, and returns that generation. Refused before the person
  /// confirmed the code ([SyncRecoveryCodeNotConfirmed]). A wrapper of this
  /// code that a lost answer already wrote is found and not written again.
  Future<int> write(String userId, PendingRecoveryCode code) async {
    if (!code.seen) throw const SyncRecoveryCodeNotConfirmed();
    final root = await _gate.root(userId);
    return _writeFor(userId, code, root);
  }

  /// The code was seen by somebody else: a new root first, so that later data
  /// is closed under a key that code never opened, then [code] for that new
  /// root. A cut after the new root leaves the old wrapper as the way back
  /// and this device holding every key; [write] with the same code finishes.
  Future<int> writeAfterSeen(String userId, PendingRecoveryCode code) async {
    if (!code.seen) throw const SyncRecoveryCodeNotConfirmed();
    final root = await _gate.newRoot(userId);
    return _writeFor(userId, code, root);
  }

  /// Asks the server to remove the wrappers below the newest one; called after
  /// a new code and at every later start. The server removes one only seven
  /// days after the newer one was written.
  Future<void> retireSuperseded(String userId) =>
      retireSupersededRecoveryWrappers(_server, userId);

  Future<int> _writeFor(
    String userId,
    PendingRecoveryCode code,
    SyncRoot root,
  ) async {
    final newest = await _server.readNewest(userId);
    if (newest != null) {
      final mine = await code._kit.derive(
        accountBinding: userId,
        generation: newest.generation,
      );
      // Written already, by a call whose answer was lost.
      if (_b64(mine.locator) == newest.locator) return newest.generation;
    }
    final generation = (newest?.generation ?? 0) + 1;
    final material = await code._kit.derive(
      accountBinding: userId,
      generation: generation,
    );
    final context = SyncRecoveryContext(
      accountBinding: userId,
      sourceDeviceId: _deviceId,
      recipientDeviceId: kRecoveryAnyDevice,
      generation: generation,
      keyVersion: root.version,
      sessionId: _newSessionId(),
      recipientPublicKeyDigest: kRecoveryNoDeviceKey,
      expiresAt: kRecoveryWrapperEnd,
    );
    final wrapper = await _protocol.wrapRootKey(
      rootKey: root.key,
      proof: SyncRecoveryProof.offlineKit(code._kit),
      context: context,
      now: _now(),
    );
    await _server.insert(
      SyncRecoveryWrapperRow(
        userId: userId,
        generation: generation,
        keyVersion: root.version,
        locator: _b64(material.locator),
        wrapper: SyncRecoveryWrapperBlob.encode(wrapper),
        rotationVerifier: await material.rotationVerifier(),
      ),
    );
    return generation;
  }

  static String _b64(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');

  static String _randomSessionId() =>
      _b64(SecretKeyData.random(length: 16).bytes);
}

/// Asks [server] to remove the wrappers of [userId] below the newest one. The
/// server removes one only seven days after the newer one was written; the
/// newest one is never asked for.
Future<void> retireSupersededRecoveryWrappers(
  SyncRecoveryWrapperServer server,
  String userId,
) async {
  final newest = await server.readNewest(userId);
  if (newest == null || newest.generation <= 1) return;
  await server.deleteBelow(userId, newest.generation);
}

/// SQLSTATEs of the server that mean "another wrapper came first".
const Set<String> _racedCodes = {'23505', '55000', 'LR004'};

final class SupabaseSyncRecoveryWrapperServer
    implements SyncRecoveryWrapperServer {
  SupabaseSyncRecoveryWrapperServer(this._client, {this.checkCurrent});

  final SupabaseClient _client;
  final void Function()? checkCurrent;

  static const Duration _timeout = Duration(seconds: 20);

  @override
  Future<SyncRecoveryWrapperHead?> readNewest(String userId) async {
    checkCurrent?.call();
    final rows = await syncServerCall(
      () => _client
          .from(kSyncRecoveryWrappersTable)
          .select('generation, locator_b64')
          .eq('user_id', userId)
          .order('generation', ascending: false)
          .limit(1)
          .timeout(_timeout),
    );
    checkCurrent?.call();
    if (rows.length > 1) throw const SyncRootAnswerUnclear();
    if (rows.isEmpty) return null;
    final generation = rows.single['generation'];
    final locator = rows.single['locator_b64'];
    if (generation is! int ||
        generation < 1 ||
        locator is! String ||
        locator.isEmpty) {
      throw const SyncRootAnswerUnclear();
    }
    return SyncRecoveryWrapperHead(generation, locator);
  }

  @override
  Future<void> insert(SyncRecoveryWrapperRow row) async {
    checkCurrent?.call();
    try {
      await _client
          .from(kSyncRecoveryWrappersTable)
          .insert({
            'user_id': row.userId,
            'generation': row.generation,
            'key_version': row.keyVersion,
            'wrapper_version': SyncRecoveryWrapperRow.wrapperVersion,
            'locator_b64': row.locator,
            'wrapper_b64': row.wrapper,
            'rotation_verifier_b64': row.rotationVerifier,
          })
          .timeout(_timeout);
    } on PostgrestException catch (error) {
      if (_racedCodes.contains(error.code)) throw const SyncRecoveryCodeRaced();
      throw SyncServerRefused(error.code);
    }
    checkCurrent?.call();
  }

  @override
  Future<void> deleteBelow(String userId, int generation) async {
    checkCurrent?.call();
    await syncServerCall(
      () => _client
          .from(kSyncRecoveryWrappersTable)
          .delete()
          .eq('user_id', userId)
          .lt('generation', generation)
          .timeout(_timeout),
    );
    checkCurrent?.call();
  }
}
