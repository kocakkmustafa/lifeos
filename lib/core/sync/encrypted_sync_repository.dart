import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/sync/conflict_resolver.dart';

const String kEncryptedSyncTable = 'encrypted_sync_records';

/// Thrown when a fetched `encrypted_sync_records` row cannot be turned back
/// into a payload — missing/malformed columns, no key available for its
/// `key_version`, or the envelope itself fails to decrypt (wrong key,
/// tampered data, corrupted ciphertext). Callers pulling many rows should
/// catch this PER ROW and skip, not let one bad row abort the whole pull.
class EncryptedSyncRowException implements Exception {
  const EncryptedSyncRowException(this.message);

  final String message;

  @override
  String toString() => 'EncryptedSyncRowException: $message';
}

/// The non-payload columns of an `encrypted_sync_records` row.
class EncryptedSyncRecordMeta {
  const EncryptedSyncRecordMeta({
    required this.id,
    required this.userId,
    required this.recordType,
    required this.schemaVersion,
    required this.keyVersion,
    required this.deviceId,
    required this.updatedAt,
    required this.deletedAt,
  });

  final String id;
  final String userId;
  final String recordType;
  final int schemaVersion;
  final int keyVersion;
  final String deviceId;
  final DateTime updatedAt;
  final DateTime? deletedAt;
}

/// A successfully decrypted `encrypted_sync_records` row.
class DecryptedSyncRecord {
  const DecryptedSyncRecord({required this.meta, required this.payload});

  final EncryptedSyncRecordMeta meta;
  final Map<String, dynamic> payload;
}

/// Resolves the [SecretKey] for a given user + key version — normally
/// backed by [SyncKeyService.getKeyForVersion], injected rather than
/// called directly so this codec stays unit-testable without Secure
/// Storage.
typedef SyncKeyResolver =
    Future<SecretKey> Function(String userId, int keyVersion);

/// Pure encode/decode between [SyncEnvelope] and the exact column shape of
/// `public.encrypted_sync_records` (roadmap §6.2). Deliberately has no
/// Supabase/network dependency — [EncryptedSyncRepository] is the thin I/O
/// layer around this; this class is what's actually worth unit-testing
/// (the codebase's established pattern: pure compute is unit-tested here,
/// the Supabase-calling glue is exercised by integration_test/, matching
/// how sync_service.dart itself has no unit tests today).
class EncryptedSyncRowCodec {
  /// Encrypts [payload] under [key] and returns the exact row to
  /// upsert into `encrypted_sync_records`.
  static Future<Map<String, dynamic>> toRow({
    required Map<String, dynamic> payload,
    required SecretKey key,
    required SyncRecordContext context,
    required String deviceId,
  }) async {
    final envelope = await SyncEnvelope.encrypt(
      payload: payload,
      key: key,
      context: context,
    );
    return {
      'id': context.id,
      'user_id': context.userId,
      'record_type': context.recordType,
      'schema_version': context.schemaVersion,
      'key_version': context.keyVersion,
      'nonce_b64': envelope.nonceB64,
      'ciphertext_b64': envelope.ciphertextB64,
      'content_hash': envelope.contentHash,
      'device_id': deviceId,
      'updated_at': context.updatedAt.toUtc().toIso8601String(),
    };
  }

