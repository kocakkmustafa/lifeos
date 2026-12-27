/// L2-132 — the version an undone tracker, entry or plan gets
/// ([UndoVersions]): later than what is stored here, than its deletion mark and
/// than now, by this device, still to be sent.
library;

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/sync_conflicts.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/write_gate/undo_versions.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

abstract final class TrackerUndoVersions {
  static const Map<String, String> _entityTypes = {
    'trackers': 'tracker',
    'tracker_entries': 'tracker_entry',
    'tracker_plans': 'tracker_plan',
  };

  static const Set<String> _stamps = {
    'updatedAtEpochMs',
    'deviceId',
    'localSyncPending',
    'localSyncCreated',
    'localSyncCreateAttempted',
    'lastSyncedAtEpochMs',
  };

  static void bind() {
    UndoVersions.restamp = restamp;
    UndoVersions.stampFields = (store, target) =>
        _parts(store, target) == null ? const {} : _stamps;
  }

  static (String box, String scope, String id)? _parts(
    StoreKind store,
    String target,
  ) {
    if (store != StoreKind.hive) return null;
    final parts = target.split('/');
    return parts.length < 3 || !_entityTypes.containsKey(parts.first)
        ? null
        : (parts[0], parts[1], parts.skip(2).join('/'));
  }

  /// Null: the undo would take a tracker away from under entries or plans that
  /// were written since.
  static Future<List<WriteStep>?> restamp(
    List<WriteStep> steps,
    int nowMs,
  ) async {
    if (!steps.any((s) => _parts(s.store, s.target) != null)) return steps;
    final device = await HiveService.getOrCreateDeviceId();
    final touched = {for (final s in steps) s.target};
    final out = <WriteStep>[];
    void add(
      WriteOp op,
      String target, [
      Map<String, Object?> payload = const {},
    ]) => out.add(
      WriteStep(
        stepNo: out.length,
        store: StoreKind.hive,
        op: op,
        target: target,
        payload: payload,
      ),
    );
    for (final s in steps) {
      final parts = _parts(s.store, s.target);
      if (parts == null) {
        out.add(
          WriteStep(
            stepNo: out.length,
            store: s.store,
            op: s.op,
            target: s.target,
            payload: s.payload,
          ),
        );
        continue;
      }
      final (box, scope, id) = parts;
      final now = HiveService.readTrackerRecordInScope(box, scope, id);
      final mark = HiveService.readTombstoneInScope(scope, id);
      final markTarget = TrackerHiveExecutor.target('tombstones', scope, id);
      final ownMark =
          !touched.contains(markTarget) && mark?['permanent'] != true;
      var at = nowMs;
      for (final before in [
        now?['updatedAtEpochMs'],
        mark?['deletedAtEpochMs'],
      ]) {
        if (before is int && before >= at) at = before + 1;
      }
      if (s.op == WriteOp.delete) {
        if (box == 'trackers' &&
            (HiveService.currentScope() != scope ||
                SyncConflicts.hasRecordsUnder(id))) {
          return null;
        }
        // Without a mark the version that was sent would come back.
        if (ownMark) {
          add(mark == null ? WriteOp.create : WriteOp.update, markTarget, {
            'id': id,
            'entityType': _entityTypes[box],
            'deletedAtEpochMs': at,
            'deviceId': device,
          });
        }
        add(WriteOp.delete, s.target);
        continue;
      }
      final row = {...s.payload, 'updatedAtEpochMs': at, 'deviceId': device};
      if (box == 'tracker_entries') {
        row['localSyncPending'] = true;
        for (final flag in ['localSyncCreated', 'localSyncCreateAttempted']) {
          // What the server has of it did not change with the undo.
          if (now == null) continue;
          now[flag] == true ? row[flag] = true : row.remove(flag);
        }
      }
      add(s.op, s.target, row);
      if (ownMark && mark != null) add(WriteOp.delete, markTarget);
    }
    return out;
  }
}
