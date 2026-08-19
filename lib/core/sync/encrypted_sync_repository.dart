import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/crypto/sync_envelope.dart';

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
typedef SyncKeyResolver = Future<SecretKey> Function(String userId, int keyVersion);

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
      deletedAt = deletedAtRaw == null ? null : DateTime.parse(deletedAtRaw).toUtc();
      nonceB64 = row['nonce_b64'] as String;
      ciphertextB64 = row['ciphertext_b64'] as String;
      contentHash = row['content_hash'] as String;
    } catch (e) {
      throw EncryptedSyncRowException('malformed row: missing/wrong-typed column ($e)');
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
      throw EncryptedSyncRowException('row $id failed to decrypt: ${e.message}');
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

/// Thin Supabase I/O around [EncryptedSyncRowCodec] — the only class in
/// this file that talks to the network. Not unit-tested directly (see
/// [EncryptedSyncRowCodec]'s doc comment for why); exercised by
/// integration_test/cross_domain_test.dart per the roadmap's own kabul
/// komutu, the same way sync_service.dart's plaintext path already is.
class EncryptedSyncRepository {
  const EncryptedSyncRepository(this._client);

  final SupabaseClient _client;

  Future<void> upsertRecord({
    required Map<String, dynamic> payload,
    required SecretKey key,
    required SyncRecordContext context,
    required String deviceId,
  }) async {
    final row = await EncryptedSyncRowCodec.toRow(
      payload: payload,
      key: key,
      context: context,
      deviceId: deviceId,
    );
    await _client.from(kEncryptedSyncTable).upsert(row, onConflict: 'id');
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
    final rows = await _client
        .from(kEncryptedSyncTable)
        .select()
        .eq('user_id', userId)
        .gt('updated_at', since.toUtc().toIso8601String());

    final records = <DecryptedSyncRecord>[];
    final failedRowIds = <String>[];
    for (final raw in rows) {
      final row = Map<String, dynamic>.from(raw as Map);
      try {
        records.add(await EncryptedSyncRowCodec.fromRow(
          row: row,
          keyResolver: keyResolver,
        ));
      } on EncryptedSyncRowException catch (e) {
        failedRowIds.add(row['id']?.toString() ?? '<unknown>');
        if (kDebugMode) {
          debugPrint('[EncryptedSync] skipped undecryptable row: $e');
        }
      }
    }
    return EncryptedSyncPullResult(records: records, failedRowIds: failedRowIds);
  }
}