  /// Decrypts a fetched `encrypted_sync_records` [row] back to its
  /// payload and metadata. [keyResolver] is asked for the key matching
  /// the row's OWN `key_version` — never a fixed/current one — so rows
  /// written under a since-rotated key version still decrypt correctly.
  static Future<DecryptedSyncRecord> fromRow({
    required Map<String, dynamic> row,
    required SyncKeyResolver keyResolver,
  }) async {
    final String id;
    final String userId;
    final String recordType;
    final int schemaVersion;
    final int keyVersion;
    final String deviceId;
    final DateTime updatedAt;
    final DateTime? deletedAt;
    final String nonceB64;
    final String ciphertextB64;
    final String contentHash;
    try {
      id = row['id'] as String;
      userId = row['user_id'] as String;
      recordType = row['record_type'] as String;
      schemaVersion = row['schema_version'] as int;
      keyVersion = row['key_version'] as int;
      deviceId = row['device_id'] as String;
      updatedAt = DateTime.parse(row['updated_at'] as String).toUtc();
      final deletedAtRaw = row['deleted_at'] as String?;
      deletedAt = deletedAtRaw == null
          ? null
          : DateTime.parse(deletedAtRaw).toUtc();
      nonceB64 = row['nonce_b64'] as String;
      ciphertextB64 = row['ciphertext_b64'] as String;
      contentHash = row['content_hash'] as String;
    } catch (e) {
      throw EncryptedSyncRowException(
        'malformed row: missing/wrong-typed column ($e)',
      );
    }

    final SecretKey key;
    try {
      key = await keyResolver(userId, keyVersion);
    } catch (e) {
      throw EncryptedSyncRowException(
        'no key available for user $userId key_version $keyVersion: $e',
      );
    }

    final context = SyncRecordContext(
      userId: userId,
      recordType: recordType,
      id: id,
      schemaVersion: schemaVersion,
      keyVersion: keyVersion,
      updatedAt: updatedAt,
    );
    final envelope = SyncEnvelope(
      nonceB64: nonceB64,
      ciphertextB64: ciphertextB64,
      contentHash: contentHash,
    );

    final Map<String, dynamic> payload;
    try {
      payload = await envelope.decrypt(key: key, context: context);
    } on SyncEnvelopeException catch (e) {
      throw EncryptedSyncRowException(
        'row $id failed to decrypt: ${e.message}',
      );
    }

    return DecryptedSyncRecord(
      meta: EncryptedSyncRecordMeta(
        id: id,
        userId: userId,
        recordType: recordType,
        schemaVersion: schemaVersion,
        keyVersion: keyVersion,
        deviceId: deviceId,
        updatedAt: updatedAt,
        deletedAt: deletedAt,
      ),
      payload: payload,
    );
  }
}

/// Result of [EncryptedSyncRepository.pullSince] — successfully decrypted
/// records plus a count of rows that failed and were skipped, so a caller
/// can log/surface that without the failures aborting the whole pull.
class EncryptedSyncPullResult {
  const EncryptedSyncPullResult({
    required this.records,
    required this.failedRowIds,
  });

  final List<DecryptedSyncRecord> records;
  final List<String> failedRowIds;

  int get maxSeenUpdatedAtEpochMs => records.fold(
    0,
    (max, r) => r.meta.updatedAt.millisecondsSinceEpoch > max
        ? r.meta.updatedAt.millisecondsSinceEpoch
        : max,
  );
}

/// The authenticated, plaintext ordering inputs for one encrypted row.
///
/// Ciphertext arrival order is deliberately absent. Every device compares
/// the same three values in the same order, so swapping local and remote
/// reverses the answer instead of making both devices keep their own row.
class EncryptedSyncVersion {
  const EncryptedSyncVersion({
    required this.updatedAt,
    required this.deviceId,
    required this.payload,
  });

  final DateTime updatedAt;
  final String deviceId;
  final Map<String, dynamic> payload;
}

int _comparisonSign(int value) => value == 0 ? 0 : (value > 0 ? 1 : -1);

/// Returns a positive value when [candidate] wins, a negative value when
/// [current] wins, and zero when both versions are semantically identical.
int compareEncryptedSyncVersions(
  EncryptedSyncVersion candidate,
  EncryptedSyncVersion current,
) {
  final byTime = candidate.updatedAt.toUtc().compareTo(
    current.updatedAt.toUtc(),
  );
  if (byTime != 0) return _comparisonSign(byTime);

  final byDevice = candidate.deviceId.compareTo(current.deviceId);
  if (byDevice != 0) return _comparisonSign(byDevice);

  return _comparisonSign(
    syncContentKeyFromMap(
      candidate.payload,
    ).compareTo(syncContentKeyFromMap(current.payload)),
  );
}

/// A row plus the already-authenticated version used to order it.
class EncryptedSyncCandidate {
  const EncryptedSyncCandidate({required this.row, required this.version});

  final Map<String, dynamic> row;
  final EncryptedSyncVersion version;
}

