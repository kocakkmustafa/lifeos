import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart' as hashes;
import 'package:cryptography/cryptography.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/crypto/sync_recovery_protocol.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

/// Why a pairing step was refused. Fixed words only: no key, code, id or
/// server text ever goes into a refusal, a log or a crash report.
enum PairingRefusal {
  /// The request was approved or used already (also by another device).
  used,

  /// The request is past its end on the server.
  expired,

  /// Something of the request or of its answer is not what was shown or sent.
  changed,

  /// The request belongs to another account.
  foreign,

  /// This device already holds the root key, or this request was finished.
  repeated,

  /// The person did not confirm the code shown for this request.
  notConfirmed,

  /// The server answered in a form the app does not know.
  unclear,
}

final class PairingRefused implements Exception {
  const PairingRefused(this.reason);

  final PairingRefusal reason;

  @override
  String toString() => 'PairingRefused(${reason.name})';
}

/// One row of `sync_pairing_sessions` (20261203100000), public values only.
final class PairingSessionRow {
  const PairingSessionRow({
    required this.id,
    required this.userId,
    required this.requesterDeviceId,
    required this.requesterPublicKeyB64,
    required this.requesterKeyDigestB64,
    required this.createdAt,
    required this.expiresAt,
    this.approverDeviceId,
    this.approverPublicKeyB64,
    this.sealedB64,
    this.approvedAt,
    this.consumedAt,
  });

  final String id;
  final String userId;
  final String requesterDeviceId;
  final String requesterPublicKeyB64;
  final String requesterKeyDigestB64;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String? approverDeviceId;
  final String? approverPublicKeyB64;
  final String? sealedB64;
  final DateTime? approvedAt;
  final DateTime? consumedAt;

  static PairingSessionRow fromRow(Object? row) {
    try {
      final map = row! as Map;
      String text(String name) => map[name]! as String;
      String? optional(String name) => map[name] as String?;
      DateTime? time(String name) =>
          map[name] == null ? null : DateTime.parse(map[name]! as String);
      return PairingSessionRow(
        id: text('id'),
        userId: text('user_id'),
        requesterDeviceId: text('requester_device_id'),
        requesterPublicKeyB64: text('requester_public_key_b64'),
        requesterKeyDigestB64: text('requester_key_digest_b64'),
        createdAt: time('created_at')!,
        expiresAt: time('expires_at')!,
        approverDeviceId: optional('approver_device_id'),
        approverPublicKeyB64: optional('approver_public_key_b64'),
        sealedB64: optional('approved_wrapper_b64'),
        approvedAt: time('approved_at'),
        consumedAt: time('consumed_at'),
      );
    } catch (_) {
      throw const PairingRefused(PairingRefusal.unclear);
    }
  }

  @override
  String toString() => 'PairingSessionRow(<redacted>)';
}

/// The server side of pairing (production: [SupabaseSyncPairingServer]).
abstract interface class SyncPairingServer {
  Future<PairingSessionRow> create({
    required String userId,
    required String requesterDeviceId,
    required String publicKeyB64,
    required String digestB64,
  });

  /// The row, or null when this account cannot see it.
  Future<PairingSessionRow?> read(String id);

  /// True only when this call approved the request; false when another
  /// approval, a use or the end of the request came first.
  Future<bool> approve({
    required String id,
    required String approverDeviceId,
    required String approverPublicKeyB64,
    required String sealedB64,
  });

  /// True only when this call used the request; false when it was used or
  /// ended already.
  Future<bool> consume(String id);
}

/// Pairing message v1: one byte 0x01, the 12-byte nonce, the 32 closed bytes
/// of the root key and the 16-byte tag, base64url without `=`. Everything
/// else the opening needs comes from the server row and the sign-in, never
/// from the message (docs/crypto/pairing-v1.md).
String encodePairingMessage(SyncRecoveryWrapper wrapper) => base64Url
    .encode([1, ...wrapper.nonce, ...wrapper.cipherText, ...wrapper.mac])
    .replaceAll('=', '');

