import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/services/supabase_dtos.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';

/// Result of backfilling one plaintext table (`trackers` or
/// `tracker_entries`) into `encrypted_sync_records` for one user.
///
/// This class never implies plaintext was touched — backfill only reads
/// plaintext and writes encrypted; nothing in [SyncBackfillService] ever
/// issues a DELETE against `trackers`/`tracker_entries`. "Plaintext
/// revoke" is a deliberately separate, later roadmap stage (§6.2).
class BackfillReport {
  const BackfillReport({
    required this.recordType,
    required this.plaintextCount,
    required this.encryptedCount,
    required this.sampleVerifiedCount,
    required this.sampleAttemptedCount,
    required this.failedIds,
  });

  final String recordType;

  /// Rows found in the plaintext table for this user at backfill time.
  final int plaintextCount;

  /// Rows now present in encrypted_sync_records for this user+record_type
  /// (re-counted from the server AFTER writing, not just "how many we
  /// attempted" — catches partial failures a naive attempt-count would
  /// hide).
  final int encryptedCount;

  /// How many of the sampled rows, decrypted back from what was actually
  /// written, hashed to the SAME content_hash as their plaintext
  /// original — the roadmap's "sample decrypt" check.
  final int sampleVerifiedCount;
  final int sampleAttemptedCount;

  /// Ids that failed to encrypt/write. Never empty silently — every id
  /// here means that specific row's plaintext is UNCHANGED and still the
  /// only copy; retry is always safe (writes are upserts, keyed by id).
  final List<String> failedIds;

  bool get countsMatch => plaintextCount == encryptedCount;
  bool get sampleFullyVerified =>
      sampleAttemptedCount > 0 && sampleVerifiedCount == sampleAttemptedCount;

  /// True only if every row wrote successfully, the server-side count
  /// matches the plaintext count, and every sampled row round-tripped —
  /// the roadmap's three explicit checks (count, encrypt, sample decrypt)
  /// all passed. A batch can be RETRIED safely regardless (upsert-by-id),
  /// this just tells the caller whether it needs to.
  bool get succeeded =>
      failedIds.isEmpty &&
      countsMatch &&
      (sampleAttemptedCount == 0 || sampleFullyVerified);

  @override
  String toString() =>
      'BackfillReport($recordType: plaintext=$plaintextCount encrypted=$encryptedCount '
      'sample=$sampleVerifiedCount/$sampleAttemptedCount failed=${failedIds.length})';
}

/// Client-side backfill of existing plaintext `trackers`/`tracker_entries`
/// rows into `encrypted_sync_records` — roadmap §6.2/§9's "client
/// encrypt/backfill → checksum/sample decrypt" migration stage. Runs on
/// the client because that's the only place the root key ever exists;
/// the server never sees plaintext payloads, only what this class
/// uploads already encrypted.
///
/// Not wired into any automatic trigger yet (no UI/cron calls this) —
/// same "built but not activated" status as the rest of the P0-02
/// encrypted-sync mechanism (EncryptedSyncFlags defaults off, nothing
/// calls setEnabled(true)). Intended future call site: whatever flow
/// eventually turns EncryptedSyncFlags on for a user should run this
/// first, so pre-existing data is present in encrypted_sync_records
/// before dual-read/write depends on it.
class SyncBackfillService {
  const SyncBackfillService(this._client);

  final SupabaseClient _client;

  Future<BackfillReport> backfillTrackers({
    required String userId,
    required String deviceId,
    required SecretKey key,
    int sampleVerifyCount = 5,
  }) {
    return _backfillTable(
      userId: userId,
      deviceId: deviceId,
      key: key,
      plaintextTable: 'trackers',
      recordType: 'tracker',
      toPayloadAndMeta: (row) {
        final local = TrackerDto.fromRow(row).toLocal();
        return (local.toMap(), local.id, local.updatedAtEpochMs);
      },
      sampleVerifyCount: sampleVerifyCount,
    );
  }

  Future<BackfillReport> backfillTrackerEntries({
    required String userId,
    required String deviceId,
    required SecretKey key,
    int sampleVerifyCount = 5,
  }) {
    return _backfillTable(
      userId: userId,
      deviceId: deviceId,
      key: key,
      plaintextTable: 'tracker_entries',
      recordType: 'entry',
      toPayloadAndMeta: (row) {
        final local = TrackerEntryDto.fromRow(row).toLocal();
        return (local.toMap(), local.id, local.updatedAtEpochMs);
      },
      sampleVerifyCount: sampleVerifyCount,
    );
  }

  Future<BackfillReport> _backfillTable({
    required String userId,
    required String deviceId,
    required SecretKey key,
    required String plaintextTable,
    required String recordType,
    required (Map<String, dynamic>, String, int) Function(
      Map<String, dynamic> row,
    )
    toPayloadAndMeta,
    required int sampleVerifyCount,
  }) async {
    final plaintextRows = await _client
        .from(plaintextTable)
        .select()
        .eq('user_id', userId);
    final plaintextCount = (plaintextRows as List).length;

    final repo = EncryptedSyncRepository(_client);
    final writtenIds = <String>[];
    final failedIds = <String>[];
    final originalHashes = <String, String>{};

    for (final raw in plaintextRows) {
      final row = Map<String, dynamic>.from(raw as Map);
      try {
        final (payload, id, updatedAtEpochMs) = toPayloadAndMeta(row);
        final hash = SyncEnvelope.hashPayload(payload);
        await repo.upsertRecord(
          payload: payload,
          key: key,
          context: SyncRecordContext(
            userId: userId,
            recordType: recordType,
            id: id,
            schemaVersion: 1,
            keyVersion: SyncKeyService.currentKeyVersion,
            updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAtEpochMs),
          ),
          deviceId: deviceId,
        );
        writtenIds.add(id);
        originalHashes[id] = hash;
      } catch (e) {
        // This row's plaintext original is completely untouched — safe
        // to retry the whole backfill later, upserts are idempotent.
        final fallbackId = row['id']?.toString() ?? '<unknown>';
        failedIds.add(fallbackId);
        if (kDebugMode) {
          debugPrint('[Backfill] $recordType row $fallbackId failed: $e');
        }
      }
    }

    // Sample-decrypt: re-fetch what was ACTUALLY written (not the local
    // in-memory payload) and confirm it decrypts back to the same
    // content_hash — this is the check that would catch a corrupted
    // write, not just a failed one.
    final sampleIds = writtenIds.take(sampleVerifyCount).toList();
    var sampleVerified = 0;
    for (final id in sampleIds) {
      try {
        final fetched = await _client
            .from(kEncryptedSyncTable)
            .select()
            .eq('user_id', userId)
            .eq('id', id)
            .single();
        final decrypted = await EncryptedSyncRowCodec.fromRow(
          row: Map<String, dynamic>.from(fetched),
          keyResolver: (uid, version) async => key,
        );
        if (SyncEnvelope.hashPayload(decrypted.payload) == originalHashes[id]) {
          sampleVerified++;
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('[Backfill] sample verify failed for $id: $e');
        }
      }
    }

    final encryptedRows = await _client
        .from(kEncryptedSyncTable)
        .select('id')
        .eq('user_id', userId)
        .eq('record_type', recordType);
    final encryptedCount = (encryptedRows as List).length;

    return BackfillReport(
      recordType: recordType,
      plaintextCount: plaintextCount,
      encryptedCount: encryptedCount,
      sampleVerifiedCount: sampleVerified,
      sampleAttemptedCount: sampleIds.length,
      failedIds: failedIds,
    );
  }
}