/// Produces the exact PostgREST UPDATE payload for a CAS replacement.
///
/// PostgreSQL leaves omitted columns unchanged. A live row replacing a
/// tombstone must therefore send `deleted_at: null` explicitly; otherwise the
/// old deletion marker survives and later pulls reject the live row. A
/// tombstone candidate already carries its authored timestamp, which this
/// copy preserves unchanged.
@visibleForTesting
Map<String, dynamic> encryptedSyncReplacementUpdateRow(
  EncryptedSyncCandidate replacement,
) => <String, dynamic>{
  ...replacement.row,
  'deleted_at': replacement.row['deleted_at'],
};

/// Minimal compare-and-swap boundary. The production implementation uses
/// PostgREST; tests use an in-memory port to exercise real contention.
abstract interface class EncryptedSyncCasPort {
  Future<EncryptedSyncCandidate?> readCurrent(EncryptedSyncCandidate candidate);

  Future<bool> insertIfAbsent(EncryptedSyncCandidate candidate);

  Future<bool> replaceIfUnchanged({
    required EncryptedSyncCandidate observed,
    required EncryptedSyncCandidate replacement,
  });
}

enum EncryptedSyncWriteOutcome { inserted, replaced, unchanged, skipped }

class EncryptedSyncContentionException implements Exception {
  const EncryptedSyncContentionException(this.message);

  final String message;

  @override
  String toString() => 'EncryptedSyncContentionException: $message';
}

/// Bounded optimistic writer. A lost insert/update race is reread and
/// re-compared; it is never reported as success without owning the CAS.
class EncryptedSyncConvergentWriter {
  const EncryptedSyncConvergentWriter(this._port, {this.maxAttempts = 4})
    : assert(maxAttempts > 0);

  final EncryptedSyncCasPort _port;
  final int maxAttempts;

  Future<EncryptedSyncWriteOutcome> write(
    EncryptedSyncCandidate candidate,
  ) async {
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final current = await _port.readCurrent(candidate);
      if (current == null) {
        if (await _port.insertIfAbsent(candidate)) {
          return EncryptedSyncWriteOutcome.inserted;
        }
        continue;
      }

      final comparison = compareEncryptedSyncVersions(
        candidate.version,
        current.version,
      );
      if (comparison < 0) {
        return EncryptedSyncWriteOutcome.skipped;
      }
      if (comparison == 0) return EncryptedSyncWriteOutcome.unchanged;

      if (await _port.replaceIfUnchanged(
        observed: current,
        replacement: candidate,
      )) {
        return EncryptedSyncWriteOutcome.replaced;
      }
    }

    throw EncryptedSyncContentionException(
      'could not converge encrypted row ${candidate.row['id']} after '
      '$maxAttempts attempts',
    );
  }
}

/// Thin Supabase I/O around [EncryptedSyncRowCodec] — the only class in
/// this file that talks to the network. Not unit-tested directly (see
/// [EncryptedSyncRowCodec]'s doc comment for why); exercised by
/// integration_test/cross_domain_test.dart per the roadmap's own kabul
/// komutu, the same way sync_service.dart's plaintext path already is.
class EncryptedSyncRepository {
  const EncryptedSyncRepository(this._client, {this.checkCurrent});

  final SupabaseClient _client;
  final void Function()? checkCurrent;

  Future<EncryptedSyncWriteOutcome> upsertRecord({
    required Map<String, dynamic> payload,
    required SecretKey key,
    required SyncRecordContext context,
    required String deviceId,
    DateTime? deletedAt,
    SyncKeyResolver? keyResolver,
  }) async {
    checkCurrent?.call();
    final row = await EncryptedSyncRowCodec.toRow(
      payload: payload,
      key: key,
      context: context,
      deviceId: deviceId,
    );
    checkCurrent?.call();
    if (deletedAt != null) {
      row['deleted_at'] = deletedAt.toUtc().toIso8601String();
    }
    final candidate = EncryptedSyncCandidate(
      row: row,
      version: EncryptedSyncVersion(
        updatedAt: context.updatedAt,
        deviceId: deviceId,
        payload: payload,
      ),
    );
    final resolver =
        keyResolver ??
        (String userId, int version) async {
          if (version != context.keyVersion) {
            throw EncryptedSyncRowException(
              'no resolver for previous key version $version',
            );
          }
          return key;
        };
    return EncryptedSyncConvergentWriter(
      _SupabaseEncryptedSyncCasPort(_client, resolver, checkCurrent),
    ).write(candidate);
  }

