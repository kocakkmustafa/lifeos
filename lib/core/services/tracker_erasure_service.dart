import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/erased_record_copies.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/core/storage/tracker_mutations.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/erasure_read_place.dart';
import 'package:lifeos/core/sync/service_pause.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';
import 'package:lifeos/data/repositories/tracker_erasure_gate_writer.dart';

class TrackerErasureResult {
  const TrackerErasureResult(this.deletedCount, {this.remotePending = false});
  final int deletedCount;
  final bool remotePending;
}

/// Permanent erasure is not a newer LWW edit. Minimal immutable identifiers
/// survive offline operation, stale pulls and backups; private content does not.
abstract final class TrackerErasureService {
  @visibleForTesting
  static SupabaseClient? clientForTesting;

  static bool get isPending =>
      HiveService.readScopedMeta()['trackerErasurePending'] == true;

  /// The kinds this service erases on the server. What another kind left
  /// behind is only remembered by its id, which does not come back; it is
  /// neither sent, looked for nor waited for here.
  static const _kinds = {'tracker', 'entry', 'plan'};

  static Map<String, String> _known() => {
    for (final m in HiveService.readTombstones())
      if (m['permanent'] == true && _kinds.contains(m['entityType']))
        m['id'] as String: m['entityType'] as String,
  };

  static Future<TrackerErasureResult> deleteArchived(
    Iterable<String> ids,
  ) async {
    final revision = BackupLifecycle.revision;
    final count = await TrackerMutations.run((lease) async {
      final selected = <String, String>{};
      for (final id in ids.toSet()) {
        final raw = HiveService.readTracker(id);
        // The stored state, not an archived model retained by an old screen.
        if (raw != null && Tracker.fromMap(raw).isArchived) {
          selected[id] = 'tracker';
        }
      }
      if (selected.isEmpty) return 0;
      await HiveService.writePermanentErasures(selected);
      lease.checkCurrent();
      await HiveService.updateScopedMeta({
        'trackerErasurePending': ScopeService.currentUserId() != null,
      });
      lease.checkCurrent();
      await _purge(lease);
      return selected.length;
    });
    if (BackupLifecycle.revision != revision || BackupLifecycle.isWiping) {
      throw const BackupOperationCancelled();
    }
    if (count == 0 || ScopeService.currentUserId() == null) {
      return TrackerErasureResult(count);
    }
    return TrackerErasureResult(count, remotePending: !await synchronize());
  }

  /// Mark every local descendant before deleting any of its content. Repeating
  /// this after an interrupted disk write finishes the same intent safely.
  static Future<void> _purge(BackupOperation lease) async {
    // Account the erasure intent belongs to; read in the same sync slice as
    // the records below.
    final scope = HiveService.currentScope();
    final records = [
      for (final m in HiveService.readTrackerEntries()) ('entry', m),
      for (final m in HiveService.readTrackerPlans()) ('plan', m),
      for (final m in HiveService.readTrackers()) ('tracker', m),
    ];
    final selected = <String, String>{};
    for (final (type, record) in records) {
      final id = record['id'] as String;
      final parent = record['trackerId'] ?? record['categoryId'];
      if (HiveService.isPermanentlyErased(
        id,
        trackerId: parent is String ? parent : null,
      )) {
        selected[id] = type;
      }
    }
    await HiveService.writePermanentErasures(selected);
    lease.checkCurrent();
    // Copies outside the record boxes go first: a delete that stops half-way
    // must not leave them behind.
    await ErasedRecordCopies.purge();
    lease.checkCurrent();
    final done = <String>{};
    // Children first, root last: a partial failure remains visible/retryable.
    for (final (type, record) in records) {
      final id = record['id'] as String;
      if (!selected.containsKey(id)) continue;
      lease.checkCurrent();
      // LIFE-099c2c1: content deletion goes through the single write gate
      // (journal row, record lock, account barrier + scope check). `scope` is
      // the account the erasure intent was written for; a switch refuses the
      // delete instead of touching the new account's row.
      try {
        await TrackerErasureGateWriter.delete(
          type,
          id,
          scope: scope,
          verify: lease.checkCurrent,
        );
      } on StateError {
        // The delete may have been applied while marking its journal row
        // failed (the erasure marker stops compensation): the undo copy must
        // not outlive the purge. A refusal (`BackupOperationCancelled`) or a
        // pre-write error does not reach here and clears nothing.
        await _eraseUndo(id);
        rethrow;
      }
      // Dayanak §3: permanent erasure also removes the journal inverse data.
      // Called whenever the delete happened (a cancelled lease must not leave
      // the inverse behind for Recovery to resurrect). The delete commit has
      // released its lock; the erasure marker (written before) refuses any
      // re-write of this record in the gap between the two locks.
      await _eraseUndo(id);
      done.add(id);
      lease.checkCurrent();
    }
    // Crash window / swallowed hook error: a record that already carries a
    // permanent-erasure marker in this account may be gone from Hive while its
    // sealed undo copy is still in the journal. Idempotent and cheap.
    lease.checkCurrent();
    if (HiveService.currentScope() != scope) {
      throw const BackupOperationCancelled();
    }
    // Bounded: only markers whose record still has a row in the
    // journal are touched (one read, no per-marker update otherwise).
    final markers = <String>{
      for (final m in HiveService.readTombstones())
        if (m['permanent'] == true && m['id'] is String) m['id'] as String,
    }..removeAll(done);
    if (markers.isEmpty) return;
    for (final id in await RecordErasureHook.pending(markers)) {
      await _eraseUndo(id);
      lease.checkCurrent();
    }
  }

