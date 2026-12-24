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
  Future<void> insertClaim({
    required String userId,
    required int keyVersion,
    required String keyCheck,
    required bool newRoot,
  }) async {
    await _step('insertClaim');
    inserts++;
    if (claim != null) throw const SyncRootClaimTaken();
    if (newRoot && (encryptedState || record != null)) {
      throw const SyncRootStateExists();
    }
    claim = keyCheck;
    origin = newRoot ? 'new' : 'kept';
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
}

bool sameBytes(List<int> a, List<int> b) =>
    a.length == b.length &&
    Iterable<int>.generate(a.length).every((i) => a[i] == b[i]);