  /// Pulls every row for [userId] updated after [since], decrypting each
  /// via [keyResolver]. A row that fails to decrypt (wrong/missing key,
  /// tampered or corrupted envelope, malformed columns) is skipped and
  /// its id recorded in [EncryptedSyncPullResult.failedRowIds] — it does
  /// NOT abort the pull of the other rows.
  Future<EncryptedSyncPullResult> pullSince({
    required String userId,
    required DateTime since,
    required SyncKeyResolver keyResolver,
  }) async {
    checkCurrent?.call();
    final rows = await _client
        .from(kEncryptedSyncTable)
        .select()
        .eq('user_id', userId)
        .gt('updated_at', since.toUtc().toIso8601String());
    checkCurrent?.call();

    final records = <DecryptedSyncRecord>[];
    final failedRowIds = <String>[];
    for (final raw in rows) {
      checkCurrent?.call();
      final row = Map<String, dynamic>.from(raw as Map);
      try {
        records.add(
          await EncryptedSyncRowCodec.fromRow(
            row: row,
            keyResolver: keyResolver,
          ),
        );
        checkCurrent?.call();
      } on EncryptedSyncRowException catch (e) {
        // A key resolver may wrap cancellation as a row error. Do not turn an
        // expired operation into a partial-success pull or continue its rows.
        checkCurrent?.call();
        failedRowIds.add(row['id']?.toString() ?? '<unknown>');
        if (kDebugMode) {
          debugPrint('[EncryptedSync] skipped undecryptable row: $e');
        }
      }
    }
    return EncryptedSyncPullResult(
      records: records,
      failedRowIds: failedRowIds,
    );
  }
}

class _SupabaseEncryptedSyncCasPort implements EncryptedSyncCasPort {
  const _SupabaseEncryptedSyncCasPort(
    this._client,
    this._keyResolver,
    this._checkCurrent,
  );

  final SupabaseClient _client;
  final SyncKeyResolver _keyResolver;
  final void Function()? _checkCurrent;

  @override
  Future<EncryptedSyncCandidate?> readCurrent(
    EncryptedSyncCandidate candidate,
  ) async {
    _checkCurrent?.call();
    final raw = await _client
        .from(kEncryptedSyncTable)
        .select()
        .eq('user_id', candidate.row['user_id'] as String)
        .eq('id', candidate.row['id'] as String)
        .maybeSingle();
    _checkCurrent?.call();
    if (raw == null) return null;

    final row = Map<String, dynamic>.from(raw);
    final decrypted = await EncryptedSyncRowCodec.fromRow(
      row: row,
      keyResolver: _keyResolver,
    );
    _checkCurrent?.call();
    return EncryptedSyncCandidate(
      row: row,
      version: EncryptedSyncVersion(
        updatedAt: decrypted.meta.updatedAt,
        deviceId: decrypted.meta.deviceId,
        payload: decrypted.payload,
      ),
    );
  }

  @override
  Future<bool> insertIfAbsent(EncryptedSyncCandidate candidate) async {
    try {
      _checkCurrent?.call();
      await _client.from(kEncryptedSyncTable).insert(candidate.row);
      _checkCurrent?.call();
      return true;
    } on PostgrestException catch (error) {
      _checkCurrent?.call();
      if (error.code == '23505') return false;
      rethrow;
    }
  }

  @override
  Future<bool> replaceIfUnchanged({
    required EncryptedSyncCandidate observed,
    required EncryptedSyncCandidate replacement,
  }) async {
    _checkCurrent?.call();
    final rows = await _client
        .from(kEncryptedSyncTable)
        .update(encryptedSyncReplacementUpdateRow(replacement))
        .eq('user_id', observed.row['user_id'] as String)
        .eq('id', observed.row['id'] as String)
        .eq('updated_at', observed.row['updated_at'] as String)
        .eq('device_id', observed.row['device_id'] as String)
        .eq('content_hash', observed.row['content_hash'] as String)
        .select('id');
    _checkCurrent?.call();
    return rows.isNotEmpty;
  }
}
