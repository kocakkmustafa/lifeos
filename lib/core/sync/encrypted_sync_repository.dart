import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/sync/conflict_resolver.dart';
import 'package:lifeos/core/sync/record_sync_switch.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';

const String kEncryptedSyncTable = 'encrypted_sync_records';

/// The longest wait for one answer. Without it a connection that hangs would
/// hold the run, and every later one, for good. A write that is stored after
/// all is found by the next run: it reads before it writes.
const _requestTimeout = Duration(seconds: 15);

/// The same for one write of many new rows: up to four times as many bytes as
/// the largest single record, so the line may be as slow as for that one.
const _bulkTimeout = Duration(seconds: 60);

/// Thrown when a fetched `encrypted_sync_records` row cannot be turned back
/// into a payload — missing/malformed columns, no key available for its
/// `key_version`, or the envelope itself fails to decrypt (wrong key,
/// tampered data, corrupted ciphertext). Callers pulling many rows should
/// catch this PER ROW and skip, not let one bad row abort the whole pull.
class EncryptedSyncRowException implements Exception {
  const EncryptedSyncRowException(
    this.message, {
    this.refusal = SyncRefusal.tryAgain,
  });

  final String message;

  /// L2-127: which answer the refusal asks for. Never a reason to delete or
  /// overwrite a local record.
  final SyncRefusal refusal;

  @override
  String toString() => 'EncryptedSyncRowException: $message';
}

/// Invalid ordering cannot be skipped like an undecryptable payload: without
/// strictly advancing numbers, the caller cannot know that the pull is
/// complete.
class EncryptedSyncPageException implements Exception {
  const EncryptedSyncPageException(
    this.message, {
    this.refusal = SyncRefusal.tryAgain,
  });

  final String message;

  /// L2-127: [SyncRefusal.notYours] when the server gave a row of another
  /// account; the pull stops and applies nothing of that page.
  final SyncRefusal refusal;

  @override
  String toString() => 'EncryptedSyncPageException: $message';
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
    this.change,
  });

  final String id;
  final String userId;
  final String recordType;
  final int schemaVersion;
  final int keyVersion;
  final String deviceId;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  /// The server's number of this change (`change_seq`), where it was read.
  final int? change;
}

/// A successfully decrypted `encrypted_sync_records` row.
class DecryptedSyncRecord {
  const DecryptedSyncRecord({
    required this.meta,
    required this.payload,
    this.refusal,
  });

  final EncryptedSyncRecordMeta meta;
  final Map<String, dynamic> payload;

  /// L2-127: set when the record opened but this app must not apply it.
  final SyncRefusal? refusal;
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
/// layer around this. Codec tests cover the envelope contract; repository
/// tests separately capture pagination requests with a fake HTTP transport.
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
    // Opened: the key is the right one. Whether this app may apply it is a
    // second question (L2-127), answered by [read].
    final refusal =
        SyncRecordFormat.classify(
          recordType: recordType,
          schemaVersion: schemaVersion,
        ) ??
        (payload['id'] == id ? null : SyncRefusal.tryAgain);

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
        change: row['change_seq'] is int ? row['change_seq'] as int : null,
      ),
      payload: payload,
      refusal: refusal,
    );
  }

  /// [fromRow] for a reader that applies or compares the record: a record
  /// this app must not apply (newer kind or format, payload of another record)
  /// is thrown as [EncryptedSyncRowException] with its [SyncRefusal].
  static Future<DecryptedSyncRecord> read({
    required Map<String, dynamic> row,
    required SyncKeyResolver keyResolver,
  }) async {
    final record = await fromRow(row: row, keyResolver: keyResolver);
    final refusal = record.refusal;
    if (refusal == null) return record;
    throw EncryptedSyncRowException(
      'row ${record.meta.id} is not applied here '
      '(${record.meta.recordType}/${record.meta.schemaVersion})',
      refusal: refusal,
    );
  }
}

/// One page of a pull and the server's number of its last row. Once the page is
/// applied, a pull that starts after [lastChange] goes on where it ended.
class EncryptedSyncPage {
  const EncryptedSyncPage({
    required this.records,
    required this.failedRowIds,
    required this.lastChange,
    this.newerFormat = const {},
    this.firstRefused,
  });

  final List<DecryptedSyncRecord> records;

  /// Rows that could not be read now; the next pull reads them again.
  final List<String> failedRowIds;
  final int lastChange;