({List<int> nonce, List<int> cipherText, List<int> mac}) decodePairingMessage(
  String text,
) {
  try {
    if (text.contains('=')) throw const FormatException();
    final bytes = base64Url.decode(base64Url.normalize(text));
    if (bytes.length != 61 || bytes.first != 1) throw const FormatException();
    if (base64Url.encode(bytes).replaceAll('=', '') != text) {
      throw const FormatException();
    }
    return (
      nonce: bytes.sublist(1, 13),
      cipherText: bytes.sublist(13, 45),
      mac: bytes.sublist(45),
    );
  } catch (_) {
    throw const PairingRefused(PairingRefusal.changed);
  }
}

String _b64(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

/// SHA-256 of the requester's public key, as the row and the sealing name it.
String pairingKeyDigest(List<int> publicKey) =>
    _b64(hashes.sha256.convert(publicKey).bytes);

/// The code both phones show. The person compares them before saying yes:
/// eight digits from the request id, the new phone's public key and the
/// account.
String pairingComparisonCode({
  required String userId,
  required String sessionId,
  required String requesterPublicKeyB64,
}) {
  final digest = hashes.sha256.convert(
    utf8.encode(
      'lifeos.pairing.compare.v1\u0000$userId\u0000$sessionId'
      '\u0000$requesterPublicKeyB64',
    ),
  );
  final b = digest.bytes;
  final value = ((b[0] << 24) | (b[1] << 16) | (b[2] << 8) | b[3]) % 100000000;
  final digits = value.toString().padLeft(8, '0');
  return '${digits.substring(0, 4)} ${digits.substring(4)}';
}

const int _pairingGeneration = 1;

SyncRecoveryContext _context(PairingSessionRow row, String approverDeviceId) =>
    SyncRecoveryContext(
      accountBinding: row.userId,
      sourceDeviceId: approverDeviceId,
      recipientDeviceId: row.requesterDeviceId,
      generation: _pairingGeneration,
      keyVersion: SyncRootGate.keyVersion,
      sessionId: row.id,
      recipientPublicKeyDigest: row.requesterKeyDigestB64,
      expiresAt: row.expiresAt,
    );

/// A request of this (new) device. It holds the private half of a key pair
/// made for this request only and kept in memory only.
final class PairingRequest {
  PairingRequest._(
    this.sessionId,
    this.comparisonCode,
    this.expiresAt,
    this._userId,
    this._row,
    this._keyPair,
  );

  final String sessionId;
  final String comparisonCode;
  final DateTime expiresAt;
  final String _userId;
  final PairingSessionRow _row;
  final SimpleKeyPair _keyPair;
  bool _finished = false;

  @override
  String toString() => 'PairingRequest(<redacted>)';
}

/// What the old device shows before the person says yes.
final class PairingOffer {
  PairingOffer._(this._row, this.comparisonCode);

  final PairingSessionRow _row;

  /// The same code the new device shows.
  final String comparisonCode;

  String get sessionId => _row.id;

  /// The name the new device gave itself (a label, no proof).
  String get requesterDeviceId => _row.requesterDeviceId;
  DateTime get createdAt => _row.createdAt;
  DateTime get expiresAt => _row.expiresAt;

  @override
  String toString() => 'PairingOffer(<redacted>)';
}

/// L2-123: pairing a new device with one that holds the root key. Good once:
/// a used, ended, changed, foreign or repeated request is refused, and the
/// old device shows what it lets in before it says yes.
final class SyncPairing {
  SyncPairing({
    required this._server,
    required this._rootServer,
    this._store = const SecureSyncRootKeyStore(),
    DateTime Function()? clock,
    required this.checkCurrent,
  }) : _clock = clock ?? DateTime.now;

  final SyncPairingServer _server;
  final SyncRootServer _rootServer;
  final SyncRootKeyStore _store;

  /// Runs before every write to the key store (see [SyncRootGate]); throws
  /// when the account this pairing works for is no longer signed in.
  final void Function() checkCurrent;
  final DateTime Function() _clock;
  final X25519 _x25519 = X25519();
  final SyncRecoveryProtocol _protocol = SyncRecoveryProtocol();

  // ---- the new device ----

  /// Opens a request. Refused when this device already holds the root key.
  Future<PairingRequest> request({
    required String userId,
    required String deviceId,
  }) async {
    if (await _store.readHeld(userId, SyncRootGate.keyVersion) != null) {
      throw const PairingRefused(PairingRefusal.repeated);
    }
    final pair = await _x25519.newKeyPair();
    final public = (await pair.extractPublicKey()).bytes;
    final publicB64 = _b64(public);
    final row = await _server.create(
      userId: userId,
      requesterDeviceId: deviceId,
      publicKeyB64: publicB64,
      digestB64: pairingKeyDigest(public),
    );
    if (row.userId != userId ||
        row.requesterPublicKeyB64 != publicB64 ||
        row.requesterDeviceId != deviceId ||
        row.requesterKeyDigestB64 != pairingKeyDigest(public)) {
      throw const PairingRefused(PairingRefusal.changed);
    }
    return PairingRequest._(
      row.id,
      pairingComparisonCode(
        userId: userId,
        sessionId: row.id,
        requesterPublicKeyB64: publicB64,
      ),
      row.expiresAt,
      userId,
      row,
      pair,
    );
  }

  /// Looks whether the request was approved. Returns false while it waits;
  /// true once the root key is opened, checked against the account's claim,
  /// the request used, and the key stored. Throws [PairingRefused] otherwise.
  Future<bool> complete(PairingRequest request) async {
    if (request._finished) throw const PairingRefused(PairingRefusal.repeated);
    final userId = request._userId;
    if (await _store.readHeld(userId, SyncRootGate.keyVersion) != null) {
      throw const PairingRefused(PairingRefusal.repeated);
    }
    final row = await _server.read(request.sessionId);
    if (row == null) throw const PairingRefused(PairingRefusal.foreign);
    _sameRequest(row, request._row);
    if (row.consumedAt != null) {
      throw const PairingRefused(PairingRefusal.used);
    }
    if (!_clock().isBefore(row.expiresAt)) {
      throw const PairingRefused(PairingRefusal.expired);
    }
    if (row.approvedAt == null) return false;
    final approverId = row.approverDeviceId;
    final approverKey = row.approverPublicKeyB64;
    final sealed = row.sealedB64;
    if (approverId == null || approverKey == null || sealed == null) {
      throw const PairingRefused(PairingRefusal.used);
    }
    final List<int> approverBytes;
    try {
      approverBytes = base64Url.decode(base64Url.normalize(approverKey));
      if (approverBytes.length != 32) throw const FormatException();
    } catch (_) {
      throw const PairingRefused(PairingRefusal.changed);
    }
    final parts = decodePairingMessage(sealed);
    final context = _context(row, approverId);
    final shared = await _x25519.sharedSecretKey(
      keyPair: request._keyPair,
      remotePublicKey: SimplePublicKey(approverBytes, type: KeyPairType.x25519),
    );
    final SecretKey root;
    try {
      root = await _protocol.unwrapRootKey(
        wrapper: SyncRecoveryWrapper(
          context: context,
          proofKind: SyncRecoveryProofKind.pairedDevice,
          nonce: parts.nonce,
          cipherText: parts.cipherText,
          mac: parts.mac,
        ),
        proof: SyncRecoveryProof.pairedDevice(shared),
        expectedContext: context,
        now: _clock(),
      );
    } on SyncRecoveryRejected {
      throw const PairingRefused(PairingRefusal.changed);
    }
    // The key must be the account's one root, whoever sent it.
    final check = await syncRootKeyCheck(
      root,
      userId: userId,
      keyVersion: SyncRootGate.keyVersion,
    );
    final claim = await _rootServer.readClaim(userId, SyncRootGate.keyVersion);
    if (claim == null || claim != check) {
      throw const PairingRefused(PairingRefusal.changed);
    }
    // The key is kept before the request is used up: a crash after the use
    // leaves it pending, and the next start installs it (it matches the
    // claim). A request that cannot be used leaves no key behind.
    // It runs in the turn of the root gate, so that no root decision of this
    // device reads or removes the pending key meanwhile.
    return SyncRootGate.inTurn(_store, userId, () async {
      checkCurrent();
      await _store.keepPending(userId, SyncRootGate.keyVersion, root);
      if (!await _server.consume(request.sessionId)) {
        checkCurrent();
        await _store.deletePending(userId, SyncRootGate.keyVersion);
        throw PairingRefused(await _whyNotOpen(request.sessionId));
      }
      request._finished = true;
      checkCurrent();
      await _store.activate(userId, SyncRootGate.keyVersion, root);
      checkCurrent();
      await _store.writeConfirmed(userId, SyncRootGate.keyVersion, check);
      checkCurrent();
      await _store.deletePending(userId, SyncRootGate.keyVersion);
      return true;
    });
  }

  /// Why the server refused to approve or use a request: it was approved or
  /// used already, or (the server's clock decides) it ended.
  Future<PairingRefusal> _whyNotOpen(String sessionId) async {
    final row = await _server.read(sessionId);
    if (row == null) return PairingRefusal.foreign;
    if (row.consumedAt != null) return PairingRefusal.used;
    return PairingRefusal.expired;
  }

  // ---- the old device ----

  /// Reads a request so that the person can compare its code. Refused when
  /// it is not of this account, used, ended, or not well formed.
  Future<PairingOffer> inspect({
    required String userId,
    required String sessionId,
    required String ownDeviceId,
  }) async {
    final row = await _server.read(sessionId);
    if (row == null || row.userId != userId) {
      throw const PairingRefused(PairingRefusal.foreign);
    }
    _openRequest(row, ownDeviceId);
    return PairingOffer._(
      row,
      pairingComparisonCode(
        userId: userId,
        sessionId: row.id,
        requesterPublicKeyB64: row.requesterPublicKeyB64,
      ),
    );
  }

  /// Seals the root key to the request the person saw, after they confirmed
  /// its code. The request is read again: if anything differs from what was
  /// shown, nothing is sent.
  Future<void> approve(
    PairingOffer offer, {
    required String userId,
    required String ownDeviceId,
    required String confirmedCode,
  }) async {
    if (confirmedCode != offer.comparisonCode) {
      throw const PairingRefused(PairingRefusal.notConfirmed);
    }
    final row = await _server.read(offer.sessionId);
    if (row == null || row.userId != userId) {
      throw const PairingRefused(PairingRefusal.foreign);
    }
    _sameRequest(row, offer._row);
    _openRequest(row, ownDeviceId);
    // Only the confirmed one root of the account is ever sent.
    final root = await SyncRootGate(
      server: _rootServer,
      store: _store,
      checkCurrent: checkCurrent,
    ).rootKey(userId);
    // The root gate may have waited for the server: look at the end again.
    if (!_clock().isBefore(row.expiresAt)) {
      throw const PairingRefused(PairingRefusal.expired);
    }
    final pair = await _x25519.newKeyPair();
    final List<int> requesterBytes;
    try {
      requesterBytes = base64Url.decode(
        base64Url.normalize(row.requesterPublicKeyB64),
      );
      if (requesterBytes.length != 32 ||
          pairingKeyDigest(requesterBytes) != row.requesterKeyDigestB64) {
        throw const FormatException();
      }
    } catch (_) {
      throw const PairingRefused(PairingRefusal.changed);
    }
    final shared = await _x25519.sharedSecretKey(
      keyPair: pair,
      remotePublicKey: SimplePublicKey(
        requesterBytes,
        type: KeyPairType.x25519,
      ),
    );
    final SyncRecoveryWrapper wrapper;
    try {
      wrapper = await _protocol.wrapRootKey(
        rootKey: root,
        proof: SyncRecoveryProof.pairedDevice(shared),
        context: _context(row, ownDeviceId),
        now: _clock(),
      );
    } on SyncRecoveryRejected {
      throw const PairingRefused(PairingRefusal.changed);
    }
    final approved = await _server.approve(
      id: row.id,
      approverDeviceId: ownDeviceId,
      approverPublicKeyB64: _b64((await pair.extractPublicKey()).bytes),
      sealedB64: encodePairingMessage(wrapper),
    );
    if (!approved) throw PairingRefused(await _whyNotApproved(row.id));
  }

  Future<PairingRefusal> _whyNotApproved(String sessionId) async {
    final row = await _server.read(sessionId);
    if (row == null) return PairingRefusal.foreign;
    if (row.approvedAt != null || row.consumedAt != null) {
      return PairingRefusal.used;
    }
    return PairingRefusal.expired;
  }

  void _openRequest(PairingSessionRow row, String ownDeviceId) {
    if (row.approvedAt != null || row.consumedAt != null) {
      throw const PairingRefused(PairingRefusal.used);
    }
    if (!_clock().isBefore(row.expiresAt)) {
      throw const PairingRefused(PairingRefusal.expired);
    }
    if (row.requesterDeviceId == ownDeviceId) {
      throw const PairingRefused(PairingRefusal.changed);
    }
  }

  void _sameRequest(PairingSessionRow now, PairingSessionRow seen) {
    if (now.userId != seen.userId) {
      throw const PairingRefused(PairingRefusal.foreign);
    }
    if (now.id != seen.id ||
        now.requesterDeviceId != seen.requesterDeviceId ||
        now.requesterPublicKeyB64 != seen.requesterPublicKeyB64 ||
        now.requesterKeyDigestB64 != seen.requesterKeyDigestB64 ||
        now.expiresAt != seen.expiresAt) {
      throw const PairingRefused(PairingRefusal.changed);
    }
  }
}

/// The table of 20261203100000.
const String kSyncPairingTable = 'sync_pairing_sessions';

final class SupabaseSyncPairingServer implements SyncPairingServer {
  SupabaseSyncPairingServer(this._client);

  final SupabaseClient _client;
  static const Duration _timeout = Duration(seconds: 20);

  @override
  Future<PairingSessionRow> create({
    required String userId,
    required String requesterDeviceId,
    required String publicKeyB64,
    required String digestB64,
  }) async {
    final rows = await syncServerCall(
      () => _client
          .from(kSyncPairingTable)
          .insert({
            'user_id': userId,
            'requester_device_id': requesterDeviceId,
            'requester_public_key_b64': publicKeyB64,
            'requester_key_digest_b64': digestB64,
          })
          .select()
          .timeout(_timeout),
    );
    if (rows.length != 1) throw const PairingRefused(PairingRefusal.unclear);
    return PairingSessionRow.fromRow(rows.single);
  }

  @override
  Future<PairingSessionRow?> read(String id) async {
    final rows = await syncServerCall(
      () => _client
          .from(kSyncPairingTable)
          .select()
          .eq('id', id)
          .timeout(_timeout),
    );
    if (rows.length > 1) throw const PairingRefused(PairingRefusal.unclear);
    return rows.isEmpty ? null : PairingSessionRow.fromRow(rows.single);
  }

  @override
  Future<bool> approve({
    required String id,
    required String approverDeviceId,
    required String approverPublicKeyB64,
    required String sealedB64,
  }) => _once(
    _client
        .from(kSyncPairingTable)
        .update({
          'approver_device_id': approverDeviceId,
          'approver_public_key_b64': approverPublicKeyB64,
          'approved_wrapper_b64': sealedB64,
        })
        .eq('id', id)
        .isFilter('approved_at', null)
        .select('id'),
  );

  @override
  Future<bool> consume(String id) => _once(
    _client
        .from(kSyncPairingTable)
        // The server stamps its own time (guard of 20261203100000).
        .update({'consumed_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', id)
        .isFilter('consumed_at', null)
        .not('approved_at', 'is', null)
        .select('id'),
  );

  Future<bool> _once(Future<List<Map<String, dynamic>>> update) async {
    try {
      final rows = await update.timeout(_timeout);
      return rows.length == 1;
    } on PostgrestException catch (error) {
      // The guard refuses a second approval or use and an ended request.
      if (error.code == '55000') return false;
      throw SyncServerRefused(error.code);
    }
  }
}
