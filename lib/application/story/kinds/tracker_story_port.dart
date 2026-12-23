/// L2-068 — the tracker kind's port to the tracker family (L2-041): one
/// journaled Hive step through the write gate, with the story key as
/// idempotency key, so the strip gets the journal id back and the undo of the
/// gate restores it.
library;

import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/repositories/gate_writes.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Free plan limit of active trackers, the same rule as the trackers screen
/// (`TrackerWriter.freeActiveLimit` with the unlimited-trackers access). The
/// chat path adds no limit of its own.
typedef TrackerLimit = bool Function(int activeNow);

class GateTrackerStoryPort implements TrackerStoryPort {
  GateTrackerStoryPort({
    required this.allowsOneMore,
    StoreExecutor? Function()? executor,
    DateTime Function()? clock,
    this.deviceId,
  }) : _executor = executor ?? (() => TrackerEntryGateWriter.executor),
       _clock = clock ?? DateTime.now;

  /// True when one more active tracker is allowed now.
  final TrackerLimit allowsOneMore;
  final StoreExecutor? Function() _executor;
  final DateTime Function() _clock;
  final String? deviceId;

  /// The scope of [ownerRef] when it is the active one; else null: another
  /// owner's trackers are never read from here.
  String? _activeScopeOf(String ownerRef) {
    final scope = ScopeService.currentScope();
    return ownerRefForScope(scope) == ownerRef ? scope : null;
  }

  @override
  List<KnownTracker>? existing(String ownerRef) {
    if (_activeScopeOf(ownerRef) == null) return null;
    return [
      for (final raw in HiveService.readTrackers())
        if (raw['id'] is String)
          KnownTracker(
            id: raw['id'] as String,
            title: raw['title']?.toString() ?? '',
            unit: raw['unit']?.toString() ?? '',
            archived: raw['isArchived'] == true,
          ),
    ];
  }

  @override
  Future<WriteResult> writeTracker(
    KindWriteContext c, {
    required String title,
    required String unit,
    double? target,
  }) async {
    final scope = _activeScopeOf(c.ownerRef);
    final ex = _executor();
    if (scope == null || ex == null) {
      return WriteResult(
        status: WriteStatus.rejected,
        journalId: null,
        error: scope == null ? 'foreignOwner' : 'noGate',
      );
    }
    final active = existing(c.ownerRef)!.where((t) => !t.archived).length;
    if (!allowsOneMore(active)) {
      return const WriteResult(
        status: WriteStatus.rejected,
        journalId: null,
        error: 'limit',
      );
    }
    final now = _clock().millisecondsSinceEpoch;
    final tracker = Tracker(
      id: c.recordId,
      title: title.trim(),
      icon: 'category',
      colorHex: '#5B8DEF',
      sortOrder: 0,
      isArchived: false,
      targetValue: target,
      valueType: TrackerValueType.numeric,
      unit: unit.trim(),
      deviceId: deviceId,
      createdAtEpochMs: now,
      updatedAtEpochMs: now,
    );
    return GateWrites.steps(
      StepsWriteRequest(
        kind: 'tracker',
        op: WriteOp.create,
        recordId: c.recordId,
        ownerRef: c.ownerRef,
        source: c.source,
        occurredAt: c.occurredAt.millisecondsSinceEpoch,
        idempotencyKey: c.key,
        steps: [
          WriteStep(
            stepNo: 0,
            store: StoreKind.hive,
            op: WriteOp.create,
            target: 'trackers/$scope/${c.recordId}',
            payload: tracker.toMap(),
          ),
        ],
      ),
      ex,
      clock: _clock,
    );
  }
}
