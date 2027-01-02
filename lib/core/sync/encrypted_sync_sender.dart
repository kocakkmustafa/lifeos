/// L2-131: the sending half of an encrypted sync run (moved out of
/// `sync_service.dart`, which has a line limit).
///
/// Every local record is looked at in every run, so a change made while there
/// was no network needs no list of its own: the run compares what is stored now
/// with what the server holds. A version the pull of the same run has just read
/// is not asked for again. Each record is read at the moment it is sent; many
/// edits made without a network are therefore one write, and an answer that was
/// lost on the way is recognised at the next try, not written twice.
///
/// What the server has never seen goes up together, up to
/// [EncryptedSyncRepository.maxBulkRows] records in one write; every other
/// record has a read and a write of its own with the version check.
///
/// A refusal that concerns one record puts it into the [SyncSendQueue] and the
/// run goes on with the next one. Anything else ends the run.
library;

import 'dart:convert';

import 'package:cryptography/cryptography.dart' show SecretKey;
import 'package:flutter/foundation.dart' show immutable;

import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/domain/category_models.dart' as models;
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/bare_deletion.dart';
import 'package:lifeos/core/sync/conflict_resolver.dart';
import 'package:lifeos/core/sync/encrypted_read_place.dart';
import 'package:lifeos/core/sync/encrypted_sync_payloads.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_conflicts.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';
import 'package:lifeos/data/repositories/tracker_sync_gate_writer.dart';

@immutable
class EncryptedPushCursorState {
  const EncryptedPushCursorState({
    required this.maxAcceptedAtEpochMs,
    this.hadSkippedWrite = false,
  });

  final int maxAcceptedAtEpochMs;
  final bool hadSkippedWrite;

  EncryptedPushCursorState record({
    required int candidateUpdatedAtEpochMs,
    required EncryptedSyncWriteOutcome outcome,
  }) {
    if (outcome == EncryptedSyncWriteOutcome.skipped) {
      return EncryptedPushCursorState(
        maxAcceptedAtEpochMs: maxAcceptedAtEpochMs,
        hadSkippedWrite: true,
      );
    }
    return EncryptedPushCursorState(
      maxAcceptedAtEpochMs: candidateUpdatedAtEpochMs > maxAcceptedAtEpochMs
          ? candidateUpdatedAtEpochMs
          : maxAcceptedAtEpochMs,
      hadSkippedWrite: hadSkippedWrite,
    );
  }
}

/// The exact versions a pull has read, so that the send of the same run does
/// not ask for them one by one. Two versions are the same only when the kind,
/// the time, the author and the whole content are.
final class PulledVersions {
  final _byId = <String, String>{};

  static String _of(
    String kind,
    int at,
    String deviceId,
    Map<String, dynamic> payload,
  ) => '$kind|$at|$deviceId|${SyncEnvelope.hashPayload(payload)}';

  void add(DecryptedSyncRecord record) => _byId[record.meta.id] = _of(
    record.meta.recordType,
    record.meta.updatedAt.millisecondsSinceEpoch,
    record.meta.deviceId,
    record.payload,
  );

  /// The server changed the row after it was read, to one that is not readable.
  void remove(String id) => _byId.remove(id);

  /// Whether [row] is the version that was read.
  bool holdsRow(EncryptedSyncCandidate row) =>
      _byId['${row.row['id']}'] ==
      _of(
        '${row.row['record_type']}',
        row.version.updatedAt.millisecondsSinceEpoch,
        row.version.deviceId,
        row.version.payload,
      );

  bool holds(SyncSendRecord record) => _holds(record, record.payload);

  /// Whether the version is there without its content ([SyncSendRecord.bare]).
  bool holdsBare(SyncSendRecord record) => _holds(record, record.bare);

  bool _holds(SyncSendRecord record, Map<String, dynamic>? form) =>
      form != null &&
      _byId[record.id] == _of(record.kind, record.at, record.deviceId, form);
}

