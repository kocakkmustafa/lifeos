/// L2-132: one step of the sync of records, inside one database transaction.
///
/// It sees what was written on this phone since ([of]), weighs it against what
/// the server holds ([weigh]), and joins what is the same thing under two ids
/// ([meet]). What becomes of two versions is decided by the pure rules
/// (`record_conflicts.dart`); this file only keeps what they ask for: every
/// result whole, the base, and all that went out unanswered.
///
/// Nobody else says what a change has behind it: the screens write the row, and
/// the row is compared here with what the sync last knew. So no writer can
/// forget it, and a phone without the sync writes nothing more than before.
library;

import 'dart:convert';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/models/conflict_audit.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/record_sync_store.dart';
import 'package:lifeos/domain/write_gate/record_choices.dart';
import 'package:lifeos/domain/write_gate/record_conflicts.dart';
import 'package:lifeos/domain/write_gate/record_rules.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';
import 'package:lifeos/domain/write_gate/write_rules.dart';

/// A row of the server as it was opened; [state] null: [refusal] says why not.
typedef RemoteRecord = ({
  String id,
  ServerVersion version,
  int format,
  RecordState? state,
  SyncRefusal? refusal,
});

/// What goes out: [state] over the version [over] (null: as a new row).
typedef RecordToSend = ({RecordState state, ServerVersion? over, int format});

/// Wait reason of a record that may have been deleted elsewhere while this
/// phone was away for too long: it stays here and is not sent before somebody
/// changes it.
const String kRecordHeld = 'held';

final class RecordSyncSession {
  RecordSyncSession(
    this.store, {
    required this.deviceId,
    required this.forms,
    required this.nowMs,
  });

  final RecordSyncStore store;
  final String deviceId;

  /// The forms that take part.
  final Set<String> forms;
  final int nowMs;

  final Map<String, RecordSlot> _slots = {};
  final List<(String id, KeptVersion version)> _kept = [];
  Map<String, String>? _merged;

  /// Something here was erased for good.
  bool erasedSomething = false;

  /// A row the screens show was written.
  bool rowsChanged = false;

  RecordStamp get _stamp => RecordStamp(nowMs: nowMs, deviceId: deviceId);

  static final Set<String> _referring = {
    for (final f in kRecordSyncForms)
      if (f.references.isNotEmpty) f.form,
  };

  /// What this phone holds of [id], with what was written here since.
  Future<RecordSlot> of(String id) async {
    final known = _slots[id];
    if (known != null) return known;
    final slot = _slots[id] = await store.load(id);
    if (slot.local is ErasedRecord || HiveService.isPermanentlyErased(id)) {
      // The server is told of it when it may have the record: the app can end
      // between the mark and this, and being told twice does no harm.
      if (slot.local is! ErasedRecord) {
        slot.unsent = slot.serverRevision != null || slot.sent.isNotEmpty;
      }
      _erase(slot, hadLine: slot.local != null);
      return slot;
    }
    await _capture(slot);
    return slot;
  }

  void _erase(RecordSlot slot, {required bool hadLine}) {
    slot
      ..erased = true
      ..local = ErasedRecord(slot.id)
      ..base = null
      ..sent = []
      ..meet = 0
      ..touched = true
      ..rowChanged = true;
    if (hadLine) erasedSomething = true;
  }

  // -------------------------------------------------------------------------
  // What was written here.

  Future<void> _capture(RecordSlot slot) async {
    final row = slot.row, was = slot.local;
    final form = row?.form ?? slot.form;
    if (form != null && !forms.contains(form) || row != null && form == null) {
      slot.resting = true;
      return;
    }
    if (slot.seen) return;
    slot
      ..seen = true
      ..touched = true;
    final next = row == null || row.deleted ? null : _versionOf(row, was);
    switch (was) {
      case null when next != null:
        slot
          ..local = next
          ..unsent = true
          ..meet = 1;
      case null when row != null:
        // Deleted before the sync knew it. Another phone may have the old
        // record it was made from; one that was born here nobody has.
        final d = deletionOf(
          _versionOf(row, null),
          nowMs: row.deletedAt ?? _writtenAt(slot, 0),
          deviceId: deviceId,
        );
        slot
          ..local = d
          ..unsent = d.sourceRef != null
          ..meet = 1;
      case null:
        break;
      case final RecordVersion v when next != null:
        if (contentTextOf(v) == contentTextOf(next)) {
          // Nothing another phone would see; the file's place may be new.
          slot.local = withLocalFields(v, localFieldsOf(next));
        } else {
          _write(
            slot,
            editedVersion(v, next, _stampOf(slot, row!, v.updatedAt)),
          );
        }
      case final RecordVersion v:
        // The row waits for a decision, nobody deleted it.
        if (row == null && slot.meet == 2) break;
        _write(
          slot,
          deletionOf(
            v,
            nowMs: row?.deletedAt ?? _writtenAt(slot, v.updatedAt),
            deviceId: deviceId,
          ),
        );
        // Nobody else ever had it.
        if (slot.serverRevision == null &&
            slot.sent.isEmpty &&
            RecordSyncStore.oldSourceOf(v) == null) {
          slot.unsent = false;
        }
      case final DeletedRecord d when next != null:
        await _back(slot, row!, d, next);
      default:
        break;
    }
  }