  static Future<void> _eraseUndo(String id) =>
      RecordErasureHook.guard([id], () => RecordErasureHook.erased(id));

  /// Runs before ordinary sync, or from the explicit pending-erasure action.
  /// Never enables sync, uploads live content, changes auth, or uses service role.
  /// Missing migration, permissions, keys or readback => pending, never success.
  ///
  /// [passPause] (L2-223): a stop of sync on the server is thrown on instead
  /// of read as "not finished", so the sync run can wait instead of retrying.
  /// Only the sync run asks for it ([synchronizeForSync]); the archive screen
  /// keeps its answer "pending".
  ///
  /// [checkRun] is asked at every step and throws once the run has ended.
  ///
  /// [readAll]: look through all encrypted rows, not only those that changed
  /// since the last verified erasure ([ErasureReadPlace]). Only a sync run the
  /// person did not ask for leaves it out.
  static Future<bool> synchronizeForSync(
    SupabaseClient client, {
    void Function()? checkRun,
    bool readAll = false,
  }) => synchronize(
    client: client,
    passPause: true,
    checkRun: checkRun,
    readAll: readAll,
  );

  /// L2-228: while the person has turned the sync off on this phone, what was
  /// erased here is sent and confirmed, and nothing from the server changes a
  /// record here: the marks of other phones wait for the next sync run. Turned
  /// off in between, this ends at once and stays pending.
  static Future<bool> synchronize({
    SupabaseClient? client,
    bool passPause = false,
    void Function()? checkRun,
    bool readAll = true,
  }) async {
    client ??=
        clientForTesting ??
        (SupabaseService.isConfigured ? SupabaseService.client : null);
    if (client == null ||
        client.auth.currentSession == null ||
        client.auth.currentUser?.id != ScopeService.currentUserId()) {
      return false;
    }
    final guard = _ErasureLifetime(client, checkRun: checkRun);
    final wasPending = isPending;
    try {
      final before = await _pullMarkers(guard);
      if (_known().isEmpty) {
        await guard.local(
          (_) => HiveService.updateScopedMeta({'trackerErasurePending': false}),
        );
        return true;
      }
      await guard.local(
        (_) => HiveService.updateScopedMeta({'trackerErasurePending': true}),
      );
      // Erase known content immediately, even if a rotated key later prevents
      // identifying remote-only encrypted descendants.
      await _send(guard);
      final startedAt = DateTime.now().millisecondsSinceEpoch;
      ErasureReadPlace? placeNow() => readAll
          ? null
          : ErasureReadPlace.open(_known(), nowEpochMs: startedAt);
      var placeBefore = placeNow();
      final collected =
          await _discoverEncrypted(
            guard,
            collect: true,
            after: placeBefore?.after,
          ).onError<PostgrestException>((_, _) {
            placeBefore = null;
            return _discoverEncrypted(guard, collect: true);
          }, test: (error) => placeBefore != null && _hasNoNumbers(error));
      await _send(guard);
      // server-only children too
      final acknowledged = await _pullMarkers(guard, before: before);
      final verifying = _known();
      final plainGone = await _plaintextAbsent(guard);
      // One more erased record since the first look, and all rows are looked
      // through again. Otherwise only what that look has not seen, or the same
      // rows once more when some of them had to go.
      final place = placeBefore == null ? null : placeNow();
      final after = place == null
          ? null
          : collected.found
          ? place.after
          : collected.readUpTo;
      // Asked before the rows are read: what changes meanwhile is above it.
      final lastChange = after == null ? await _lastChange(guard) : null;
      final verified = await _discoverEncrypted(
        guard,
        collect: false,
        after: after,
      );
      final readUpTo = after == null ? lastChange : verified.readUpTo;
      return await guard.local((_) async {
        // A second deletion may begin while readback is in flight. Its new
        // intent must not be acknowledged by this older verification pass.
        final complete =
            collected.clean &&
            plainGone &&
            verified.clean &&
            mapEquals(verifying, _known()) &&
            verifying.entries.every((e) => acknowledged[e.key] == e.value);
        await HiveService.updateScopedMeta({
          'trackerErasurePending': !complete,
          if (complete && readUpTo != null)
            kErasureReadPlaceMetaKey: ErasureReadPlace.toMeta(
              verifying,
              readUpTo: readUpTo,
              allReadAt: place?.allReadAt ?? startedAt,
            ),
          // What was erased made room in a full account (L2-130).
          if (complete && wasPending)
            kSyncSendQueueMetaKey: (SyncSendQueue.read()..roomFreed()).toMeta(),
        });
        return complete;
      });
    } on BackupOperationCancelled {
      if (checkRun == null && guard.isOnlyTurnedOff) return false;
      rethrow;
    } catch (error) {
      // No raw HTTP exception, ciphertext, user ID or private content in logs.
      if (checkRun == null && guard.isOnlyTurnedOff) return false;
      guard.checkCurrent();
      if (passPause && isServicePausedError(error)) rethrow;
      return false;
    }
  }

  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  );

  /// Keyset pagination ends only on an empty page, not a server-capped short
  /// page. Reject repeats/out-of-order IDs instead of claiming full coverage:
  /// each page has to bring higher IDs, so there is no other end than the last.
  static Stream<Map<String, dynamic>> _pages(
    _ErasureLifetime guard,
    String table,
  ) async* {
    String? after;
    while (true) {
      guard.checkCurrent();
      var query = guard.client.from(table).select().eq('user_id', guard.userId);
      if (after != null) query = query.gt('id', after);
      final rows = await query
          .order('id', ascending: true)
          .limit(200)
          .timeout(const Duration(seconds: 15));
      guard.checkCurrent();
      if (rows.isEmpty) return;
      for (final row in rows) {
        final id = row['id'];
        if (row['user_id'] != guard.userId ||
            id is! String ||
            !_uuid.hasMatch(id) ||
            (after != null && id.compareTo(after) <= 0)) {
          throw const FormatException('Incomplete erasure readback');
        }
        after = id;
        yield row;
      }
    }
  }

  /// The encrypted rows that changed after [after], in the order of their
  /// change; a row that changes meanwhile comes again at the end. Ends, as
  /// [_pages], only on an empty page.
  static Stream<Map<String, dynamic>> _changedAfter(
    _ErasureLifetime guard,
    int after,
  ) async* {
    var last = after;
    while (true) {
      guard.checkCurrent();
      final rows = await guard.client
          .from(kEncryptedSyncTable)
          .select()
          .eq('user_id', guard.userId)
          .gt('change_seq', last)
          .order('change_seq', ascending: true)
          .limit(200)
          .timeout(const Duration(seconds: 15));
      guard.checkCurrent();
      if (rows.isEmpty) return;
      for (final row in rows) {
        final id = row['id'], change = row['change_seq'];
        if (row['user_id'] != guard.userId ||
            id is! String ||
            !_uuid.hasMatch(id) ||
            change is! int ||
            change <= last) {
          throw const FormatException('Incomplete erasure readback');
        }
        last = change;
        yield row;
      }
    }
  }

  /// The server has no column for the change numbers. They only spare reading,
  /// so an erasure is verified without them: by looking through all rows.
  static bool _hasNoNumbers(PostgrestException error) => error.code == '42703';

  /// The highest change number of the account, 0 without rows; null when the
  /// server gives none: then no place is kept.
  static Future<int?> _lastChange(_ErasureLifetime guard) async {
    guard.checkCurrent();
    final List<Map<String, dynamic>> rows;
    try {
      rows = await guard.client
          .from(kEncryptedSyncTable)
          .select('change_seq')
          .eq('user_id', guard.userId)
          .order('change_seq', ascending: false)
          .limit(1)
          .timeout(const Duration(seconds: 15));
    } on PostgrestException catch (error) {
      if (!_hasNoNumbers(error)) rethrow;
      guard.checkCurrent();
      return null;
    }
    guard.checkCurrent();
    if (rows.isEmpty) return 0;
    final change = rows.first['change_seq'];
    return change is int ? change : null;
  }

  /// All marks of the account, applied here. While the sync rests they wait;
  /// only the children that came up since [before], with what was erased here,
  /// are remembered, and never one this phone still has.
  static Future<Map<String, String>> _pullMarkers(
    _ErasureLifetime guard, {
    Map<String, String>? before,
  }) async {
    final markers = <String, String>{};
    await for (final row in _pages(guard, 'tracker_erasure_markers')) {
      final type = row['entity_type'];
      if (type is! String ||
          !HiveService.isErasedType(type) ||
          DateTime.tryParse(row['deleted_at']?.toString() ?? '') == null) {
        throw const FormatException('Invalid erasure marker');
      }
      markers[row['id'] as String] = type;
    }
    await guard.local((lease) async {
      await HiveService.writePermanentErasures(
        guard.rests
            ? {
                if (before != null)
                  for (final MapEntry(key: id, value: type) in markers.entries)
                    if ((type == 'entry' || type == 'plan') &&
                        !before.containsKey(id) &&
                        !_isHere(id))
                      id: type,
              }
            : markers,
      );
      lease.checkCurrent();
      await _purge(lease);
    });
    return markers;
  }

  static bool _isHere(String id) =>
      HiveService.readEntry(id) != null ||
      HiveService.readTrackerPlan(id) != null;

  static Iterable<List<MapEntry<String, String>>> _batches(
    Map<String, String> ids,
  ) sync* {
    final entries = ids.entries.toList();
    for (var start = 0; start < entries.length; start += 200) {
      yield entries.sublist(start, (start + 200).clamp(0, entries.length));
    }
  }

  static Future<void> _send(_ErasureLifetime guard) async {
    for (final batch in _batches(_known())) {
      guard.checkCurrent();
      if (batch.any((e) => !_uuid.hasMatch(e.key))) {
        throw const FormatException('Invalid remote erasure identifier');
      }
      final accepted = await guard.client
          .rpc(
            'erase_tracker_records',
            params: {
              for (final type in _kinds)
                '${type}_ids': batch
                    .where((e) => e.value == type)
                    .map((e) => e.key)
                    .toList(),
            },
          )
          .timeout(const Duration(seconds: 15));
      guard.checkCurrent();
      if (accepted != true) throw StateError('Erasure not acknowledged');
    }
  }

  /// Looks through the encrypted rows, all of them or those that changed after
  /// [after]. `clean`: each could be told apart and, unless they are collected,
  /// none has to go. `found`: some have to. `readUpTo`: the last change seen,
  /// only with [after].
  static Future<({bool clean, bool found, int? readUpTo})> _discoverEncrypted(
    _ErasureLifetime guard, {
    required bool collect,
    int? after,
  }) async {
    var readUpTo = after;
    final known = _known();
    final roots = known.entries
        .where((e) => e.value == 'tracker')
        .map((e) => e.key)
        .toSet();
    var covered = true;
    final found = <String, String>{};
    // The parent ID lives inside authenticated ciphertext. Inspect existing
    // encrypted rows even when the encrypted-write feature flag is now OFF.
    await for (final row
        in after == null
            ? _pages(guard, kEncryptedSyncTable)
            : _changedAfter(guard, after)) {
      final id = row['id'] as String;
      if (after != null) readUpTo = row['change_seq'] as int;
      if (known.containsKey(id)) {
        found[id] = known[id]!;
        continue;
      }
      if (roots.isEmpty) continue;
      final type = row['record_type'];
      // None of these is ever a child of a tracker.
      if (type == 'tracker' || type == 'tombstone' || type == 'record') {
        continue;
      }
      if (type != 'entry' && type != 'plan') {
        covered = false;
        continue;
      }
      try {
        final record = await EncryptedSyncRowCodec.fromRow(
          row: row,
          keyResolver: (owner, version) => guard.local(
            (_) => SyncKeyService.getReadKeyForVersion(owner, version),
          ),
        );
        guard.checkCurrent();
        final parent =
            record.payload['trackerId'] ?? record.payload['categoryId'];
        if (record.payload['id'] != id ||
            parent is! String ||
            !_uuid.hasMatch(parent)) {
          covered = false;
        } else if (roots.contains(parent)) {
          found[id] = type as String;
        }
      } on BackupOperationCancelled {
        rethrow;
      } catch (_) {
        covered = false;
      }
    }
    if (collect && found.isNotEmpty) {
      await guard.local((lease) async {
        // What this phone still has is no child of an erased record here.
        if (guard.rests) {
          found.removeWhere((id, _) => _isHere(id));
        }
        await HiveService.writePermanentErasures(found);
        lease.checkCurrent();
        await _purge(lease);
      });
    }
    return (
      clean: covered && (collect || found.isEmpty),
      found: found.isNotEmpty,
      readUpTo: readUpTo,
    );
  }

  static Future<bool> _plaintextAbsent(_ErasureLifetime guard) async {
    for (final batch in _batches(_known())) {
      for (final (type, table, field) in [
        ('tracker', 'trackers', 'id'),
        ('tracker', 'tracker_entries', 'tracker_id'),
        ('entry', 'tracker_entries', 'id'),
      ]) {
        final ids = batch
            .where((e) => e.value == type)
            .map((e) => e.key)
            .toList();
        if (ids.isEmpty) continue;
        guard.checkCurrent();
        final rows = await guard.client
            .from(table)
            .select('id')
            .eq('user_id', guard.userId)
            .inFilter(field, ids)
            .limit(1)
            .timeout(const Duration(seconds: 15));
        guard.checkCurrent();
        if (rows.isNotEmpty) return false;
      }
    }
    return true;
  }
}