/// One stored record in the form it is sent in.
final class SyncSendRecord {
  const SyncSendRecord({
    required this.kind,
    required this.id,
    required this.at,
    required this.deviceId,
    required this.payload,
    this.parentId,
    this.pending = false,
    this.entry,
  });

  final String kind;
  final String id;
  final int at;
  final String deviceId;
  final Map<String, dynamic> payload;
  final String? parentId;
  final bool pending;
  final models.TrackerEntry? entry;

  DateTime? get deletedAt =>
      kind == 'tombstone' ? DateTime.fromMillisecondsSinceEpoch(at) : null;

  /// The form without content for the deletion of an entry that has some; null
  /// for all else.
  Map<String, dynamic>? get bare {
    final e = entry;
    if (e == null || !e.isDeleted) return null;
    final form = BareDeletion.of(e);
    final same = BareDeletion.isBare(payload) && payload.length == form.length;
    return same ? null : form;
  }

  /// Whether the server has this very deletion without its content.
  bool isBareOn(EncryptedSyncCandidate there) =>
      bare != null &&
      there.row['record_type'] == kind &&
      there.version.updatedAt.millisecondsSinceEpoch == at &&
      there.version.deviceId == deviceId &&
      BareDeletion.isBare(there.version.payload);

  static SyncSendRecord tracker(Map<String, dynamic> raw, String device) {
    final t = models.Tracker.fromMap(raw);
    return SyncSendRecord(
      kind: 'tracker',
      id: t.id,
      at: t.updatedAtEpochMs,
      deviceId: t.deviceId ?? device,
      payload: SyncRecordFormat.wireOf('tracker', raw),
    );
  }

  static SyncSendRecord ofEntry(Map<String, dynamic> raw, String device) {
    final e = models.TrackerEntry.fromMap(raw);
    return SyncSendRecord(
      kind: 'entry',
      id: e.id,
      at: e.updatedAtEpochMs,
      deviceId: e.deviceId ?? device,
      payload: SyncRecordFormat.wireOf('entry', raw),
      parentId: e.trackerId,
      pending: raw['localSyncPending'] == true,
      entry: e,
    );
  }

  static SyncSendRecord plan(Map<String, dynamic> raw, String device) {
    final p = models.TrackerPlan.fromMap(raw);
    return SyncSendRecord(
      kind: 'plan',
      id: p.id,
      at: p.updatedAtEpochMs,
      deviceId: p.deviceId ?? device,
      payload: SyncRecordFormat.wireOf('plan', raw),
      parentId: p.trackerId,
    );
  }

  /// null: not a deletion this app sends (erased for good, or incomplete).
  static SyncSendRecord? tombstone(Map<String, dynamic> raw) {
    if (raw['permanent'] == true) return null;
    final id = raw['id'];
    final entityType = raw['entityType'];
    final deletedAt = raw['deletedAtEpochMs'];
    final author = raw['deviceId'];
    if (id is! String ||
        id.isEmpty ||
        entityType is! String ||
        !kSupportedTombstoneEntityTypes.contains(entityType) ||
        deletedAt is! int ||
        author is! String ||
        author.isEmpty) {
      return null;
    }
    return SyncSendRecord(
      kind: 'tombstone',
      id: id,
      at: deletedAt,
      deviceId: author,
      payload: {
        'id': id,
        'entityType': entityType,
        'deletedAtEpochMs': deletedAt,
        'deviceId': author,
      },
    );
  }
}

/// The records of the open account that the offline guard does not write back:
/// they are not on the server and were not changed here since the last sync, so
/// another device deleted them (see sync_offline_guard.dart). [held] is the
/// stored list (id → the version that was held) and changes here. A record held
/// only because its tracker is held is stored with a negative version.
final class ResurrectionHold {
  ResurrectionHold({
    required this.held,
    required this.remoteIds,
    required this.plainIds,
    required this.guardActive,
    required this.cutoffEpochMs,
    this.sentVersions,
  });

  final Map<String, int> held;

  /// All ids of the server, or only those that arrived in this run while
  /// nothing is held and nothing waits that [holds] would look for.
  final Set<String> remoteIds;