  /// When the row was written, for a writer that did not say so: a phone that
  /// was offline may hear of the others long after. A clock that was moved
  /// since [after] or is ahead of now says nothing.
  int _writtenAt(RecordSlot slot, int after) => switch (slot.writtenAt) {
    final int at when at > after && at <= nowMs => at,
    _ => nowMs,
  };

  /// The time a [row] was given its content, which came after [after]: the one
  /// its writer named, or else the one of the writing itself.
  RecordStamp _stampOf(RecordSlot slot, RecordRow row, int after) {
    final at = row.updatedAt ?? 0;
    return RecordStamp(
      nowMs: at > after ? at : _writtenAt(slot, after),
      deviceId: deviceId,
    );
  }

  /// The person brought a deleted record back.
  Future<void> _back(
    RecordSlot slot,
    RecordRow row,
    DeletedRecord d,
    RecordVersion v,
  ) async {
    if (d.mergedInto == null) {
      _write(slot, restoredVersion(d, v, _stampOf(slot, row, d.deletedAt)));
      return;
    }
    // It lives on under another id, or is deleted there.
    slot.rowChanged = true;
    final end = await of(finalIdOf(slot.id, await _mergedInto()));
    final was = end.local;
    if (end.resting || end.erased || was == null) return;
    if (was is DeletedRecord) {
      _write(end, restoredVersion(was, v, _stampOf(slot, row, was.deletedAt)));
      end.rowChanged = true;
    } else if (was is RecordVersion && contentTextOf(was) != contentTextOf(v)) {
      _kept.add((end.id, KeptVersion(kWholeRecord, v.toMap())));
    }
  }

  RecordVersion _versionOf(RecordRow row, RecordState? was) {
    final before = was is RecordVersion ? was : null;
    return RecordVersion(
      id: row.id,
      form: row.form!,
      kind: row.kind,
      kindVersion: row.kindVersion,
      sourceRef: row.sourceRef,
      naturalKey: row.naturalKey,
      occurredAt: row.occurredAt,
      recordedAt: row.recordedAt,
      localDay: row.localDay,
      utcOffsetMinutes: row.utcOffsetMinutes,
      source: row.source,
      updatedAt: row.updatedAt ?? row.recordedAt,
      deviceId: deviceId,
      payload: jsonDecode(row.payload) as Map<String, Object?>,
      // The row does not say what is open; it is the same as before.
      open: before?.open ?? const {},
      unknown: before?.unknown ?? const {},
    );
  }

  /// The person took value [index] of the open choice [shown]. False when it
  /// is no longer the one that was shown.
  Future<bool> choose(RecordChoice shown, int index) async {
    final slot = await of(shown.recordId);
    if (slot.resting || slot.erased) return false;
    final next = pickValue(slot.local, shown, index, _stamp);
    if (next == null) return false;
    _write(slot, next);
    slot.rowChanged = true;
    return true;
  }

  /// A change of the person, or one the rules ask for.
  void _write(RecordSlot slot, RecordState next) {
    if (!slot.unsent) {
      slot
        ..base = slot.serverRevision == null ? null : slot.local
        ..unsent = true;
    }
    _hold(slot, next);
  }

  void _hold(RecordSlot slot, RecordState next) {
    slot
      ..local = next
      ..touched = true
      ..waitsNoMore();
    if (slot.meet == 0) slot.meet = 1;
    if (next is RecordVersion) slot.form = next.form;
    if (next is DeletedRecord && next.mergedInto != null) {
      _merged?[slot.id] = next.mergedInto!;
    } else {
      _merged?.remove(slot.id);
    }
  }

