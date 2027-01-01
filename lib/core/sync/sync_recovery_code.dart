import 'dart:convert';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:cryptography/cryptography.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/crypto/sync_key_service.dart';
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

  /// The version of the new root made for this code by
  /// [SyncRecoveryCodes.writeAfterSeen]: a retry makes no second one.
  int? _rootMadeFor;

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
  const SyncRecoveryWrapperHead(this.generation, this.locator, this.keyVersion);

  final int generation;
  final String locator;

  /// The root version the wrapper closes.
  final int keyVersion;
}

/// What this device remembers of the recovery code, across starts. Nothing of
/// it is secret: the code itself is never kept.
abstract interface class SyncRecoveryCodeMarks {
  /// The newest wrapper this device wrote for [userId], or null.
  Future<SyncRecoveryWrapperHead?> readWritten(String userId);
  Future<void> writeWritten(String userId, SyncRecoveryWrapperHead head);

  /// The root version that has no wrapper of a code yet because a new root
  /// was made for a code that was not written (a cut), or null.
  Future<int?> readOwed(String userId);
  Future<void> writeOwed(String userId, int? version);
}

/// [SyncRecoveryCodeMarks] in the secure storage of the sync keys.
final class SecureSyncRecoveryCodeMarks implements SyncRecoveryCodeMarks {
  const SecureSyncRecoveryCodeMarks();

  @override
  Future<SyncRecoveryWrapperHead?> readWritten(String userId) async {
    final parts = (await SyncKeyService.readRecoveryMark(
      'written',
      userId,
    ))?.split(':');
    if (parts == null || parts.length != 3) return null;
    final generation = int.tryParse(parts[0]);
    final keyVersion = int.tryParse(parts[2]);
    if (generation == null || keyVersion == null) return null;
    return SyncRecoveryWrapperHead(generation, parts[1], keyVersion);
  }

  @override
  Future<void> writeWritten(String userId, SyncRecoveryWrapperHead head) =>
      SyncKeyService.writeRecoveryMark(
        'written',
        userId,
        '${head.generation}:${head.locator}:${head.keyVersion}',
      );

  @override
  Future<int?> readOwed(String userId) async =>
      int.tryParse(await SyncKeyService.readRecoveryMark('owed', userId) ?? '');

  @override
  Future<void> writeOwed(String userId, int? version) =>
      SyncKeyService.writeRecoveryMark('owed', userId, version?.toString());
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