  /// Held before and free now: to be sent, whatever the last run knew.
  final released = <String>{};

  void _release(String id) {
    if (held.remove(id) != null) released.add(id);
  }

  /// Records the server still has in a plain table: not converted yet, so
  /// their absence among the encrypted ones is no deletion (L2-133).
  final Set<String> plainIds;
  final bool guardActive;
  final int cutoffEpochMs;

  /// [SyncConflicts.sentVersions].
  final Map<String, Object?>? sentVersions;

  /// Trackers with an entry the person made or changed here and that was not
  /// sent. Asked only before a tracker is held; a new entry under a held one
  /// waits with it.
  late final unsentIn = {
    for (final entry in HiveService.readTrackerEntries())
      if (entry['localSyncPending'] == true && entry['isDeleted'] != true)
        entry['trackerId'],
  };

  /// Sunucuda yok ve (a) önceden tutulmuş + değişmemiş, (b) ebeveyni tutulmuş
  /// ya da (c) koruma açıkken silinmiş-sanılan kayıt geri yazılmaz. Sunucuda
  /// beliren ya da kullanıcının düzenlediği (updatedAt değişen) kayıt serbest
  /// kalır: düzenleme bilinçli yeni veridir, kilitlenme olmaz. [wait]: the
  /// record is known not to be sent yet, so its absence says nothing, unless
  /// the server had it in a form this app could not read
  /// ([SyncSendReason.wasOnServer]) and nothing was changed here since it was
  /// last there: a change that was never sent is never held for that, and a
  /// tracker goes with its unsent entries.
  bool holds(SyncSendRecord record, {required SyncSendWait? wait}) {
    final id = record.id;
    if (remoteIds.contains(id) ||
        plainIds.contains(id) && !(wait?.reason.wasOnServer ?? false)) {
      _release(id);
      return false;
    }
    final parentId = record.parentId;
    if (parentId != null && held.containsKey(parentId)) {
      held[id] = -record.at;
      return true;
    }
    final prior = held[id];
    if (prior != null) {
      if (prior == record.at) return true;
      // Edited since, or its tracker was edited and is sent again: the record
      // goes with it, otherwise other devices would see the tracker empty.
      _release(id);
      return false;
    }
    if (wait != null &&
        wait.reason.wasOnServer &&
        wait.at == record.at &&
        !record.pending &&
        !unsentIn.contains(id) &&
        (record.kind == 'entry' || sentVersions?[id] == record.at)) {
      held[id] = record.at;
      return true;
    }
    if (!guardActive ||
        !mustNotResurrect(
          remoteIds: remoteIds,
          id: id,
          updatedAtEpochMs: record.at,
          cutoffEpochMs: cutoffEpochMs,
          hasPendingLocalChange: record.pending || wait != null,
        )) {
      return false;
    }
    held[id] = record.at;
    return true;
  }
}

final class EncryptedSyncSender {
  EncryptedSyncSender({
    required this.repository,
    required this.checkCurrent,
    required this.runLocal,
    required this.userId,
    required this.deviceId,
    required this.key,
    required this.keyVersion,
    required this.pulled,
    required this.hold,
    required this.queue,
    required this.conflicts,
    required this.manual,
    required this.isKnownThere,
    required this.hasAllIds,
  });

  final EncryptedSyncRepository repository;

  /// Throws when the account of the run is gone.
  final void Function() checkCurrent;

  /// Runs local IO inside the run.
  final Future<T> Function<T>(Future<T> Function() action) runLocal;
  final String userId;
  final String deviceId;
  final SecretKey key;
  final int keyVersion;
  final PulledVersions pulled;
  final ResurrectionHold hold;
  final SyncSendQueue queue;
  final SyncConflicts conflicts;
  final bool manual;

  /// Whether the server has a record of this version, known without reading it.
  final bool Function(SyncSendRecord record) isKnownThere;

  /// Whether the ids of [hold] are all the server has; read when needed.
  bool hasAllIds;