  Future<Map<String, String>> _mergedInto() async {
    if (_merged case final all?) return all;
    final all = await store.mergedInto();
    for (final s in _slots.values) {
      if (s.local case DeletedRecord(mergedInto: final to?)) {
        all[s.id] = to;
      } else if (s.touched) {
        all.remove(s.id);
      }
    }
    return _merged = all;
  }

  // -------------------------------------------------------------------------
  // What the server holds.

  /// Whether one of [there] says something this phone wrote and has forgotten:
  /// then it was set back, and its name belongs to another line of history.
  Future<bool> isSetBack(Iterable<RemoteRecord> there) async {
    for (final r in there) {
      final state = r.state;
      if (state == null) continue;
      final line = await store.load(r.id);
      if (line.local is ErasedRecord) continue;
      final known = [line.local, line.base, ...line.sent].nonNulls.fold(
        const <String, int>{},
        (Writings all, s) => together(all, knownOf(s)),
      );
      if (wroteUnknown(state, deviceId, known)) return true;
    }
    return false;
  }

  /// Weighs the row [r] of the server against what this phone holds.
  Future<void> weigh(RemoteRecord r) async {
    final there = r.state;
    if (there is RecordVersion && !forms.contains(there.form)) return;
    final slot = await of(r.id);
    if (slot.erased || slot.resting) return;
    final moved =
        slot.serverRevision != r.version.revision ||
        slot.serverChange != r.version.change;
    final d = decideRecord(
      local: slot.local == null
          ? const Lookup.absent()
          : Lookup.found(slot.local!),
      unsent: slot.unsent,
      base: slot.base,
      sent: slot.sent,
      remote: there == null ? const Lookup.unreadable() : Lookup.found(there),
      remoteMoved: moved,
      stamp: _stamp,
    );
    _keep(r.id, d.kept);
    switch (d.action) {
      case RecordAction.hold || RecordAction.refuse:
        if (slot.unsent) {
          _wait(
            slot,
            d.action == RecordAction.refuse
                ? SyncSendReason.refused
                : r.refusal == SyncRefusal.updateApp
                ? SyncSendReason.newerFormat
                : SyncSendReason.unreadable,
          );
        }
        return;
      case RecordAction.erase:
        return;
      case RecordAction.keep:
        slot.touched = true;
      case RecordAction.take:
        final was = slot.local;
        _hold(slot, d.result!);
        slot
          ..base = null
          ..unsent = false
          ..rowChanged = slot.rowChanged || !_sameRow(was, d.result!);
      case RecordAction.send || RecordAction.merge:
        final was = slot.local;
        _hold(slot, d.result!);
        slot
          ..base = there
          ..unsent = true
          ..rowChanged = slot.rowChanged || !_sameRow(was, d.result!);
    }
    slot
      ..serverRevision = r.version.revision
      ..serverChange = r.version.change
      ..serverFormat = r.format;
    if (moved || !slot.unsent) slot.sent = [];
    if (d.carry case final v?) {
      await _carry(v, d.result! as DeletedRecord, d.carryBase);
    }
  }

  static bool _sameRow(RecordState? a, RecordState b) => switch ((a, b)) {
    (final RecordVersion x, final RecordVersion y) =>
      contentTextOf(x) == contentTextOf(y) &&
          canonicalText(localFieldsOf(x)) == canonicalText(localFieldsOf(y)) &&
          x.sourceRef == y.sourceRef &&
          x.naturalKey == y.naturalKey,
    (final DeletedRecord x, final DeletedRecord y) =>
      x.mergedInto == y.mergedInto,
    _ => false,
  };

  /// The change belongs to the record this one became.
  Future<void> _carry(
    RecordVersion v,
    DeletedRecord from,
    RecordVersion? base,
  ) async {
    final way = {from.id};
    String? next = from.mergedInto;
    while (next != null && way.add(next)) {
      next = switch ((await of(next)).local) {
        DeletedRecord(:final mergedInto) => mergedInto,
        _ => null,
      };
    }
    final c = decideCarried(
      carry: v,
      from: from,
      base: base,
      held: (id) => _slots[id]?.local,
      stamp: _stamp,
    );
    _keep(c.id, c.decision.kept);
    final result = c.decision.result;
    final target = await of(c.id);
    if (c.decision.action == RecordAction.refuse ||
        result == null ||
        target.erased ||
        target.resting) {
      return;
    }
    if (target.local == null) {
      // Not read yet: the change waits for it with the base it has.
      _hold(target, result);
      target
        ..base = c.base
        ..unsent = true;
    } else if (c.decision.action == RecordAction.take) {
      _hold(target, result);
    } else {
      _write(target, result);
    }
    target.rowChanged = true;
  }

