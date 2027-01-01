/// L2-069 — the plan kind's port to the tracker plans (L2-041): one journaled
/// Hive step through the write gate with the story key as idempotency key, so
/// the strip gets the journal id back and the undo of the gate restores it.
/// The category it names is read again inside the trackers' queue: a plan is
/// never written for a category that is gone, and never creates one.
library;

import 'package:lifeos/application/story/kinds/plan_kind.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/application/story/kinds/tracker_story_port.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/tracker_mutations.dart';
import 'package:lifeos/data/repositories/gate_writes.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_plan_gate_writer.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class GatePlanStoryPort implements PlanStoryPort, PlanRowStory {
  GatePlanStoryPort({
    StoreExecutor? Function()? executor,
    DateTime Function()? clock,
    Future<String?> Function()? deviceId,
    this.afterWrite,
  }) : _executor = executor ?? (() => TrackerEntryGateWriter.executor),
       _clock = clock ?? DateTime.now,
       _deviceId = deviceId ?? HiveService.getOrCreateDeviceId,
       _trackers = GateTrackerStoryPort(
         allowsOneMore: (_) => true,
         executor: executor,
       );

  /// The port the wiring installs: the screen's sync after a durable write.
  factory GatePlanStoryPort.product() =>
      GatePlanStoryPort(afterWrite: SyncService.scheduleSync);

  final StoreExecutor? Function() _executor;
  final DateTime Function() _clock;
  final Future<String?> Function() _deviceId;

  /// Reads categories and trackers as the tracker kind does (active owner
  /// only).
  final GateTrackerStoryPort _trackers;

  /// Called after a new applied write; its failure never changes the answer.
  final Future<void> Function()? afterWrite;

  String? _activeScopeOf(String ownerRef) {
    final scope = ScopeService.currentScope();
    return ownerRefForScope(scope) == ownerRef ? scope : null;
  }

  @override
  List<KnownTracker>? categories(String ownerRef) =>
      _trackers.existing(ownerRef);

  @override
  List<KnownPlan>? plans(String ownerRef) {
    if (_activeScopeOf(ownerRef) == null) return null;
    return [
      for (final raw in HiveService.readTrackerPlans())
        if (raw['id'] is String)
          KnownPlan(
            id: raw['id'] as String,
            trackerId:
                (raw['trackerId'] ?? raw['categoryId'])?.toString() ?? '',
            cadence: raw['cadence']?.toString() ?? 'daily',
            title: raw['title']?.toString() ?? '',
          ),
    ];
  }

  static WriteResult _refused(String why) =>
      WriteResult(status: WriteStatus.rejected, journalId: null, error: why);

  @override
  Future<WriteResult> writePlan(
    KindWriteContext c, {
    required String trackerId,
    required String cadence,
    required String title,
  }) async {
    if (_executor() == null) return _refused('noGate');
    final cad = PlanCadence.values.where((x) => x.name == cadence);
    if (cad.isEmpty) return _refused('cadence');
    return _queued(c, (scope, ex, known, plans, device, checkCurrent) async {
      final id = planIdOf(c.recordId);
      // Inside the queue: the category must still be there and active,
      // and the same plan made meanwhile is never doubled.
      if (!known.any((t) => t.id == trackerId && !t.archived)) {
        return _refused('noCategory');
      }
      if (plans.any(
        (p) => p.id != id && samePlan(p, trackerId, cadence, title),
      )) {
        return _refused('exists');
      }
      checkCurrent();
      final now = _clock().millisecondsSinceEpoch;
      final plan = TrackerPlan(
        id: id,
        trackerId: trackerId,
        cadence: cad.single,
        title: title.trim(),
        deviceId: device,
        createdAtEpochMs: now,
        updatedAtEpochMs: now,
      );
      return _commit(c, WriteOp.create, id, ex, [
        WriteStep(
          stepNo: 0,
          store: StoreKind.hive,
          op: WriteOp.create,
          target: 'tracker_plans/$scope/$id',
          payload: plan.toMap(),
        ),
      ]);
    });
  }

  @override
  Future<WriteResult> amendPlan(
    KindWriteContext c, {
    required String cadence,
    required String title,
  }) => _queued(c, (scope, ex, _, plans, device, checkCurrent) async {
    final id = c.recordId;
    final row = _standing(scope, id);
    final own = plans.where((p) => p.id == id).firstOrNull;
    if (row == null || own == null) return _refused('gone');
    // An old double keeps its words: only new words can meet another plan.
    if (!samePlan(own, own.trackerId, cadence, title) &&
        plans.any(
          (p) => p.id != id && samePlan(p, own.trackerId, cadence, title),
        )) {
      return _refused('exists');
    }
    checkCurrent();
    return _commit(c, c.op, id, ex, [
      WriteStep(
        stepNo: 0,
        store: StoreKind.hive,
        op: WriteOp.update,
        target: 'tracker_plans/$scope/$id',
        // Later than the stored version, so a sync keeps the change.
        payload:
            TrackerEntryGateWriter.laterThanStored('tracker_plans', scope, id, {
              ...row,
              'cadence': cadence,
              'title': title.trim(),
              'deviceId': device ?? row['deviceId'],
              'updatedAtEpochMs': _clock().millisecondsSinceEpoch,
            }),
      ),
    ]);
  });

  /// The deletion mark and the removal are one journaled write: an undo takes
  /// the mark away with the plan's return.
  @override
  Future<WriteResult> removePlan(KindWriteContext c) => _queued(c, (
    scope,
    ex,
    _,
    _,
    device,
    checkCurrent,
  ) async {
    final id = c.recordId;
    final row = _standing(scope, id);
    if (row == null) return _refused('gone');
    // Without its author other devices would not take the mark.
    if (device == null) {
      return const WriteResult(
        status: WriteStatus.failed,
        journalId: null,
        error: 'device',
      );
    }
    final now = _clock().millisecondsSinceEpoch;
    final stored = row['updatedAtEpochMs'];
    checkCurrent();
    return _commit(c, WriteOp.delete, id, ex, [
      WriteStep(
        stepNo: 0,
        store: StoreKind.hive,
        op: WriteOp.create,
        target: 'tombstones/$scope/$id',
        payload: {
          'id': id,
          'entityType': TrackerPlanGateWriter.kind,
          'deletedAtEpochMs': stored is int && stored >= now ? stored + 1 : now,
          'deviceId': device,
        },
      ),
      WriteStep(
        stepNo: 1,
        store: StoreKind.hive,
        op: WriteOp.delete,
        target: 'tracker_plans/$scope/$id',
        payload: const {},
      ),
    ]);
  });

  /// The stored plan [id]; null when it is gone or marked deleted.
  static Map<String, dynamic>? _standing(String scope, String id) =>
      HiveService.readTombstoneInScope(scope, id) != null
      ? null
      : HiveService.readTrackerRecordInScope('tracker_plans', scope, id);

  Future<WriteResult> _commit(
    KindWriteContext c,
    WriteOp op,
    String id,
    StoreExecutor ex,
    List<WriteStep> steps,
  ) => GateWrites.steps(
    StepsWriteRequest(
      kind: TrackerPlanGateWriter.kind,
      op: op,
      recordId: id,
      ownerRef: c.ownerRef,
      source: c.source,
      occurredAt: c.occurredAt.millisecondsSinceEpoch,
      idempotencyKey: c.key,
      steps: steps,
    ),
    ex,
    clock: _clock,
  );

  /// [body] in the trackers' own queue, with the owner's scope, records and
  /// plans read there and the id of this device.
  Future<WriteResult> _queued(
    KindWriteContext c,
    Future<WriteResult> Function(
      String scope,
      StoreExecutor ex,
      List<KnownTracker> known,
      List<KnownPlan> plans,
      String? device,
      void Function() checkCurrent,
    )
    body,
  ) async {
    if (_executor() == null) return _refused('noGate');
    String? device;
    try {
      device = await _deviceId();
    } on Object {
      device = null; // sync fills it, as for a tracker
    }
    WriteResult? answered;
    final WriteResult r;
    try {
      r = await TrackerMutations.run((lease) async {
        final scope = _activeScopeOf(c.ownerRef);
        final ex = _executor();
        if (scope == null) return _refused('foreignOwner');
        if (ex == null) return _refused('noGate');
        final List<KnownTracker> known;
        final List<KnownPlan> plans;
        try {
          known = categories(c.ownerRef)!;
          plans = this.plans(c.ownerRef)!;
        } on Object {
          return const WriteResult(
            status: WriteStatus.failed,
            journalId: null,
            error: 'unread',
          );
        }
        return answered = await body(
          scope,
          ex,
          known,
          plans,
          device,
          lease.checkCurrent,
        );
      });
    } on BackupOperationCancelled {
      final done = answered;
      if (done?.journalId != null) return done!;
      return const WriteResult(
        status: WriteStatus.failed,
        journalId: null,
        error: 'cancelled',
      );
    }
    if (r.status == WriteStatus.applied && !r.duplicate) {
      try {
        await afterWrite?.call();
      } on Object {
        // The sync worker tries again on its own schedule.
      }
    }
    return r;
  }
}