  /// The deletions this run has dealt with, for the place of the next one.
  bool hasDealtWith(SyncSendRecord deletion) =>
      !queue.contains(deletion.id) && _deletions[deletion.id] == deletion.at;
  final _deletions = <String, int>{};

  /// Record id → the version this run has dealt with (sent, found on the
  /// server, held back or waiting).
  final settled = <String, int>{};
  var _cursor = const EncryptedPushCursorState(maxAcceptedAtEpochMs: 0);

  /// The smallest record this run was refused because the account is full. A
  /// new one of that size or larger is not asked; a smaller one may still fit.
  int _noRoomFor = 1 << 62;

  /// Sends what the server does not hold yet. The queue is stored at the end
  /// and also when the run breaks off: a kill in between only loses the
  /// waiting times, because the next run looks at every record again.
  Future<EncryptedPushCursorState> run(int lastSync) async {
    _cursor = EncryptedPushCursorState(maxAcceptedAtEpochMs: lastSync);
    final trackers = _ids(HiveService.readTrackers());
    final entries = _ids(HiveService.readTrackerEntries());
    final plans = _ids(HiveService.readTrackerPlans());
    final marks = HiveService.readTombstones();
    queue.keepOnly({
      ...trackers,
      ...entries,
      ...plans,
      // What was erased for good is never sent, so it waits for nothing.
      for (final mark in marks)
        if (mark['permanent'] != true) ..._ids([mark]),
    });
    try {
      for (final id in trackers) {
        await _next(id, 'tracker', HiveService.readTracker, _tracker);
      }
      // Trackers first: the next kind belongs to them.
      await _sendNew();
      for (final id in entries) {
        await _next(id, 'entry', HiveService.readEntry, _entry);
      }
      await _sendNew();
      for (final id in plans) {
        await _next(id, 'plan', HiveService.readTrackerPlan, _plan);
      }
      await _sendNew();
      for (final id in _ids(marks)) {
        checkCurrent();
        final raw = HiveService.readTombstone(id);
        if (raw != null && _isSuperseded(id, raw)) {
          // The record came back with a later version; the old deletion would
          // be refused in every run.
          await runLocal(() => HiveService.deleteTombstone(id));
          // The record itself may wait under the same id.
          if (queue[id]?.kind == 'tombstone') queue.done(id);
          continue;
        }
        final record = raw == null ? null : SyncSendRecord.tombstone(raw);
        if (record != null) await _send(record);
      }
      await _sendNew();
    } finally {
      // The account may be gone: then nothing is written for it.
      await runLocal(() async {
        await storeQueue();
        await EncryptedReadPlace.recount();
      }).catchError((Object _) {});
    }
    checkCurrent();
    await runLocal(
      () => HiveService.appendLog({
        'level': 'info',
        'tag': 'encrypted_sync',
        'message': 'push_completed',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {
          'trackers': trackers.length,
          'entries': entries.length,
          'plans': plans.length,
          'tombstones': marks.length,
          'waiting': queue.ids.length,
        },
      }),
    );
    return _cursor;
  }

  static bool _isSuperseded(String id, Map<String, dynamic> mark) {
    final deletedAt = mark['deletedAtEpochMs'];
    final type = mark['entityType'];
    if (mark['permanent'] == true ||
        deletedAt is! int ||
        type is! String ||
        !kSupportedTombstoneEntityTypes.contains(type)) {
      return false;
    }
    final row = switch (kindOfTrackerBox(tombstonedBoxOf(type))) {
      'tracker' => HiveService.readTracker(id),
      'plan' => HiveService.readTrackerPlan(id),
      _ => HiveService.readEntry(id),
    };
    final at = row?['updatedAtEpochMs'];
    if (row == null || at is! int || at != deletedAt) {
      return at is int && at > deletedAt;
    }
    // The same time: the device decides, as on the server.
    return '${row['deviceId'] ?? ''}'.compareTo('${mark['deviceId'] ?? ''}') >
        0;
  }

