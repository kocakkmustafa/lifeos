// L2-123: a server that knows one root claim and the key store of one device,
// in memory, with the rules of sync_root_claims and SyncKeyService.
import 'package:cryptography/cryptography.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

/// One account on the server. [insertClaim] is atomic, as the primary key of
/// `sync_root_claims` makes it.
class FakeRootServer implements SyncRootServer {
  String? claim;
  String? origin;
  bool encryptedState = false;

  /// One encrypted record of the account (`encrypted_sync_records` row).
  Map<String, dynamic>? record;
  int inserts = 0;

  /// Called before an answer leaves the fake: a test can wait, fail or lose it.
  Future<void> Function(String step)? before;
  Future<void> Function(String step)? after;

  Future<void> _step(String step) async => before?.call(step);

  @override
  Future<String?> readClaim(String userId, int keyVersion) async {
    await _step('readClaim');
    final value = claim;
    await after?.call('readClaim');
    return value;
  }

  /// Version 1 only: the claim of this fake is the first root, read as one
  /// `readClaim` step (a test that holds or fails that step meets both).
  @override
  Future<SyncRootClaim?> readCurrentClaim(String userId) async {
    final value = await readClaim(userId, 1);
    return value == null ? null : SyncRootClaim(1, value);
  }

  /// The verifier sent with the claim (L2-124).
  String? nextVerifier;

  @override
  Future<bool> hasEncryptedState(String userId) async {
    await _step('hasEncryptedState');
    return encryptedState || record != null;
  }

  @override
  Future<Map<String, dynamic>?> readOneRecord(
    String userId,
    int keyVersion,
  ) async {
    await _step('readOneRecord');
    return record;
  }

  @override
  Future<SyncRootLink?> readPreviousLink(String userId, int keyVersion) async =>
      throw StateError('a first root only');

  @override
  Future<DateTime?> readStartedOver(String userId, int aboveVersion) async =>
      null;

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
    await _step('insertClaim');
    inserts++;
    if (claim != null) throw const SyncRootClaimTaken();
    if (newRoot && (encryptedState || record != null)) {
      throw const SyncRootStateExists();
    }
    if (keyVersion != 1 ||
        previousProof != null ||
        previousSealed != null ||
        startOver) {
      throw StateError('a first root only');
    }
    claim = keyCheck;
    origin = newRoot ? 'new' : 'kept';
    this.nextVerifier = nextVerifier;
    await after?.call('insertClaim');
  }
}

/// The key store of one device, with the rules of [SyncKeyService].
class MemoryKeyStore implements SyncRootKeyStore {
  List<int>? active;
  List<int>? held;
  List<int>? pendingBytes;
  String? confirmed;
  bool marker = false;

  Map<String, Object?> snapshot() => {
    'active': active,
    'held': held,
    'pending': pendingBytes,
    'confirmed': confirmed,
    'marker': marker,
  };

  @override
  Future<SecretKey?> readActive(String userId) async =>
      marker && held != null ? SecretKey(held!) : null;

  @override
  Future<int?> readActiveVersion(String userId) async => marker ? 1 : null;

  @override
  Future<void> promote(
    String userId,
    int fromVersion,
    int toVersion,
    SecretKey key,
  ) async => throw StateError('a first root only');

  @override
  Future<SecretKey?> readHeld(String userId, int version) async =>
      held == null ? null : SecretKey(held!);

  @override
  Future<SecretKey?> readPending(String userId, int version) async =>
      pendingBytes == null ? null : SecretKey(pendingBytes!);

  @override
  Future<SecretKey> pending(String userId, int version) async {
    pendingBytes ??= await (await AesGcm.with256bits().newSecretKey())
        .extractBytes();
    return SecretKey(pendingBytes!);
  }

  @override
  Future<void> keepPending(String userId, int version, SecretKey key) async =>
      pendingBytes = await key.extractBytes();

  @override
  Future<void> keepOlder(String userId, int version, SecretKey key) async =>
      throw StateError('a first root only');

  @override
  Future<void> deletePending(String userId, int version) async =>
      pendingBytes = null;

  @override
  Future<void> activate(String userId, int version, SecretKey key) async {
    final bytes = await key.extractBytes();
    if (held != null && !sameBytes(held!, bytes)) {
      throw const SyncKeyUnavailableException();
    }
    held = bytes;
    marker = true;
  }

  @override
  Future<String?> readConfirmed(String userId, int version) async => confirmed;

  @override
  Future<void> writeConfirmed(String userId, int version, String check) async =>
      confirmed = check;

  /// The key set aside by [setAside] (L2-124).
  List<int>? aside;

  @override
  Future<List<int>> asideVersions(String userId) async =>
      aside == null ? [] : [1];

  @override
  Future<void> setAside(String userId, int version) async {
    final key = held;
    if (key == null) return;
    if (aside != null && !sameBytes(aside!, key)) {
      throw const SyncKeyUnavailableException();
    }
    aside = key;
    confirmed = null;
    marker = false;
    held = null;
  }
}

bool sameBytes(List<int> a, List<int> b) =>
    a.length == b.length &&
    Iterable<int>.generate(a.length).every((i) => a[i] == b[i]);
