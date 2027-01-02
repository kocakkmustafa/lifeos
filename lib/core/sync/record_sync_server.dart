/// L2-132: the rows of records on the server. Only sealed content goes there
/// and comes back; which rows a run asks for is `record_sync_engine.dart`'s.
library;

import 'package:cryptography/cryptography.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/record_seal.dart';
import 'package:lifeos/core/sync/record_sync_session.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:lifeos/data/repositories/record_sync_store.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';

typedef SealedRow = Map<String, dynamic>;

final class RecordSyncServer {
  RecordSyncServer({
    required this.client,
    required this.userId,
    required this.keyResolver,
    required this.checkCurrent,
  });

  final SupabaseClient client;
  final String userId;
  final SyncKeyResolver keyResolver;
  final void Function() checkCurrent;

  static const _timeout = Duration(seconds: 15);
  static const pageSize = 200;
  static const _headSize = 1000;

  /// The lowest format of a record. Rows below it are trackers, which another
  /// reader takes; the format stands in a column the server can filter by.
  static const int _below = SyncRecordFormat.recordFormat - 1;

  PostgrestFilterBuilder<List<Map<String, dynamic>>> _rows([String? columns]) {
    checkCurrent();
    return client
        .from(kEncryptedSyncTable)
        .select(columns ?? '*')
        .eq('user_id', userId)
        .gt('schema_version', _below);
  }

  /// The next rows after the change [after], in the order the server stored
  /// them; none: that was all.
  Future<List<SealedRow>> page(int after) async {
    final rows = await _rows()
        .gt('change_seq', after)
        .order('change_seq', ascending: true)
        .limit(pageSize)
        .timeout(_timeout);
    checkCurrent();
    var last = after;
    for (final row in rows) {
      _check(row);
      final change = row['change_seq'];
      if (change is! int || change <= last) {
        throw const EncryptedSyncPageException('record rows out of order');
      }
      last = change;
    }
    return rows;
  }

  Future<List<SealedRow>> byIds(List<String> ids) async {
    final rows = await _rows().inFilter('id', ids).timeout(_timeout);
    checkCurrent();
    return rows..forEach(_check);
  }

  static ServerVersion versionOf(SealedRow row) =>
      (revision: row['revision'] as int, change: row['change_seq'] as int);

  /// Every id with its version, without the contents.
  Future<Map<String, ServerVersion>> versions() async {
    final out = <String, ServerVersion>{};
    String? last;
    while (true) {
      var query = _rows('id,user_id,revision,change_seq');
      if (last != null) query = query.gt('id', last);
      final rows = await query
          .order('id', ascending: true)
          .limit(_headSize)
          .timeout(_timeout);
      checkCurrent();
      if (rows.isEmpty) return out;
      for (final row in rows) {
        _check(row);
        final id = row['id'] as String;
        if (last != null && id.compareTo(last) <= 0) {
          throw const EncryptedSyncPageException('record ids out of order');
        }
        last = id;
        out[id] = versionOf(row);
      }
    }
  }

  void _check(SealedRow row) {
    if (row['user_id'] != userId) {
      throw const EncryptedSyncPageException(
        'unexpected encrypted sync row owner',
        refusal: SyncRefusal.notYours,
      );
    }
    final id = row['id'];
    if (id is! String ||
        id.isEmpty ||
        row['revision'] is! int ||
        row['change_seq'] is! int) {
      throw const EncryptedSyncPageException('record row without its version');
    }
  }

  /// Opens [row]. What cannot be read stays on the server as it is.
  Future<RemoteRecord> open(SealedRow row) async {
    final format = row['schema_version'];
    RemoteRecord record(RecordState? state, SyncRefusal? refusal) => (
      id: row['id'] as String,
      version: versionOf(row),
      format: format is int ? format : 0,
      state: state,
      refusal: refusal,
    );
    if (format is! int) return record(null, SyncRefusal.tryAgain);
    final type = '${row['record_type']}';
    final refused = SyncRecordFormat.classify(
      recordType: type,
      schemaVersion: format,
      records: true,
    );
    if (refused != null) return record(null, refused);
    final DecryptedSyncRecord opened;
    try {
      opened = await EncryptedSyncRowCodec.fromRow(
        row: row,
        keyResolver: keyResolver,
      );
    } on EncryptedSyncRowException {
      // A stopped run may look like a missing key.
      checkCurrent();
      return record(null, SyncRefusal.tryAgain);
    }
    checkCurrent();
    final read = RecordSeal.read(
      recordType: type,
      id: opened.meta.id,
      updatedAtMs: opened.meta.updatedAt.millisecondsSinceEpoch,
      deletedAtMs: opened.meta.deletedAt?.millisecondsSinceEpoch,
      deviceId: opened.meta.deviceId,
      sealed: opened.payload,
    );
    return record(read.state, read.refusal);
  }

  static EncryptedSyncNewRecord _sealed(
    RecordToSend what,
    String userId,
    int keyVersion,
  ) {
    final content = RecordSeal.write(what.state);
    final at = DateTime.fromMillisecondsSinceEpoch(what.state.at, isUtc: true);
    final deleted = what.state is DeletedRecord;
    return EncryptedSyncNewRecord(
      payload: content,
      deviceId: content['deviceId']! as String,
      deletedAt: deleted ? at : null,
      context: SyncRecordContext(
        userId: userId,
        recordType: deleted ? 'tombstone' : 'record',
        id: what.state.id,
        schemaVersion: what.format,
        keyVersion: keyVersion,
        updatedAt: at,
      ),
    );
  }

  /// Stores those of [all] the server has no row for and answers with their
  /// ids, each with the number of its change; their version is 1.
  Future<Map<String, int?>> insert(
    List<RecordToSend> all, {
    required SecretKey key,
    required int keyVersion,
  }) async {
    final changes = <String, int>{};
    final stored =
        await EncryptedSyncRepository(
          client,
          checkCurrent: checkCurrent,
        ).insertMissing(
          [for (final what in all) _sealed(what, userId, keyVersion)],
          key: key,
          changes: changes,
        );
    return {for (final id in stored) id: changes[id]};
  }

  /// Stores [what] when the row still is the one it was weighed against, and
  /// answers with its new version; null: it is another one.
  Future<ServerVersion?> replace(
    RecordToSend what, {
    required SecretKey key,
    required int keyVersion,
  }) async {
    final record = _sealed(what, userId, keyVersion);
    final row = await EncryptedSyncRowCodec.toRow(
      payload: record.payload,
      key: key,
      context: record.context,
      deviceId: record.deviceId,
    );
    checkCurrent();
    final (:revision, :change) = what.over!;
    try {
      var query = client
          .from(kEncryptedSyncTable)
          .update({
            ...row,
            'deleted_at': record.deletedAt?.toIso8601String(),
            'revision': revision + 1,
          })
          .eq('user_id', userId)
          .eq('id', what.state.id)
          .eq('revision', revision);
      if (change != null) query = query.eq('change_seq', change);
      final rows = await query
          .select('id,user_id,revision,change_seq')
          .timeout(_timeout);
      checkCurrent();
      if (rows.isEmpty) return null;
      _check(rows.single);
      return versionOf(rows.single);
    } on PostgrestException catch (error) {
      checkCurrent();
      if (error.code == 'PT409') return null;
      rethrow;
    }
  }

  /// Removes the rows of [ids] for good; false: not all of them are gone.
  Future<bool> erase(List<String> ids) async {
    checkCurrent();
    final all = await client
        .rpc<Object?>('erase_sync_records', params: {'ids': ids})
        .timeout(_timeout);
    checkCurrent();
    return all == true;
  }
}