  /// What is held back goes into the same write: a record that left the queue
  /// because it is held must not be taken for an ordinary one afterwards. What
  /// is free again is only stored by a complete run: the entries of a tracker
  /// that was sent may still have to follow it.
  Future<void> storeQueue() async {
    final next = queue.toMeta();
    final meta = HiveService.readScopedMeta();
    final held = meta[kResurrectionHeldMetaKey];
    bool nothing(Map<String, Object?> now, Object? stored) =>
        now.isEmpty && (stored is! Map || stored.isEmpty);
    if (nothing(next, meta[kSyncSendQueueMetaKey]) &&
        nothing(hold.held, held)) {
      return;
    }
    await HiveService.updateScopedMeta({
      kSyncSendQueueMetaKey: next,
      kResurrectionHeldMetaKey: {if (held is Map) ...held, ...hold.held},
    });
  }

  /// Trackers and plans carry no mark of an unsent change. What was written
  /// while this run was sending joins the queue, so that a long time without a
  /// network does not take it for deleted elsewhere (entries carry the mark).
  void queueChangedSince(int now) {
    void look(
      List<Map<String, dynamic>> rows,
      SyncSendRecord Function(Map<String, dynamic>, String) of,
    ) {
      for (final raw in rows) {
        final record = _formed(raw, of);
        if (record == null) continue;
        if (settled[record.id] == record.at ||
            hold.held.containsKey(record.id) ||
            HiveService.isPermanentlyErased(
              record.id,
              trackerId: record.parentId,
            )) {
          continue;
        }
        queue.wait(
          record.id,
          kind: record.kind,
          at: record.at,
          reason: SyncSendReason.later,
          now: now,
        );
      }
    }

    look(HiveService.readTrackers(), _tracker);
    look(HiveService.readTrackerPlans(), _plan);
  }

  static const _tracker = SyncSendRecord.tracker;
  static const _entry = SyncSendRecord.ofEntry;
  static const _plan = SyncSendRecord.plan;

  /// The stored row in the form it is sent in; null when the row is damaged.
  SyncSendRecord? _formed(
    Map<String, dynamic> raw,
    SyncSendRecord Function(Map<String, dynamic>, String) of,
  ) {
    try {
      return of(raw, deviceId);
    } catch (_) {
      return null;
    }
  }

  static List<String> _ids(List<Map<String, dynamic>> rows) => [
    for (final row in rows)
      if (row['id'] case final String id when id.isNotEmpty) id,
  ];

  Future<void> _next(
    String id,
    String kind,
    Map<String, dynamic>? Function(String id) read,
    SyncSendRecord Function(Map<String, dynamic>, String) of,
  ) async {
    checkCurrent();
    final raw = read(id);
    if (raw == null) return;
    final record = _formed(raw, of);
    if (record == null) {
      // It stays on the device and is shown as a fault; the records behind it
      // are sent.
      queue.wait(
        id,
        kind: kind,
        at: 0,
        reason: SyncSendReason.damaged,
        now: DateTime.now().millisecondsSinceEpoch,
      );
      return;
    }
    if (_isErased(record)) {
      queue.done(record.id);
      return;
    }
    if (hold.holds(record, wait: queue[record.id])) {
      if (queue[record.id]?.reason.wasOnServer ?? false) queue.done(record.id);
      return;
    }
    await _send(record);
  }