  /// L2-124: every wrapper of the account, the newest first.
  Future<List<SyncRecoveryWrapperRow>> readAll(String userId);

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
    this._marks = const SecureSyncRecoveryCodeMarks(),
    DateTime Function()? now,
    String Function()? newSessionId,
  }) : _now = now ?? DateTime.now,
       _newSessionId = newSessionId ?? _randomSessionId;

  final SyncRootGate _gate;
  final SyncRecoveryWrapperServer _server;
  final String _deviceId;
  final SyncRecoveryCodeMarks _marks;
  final DateTime Function() _now;
  final String Function() _newSessionId;
  final SyncRecoveryProtocol _protocol = SyncRecoveryProtocol();

  /// A new code. Nothing is written until [write] or [writeAfterSeen].
  PendingRecoveryCode make() =>
      PendingRecoveryCode._(SyncRecoveryKit.generateCode());

  /// A new code for a test of a screen; it is written only through an
  /// instance ([write], [writeAfterSeen]).
  @visibleForTesting
  static PendingRecoveryCode makeForTest() =>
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
  /// root. A retry with the same [code] makes no second root.
  ///
  /// The server cannot take the new root and its wrapper in one step. A cut
  /// in between leaves the old code opening the roots before, this device
  /// holding every key, and the new root marked as owed ([owedRoot]) until a
  /// code is written for it: the screen asks for a new code then.
  Future<int> writeAfterSeen(String userId, PendingRecoveryCode code) async {
    if (!code.seen) throw const SyncRecoveryCodeNotConfirmed();
    if (code._rootMadeFor != null) return write(userId, code);
    final before = await _gate.root(userId);
    final owed = await _marks.readOwed(userId);
    // A new root made for a code before (its answer was lost, or the app
    // stopped) is used, never followed by one more.
    if (owed != null && before.version >= owed) {
      code._rootMadeFor = before.version;
      return write(userId, code);
    }
    await _marks.writeOwed(userId, before.version + 1);
    final SyncRoot root;
    try {
      root = await _gate.newRoot(userId);
    } catch (_) {
      // A refused new root leaves the old one, which has its code. A claim
      // whose answer was lost made the root: it is this code's.
      try {
        final now = await _gate.root(userId);
        if (now.version == before.version) {
          await _marks.writeOwed(userId, null);
        } else {
          code._rootMadeFor = now.version;
        }
      } on Exception {
        // Unknown: the owed mark stays and decides at the next try.
      }
      rethrow;
    }
    code._rootMadeFor = root.version;
    if (root.version != before.version + 1) {
      await _marks.writeOwed(userId, root.version);
    }
    return _writeFor(userId, code, root);
  }

  /// L2-124: removes every other device of the account from the encrypted
  /// sync: a new root ([SyncRootGate.newRoot]; the server wants a sign-in of
  /// the last ten minutes and ends every other sign-in with it), so that a
  /// removed device can neither go on nor read what comes later. The new root
  /// has no code yet: it is marked as owed ([owedRoot]) before it is made, and
  /// the screen asks for a new code. The old code still opens the roots
  /// before, so no step leaves the account without a way back.
  Future<SyncRoot> removeOtherDevices(String userId) async {
    final before = await _gate.root(userId);
    return _rootOwingACode(userId, before.version, () => _gate.newRoot(userId));
  }

  /// L2-124: takes the account back after a start over made elsewhere, on a
  /// device that holds the newest root before it ([SyncRootGate.newRoot]):
  /// the new root proves and carries that root, and the server ends every
  /// other sign-in with it. It has no code yet: marked as owed before it is
  /// made, like [removeOtherDevices]. Another root on this device:
  /// [SyncRootNeedsPairing]. A device that already holds the newest root (a
  /// take-back whose answer was lost, installed since) gets it, no new one.
  Future<SyncRoot> takeBack(String userId) async {
    try {
      return await _gate.root(userId);
    } on SyncRootNeedsPairing {
      // The case this is for.
    }
    final before = await _gate.newestVersion(userId);
    if (before == null) throw const SyncRootNeedsPairing();
    return _rootOwingACode(userId, before, () => _gate.newRoot(userId));
  }

  /// L2-124: the way out for an account whose newest root no device holds and
  /// whose person has no code ([SyncRootGate.startOver]); only after the
  /// person agreed in plain words that the data under the older roots stays
  /// closed to this device. The new root is marked as owed before it is made.
  Future<SyncRoot> startOver(String userId) async {
    final before = await _gate.newestVersion(userId);
    if (before == null) {
      throw const SyncRootStartOverNotAllowed(holdsRoot: false);
    }
    return _rootOwingACode(userId, before, () => _gate.startOver(userId));
  }

  /// L2-124: the way back for a device without the root (the only phone was
  /// lost): the person types the code. The wrapper it opens gives the root of
  /// its version, installed only when the claim of that version names it
  /// ([SyncRootGate.receive]); the roots below it come from the chain. Returns
  /// that version: a root made after the code was written still needs a
  /// paired device or a start over ([SyncRootGate.root] says so). A code that
  /// opens no wrapper, or a root the claim does not name:
  /// [SyncRecoveryRejected]. [typed] is never kept, logged or part of an error.
  Future<int> open(String userId, String typed) async {
    final SyncRecoveryKit kit;
    try {
      kit = SyncRecoveryKit.parseCode(typed);
    } catch (_) {
      throw const SyncRecoveryRejected();
    }
    for (final row in await _server.readAll(userId)) {
      final material = await kit.derive(
        accountBinding: userId,
        generation: row.generation,
      );
      if (_b64(material.locator) != row.locator) continue;
      final SecretKey key;
      try {
        final wrapper = SyncRecoveryWrapperBlob.decode(
          row.wrapper,
          userId: userId,
          generation: row.generation,
          keyVersion: row.keyVersion,
        );
        key = await _protocol.unwrapRootKey(
          wrapper: wrapper,
          proof: SyncRecoveryProof.offlineKit(kit),
          expectedContext: wrapper.context,
          now: _now(),
        );
      } catch (_) {
        // Any wrapper that does not open with this code: one answer.
        throw const SyncRecoveryRejected();
      }
      if (!await _gate.receive(userId, row.keyVersion, key)) {
        throw const SyncRecoveryRejected();
      }
      return row.keyVersion;
    }
    throw const SyncRecoveryRejected();
  }

  /// A new root of the version after [before] by [make], marked as owing a
  /// code before it is made. A root up to [before] that still owes its code
  /// keeps its mark (a code for a later root pays it too, through the chain).
  /// A refused one leaves the mark as it was; one whose answer was lost was
  /// made and stays owed.
  Future<SyncRoot> _rootOwingACode(
    String userId,
    int before,
    Future<SyncRoot> Function() make,
  ) async {
    final earlier = await _marks.readOwed(userId);
    final kept = earlier != null && earlier <= before ? earlier : null;
    await _marks.writeOwed(userId, kept ?? before + 1);
    final SyncRoot root;
    try {
      root = await make();
    } catch (_) {
      try {
        final now = await _gate.root(userId);
        if (now.version <= before) await _marks.writeOwed(userId, kept);
      } on SyncRootNeedsPairing {
        // This device holds no newer root: nothing more it owes.
        await _marks.writeOwed(userId, kept);
      } on Exception {
        // Unknown: the owed mark stays and decides at the next try.
      }
      rethrow;
    }
    if (kept == null && root.version != before + 1) {
      await _marks.writeOwed(userId, root.version);
    }
    return root;
  }

  /// The root version for which a new code is still owed (a cut between a new
  /// root and its code), or null. A mark whose root never came is cleared.
  Future<int?> owedRoot(String userId) async {
    final owed = await _marks.readOwed(userId);
    if (owed == null) return null;
    final SyncRoot root;
    try {
      root = await _gate.root(userId);
    } on SyncRootNeedsPairing {
      // This device holds no root (reset, or not paired yet): nothing it owes.
      return null;
    }
    final written = await _marks.readWritten(userId);
    if (root.version < owed ||
        (written != null && written.keyVersion >= owed)) {
      await _marks.writeOwed(userId, null);
      return null;
    }
    return owed;
  }

  /// Asks the server to remove the wrappers below the newest one, only when
  /// this device wrote that newest one; called after a new code and at every
  /// later start. The server removes one only seven days after the newer one
  /// was written. The new code is written by then, so a failure here never
  /// counts as a code that was not written; every sync asks again.
  Future<void> retireSuperseded(String userId) async {
    try {
      await retireSupersededRecoveryWrappers(_server, _marks, userId);
    } on Exception {
      // Nothing is lost: the older wrappers stay until the next ask.
    }
  }

  Future<int> _writeFor(
    String userId,
    PendingRecoveryCode code,
    SyncRoot root,
  ) async {
    final newest = await _server.readNewest(userId);
    if (newest != null && newest.keyVersion == root.version) {
      final mine = await code._kit.derive(
        accountBinding: userId,
        generation: newest.generation,
      );
      // Written already for this root, by a call whose answer was lost.
      if (_b64(mine.locator) == newest.locator) {
        await _wrote(userId, newest);
        return newest.generation;
      }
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
    final locator = _b64(material.locator);
    await _server.insert(
      SyncRecoveryWrapperRow(
        userId: userId,
        generation: generation,
        keyVersion: root.version,
        locator: locator,
        wrapper: SyncRecoveryWrapperBlob.encode(wrapper),
        rotationVerifier: await material.rotationVerifier(),
      ),
    );
    await _wrote(
      userId,
      SyncRecoveryWrapperHead(generation, locator, root.version),
    );
    return generation;
  }

  /// The owed mark is cleared by [owedRoot] once a wrapper of this device
  /// closes the owed root.
  Future<void> _wrote(String userId, SyncRecoveryWrapperHead head) =>
      _marks.writeWritten(userId, head);

  static String _b64(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');

  static String _randomSessionId() =>
      _b64(SecretKeyData.random(length: 16).bytes);
}

/// Asks [server] to remove the wrappers of [userId] below the newest one. The
/// server removes one only seven days after the newer one was written; the
/// newest one is never asked for. Only a device that wrote the newest wrapper
/// itself ([marks]) asks: a newest wrapper of unknown origin (another sign-in
/// could write one) never makes this device remove the way back the person
/// holds.
Future<void> retireSupersededRecoveryWrappers(
  SyncRecoveryWrapperServer server,
  SyncRecoveryCodeMarks marks,
  String userId,
) async {
  final newest = await server.readNewest(userId);
  if (newest == null || newest.generation <= 1) return;
  final written = await marks.readWritten(userId);
  if (written == null ||
      written.generation != newest.generation ||
      written.locator != newest.locator) {
    return;
  }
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
          .select('generation, locator_b64, key_version')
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
    final keyVersion = rows.single['key_version'];
    if (generation is! int ||
        generation < 1 ||
        locator is! String ||
        locator.isEmpty ||
        keyVersion is! int ||
        keyVersion < 1) {
      throw const SyncRootAnswerUnclear();
    }
    return SyncRecoveryWrapperHead(generation, locator, keyVersion);
  }

  @override
  Future<List<SyncRecoveryWrapperRow>> readAll(String userId) async {
    checkCurrent?.call();
    final rows = await syncServerCall(
      () => _client
          .from(kSyncRecoveryWrappersTable)
          .select(
            'generation, key_version, locator_b64, wrapper_b64, '
            'rotation_verifier_b64',
          )
          .eq('user_id', userId)
          .order('generation', ascending: false)
          .timeout(_timeout),
    );
    checkCurrent?.call();
    return [
      for (final row in rows)
        if (row['generation'] is int &&
            row['key_version'] is int &&
            row['locator_b64'] is String &&
            row['wrapper_b64'] is String)
          SyncRecoveryWrapperRow(
            userId: userId,
            generation: row['generation'] as int,
            keyVersion: row['key_version'] as int,
            locator: row['locator_b64'] as String,
            wrapper: row['wrapper_b64'] as String,
            rotationVerifier: row['rotation_verifier_b64'] as String? ?? '',
          )
        else
          throw const SyncRootAnswerUnclear(),
    ];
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