final class _ErasureLifetime {
  _ErasureLifetime(this.client, {this.checkRun})
    : rests = SyncService.isResting,
      session = client.auth.currentSession!,
      userId = client.auth.currentUser!.id,
      revision = BackupLifecycle.revision;
  final SupabaseClient client;
  final Session session;
  final String userId;
  final int revision;

  /// The sync run this belongs to, if any.
  final void Function()? checkRun;

  /// The sync of the person was turned off when this began.
  final bool rests;

  bool get _turnedOff => !rests && SyncService.isResting;

  bool get _sameAccount =>
      !BackupLifecycle.isWiping &&
      revision == BackupLifecycle.revision &&
      ScopeService.currentUserId() == userId &&
      identical(client.auth.currentSession, session);

  /// Nothing else has ended this than the person who turned the sync off.
  bool get isOnlyTurnedOff => _sameAccount && _turnedOff;

  void checkCurrent() {
    if (!_sameAccount || _turnedOff) throw const BackupOperationCancelled();
    checkRun?.call();
  }

  Future<T> local<T>(Future<T> Function(BackupOperation) action) {
    checkCurrent();
    return TrackerMutations.run((lease) async {
      checkCurrent();
      final result = await action(lease);
      checkCurrent();
      lease.checkCurrent();
      return result;
    });
  }
}
