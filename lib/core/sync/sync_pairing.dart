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

/// One row of `sync_pairing_sessions` (20261203100000, version 2 from
/// 20261224100000), public values only.
final class PairingSessionRow {
  const PairingSessionRow({
    required this.id,
    required this.userId,
    required this.pairingVersion,
    required this.requesterDeviceId,
    required this.requesterCommitmentB64,
    required this.createdAt,
    required this.expiresAt,
    this.requesterPublicKeyB64,
    this.requesterKeyDigestB64,
    this.approverDeviceId,
    this.approverPublicKeyB64,
    this.answeredAt,
    this.sealedB64,
    this.approvedAt,
    this.consumedAt,
  });

  final String id;
  final String userId;
  final int pairingVersion;
  final String requesterDeviceId;
  final String? requesterCommitmentB64;
  final DateTime createdAt;
  final DateTime expiresAt;
  final String? requesterPublicKeyB64;
  final String? requesterKeyDigestB64;
  final String? approverDeviceId;
  final String? approverPublicKeyB64;
  final DateTime? answeredAt;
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
        pairingVersion: map['pairing_version']! as int,
        requesterDeviceId: text('requester_device_id'),
        requesterCommitmentB64: optional('requester_commitment_b64'),
        createdAt: time('created_at')!,
        expiresAt: time('expires_at')!,
        requesterPublicKeyB64: optional('requester_public_key_b64'),
        requesterKeyDigestB64: optional('requester_key_digest_b64'),
        approverDeviceId: optional('approver_device_id'),
        approverPublicKeyB64: optional('approver_public_key_b64'),
        answeredAt: time('answered_at'),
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
/// Every write returns true only when this call made the step; false when
/// another device, an earlier step or the end of the request came first.
abstract interface class SyncPairingServer {
  /// The new device opens a request with the commitment to its key only.
  Future<PairingSessionRow> create({
    required String userId,
    required String requesterDeviceId,
    required String commitmentB64,
  });

  /// The row, or null when this account cannot see it.
  Future<PairingSessionRow?> read(String id);

  /// The old device answers with its name and its public key.
  Future<bool> answer({
    required String id,
    required String approverDeviceId,
    required String approverPublicKeyB64,
  });

  /// The new device opens its key, after it saw [approverPublicKeyB64].
  Future<bool> reveal({
    required String id,
    required String approverPublicKeyB64,
    required String publicKeyB64,
    required String digestB64,
  });

  /// The old device sends the sealed root key, after the person said yes.
  Future<bool> approve({required String id, required String sealedB64});

  /// The new device uses the request once; the sealed key is erased.
  Future<bool> consume(String id);