  /// The server has no row for [id] any more. [hold]: this phone was away for
  /// so long that a deletion may have been forgotten there.
  Future<void> isGoneThere(String id, {required bool hold}) async {
    final slot = await of(id);
    if (slot.erased || slot.resting) return;
    slot
      ..serverRevision = null
      ..serverChange = null
      ..serverFormat = null
      ..sent = []
      ..base = null
      ..touched = true;
    if (slot.local is! RecordVersion || slot.unsent) return;
    if (hold) {
      slot.waitReason = kRecordHeld;
    } else {
      slot.unsent = true;
    }
  }

  // -------------------------------------------------------------------------
  // The same thing under two ids.

  /// Holds [id] against all that may be the same thing.
  Future<void> meet(String id) async {
    final slot = await of(id);
    if (slot.erased || slot.resting || slot.local == null) return;
    slot
      ..rowChanged = slot.rowChanged || slot.meet == 2
      ..meet = 0
      ..touched = true;
    final merged = await _mergedInto();
    switch (slot.local) {
      case final RecordVersion v when merged.isNotEmpty:
        final followed = followReferences(v, merged);
        if (!identical(followed, v)) {
          // Nobody wrote anything new, so nothing is sent for it.
          slot
            ..local = followed
            ..rowChanged = true;
        }
      case final DeletedRecord d when d.mergedInto != null:
        for (final other in await store.naming(id, _referring)) {
          final s = await of(other);
          if (s.erased || s.resting) continue;
          s.touched = true;
          if (s.meet == 0) s.meet = 1;
        }
        final end = await of(finalIdOf(id, merged));
        if (d.localFields.isNotEmpty) {
          if (end.local case final RecordVersion to when !end.resting) {
            final h = handOver(d, to);
            slot.local = h.deletions.single;
            end
              ..local = h.record
              ..touched = true
              ..rowChanged = true;
            _keep(end.id, h.kept);
          }
        }
      default:
    }
    await _saveLines();
    for (final other in await store.mayBeSame(slot.local!)) {
      final s = await of(other);
      if (s.erased || s.resting || s.local == null) continue;
      final d = decideTwins(slot.local!, s.local!, _stamp);
      if (d.nothing) continue;
      for (final next in <RecordState>[?d.record, ...d.deletions]) {
        final to = await of(next.id);
        _write(to, next);
        to.rowChanged = true;
      }
      _keep(d.record?.id ?? other, d.kept);
    }
  }

  // -------------------------------------------------------------------------
  // Sending.

  /// What of [id] goes out now, or null when it cannot. It is written down
  /// before the request: the answer may be lost, and the server have it.
  Future<RecordToSend?> toSend(String id) async {
    final slot = _slots[id] ??= await store.load(id);
    final state = slot.local;
    if (!slot.unsent || state == null || state is ErasedRecord) return null;
    final there = slot.serverFormat;
    final format = switch (state) {
      final RecordVersion v => SyncRecordFormat.writeFormat(
        v.form,
        v.kindVersion,
        onServer: there,
      ),
      _ => SyncRecordFormat.deletionFormat(
        'record',
        there ?? SyncRecordFormat.recordFormat,
      ),
    };
    if (format == null) {
      _wait(slot, SyncSendReason.newerFormat);
      return null;
    }
    final text = RecordStateText.write(state);
    if (slot.sent.isEmpty || RecordStateText.write(slot.sent.last) != text) {
      slot
        ..sent = [...slot.sent, state]
        ..touched = true;
    }
    return (
      state: state,
      over: switch (slot.serverRevision) {
        null => null,
        final revision => (revision: revision, change: slot.serverChange),
      },
      format: format,
    );
  }

  /// The server stored [what] as [version].
  Future<void> stored(RecordToSend what, ServerVersion version) async {
    final slot = _slots[what.state.id] ??= await store.load(what.state.id);
    if (slot.local == null) return;
    slot
      ..serverRevision = version.revision
      ..serverChange = version.change
      ..serverFormat = what.format
      ..sent = []
      ..touched = true
      ..waitsNoMore();
    if (RecordStateText.write(slot.local!) ==
        RecordStateText.write(what.state)) {
      slot
        ..unsent = false
        ..base = null;
    } else {
      slot.base = what.state;
    }
  }

  Future<void> waits(String id, SyncSendReason reason) async {
    final slot = _slots[id] ??= await store.load(id);
    if (slot.local != null) _wait(slot, reason);
  }

