/// L2-068 — the tracker kind's port to the tracker family (L2-041): one
/// journaled Hive step through the write gate, with the story key as
/// idempotency key, so the strip gets the journal id back and the undo of the
/// gate restores it.
library;

import 'package:lifeos/application/story/circumflex.dart';
import 'package:lifeos/application/story/kinds/category_kind.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart'
    as screen
    show TrackerWriter;
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/tracker_mutations.dart';
import 'package:lifeos/data/repositories/gate_writes.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// True when one more active tracker is allowed, given the active count now.
/// The chat path adds no limit of its own.
typedef TrackerLimit = bool Function(int activeNow);

/// The trackers screen's rule: below the free limit, or unlimited access.
bool productTrackerLimit(int activeNow) =>
    activeNow < screen.TrackerWriter.freeActiveLimit ||
    const PremiumService().hasAccess(PremiumFeature.unlimitedTrackers);

class GateTrackerStoryPort
    implements TrackerStoryPort, CategoryStoryPort, TrackerRowStory {
  GateTrackerStoryPort({
    required this.allowsOneMore,
    StoreExecutor? Function()? executor,
    DateTime Function()? clock,
    String? deviceId,
    Future<String?> Function()? readDeviceId,
    this.afterWrite,
  }) : _readDeviceId = readDeviceId ?? (() async => deviceId),
       _executor = executor ?? (() => TrackerEntryGateWriter.executor),
       _clock = clock ?? DateTime.now;

  /// The port the wiring installs: the screen's limit, the id of this device
  /// on each row as the screen puts it, and the screen's sync after a durable
  /// local write.
  factory GateTrackerStoryPort.product() => GateTrackerStoryPort(
    allowsOneMore: productTrackerLimit,
    readDeviceId: HiveService.getOrCreateDeviceId,
    afterWrite: SyncService.scheduleSync,
  );

  /// True when one more active tracker is allowed now.
  final TrackerLimit allowsOneMore;
  final StoreExecutor? Function() _executor;
  final DateTime Function() _clock;
  final Future<String?> Function() _readDeviceId;

  /// Called after a new applied write (the screen schedules its sync the same
  /// way); its failure never changes the answer.
  final Future<void> Function()? afterWrite;

  /// The scope of [ownerRef] when it is the active one; else null: another
  /// owner's trackers are never read from here.
  String? _activeScopeOf(String ownerRef) {
    final scope = ScopeService.currentScope();
    return ownerRefForScope(scope) == ownerRef ? scope : null;
  }

  @override
  bool allowsAnother(int activeNow) => allowsOneMore(activeNow);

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
            archived: (raw['isArchived'] ?? raw['isDeleted']) == true,
            yesNo: raw['valueType'] == TrackerValueType.boolean.name,
            target: Tracker.fromMap(raw).targetValue,
          ),
    ];
  }

  static WriteResult _refused(String why) =>
      WriteResult(status: WriteStatus.rejected, journalId: null, error: why);

  @override
  Future<WriteResult> writeTracker(
    KindWriteContext c, {
    required String title,
    required String unit,
    double? target,
  }) => _write(
    c,
    title,
    (id, now, device) => Tracker(
      id: id,
      title: title.trim(),
      icon: 'category',
      colorHex: '#5B8DEF',
      sortOrder: 0,
      isArchived: false,
      targetValue: target,
      valueType: TrackerValueType.numeric,
      unit: unit.trim(),
      deviceId: device,
      createdAtEpochMs: now,
      updatedAtEpochMs: now,
    ),
  );

  /// L2-069 — a yes/no category, as the categories screen makes one (its
  /// icon and colour), through the same queue, limit and name check.
  @override
  Future<WriteResult> writeCategory(
    KindWriteContext c, {
    required String title,
  }) => _write(
    c,
    title,
    (id, now, device) => Tracker(
      id: id,
      title: title.trim(),
      icon: categoryIcon,
      colorHex: '#5B8DEF',
      sortOrder: 0,
      isArchived: false,
      valueType: TrackerValueType.boolean,
      unit: '',
      deviceId: device,
      createdAtEpochMs: now,
      updatedAtEpochMs: now,
    ),
  );

  /// The icon the categories screen gives a new category.
  static final String categoryIcon = 0xe3af.toString();

  @override
  Future<WriteResult> amendTracker(
    KindWriteContext c, {
    required String title,
    ({double? value})? target,
  }) => _change(c, (row, known) {
    // Only a new name can meet another tracker's (an archived one too).
    if (renameMeets(title, '${row['title']}', [
      for (final t in known)
        if (t.id != c.recordId) t.title,
    ], trackerNameKey)) {
      return null;
    }
    return {
      ...row,
      'title': title.trim(),
      if (target != null && target.value != Tracker.fromMap(row).targetValue)
        'targetValue': target.value,
    };
  });

  @override
  Future<WriteResult> archiveTracker(KindWriteContext c) =>
      _change(c, (row, _) => {...row, 'isArchived': true});

  /// One change of the standing row [c] names, over the row as it is stored:
  /// what [change] does not name stays. Null from [change] = another record
  /// has the name.
  Future<WriteResult> _change(
    KindWriteContext c,
    Map<String, dynamic>? Function(
      Map<String, dynamic> row,
      List<KnownTracker> known,
    )
    change,
  ) => _queued(c, (scope, ex, known, device, checkCurrent) async {
    final id = c.recordId;
    final row = HiveService.readTrackerRecordInScope('trackers', scope, id);
    if (row == null || !known.any((t) => t.id == id && !t.archived)) {
      return _refused('gone');
    }
    final next = change(row, known);
    if (next == null) return _refused('exists');
    checkCurrent();
    return GateWrites.steps(
      StepsWriteRequest(
        kind: 'tracker',
        op: c.op,
        recordId: id,
        ownerRef: c.ownerRef,
        source: c.source,
        occurredAt: c.occurredAt.millisecondsSinceEpoch,
        idempotencyKey: c.key,
        steps: [
          WriteStep(
            stepNo: 0,
            store: StoreKind.hive,
            op: WriteOp.update,
            target: 'trackers/$scope/$id',
            // Later than the stored version, so a sync keeps the change.
            payload: TrackerEntryGateWriter.laterThanStored(
              'trackers',
              scope,
              id,
              {
                ...next,
                // Unread now: the author it had stays.
                'deviceId': device ?? row['deviceId'],
                'updatedAtEpochMs': _clock().millisecondsSinceEpoch,
              },
            ),
          ),
        ],
      ),
      ex,
      clock: _clock,
    );
  });

  Future<WriteResult> _write(
    KindWriteContext c,
    String title,
    Tracker Function(String id, int now, String? device) build,
  ) => _queued(c, (scope, ex, known, device, checkCurrent) async {
    final id = trackerIdOf(c.recordId);
    // Inside the queue: a tracker of the same name made meanwhile (the
    // screen, a sync) is never doubled; the item's own tracker is no other.
    final name = trackerNameKey(title);
    if (known.any((t) => t.id != id && trackerNameKey(t.title) == name)) {
      return _refused('exists');
    }
    final active = known.where((t) => !t.archived && t.id != id).length;
    if (!known.any((t) => t.id == id) && !allowsAnother(active)) {
      return _refused('limit');
    }
    checkCurrent();
    final tracker = build(id, _clock().millisecondsSinceEpoch, device);
    return GateWrites.steps(
      StepsWriteRequest(
        kind: 'tracker',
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
            target: 'trackers/$scope/$id',
            payload: tracker.toMap(),
          ),
        ],
      ),
      ex,
      clock: _clock,
    );
  });

  /// [body] in the trackers' own queue, with the owner's scope and records
  /// read there and the id of this device.
  Future<WriteResult> _queued(
    KindWriteContext c,
    Future<WriteResult> Function(
      String scope,
      StoreExecutor ex,
      List<KnownTracker> known,
      String? device,
      void Function() checkCurrent,
    )
    body,
  ) async {
    if (_executor() == null) return _refused('noGate');
    String? device;
    try {
      device = await _readDeviceId();
    } on Object {
      device = null; // a missing id never stops the write
    }
    WriteResult? answered;
    final WriteResult r;
    try {
      // Count and write in the trackers' own queue, as the screen does: a
      // tracker added there meanwhile is counted, a wipe cancels.
      r = await TrackerMutations.run((lease) async {
        final scope = _activeScopeOf(c.ownerRef);
        final ex = _executor();
        if (scope == null) return _refused('foreignOwner');
        if (ex == null) return _refused('noGate');
        final List<KnownTracker> known;
        try {
          known = existing(c.ownerRef)!;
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
          device,
          lease.checkCurrent,
        );
      });
    } on BackupOperationCancelled {
      // A write the gate already answered stays answered (a scope change after
      // it only cancels the lease); before that nothing was written.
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