  /// L2-125: the requests of [userId] nobody answered yet that have not
  /// ended, newest first, so that the old device can show who asks.
  Future<List<PairingSessionRow>> openRequests(String userId);
}

/// Pairing message, version 2: one byte 0x02, the 12-byte nonce, the 32
/// closed bytes of the root key and the 16-byte tag, base64url without `=`.
/// Everything else the opening needs comes from the server row and the
/// sign-in, never from the message (docs/crypto/pairing-v2.md).
String encodePairingMessage(SyncRecoveryWrapper wrapper) => base64Url
    .encode([
      _messageVersion,
      ...wrapper.nonce,
      ...wrapper.cipherText,
      ...wrapper.mac,
    ])
    .replaceAll('=', '');

const int _messageVersion = 2;

({List<int> nonce, List<int> cipherText, List<int> mac}) decodePairingMessage(
  String text,
) {
  try {
    if (text.contains('=')) throw const FormatException();
    final bytes = base64Url.decode(base64Url.normalize(text));
    if (bytes.length != 61 || bytes.first != _messageVersion) {
      throw const FormatException();
    }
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

/// What the new device writes before anything else: the hash of its public
/// key. The key itself is opened only after the old device answered, and it
/// must fit this value (also checked by the server, 20261224100000).
String pairingCommitment({
  required String userId,
  required String requesterPublicKeyB64,
}) => _b64(
  hashes.sha256
      .convert(
        utf8.encode(
          'lifeos.pairing.commit.v2\u0000$userId\u0000$requesterPublicKeyB64',
        ),
      )
      .bytes,
);

/// The code both phones show. The person compares them before saying yes:
/// eight digits from the account, the request and BOTH public keys. The new
/// phone's key was fixed by its commitment before the old phone answered, and
/// the old phone's key was written before the new one was opened: whoever
/// sits between them gets one try, not a search.
String pairingComparisonCode({
  required String userId,
  required String sessionId,
  required String requesterPublicKeyB64,
  required String approverPublicKeyB64,
}) {
  final digest = hashes.sha256.convert(
    utf8.encode(
      'lifeos.pairing.compare.v2\u0000$userId\u0000$sessionId'
      '\u0000$requesterPublicKeyB64\u0000$approverPublicKeyB64',
    ),
  );
  final b = digest.bytes;
  final value = ((b[0] << 24) | (b[1] << 16) | (b[2] << 8) | b[3]) % 100000000;
  final digits = value.toString().padLeft(8, '0');
  return '${digits.substring(0, 4)} ${digits.substring(4)}';
}

const int _pairingGeneration = 1;
const int _pairingVersion = 2;

/// The 32 bytes of an X25519 public key written as base64url, or `changed`.
List<int> _publicKeyBytes(String? text) {
  try {
    final bytes = base64Url.decode(base64Url.normalize(text!));
    if (bytes.length != 32 || _b64(bytes) != text) {
      throw const FormatException();
    }
    return bytes;
  } catch (_) {
    throw const PairingRefused(PairingRefusal.changed);
  }
}

SyncRecoveryContext _context(
  PairingSessionRow row,
  String approverDeviceId,
  int keyVersion,
) => SyncRecoveryContext(
  accountBinding: row.userId,
  sourceDeviceId: approverDeviceId,
  recipientDeviceId: row.requesterDeviceId,
  generation: _pairingGeneration,
  keyVersion: keyVersion,
  sessionId: row.id,
  recipientPublicKeyDigest: row.requesterKeyDigestB64!,
  expiresAt: row.expiresAt,
);

/// A request of this (new) device. It holds the private half of a key pair
/// made for this request only and kept in memory only.
final class PairingRequest {
  PairingRequest._(
    this.sessionId,
    this.expiresAt,
    this._userId,
    this._row,
    this._keyPair,
    this._publicB64,
  );

  final String sessionId;
  final DateTime expiresAt;
  final String _userId;
  final PairingSessionRow _row;
  final SimpleKeyPair _keyPair;
  final String _publicB64;

  /// The answer this device saw before it opened its key.
  String? _approverKeyB64;
  String? _approverDeviceId;

  /// The code to show; null until the old phone answered and this device
  /// opened its key.
  String? get comparisonCode => _code;
  String? _code;
  bool _finished = false;

  /// The use was sent: from then on a pending key of this device that fits
  /// the claim is installed, also when the answer of the use was lost.
  bool _useSent = false;

  @override
  String toString() => 'PairingRequest(<redacted>)';
}

/// Where a request of the new device stands after [SyncPairing.complete].
enum PairingProgress {
  /// No old phone answered yet.
  waiting,

  /// Both keys are known: show [PairingRequest.comparisonCode] and wait for
  /// the yes on the old phone.
  compare,

  /// The root key is on this device.
  paired,
}

/// What the old device shows before the person says yes.
final class PairingOffer {
  PairingOffer._(this._row, this._keyPair, this._ownPublicB64, this._ownId);

  final PairingSessionRow _row;
  final SimpleKeyPair _keyPair;
  final String _ownPublicB64;
  final String _ownId;
  PairingSessionRow? _revealed;

  /// The same code the new device shows; null until the new device opened
  /// its key ([SyncPairing.look]).
  String? get comparisonCode => _code;
  String? _code;

  String get sessionId => _row.id;

  /// The name the new device gave itself (a label, no proof).
  String get requesterDeviceId => _row.requesterDeviceId;
  DateTime get createdAt => _row.createdAt;
  DateTime get expiresAt => _row.expiresAt;

  @override
  String toString() => 'PairingOffer(<redacted>)';
}

/// L2-123, version 2 from L2-124: pairing a new device with one that holds
/// the root key (docs/crypto/pairing-v2.md). Good once: a used, ended,
/// changed, foreign or repeated request is refused, a request of version 1
/// is refused as `unclear`, and the old device shows what it lets in before
/// it says yes.
final class SyncPairing {
  SyncPairing({
    required this._server,
    required this._rootServer,
    this._store = const SecureSyncRootKeyStore(),
    DateTime Function()? clock,
    Future<SimpleKeyPair> Function()? newKeyPair,
    required this.checkCurrent,
    this.runWrite,
  }) : _clock = clock ?? DateTime.now,
       _newKeyPair = newKeyPair ?? X25519().newKeyPair;

  final SyncPairingServer _server;
  final SyncRootServer _rootServer;
  final SyncRootKeyStore _store;

  /// Runs before every write to the key store (see [SyncRootGate]); throws
  /// when the account this pairing works for is no longer signed in.
  final void Function() checkCurrent;

  /// Runs each step that writes to the key store (production: the sync
  /// lifetime's local step, see [SyncRootGate.runWrite]), so that a wipe of
  /// the device waits for a write that already started.
  final Future<T> Function<T>(Future<T> Function() write)? runWrite;
  final DateTime Function() _clock;

  /// A key pair for one request or one answer, never kept.
  final Future<SimpleKeyPair> Function() _newKeyPair;
  final X25519 _x25519 = X25519();
  final SyncRecoveryProtocol _protocol = SyncRecoveryProtocol();

  // ---- the new device ----

  /// Opens a request with the commitment to a key made for it. Refused when
  /// this device already holds the root key.
  Future<PairingRequest> request({
    required String userId,
    required String deviceId,
  }) async {
    if (await _store.readHeld(userId, await _currentVersion(userId)) != null) {
      throw const PairingRefused(PairingRefusal.repeated);
    }
    final pair = await _newKeyPair();
    final publicB64 = _b64((await pair.extractPublicKey()).bytes);
    final commitment = pairingCommitment(
      userId: userId,
      requesterPublicKeyB64: publicB64,
    );
    final row = await _server.create(
      userId: userId,
      requesterDeviceId: deviceId,
      commitmentB64: commitment,
    );
    if (row.userId != userId) {
      throw const PairingRefused(PairingRefusal.foreign);
    }
    if (row.pairingVersion != _pairingVersion) {
      throw const PairingRefused(PairingRefusal.unclear);
    }
    if (row.requesterDeviceId != deviceId ||
        row.requesterCommitmentB64 != commitment ||
        row.requesterPublicKeyB64 != null ||
        row.approverPublicKeyB64 != null) {
      throw const PairingRefused(PairingRefusal.changed);
    }
    return PairingRequest._(
      row.id,
      row.expiresAt,
      userId,
      row,
      pair,
      publicB64,
    );
  }

  /// Takes the request one step: waits for an answer, opens this device's key
  /// once an old phone answered (then the code can be shown), and once the
  /// person said yes on the old phone opens the root key, checks it against
  /// the account's claim, uses the request and stores the key. Throws
  /// [PairingRefused] otherwise.
  Future<PairingProgress> complete(PairingRequest request) async {
    if (request._finished) throw const PairingRefused(PairingRefusal.repeated);
    final userId = request._userId;
    // L2-124: the newest root of the account is the one to receive; a device
    // that holds an older one keeps it for the records written under it.
    final version = await _currentVersion(userId);
    if (await _store.readHeld(userId, version) != null) {
      throw const PairingRefused(PairingRefusal.repeated);
    }
    if (request._useSent && await _installPending(request, version)) {
      return PairingProgress.paired;
    }
    var row = await _readRequest(request);
    final digest = pairingKeyDigest(_publicKeyBytes(request._publicB64));
    if (request._approverKeyB64 == null) {
      if (row.requesterPublicKeyB64 != null) {
        // A key was opened that this device did not open.
        throw const PairingRefused(PairingRefusal.changed);
      }
      if (row.approverPublicKeyB64 == null) return PairingProgress.waiting;
      _publicKeyBytes(row.approverPublicKeyB64);
      if (row.approverDeviceId == null) {
        throw const PairingRefused(PairingRefusal.changed);
      }
      // Remembered before the key is opened: from now on only this answer.
      request._approverKeyB64 = row.approverPublicKeyB64;
      request._approverDeviceId = row.approverDeviceId;
    }
    final approverKey = request._approverKeyB64!;
    _sameAnswer(row, approverKey, request._approverDeviceId!);
    if (row.requesterPublicKeyB64 == null) {
      final opened = await _server.reveal(
        id: request.sessionId,
        approverPublicKeyB64: approverKey,
        publicKeyB64: request._publicB64,
        digestB64: digest,
      );
      row = await _readRequest(request);
      _sameAnswer(row, approverKey, request._approverDeviceId!);
      if (row.requesterPublicKeyB64 == null) {
        throw PairingRefused(
          opened
              ? PairingRefusal.unclear
              : await _whyNotOpen(request.sessionId),
        );
      }
    }
    if (row.requesterPublicKeyB64 != request._publicB64 ||
        row.requesterKeyDigestB64 != digest) {
      throw const PairingRefused(PairingRefusal.changed);
    }
    request._code ??= pairingComparisonCode(
      userId: userId,
      sessionId: row.id,
      requesterPublicKeyB64: request._publicB64,
      approverPublicKeyB64: approverKey,
    );
    if (row.approvedAt == null) return PairingProgress.compare;
    final sealed = row.sealedB64;
    if (sealed == null) throw const PairingRefused(PairingRefusal.used);
    final parts = decodePairingMessage(sealed);
    final context = _context(row, request._approverDeviceId!, version);
    final shared = await _x25519.sharedSecretKey(
      keyPair: request._keyPair,
      remotePublicKey: SimplePublicKey(
        _publicKeyBytes(approverKey),
        type: KeyPairType.x25519,
      ),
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
      keyVersion: version,
    );
    final claim = await _rootServer.readClaim(userId, version);
    if (claim == null || claim != check) {
      throw const PairingRefused(PairingRefusal.changed);
    }
    // The key is kept before the request is used up: a crash after the use
    // leaves it pending, and the next start installs it (it matches the
    // claim). A request that cannot be used leaves no key behind.
    // It runs in the turn of the root gate, so that no root decision of this
    // device reads or removes the pending key meanwhile.
    return SyncRootGate.inTurn(_store, userId, () async {
      // Another poll of the same request may have finished meanwhile.
      if (request._finished || await _store.readHeld(userId, version) != null) {
        throw const PairingRefused(PairingRefusal.repeated);
      }
      // A poll before this one sent the use: its pending key is the one to
      // install, never to replace or remove.
      if (request._useSent) {
        if (await _installPendingNow(request, version)) {
          return PairingProgress.paired;
        }
        throw PairingRefused(await _whyNotOpen(request.sessionId));
      }
      await _write(() => _store.keepPending(userId, version, root));
      request._useSent = true;
      if (!await _server.consume(request.sessionId)) {
        await _write(() => _store.deletePending(userId, version));
        throw PairingRefused(await _whyNotOpen(request.sessionId));
      }
      request._finished = true;
      await _write(() async {
        await SyncRootGate.place(_store, userId, version, root);
        checkCurrent();
        await _store.writeConfirmed(userId, version, check);
        checkCurrent();
        await _store.deletePending(userId, version);
      });
      return PairingProgress.paired;
    });
  }

  /// One local write to the key store: stops when the account changed, and
  /// runs inside [runWrite] so that a wipe waits for it. No server call runs
  /// inside, so a wipe never waits for the network.
  Future<T> _write<T>(Future<T> Function() write) {
    Future<T> checked() {
      checkCurrent();
      return write();
    }

    final run = runWrite;
    return run == null ? checked() : run<T>(checked);
  }

  /// After a use whose answer was lost: the pending key is installed when it
  /// is the account's root (it was sealed to the key this device held in
  /// memory only). False when there is none or it does not fit the claim.
  Future<bool> _installPending(PairingRequest request, int version) =>
      SyncRootGate.inTurn(
        _store,
        request._userId,
        () => _installPendingNow(request, version),
      );

  /// [_installPending] inside the turn that is already held.
  Future<bool> _installPendingNow(PairingRequest request, int version) async {
    final userId = request._userId;
    {
      final pending = await _store.readPending(userId, version);
      if (pending == null) return false;
      final check = await syncRootKeyCheck(
        pending,
        userId: userId,
        keyVersion: version,
      );
      if (await _rootServer.readClaim(userId, version) != check) {
        return false;
      }
      request._finished = true;
      await _write(() async {
        await SyncRootGate.place(_store, userId, version, pending);
        checkCurrent();
        await _store.writeConfirmed(userId, version, check);
        checkCurrent();
        await _store.deletePending(userId, version);
      });
      return true;
    }
  }

  /// The row of [request], refused when it is no longer the request this
  /// device opened, or when it was used or ended.
  Future<PairingSessionRow> _readRequest(PairingRequest request) async {
    final row = await _server.read(request.sessionId);
    if (row == null) throw const PairingRefused(PairingRefusal.foreign);
    _sameRequest(row, request._row);
    if (row.consumedAt != null) throw const PairingRefused(PairingRefusal.used);
    if (!_clock().isBefore(row.expiresAt)) {
      throw const PairingRefused(PairingRefusal.expired);
    }
    return row;
  }

  void _sameAnswer(PairingSessionRow row, String key, String device) {
    if (row.approverPublicKeyB64 != key || row.approverDeviceId != device) {
      throw const PairingRefused(PairingRefusal.changed);
    }
  }

  /// Why the server refused a step of a request: it was used already, or
  /// (the server's clock decides) it ended.
  Future<PairingRefusal> _whyNotOpen(String sessionId) async {
    final row = await _server.read(sessionId);
    if (row == null) return PairingRefusal.foreign;
    if (row.consumedAt != null) return PairingRefusal.used;
    return PairingRefusal.expired;
  }

  // ---- the old device ----

  /// L2-125: the requests of this account that wait for an answer, newest
  /// first; ended, answered, used and foreign rows and rows of version 1 are
  /// left out. Only a label of the asking device is shown; the code compare
  /// is what decides.
  Future<List<PairingSessionRow>> openRequests(String userId) async {
    final now = _clock();
    final rows = await _server.openRequests(userId);
    return [
      for (final row in rows)
        if (row.userId == userId &&
            row.pairingVersion == _pairingVersion &&
            row.approverPublicKeyB64 == null &&
            row.answeredAt == null &&
            row.consumedAt == null &&
            now.isBefore(row.expiresAt))
          row,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Answers a request with a key made for this answer. Refused when it is
  /// not of this account, answered, used, ended, not well formed, or when
  /// this device does not hold the confirmed root (it could never say yes).
  Future<PairingOffer> answer({
    required String userId,
    required String sessionId,
    required String ownDeviceId,
  }) async {
    final row = await _server.read(sessionId);
    if (row == null || row.userId != userId) {
      throw const PairingRefused(PairingRefusal.foreign);
    }
    if (row.id != sessionId) throw const PairingRefused(PairingRefusal.changed);
    _version(row);
    _openRequest(row, ownDeviceId);
    if (row.approverPublicKeyB64 != null || row.answeredAt != null) {
      throw const PairingRefused(PairingRefusal.used);
    }
    if (row.requesterPublicKeyB64 != null ||
        row.requesterCommitmentB64 == null) {
      throw const PairingRefused(PairingRefusal.changed);
    }
    await _confirmedRoot(userId);
    final pair = await _newKeyPair();
    final publicB64 = _b64((await pair.extractPublicKey()).bytes);
    if (!await _server.answer(
      id: row.id,
      approverDeviceId: ownDeviceId,
      approverPublicKeyB64: publicB64,
    )) {
      throw PairingRefused(await _whyNotAnswered(row.id));
    }
    return PairingOffer._(row, pair, publicB64, ownDeviceId);
  }

  /// Looks whether the new device opened its key. Returns false while it
  /// waits; true once the key fits the commitment seen before the answer and
  /// [PairingOffer.comparisonCode] can be shown.
  Future<bool> look(PairingOffer offer, {required String userId}) async {
    final row = await _readOffer(offer, userId);
    if (row.requesterPublicKeyB64 == null) return false;
    _fitsCommitment(row, offer._row, userId);
    offer._revealed ??= row;
    offer._code ??= pairingComparisonCode(
      userId: userId,
      sessionId: row.id,
      requesterPublicKeyB64: row.requesterPublicKeyB64!,
      approverPublicKeyB64: offer._ownPublicB64,
    );
    return true;
  }

  /// Seals the root key to the request the person saw, after they confirmed
  /// its code. The request is read again: if anything differs from what was
  /// shown, nothing is sent.
  Future<void> approve(
    PairingOffer offer, {
    required String userId,
    required String confirmedCode,
  }) async {
    final shown = offer._revealed;
    final code = offer._code;
    if (shown == null || code == null || confirmedCode != code) {
      throw const PairingRefused(PairingRefusal.notConfirmed);
    }
    final row = await _readOffer(offer, userId);
    if (row.requesterPublicKeyB64 != shown.requesterPublicKeyB64 ||
        row.requesterKeyDigestB64 != shown.requesterKeyDigestB64) {
      throw const PairingRefused(PairingRefusal.changed);
    }
    _fitsCommitment(row, offer._row, userId);
    // Only the confirmed one root of the account is ever sent.
    final root = await _confirmedRoot(userId);
    // The root gate may have waited for the server: look at the end again.
    if (!_clock().isBefore(row.expiresAt)) {
      throw const PairingRefused(PairingRefusal.expired);
    }
    final shared = await _x25519.sharedSecretKey(
      keyPair: offer._keyPair,
      remotePublicKey: SimplePublicKey(
        _publicKeyBytes(row.requesterPublicKeyB64),
        type: KeyPairType.x25519,
      ),
    );
    final SyncRecoveryWrapper wrapper;
    try {
      wrapper = await _protocol.wrapRootKey(
        rootKey: root.key,
        proof: SyncRecoveryProof.pairedDevice(shared),
        context: _context(row, offer._ownId, root.version),
        now: _clock(),
      );
    } on SyncRecoveryRejected {
      throw const PairingRefused(PairingRefusal.changed);
    }
    final approved = await _server.approve(
      id: row.id,
      sealedB64: encodePairingMessage(wrapper),
    );
    if (!approved) throw PairingRefused(await _whyNotApproved(row.id));
  }

  Future<SyncRoot> _confirmedRoot(String userId) => SyncRootGate(
    server: _rootServer,
    store: _store,
    checkCurrent: checkCurrent,
    runWrite: runWrite,
  ).root(userId);

  /// The version of the account's newest root; 1 while it has none.
  Future<int> _currentVersion(String userId) async =>
      (await _rootServer.readCurrentClaim(userId))?.version ??
      SyncRootGate.keyVersion;

  /// The row of [offer], refused unless it still carries this device's own
  /// answer and is neither approved, used nor ended.
  Future<PairingSessionRow> _readOffer(
    PairingOffer offer,
    String userId,
  ) async {
    final row = await _server.read(offer.sessionId);
    if (row == null || row.userId != userId) {
      throw const PairingRefused(PairingRefusal.foreign);
    }
    _sameRequest(row, offer._row);
    _openRequest(row, offer._ownId);
    _sameAnswer(row, offer._ownPublicB64, offer._ownId);
    return row;
  }

  /// The opened key must be the one the commitment named before this device
  /// answered, and its digest must be its hash.
  void _fitsCommitment(
    PairingSessionRow row,
    PairingSessionRow seen,
    String userId,
  ) {
    final key = row.requesterPublicKeyB64!;
    final bytes = _publicKeyBytes(key);
    if (pairingKeyDigest(bytes) != row.requesterKeyDigestB64 ||
        pairingCommitment(userId: userId, requesterPublicKeyB64: key) !=
            seen.requesterCommitmentB64) {
      throw const PairingRefused(PairingRefusal.changed);
    }
  }

  Future<PairingRefusal> _whyNotAnswered(String sessionId) async {
    final row = await _server.read(sessionId);
    if (row == null) return PairingRefusal.foreign;
    if (row.answeredAt != null ||
        row.approverPublicKeyB64 != null ||
        row.consumedAt != null) {
      return PairingRefusal.used;
    }
    return PairingRefusal.expired;
  }

  Future<PairingRefusal> _whyNotApproved(String sessionId) async {
    final row = await _server.read(sessionId);
    if (row == null) return PairingRefusal.foreign;
    if (row.approvedAt != null || row.consumedAt != null) {
      return PairingRefusal.used;
    }
    return PairingRefusal.expired;
  }

  void _version(PairingSessionRow row) {
    if (row.pairingVersion != _pairingVersion) {
      throw const PairingRefused(PairingRefusal.unclear);
    }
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
    _version(now);
    if (now.id != seen.id ||
        now.requesterDeviceId != seen.requesterDeviceId ||
        now.requesterCommitmentB64 != seen.requesterCommitmentB64 ||
        now.expiresAt != seen.expiresAt) {
      throw const PairingRefused(PairingRefusal.changed);
    }
  }
}

/// The table of 20261203100000 (version 2: 20261224100000).
const String kSyncPairingTable = 'sync_pairing_sessions';

final class SupabaseSyncPairingServer implements SyncPairingServer {
  SupabaseSyncPairingServer(this._client);

  final SupabaseClient _client;
  static const Duration _timeout = Duration(seconds: 20);

  @override
  Future<PairingSessionRow> create({
    required String userId,
    required String requesterDeviceId,
    required String commitmentB64,
  }) async {
    final rows = await syncServerCall(
      () => _client
          .from(kSyncPairingTable)
          .insert({
            'user_id': userId,
            'requester_device_id': requesterDeviceId,
            'requester_commitment_b64': commitmentB64,
          })
          .select()
          .timeout(_timeout),
    );
    if (rows.length != 1) throw const PairingRefused(PairingRefusal.unclear);
    return PairingSessionRow.fromRow(rows.single);
  }

  @override
  Future<List<PairingSessionRow>> openRequests(String userId) async {
    final rows = await syncServerCall(
      () => _client
          .from(kSyncPairingTable)
          .select()
          .eq('user_id', userId)
          .isFilter('answered_at', null)
          .isFilter('consumed_at', null)
          .order('created_at', ascending: false)
          .limit(10)
          .timeout(_timeout),
    );
    return [for (final row in rows) PairingSessionRow.fromRow(row)];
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
  Future<bool> answer({
    required String id,
    required String approverDeviceId,
    required String approverPublicKeyB64,
  }) => _once(
    _client
        .from(kSyncPairingTable)
        .update({
          'approver_device_id': approverDeviceId,
          'approver_public_key_b64': approverPublicKeyB64,
        })
        .eq('id', id)
        .isFilter('approver_public_key_b64', null)
        .select('id'),
  );

  @override
  Future<bool> reveal({
    required String id,
    required String approverPublicKeyB64,
    required String publicKeyB64,
    required String digestB64,
  }) => _once(
    _client
        .from(kSyncPairingTable)
        .update({
          'requester_public_key_b64': publicKeyB64,
          'requester_key_digest_b64': digestB64,
        })
        .eq('id', id)
        .eq('approver_public_key_b64', approverPublicKeyB64)
        .isFilter('requester_public_key_b64', null)
        .select('id'),
  );

  @override
  Future<bool> approve({required String id, required String sealedB64}) =>
      _once(
        _client
            .from(kSyncPairingTable)
            .update({'approved_wrapper_b64': sealedB64})
            .eq('id', id)
            .isFilter('approved_at', null)
            .not('requester_public_key_b64', 'is', null)
            .select('id'),
      );

  @override
  Future<bool> consume(String id) => _once(
    _client
        .from(kSyncPairingTable)
        // The server stamps its own time (guard of 20261224100000).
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
      // The guard refuses a step out of order, twice, or on an ended request.
      if (error.code == '55000') return false;
      throw SyncServerRefused(error.code);
    }
  }
}
