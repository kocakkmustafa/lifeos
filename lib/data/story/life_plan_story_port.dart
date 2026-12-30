/// L2-084 — the life plan kinds' port to the long-term goals of the main
/// database. The writes themselves are [LifePlanStoryWrites] (one journaled
/// Drift write through the gate the strip hands over); this port takes the
/// owner once, refuses another owner and reads only the owner's plans.
library;

import 'package:lifeos/application/story/circumflex.dart';
import 'package:lifeos/application/story/kinds/life_plan_kind.dart';
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/life_plan_story_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

export 'package:lifeos/data/write_families/families_084.dart'
    show LifePlanFamily, LifePlanProgressFamily;
export 'package:lifeos/data/repositories/write/life_plan_story_writes.dart'
    show
        kLifePlanKind,
        kLifePlanProgressKind,
        lifePlanIdOf,
        lifePlanProgressIdOf;

class GateLifePlanStoryPort implements LifePlanStoryPort, LifePlanRowStory {
  GateLifePlanStoryPort(
    AppDatabase db, {
    String Function()? scope,
    DateTime Function()? clock,
  }) : _writes = LifePlanStoryWrites(db),
       _scope = scope ?? ScopeService.currentScope,
       _clock = clock ?? DateTime.now;

  final LifePlanStoryWrites _writes;
  final String Function() _scope;
  final DateTime Function() _clock;

  /// The owner of the active scope when it is [ownerRef]; else null: another
  /// owner's rows are never read or written from here.
  OwnerAtWrite? _ownerOf(String ownerRef) {
    final o = OwnerAtWrite(_scope());
    return o.ownerRef == ownerRef ? o : null;
  }

  static WriteResult _rejected(String why) =>
      WriteResult(status: WriteStatus.rejected, error: why);

  LifePlanStoryWrite _write(KindWriteContext c, OwnerAtWrite owner) =>
      LifePlanStoryWrite(
        gate: c.gate,
        owner: owner,
        key: c.key,
        storyRecordId: c.recordId,
        source: c.source,
        occurredAt: c.occurredAt,
      );

  @override
  Future<List<KnownLifePlan>> plans(String ownerRef) async {
    final owner = _ownerOf(ownerRef);
    if (owner == null) return const [];
    return [
      for (final g in await _writes.activePlans(owner))
        KnownLifePlan(
          id: g.id,
          type: g.linkedModule ?? '',
          title: g.title,
          horizon: g.horizon,
        ),
    ];
  }

  @override
  Future<WriteResult> writePlan(
    KindWriteContext c, {
    required String type,
    required String title,
    required String horizon,
  }) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) return _rejected(kLifePlanForeignOwner);
    if (c.op != WriteOp.create) return _rejected('asked');
    final now = _clock();
    return _writes.writePlan(
      _write(c, owner),
      type: type,
      title: title.trim(),
      keyOf: lifePlanNameKey,
      horizon: horizon,
      targetDate: _targetDay(horizon, now),
      now: now.toUtc(),
    );
  }

  @override
  Future<WriteResult> writeProgress(
    KindWriteContext c, {
    required String plan,
    required double percent,
    required String day,
  }) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) return _rejected(kLifePlanForeignOwner);
    if (c.op != WriteOp.create || percent < 0 || percent > 100) {
      return _rejected('asked');
    }
    if (parseStoryDay(day) == null) return _rejected('asked');
    final hits = namedBy(
      await _writes.activePlans(owner),
      plan,
      nameOf: (g) => g.title,
      key: lifePlanNameKey,
    );
    if (hits.isEmpty) return _rejected('noPlan');
    if (hits.length > 1) return _rejected('twoPlans');
    return _writes.writeProgress(
      _write(c, owner),
      goalId: hits.single.id,
      percent: percent,
      day: day,
      now: _clock().toUtc(),
    );
  }

  /// The day [horizon] after [from]; empty without a horizon.
  static String _targetDay(String horizon, DateTime from) {
    final years = int.tryParse(horizon.replaceAll('Y', ''));
    return years == null
        ? ''
        : storyDay(DateTime(from.year + years, from.month, from.day));
  }

  @override
  Future<KnownLifePlanStep?> progressStep(String ownerRef, String id) async {
    final owner = _ownerOf(ownerRef);
    if (owner == null) return null;
    final hit = await _writes.standingStep(owner, id);
    if (hit == null) return null;
    return KnownLifePlanStep(
      id: id,
      plan: hit.plan.title,
      percent: hit.step.progressPercent,
      day: hit.step.date,
    );
  }

  @override
  Future<WriteResult> amendPlan(
    KindWriteContext c, {
    required String type,
    required String title,
    required String horizon,
  }) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) return _rejected(kLifePlanForeignOwner);
    return _writes.amendPlan(
      _write(c, owner),
      type: type,
      title: title.trim(),
      keyOf: lifePlanNameKey,
      horizon: horizon,
      // The time told counts from the day the plan was made.
      targetDateFrom: (made) => _targetDay(horizon, made.toLocal()),
      now: _clock().toUtc(),
    );
  }

  @override
  Future<WriteResult> removePlan(KindWriteContext c) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) return _rejected(kLifePlanForeignOwner);
    return _writes.removePlan(_write(c, owner), now: _clock().toUtc());
  }

  @override
  Future<WriteResult> amendProgress(
    KindWriteContext c, {
    required double percent,
    required String day,
  }) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) return _rejected(kLifePlanForeignOwner);
    return _writes.amendProgress(
      _write(c, owner),
      percent: percent,
      day: day,
      now: _clock().toUtc(),
    );
  }

  @override
  Future<WriteResult> removeProgress(KindWriteContext c) async {
    final owner = _ownerOf(c.ownerRef);
    if (owner == null) return _rejected(kLifePlanForeignOwner);
    return _writes.removeProgress(_write(c, owner), now: _clock().toUtc());
  }

  @override
  Future<Map<String, num>> progressCount(String ownerRef) async {
    final owner = _ownerOf(ownerRef);
    if (owner == null) return const {};
    var n = 0;
    for (final g in await _writes.activePlans(owner)) {
      n += (await _writes.progressOf(owner, g.id)).length;
    }
    return n == 0 ? const {} : {'count': n};
  }
}
