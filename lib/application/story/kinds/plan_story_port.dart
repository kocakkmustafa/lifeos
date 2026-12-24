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

class GatePlanStoryPort implements PlanStoryPort {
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
        final id = planIdOf(c.recordId);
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
        lease.checkCurrent();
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
        return answered = await GateWrites.steps(
          StepsWriteRequest(
            kind: TrackerPlanGateWriter.kind,
            op: WriteOp.create,
            recordId: id,
            ownerRef: c.ownerRef,
            source: c.source,
            occurredAt: c.occurredAt.millisecondsSinceEpoch,
            idempotencyKey: c.key,
            steps: [
              WriteStep(
                stepNo: 0,
                store: StoreKind.hive,
                op: WriteOp.create,
                target: 'tracker_plans/$scope/$id',
                payload: plan.toMap(),
              ),
            ],
          ),
          ex,
          clock: _clock,
        );
      });
    } on BackupOperationCancelled {
      final done = answered;
      if (done != null) return done;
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