  /// L2-132: rows of a newer app, id to kind. No fault: they stay on the
  /// server until this app is updated.
  final Map<String, String> newerFormat;

  /// The server's number of the first row of this page that was not taken in.
  final int? firstRefused;

  /// The newest time an author wrote on this page, at least [floor] (ms).
  int newestAuthoredAt(int floor) => records.fold(floor, (newest, r) {
    final at = r.meta.updatedAt.millisecondsSinceEpoch;
    return at > newest ? at : newest;
  });
}

/// Result of an encrypted pull — successfully decrypted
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
  const EncryptedSyncCandidate({
    required this.row,
    required this.version,
    this.newerFormat = false,
  });

  final Map<String, dynamic> row;
  final EncryptedSyncVersion version;

  /// L2-127: the row was written in a kind or format this app refuses as
  /// [SyncRefusal.updateApp]; [version] is then not read and never compared.
  final bool newerFormat;
}

/// Whether [current] on the server is of a newer format than [candidate]:
/// an older app must never replace it, whatever the times say.
bool encryptedSyncNewerOnServer(
  EncryptedSyncCandidate candidate,
  EncryptedSyncCandidate current,
) {
  if (current.newerFormat) return true;
  final mine = candidate.row['schema_version'];
  final theirs = current.row['schema_version'];
  return mine is int && theirs is int && theirs > mine;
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

  /// [onNewerFormat]: called when the write is skipped because the server holds
  /// the record in a format of a newer app, not because another version is
  /// later. No pull changes that, only an update of the app.
  /// [beforeReplace]: called with the version that is about to be replaced; when
  /// it throws, nothing is written.
  /// [isSameVersion]: whether the server's version is this one in another form
  /// (BareDeletion); then it stays.
  Future<EncryptedSyncWriteOutcome> write(
    EncryptedSyncCandidate candidate, {
    bool Function(EncryptedSyncCandidate there)? isSameVersion,
    void Function()? onNewerFormat,
    Future<void> Function(EncryptedSyncCandidate there)? beforeReplace,
  }) async {
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final current = await _port.readCurrent(candidate);
      if (current == null) {
        if (await _port.insertIfAbsent(candidate)) {
          return EncryptedSyncWriteOutcome.inserted;
        }
        continue;
      }

      if (encryptedSyncNewerOnServer(candidate, current)) {
        onNewerFormat?.call();
        return EncryptedSyncWriteOutcome.skipped;
      }
      if (isSameVersion?.call(current) ?? false) {
        return EncryptedSyncWriteOutcome.unchanged;
      }
      final comparison = compareEncryptedSyncVersions(
        candidate.version,
        current.version,
      );
      if (comparison < 0) {
        return EncryptedSyncWriteOutcome.skipped;
      }
      if (comparison == 0) return EncryptedSyncWriteOutcome.unchanged;

      await beforeReplace?.call(current);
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

/// One record for [EncryptedSyncRepository.insertMissing].
class EncryptedSyncNewRecord {
  const EncryptedSyncNewRecord({
    required this.payload,
    required this.context,
    required this.deviceId,
    this.deletedAt,
  });

  final Map<String, dynamic> payload;
  final SyncRecordContext context;
  final String deviceId;
  final DateTime? deletedAt;
}

/// Thin Supabase I/O around [EncryptedSyncRowCodec]. Repository tests capture
/// HTTP with a fake transport; they do not establish live Supabase acceptance.
class EncryptedSyncRepository {
  const EncryptedSyncRepository(this._client, {this.checkCurrent});

  final SupabaseClient _client;
  final void Function()? checkCurrent;
  static const _pullPageSize = 200;
  static const _idPageSize = 1000;

  /// The most rows of one write of new rows ([insertMissing]).
  static const maxBulkRows = 200;

  Future<EncryptedSyncWriteOutcome> upsertRecord({
    required Map<String, dynamic> payload,
    required SecretKey key,
    required SyncRecordContext context,
    required String deviceId,
    DateTime? deletedAt,
    SyncKeyResolver? keyResolver,
    void Function()? onNewerFormat,
    bool Function(EncryptedSyncCandidate there)? isSameVersion,
    Future<void> Function(EncryptedSyncCandidate there)? beforeReplace,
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
    ).write(
      candidate,
      onNewerFormat: onNewerFormat,
      isSameVersion: isSameVersion,
      beforeReplace: beforeReplace,
    );
  }

  /// Stores in one write the records of [records] the server has no row for,
  /// and answers with their ids. The server leaves a row it has as it is; its id
  /// is missing in the answer, and that says nothing about its version: the
  /// caller has to look ([upsertRecord]). The write is stored whole or not at
  /// all, so a refusal of one row refuses all of them.
  Future<Set<String>> insertMissing(
    List<EncryptedSyncNewRecord> records, {
    required SecretKey key,
    Map<String, int>? changes,
  }) async {
    assert(records.length <= maxBulkRows);
    final rows = <Map<String, dynamic>>[];
    for (final record in records) {
      checkCurrent?.call();
      rows.add({
        ...await EncryptedSyncRowCodec.toRow(
          payload: record.payload,
          key: key,
          context: record.context,
          deviceId: record.deviceId,
        ),
        // In every row: one write names the same columns for all.
        'deleted_at': record.deletedAt?.toUtc().toIso8601String(),
      });
    }
    checkCurrent?.call();
    final stored = await _client
        .from(kEncryptedSyncTable)
        .upsert(rows, onConflict: 'user_id,id', ignoreDuplicates: true)
        .select(changes == null ? 'id' : 'id,change_seq')
        .timeout(_bulkTimeout);
    checkCurrent?.call();
    for (final row in stored) {
      if (row case {'id': final String id, 'change_seq': final int change}) {
        changes?[id] = change;
      }
    }
    final answered = {for (final row in stored) row['id']};
    return {
      for (final record in records)
        if (answered.contains(record.context.id)) record.context.id,
    };
  }

  /// [pages] from the first change on, in one result.
  Future<EncryptedSyncPullResult> pullAll({
    required String userId,
    required SyncKeyResolver keyResolver,
  }) async {
    final records = <DecryptedSyncRecord>[];
    final failedRowIds = <String>[];
    await for (final page in pages(userId: userId, keyResolver: keyResolver)) {
      records.addAll(page.records);
      failedRowIds.addAll(page.failedRowIds);
    }
    return EncryptedSyncPullResult(
      records: records,
      failedRowIds: failedRowIds,
    );
  }

  /// The user's rows in the order in which the server stored their last change
  /// (`change_seq`), never by a time a device wrote. A row that changes while
  /// this reads moves behind the reader's place to the end and comes again in
  /// its new version; no version comes twice.
  ///
  /// A row that fails to decrypt (wrong/missing key, tampered or corrupted
  /// envelope, malformed columns) is skipped and its id recorded in
  /// [EncryptedSyncPage.failedRowIds] — it does NOT abort the pull of the other
  /// rows; one of a newer app is named in [EncryptedSyncPage.newerFormat]. Missing or non-increasing numbers instead throw
  /// [EncryptedSyncPageException], because completeness cannot be established
  /// by skipping them. There is no other end than the last row: each page has
  /// to bring higher numbers, so a server that repeats itself ends the pull.
  Stream<EncryptedSyncPage> pages({
    required String userId,
    required SyncKeyResolver keyResolver,
    int after = 0,
  }) async* {
    var lastChange = after;
    while (true) {
      checkCurrent?.call();
      // change_seq is unique within one account. A server may cap below our
      // requested limit, so only an empty page proves exhaustion.
      var query = _client
          .from(kEncryptedSyncTable)
          .select()
          .eq('user_id', userId)
          .gt('change_seq', lastChange);
      // L2-132: rows of the record store have a reader of their own.
      if (RecordSyncSwitch.isOn) {
        query = query.lt('schema_version', SyncRecordFormat.recordFormat);
      }
      final rows = await query
          .order('change_seq', ascending: true)
          .limit(_pullPageSize)
          .timeout(_requestTimeout);
      checkCurrent?.call();
      if (rows.isEmpty) return;
      final records = <DecryptedSyncRecord>[];
      final failedRowIds = <String>[];
      final newerFormat = <String, String>{};
      int? firstRefused;

      for (final raw in rows) {
        checkCurrent?.call();
        final row = Map<String, dynamic>.from(raw as Map);
        if (row['user_id'] != userId) {
          throw const EncryptedSyncPageException(
            'unexpected encrypted sync row owner',
            refusal: SyncRefusal.notYours,
          );
        }
        final id = row['id'];
        final change = row['change_seq'];
        if (id is! String ||
            id.trim().isEmpty ||
            change is! int ||
            change <= lastChange) {
          throw const EncryptedSyncPageException(
            'missing or non-advancing encrypted sync row number',
          );
        }
        // Even an undecryptable row must advance the pagination cursor.
        lastChange = change;
        try {
          final record = await EncryptedSyncRowCodec.read(
            row: row,
            keyResolver: keyResolver,
          );
          checkCurrent?.call();
          records.add(record);
        } on EncryptedSyncRowException catch (e) {
          // A key resolver may wrap cancellation as a row error. Do not turn an
          // expired operation into a partial-success pull or continue its rows.
          checkCurrent?.call();
          firstRefused ??= change;
          if (e.refusal == SyncRefusal.updateApp) {
            newerFormat[id] = '${row['record_type']}';
          } else {
            failedRowIds.add(id);
          }
          if (kDebugMode) {
            debugPrint('[EncryptedSync] skipped undecryptable row: $e');
          }
        }
      }
      yield EncryptedSyncPage(
        records: records,
        failedRowIds: failedRowIds,
        lastChange: lastChange,
        newerFormat: newerFormat,
        firstRefused: firstRefused,
      );
    }
  }

  /// Every record id the server holds for [userId], without the contents. A
  /// pull that went on in the middle needs it: "not on the server" may only be
  /// said about the whole set. Each page has to bring higher ids.
  Future<Set<String>> readIds(String userId) async {
    final ids = <String>{};
    String? lastId;
    while (true) {
      checkCurrent?.call();
      var query = _client
          .from(kEncryptedSyncTable)
          .select('id')
          .eq('user_id', userId);
      if (lastId != null) query = query.gt('id', lastId);
      final rows = await query
          .order('id', ascending: true)
          .limit(_idPageSize)
          .timeout(_requestTimeout);
      checkCurrent?.call();
      if (rows.isEmpty) return ids;
      for (final row in rows) {
        final id = row['id'];
        if (id is! String ||
            id.trim().isEmpty ||
            (lastId != null && id.compareTo(lastId) <= 0)) {
          throw const EncryptedSyncPageException(
            'missing or non-advancing encrypted sync row ID',
          );
        }
        ids.add(lastId = id);
      }
    }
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
    // A list, not maybeSingle(): that one replaces the code of a refusal by the
    // HTTP status, and the sender could not tell what was refused (L2-131).
    final rows = await _client
        .from(kEncryptedSyncTable)
        .select()
        .eq('user_id', candidate.row['user_id'] as String)
        .eq('id', candidate.row['id'] as String)
        .limit(1)
        .timeout(_requestTimeout);
    _checkCurrent?.call();
    if (rows.isEmpty) return null;

    final row = Map<String, dynamic>.from(rows.first);
    // Before any key is asked for: keys of an account that used this phone
    // earlier may still be on it.
    if (row['user_id'] != candidate.row['user_id']) {
      throw const EncryptedSyncPageException(
        'read before a write gave a row of another account',
        refusal: SyncRefusal.notYours,
      );
    }
    if (row['id'] != candidate.row['id']) {
      throw const EncryptedSyncRowException('another row than asked for');
    }
    final DecryptedSyncRecord decrypted;
    try {
      decrypted = await EncryptedSyncRowCodec.read(
        row: row,
        keyResolver: _keyResolver,
      );
    } on EncryptedSyncRowException catch (e) {
      if (e.refusal != SyncRefusal.updateApp) rethrow;
      _checkCurrent?.call();
      return EncryptedSyncCandidate(
        row: row,
        version: candidate.version,
        newerFormat: true,
      );
    }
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
      await _client
          .from(kEncryptedSyncTable)
          .insert(candidate.row)
          .timeout(_requestTimeout);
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
    // The server numbers the versions: a write names the one after the version
    // it has read, and only one write can get that number.
    final revision = observed.row['revision'];
    if (revision is! int) {
      throw const EncryptedSyncRowException('row without a server version');
    }
    try {
      final rows = await _client
          .from(kEncryptedSyncTable)
          .update({
            ...encryptedSyncReplacementUpdateRow(replacement),
            'revision': revision + 1,
          })
          .eq('user_id', observed.row['user_id'] as String)
          .eq('id', observed.row['id'] as String)
          .eq('revision', revision)
          .eq('updated_at', observed.row['updated_at'] as String)
          .eq('device_id', observed.row['device_id'] as String)
          .eq('content_hash', observed.row['content_hash'] as String)
          .select('id')
          .timeout(_requestTimeout);
      _checkCurrent?.call();
      return rows.isNotEmpty;
    } on PostgrestException catch (error) {
      _checkCurrent?.call();
      if (error.code == 'PT409') return false;
      rethrow;
    }
  }
}