  Future<void> _send(SyncSendRecord record) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    settled[record.id] = record.at;
    if (record.kind == 'tombstone') _deletions[record.id] = record.at;
    if (!queue.contains(record.id) &&
        !hold.released.contains(record.id) &&
        isKnownThere(record)) {
      return;
    }
    final bareThere = pulled.holdsBare(record);
    if (bareThere || pulled.holds(record)) {
      await _sent(
        record,
        EncryptedSyncWriteOutcome.unchanged,
        contentHereOnly: bareThere,
      );
      return;
    }
    if (!queue.isDue(record.id, record.at, now: now, manual: manual)) return;
    if (!_looksNew(record)) return _write(record);
    // Sealed and written as text it is a third longer, plus the other columns.
    final bytes = _sizeOf(record.payload) * 4 ~/ 3 + 600;
    if (_new.length == EncryptedSyncRepository.maxBulkRows ||
        _newBytes + bytes > _bulkBytes) {
      await _sendNew();
    }
    _new.add(record);
    _newBytes += bytes;
  }

  /// Records for the next write of new rows, and about how long it will be.
  final _new = <SyncSendRecord>[];
  var _newBytes = 0;
  static const _bulkBytes = 1000 * 1000;

  static int _sizeOf(Map<String, dynamic> payload) =>
      utf8.encode(jsonEncode(payload)).length;

  static final _uuid = RegExp(
    r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  /// Whether the server has probably no row for [record]. A wrong guess costs
  /// one request: the server then leaves its row as it is. What was refused
  /// before, or will be for its id, goes alone and does not hold up others.
  bool _looksNew(SyncSendRecord record) =>
      !queue.contains(record.id) &&
      _uuid.hasMatch(record.id) &&
      !hold.remoteIds.contains(record.id) &&
      (hasAllIds ||
          record.kind != 'tombstone' &&
              !(record.entry?.isDeleted ?? false) &&
              !(hold.sentVersions?.containsKey(record.id) ?? false));

  Future<void> _sendNew() async {
    final records = [..._new];
    _new.clear();
    _newBytes = 0;
    await _insert(records);
  }

  Future<void> _insert(List<SyncSendRecord> all) async {
    final records = <SyncSendRecord>[];
    for (final record in all) {
      checkCurrent();
      // It waited for the others: it may have been erased meanwhile.
      if (_isErased(record)) continue;
      if (record.kind != 'tombstone' &&
          _sizeOf(record.bare ?? record.payload) >= _noRoomFor) {
        await _write(record);
      } else {
        records.add(record);
      }
    }
    if (records.length < 2) {
      for (final record in records) {
        await _write(record);
      }
      return;
    }
    final Set<String> stored;
    try {
      stored = await repository.insertMissing([
        for (final record in records)
          EncryptedSyncNewRecord(
            payload: record.payload,
            context: _contextOf(record),
            deviceId: record.deviceId,
            deletedAt: record.deletedAt,
          ),
      ], key: key);
    } catch (error) {
      checkCurrent();
      if (sendReasonOf(error) == null) rethrow;
      // One of them was refused and none was stored: the halves find which.
      final half = records.length ~/ 2;
      await _insert(records.sublist(0, half));
      await _insert(records.sublist(half));
      return;
    }
    for (final record in records) {
      if (!stored.contains(record.id)) continue;
      await _sent(record, EncryptedSyncWriteOutcome.inserted);
    }
    // The server has a row for the others: which version is read before
    // anything is said or written about them.
    for (final record in records) {
      if (!stored.contains(record.id)) await _write(record);
    }
  }

  SyncRecordContext _contextOf(SyncSendRecord record) => SyncRecordContext(
    userId: userId,
    recordType: record.kind,
    id: record.id,
    schemaVersion: SyncRecordFormat.knownVersions[record.kind]!,
    keyVersion: keyVersion,
    updatedAt: DateTime.fromMillisecondsSinceEpoch(record.at),
  );

  /// Whether [record], or the tracker it belongs to, was erased for good. That
  /// may happen during every request of a run.
  static bool _isErased(SyncSendRecord record) =>
      HiveService.isPermanentlyErased(record.id, trackerId: record.parentId);

  /// Reads what the server has of [record], and writes when this version is the
  /// later one. One that was erased while others were sent is not sent.
  Future<void> _write(SyncSendRecord record) async {
    checkCurrent();
    if (_isErased(record)) {
      queue.done(record.id);
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    var bareThere = false;
    final deletes = record.kind == 'tombstone';
    final bare = record.bare;
    final size = _sizeOf(bare ?? record.payload);
    if (size >= _noRoomFor && !deletes && !hasAllIds) {
      hold.remoteIds.addAll(await repository.readIds(userId));
      hasAllIds = true;
    }
    if (size >= _noRoomFor && !deletes && !hold.remoteIds.contains(record.id)) {
      _wait(record, SyncSendReason.quota, now);
      return;
    }

    var newerFormat = false;
    EncryptedSyncWriteOutcome outcome;
    Future<EncryptedSyncWriteOutcome> send(Map<String, dynamic> payload) =>
        repository.upsertRecord(
          payload: payload,
          key: key,
          context: _contextOf(record),
          deviceId: record.deviceId,
          deletedAt: record.deletedAt,
          onNewerFormat: () => newerFormat = true,
          isSameVersion: (there) => bareThere = record.isBareOn(there),
          beforeReplace: (there) => _keepReplaced(record, there),
          keyResolver: (owner, version) => runLocal(
            () => SyncKeyService.getReadKeyForVersion(owner, version),
          ),
        );
    try {
      try {
        outcome = await send(record.payload);
      } catch (error) {
        checkCurrent();
        final reason = sendReasonOf(error);
        if (bare == null ||
            reason != SyncSendReason.tooLarge &&
                reason != SyncSendReason.quota) {
          rethrow;
        }
        // A deletion that has no room goes once more without its content: the
        // other devices must learn of it, however long the entry.
        outcome = await send(bare);
        bareThere = true;
      }
    } catch (error) {
      // A run whose account is gone may look like an unreadable record.
      checkCurrent();
      final reason = sendReasonOf(error);
      if (reason == null) rethrow;
      if (reason == SyncSendReason.quota && size < _noRoomFor) {
        _noRoomFor = size;
      }
      _wait(record, reason, now);
      return;
    }
    checkCurrent();
    if (newerFormat) {
      _wait(record, SyncSendReason.newerFormat, now);
      return;
    }
    await _sent(record, outcome, contentHereOnly: bareThere);
    if (deletes && outcome == EncryptedSyncWriteOutcome.replaced) {
      queue.roomFreed();
    }
  }

  /// L2-132: a version this device never took in is kept before it is replaced
  /// on the server. What the pull of this run has read was weighed there, also
  /// against a deletion.
  Future<void> _keepReplaced(
    SyncSendRecord record,
    EncryptedSyncCandidate there,
  ) async {
    if (pulled.holdsRow(there)) return;
    final lost = conflicts.auditOfReplaced(record.id, record.payload, there);
    await runLocal(() => conflicts.keep(lost, checkCurrent));
  }

  /// [record] waits for a later run, unless it was erased for good while its
  /// request ran: the refusal is then right and nothing is left to send.
  void _wait(SyncSendRecord record, SyncSendReason reason, int now) {
    if (_isErased(record)) return queue.done(record.id);
    queue.wait(
      record.id,
      kind: record.kind,
      at: record.at,
      reason: reason,
      now: now,
    );
  }

  Future<void> _sent(
    SyncSendRecord record,
    EncryptedSyncWriteOutcome outcome, {
    bool contentHereOnly = false,
  }) async {
    _cursor = _cursor.record(
      candidateUpdatedAtEpochMs: record.at,
      outcome: outcome,
    );
    // Skipped: another device was later; the next pull brings its version.
    if (outcome == EncryptedSyncWriteOutcome.skipped) return;
    queue.done(record.id);
    final entry = record.entry;
    if (entry == null) return;
    await runLocal(
      () => TrackerSyncGateWriter.acknowledgeEntry(
        entry.id,
        verify: checkCurrent,
        createdRemotely: outcome == EncryptedSyncWriteOutcome.inserted,
        contentHereOnly: contentHereOnly,
        isSentVersion: (raw) =>
            _revision(models.TrackerEntry.fromMap(raw)) == _revision(entry),
      ),
    );
  }

  static String _revision(models.TrackerEntry entry) =>
      '${entry.createdAtEpochMs}:${entry.updatedAtEpochMs}:${entry.deviceId}:'
      '${syncContentKeyFromMap(entry.toMap())}';
}