  void _wait(RecordSlot slot, SyncSendReason reason) {
    final tries = slot.waitTries + 1;
    final minutes = tries < 9
        ? 1 << tries
        : SyncSendQueue.longestWait.inMinutes;
    final longest = reason == SyncSendReason.quota
        ? SyncSendQueue.longestWaitForRoom.inMinutes
        : SyncSendQueue.longestWait.inMinutes;
    slot
      ..waitReason = reason.name
      ..waitTries = tries
      ..nextTryAt = reason.errorCode == null
          ? 0
          : nowMs + (minutes < longest ? minutes : longest) * 60000
      ..touched = true;
  }

  // -------------------------------------------------------------------------
  // Erasing for good.

  /// Everything of [id] goes; only the id stays until the server has answered.
  /// The mark of the erasure is written by the caller before.
  Future<void> eraseForGood(String id) async {
    final slot = _slots[id] ??= await store.load(id);
    _erase(slot, hadLine: true);
    slot.unsent = true;
  }

  Future<void> erasedThere(String id) async {
    final slot = _slots[id] ??= await store.load(id);
    _erase(slot, hadLine: true);
    slot.unsent = false;
  }

  // -------------------------------------------------------------------------

  void _keep(String id, List<KeptVersion> versions) {
    for (final v in versions) {
      _kept.add((id, v));
    }
  }

  Future<void> _saveLines() async {
    for (final slot in [..._slots.values]) {
      if (!slot.touched || slot.resting) continue;
      await store.save(slot);
      slot.touched = false;
    }
  }

  /// Writes everything. Versions that lost are kept first: a stop in between
  /// keeps them twice at most, never not at all.
  Future<void> finish() async {
    await _keepVersions();
    await _saveLines();
    final changed = [
      for (final s in _slots.values)
        if (s.rowChanged && !s.resting) s,
    ];
    if (changed.isNotEmpty) rowsChanged = true;
    for (final s in changed) {
      s.row = await store.rowOf(s.id);
    }
    // First what goes: of two rows only one may name an old record.
    for (final s in changed) {
      final state = s.local, row = s.row;
      if (row == null || state is RecordVersion) continue;
      if (state is DeletedRecord && state.mergedInto == null) {
        if (!row.deleted) await store.markDeleted(row, state.deletedAt);
      } else {
        await store.deleteRow(s.id);
      }
    }
    for (final s in changed) {
      if (s.local case final RecordVersion v) {
        if (await store.sourceIsTaken(v)) {
          s.meet = 2;
          await store.save(s);
          continue;
        }
        await store.putRow(v, s.row);
      }
    }
    for (final s in changed) {
      await store.markSeen(s.id);
      s.rowChanged = false;
    }
  }

  Future<void> _keepVersions() async {
    for (final (id, kept) in _kept) {
      final counts = _slots[id]?.local;
      final form = switch (counts) {
        RecordVersion(:final form) => form,
        _ => '${kept.version['form'] ?? _slots[id]?.form ?? ''}',
      };
      final lost = kept.part == kWholeRecord
          ? kept.version
          : <String, Object?>{
              'form': form,
              if (counts case RecordVersion(:final localDay))
                'localDay': localDay,
              'updatedAt': kept.version['updatedAt'],
              'deviceId': kept.version['deviceId'],
              'payload': {kept.part: kept.version['value']},
            };
      final stands = switch (counts) {
        final RecordVersion v => v.toMap(),
        DeletedRecord(:final deletedAt) => <String, Object?>{
          'form': form,
          'deletedAtEpochMs': deletedAt,
        },
        _ => <String, Object?>{'form': form},
      };
      final mine = lost['deviceId'] == deviceId;
      String? iso(Object? at) => at is int
          ? DateTime.fromMillisecondsSinceEpoch(at).toIso8601String()
          : null;
      final standsAt = iso(counts?.at), lostAt = iso(lost['updatedAt']);
      await HiveService.appendConflictAudit(
        ConflictAudit(
          entityType: 'record',
          entityId: id,
          detectedAtIso: DateTime.now().toIso8601String(),
          localUpdatedAtIso: mine ? lostAt : standsAt,
          remoteUpdatedAtIso: mine ? standsAt : lostAt,
          strategyUsed: 'record_rules',
          fieldDiffs: const [],
          chosenSide: mine ? 'remote' : 'local',
          localSnapshot: mine ? lost : stands,
          remoteSnapshot: mine ? stands : lost,
          needsReview: recordSyncFormOf(form)?.rule != RecordRule.later,
        ).toMap(),
      );
    }
    _kept.clear();
  }
}
