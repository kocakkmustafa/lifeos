/// L2-080 — reads the life records a story saved back for the history:
/// tracker, category, plan of a category, life plan, progress step, thing and
/// reminder, through the ports the kinds write with. A deleted, an archived,
/// a missing or another owner's record reads as null.
library;

import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/asset_story_port.dart'
    show AssetForeignOwner;
import 'package:lifeos/application/story/kinds/category_kind.dart';
import 'package:lifeos/application/story/kinds/life_plan_kind.dart';
import 'package:lifeos/application/story/kinds/plan_kind.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

const _span = SourceSpan(0, 0);

abstract class _LifeReader extends StoryRowReader {
  const _LifeReader();

  @override
  Set<WriteOp> get ops => const {WriteOp.update, WriteOp.delete};
}

KnownTracker? _standing(List<KnownTracker>? rows, String id) =>
    rows?.where((t) => t.id == id && !t.archived).firstOrNull;

class TrackerRecordReader extends _LifeReader {
  const TrackerRecordReader();

  /// The unit stays: the entries were kept in it.
  @override
  Set<String> editable(Proposal now) => const {'title', 'target'};

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final r = _standing(
      TrackerStoryPorts.current?.existing(ownerRef),
      recordId,
    );
    if (r == null) return null;
    final target = r.target;
    return TrackerProposal(
      partIndex: 0,
      span: _span,
      savedId: r.id,
      title: savedField('title', const TextSpec(maxLength: 60), r.title),
      unit: savedField('unit', const TextSpec(maxLength: 12), r.unit),
      target: savedField(
        'target',
        QuantitySpec([r.unit]),
        target == null ? null : Quantity(target, r.unit),
      ),
    );
  }
}

class CategoryRecordReader extends _LifeReader {
  const CategoryRecordReader();

  @override
  Set<String> editable(Proposal now) => const {'title'};

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final r = _standing(
      CategoryStoryPorts.current?.existing(ownerRef),
      recordId,
    );
    if (r == null) return null;
    return CategoryProposal(
      partIndex: 0,
      span: _span,
      savedId: r.id,
      title: savedField('title', const TextSpec(maxLength: 60), r.title),
    );
  }
}

class PlanRecordReader extends _LifeReader {
  const PlanRecordReader();

  /// The plan stays with its category.
  @override
  Set<String> editable(Proposal now) => const {'cadence', 'title'};

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final port = PlanStoryPorts.current;
    final r = port?.plans(ownerRef)?.where((p) => p.id == recordId).firstOrNull;
    if (port == null || r == null) return null;
    final category = port
        .categories(ownerRef)
        ?.where((t) => t.id == r.trackerId)
        .firstOrNull;
    return PlanProposal(
      partIndex: 0,
      span: _span,
      savedId: r.id,
      category: savedField(
        'category',
        const TextSpec(maxLength: 60),
        category?.title,
      ),
      cadence: savedField('cadence', const ChoiceSpec(planCadences), r.cadence),
      title: savedField('title', const TextSpec(maxLength: 120), r.title),
    );
  }
}

class LifePlanRecordReader extends _LifeReader {
  const LifePlanRecordReader();

  @override
  Set<String> editable(Proposal now) => const {'type', 'title', 'horizon'};

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final rows = await LifePlanStoryPorts.current?.plans(ownerRef);
    final r = rows?.where((p) => p.id == recordId).firstOrNull;
    if (r == null) return null;
    return LifePlanProposal(
      partIndex: 0,
      span: _span,
      type: savedField('type', const ChoiceSpec(lifePlanTypes), r.type),
      title: savedField('title', const TextSpec(maxLength: 120), r.title),
      horizon: savedField(
        'horizon',
        const ChoiceSpec(lifePlanHorizons),
        r.horizon.isEmpty ? null : r.horizon,
      ),
    );
  }
}

class LifePlanProgressRecordReader extends _LifeReader {
  const LifePlanProgressRecordReader();

  /// The step stays under its plan.
  @override
  Set<String> editable(Proposal now) => const {'percent', 'day'};

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final port = LifePlanStoryPorts.current;
    if (port is! LifePlanRowStory) return null;
    final r = await (port as LifePlanRowStory).progressStep(ownerRef, recordId);
    if (r == null) return null;
    return LifePlanProgressProposal(
      partIndex: 0,
      span: _span,
      said: '',
      saidAt: -1,
      plan: savedField('plan', const TextSpec(maxLength: 120), r.plan),
      percent: savedField(
        'percent',
        const QuantitySpec(['percent']),
        Quantity(r.percent, 'percent'),
      ),
      day: savedField('day', const DaySpec(), r.day),
    );
  }
}

/// A record of the asset kind is a thing (a warranty date is a value of it)
/// or a reminder of a thing.
class AssetRecordReader extends _LifeReader {
  const AssetRecordReader();

  /// A reminder stays with its thing.
  @override
  Set<String> editable(Proposal now) =>
      now is AssetProposal && now.act == AssetAct.reminder
      ? const {'reminder', 'due', 'km'}
      : const {'name', 'kind', 'day', 'warranty'};

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    final port = AssetStoryPorts.current;
    if (port == null) return null;
    final List<AssetThing> things;
    final List<AssetDue> dues;
    try {
      things = await port.things(ownerRef);
      dues = await port.reminders(ownerRef);
    } on AssetForeignOwner {
      return null;
    }
    final thing = things.where((t) => t.id == recordId).firstOrNull;
    if (thing != null) {
      return AssetProposal(
        act: AssetAct.thing,
        partIndex: 0,
        span: _span,
        words: '',
        wordsAt: -1,
        saved: (name: thing.name, kind: thing.kind, due: null),
        fields: [
          savedField('name', const TextSpec(maxLength: 60), thing.name),
          savedField('kind', const ChoiceSpec(assetClasses), thing.kind),
          savedField('day', const DaySpec(), thing.purchaseDate),
          savedField('warranty', const DaySpec(), thing.warrantyUntil),
        ],
      );
    }
    final due = dues.where((d) => d.id == recordId).firstOrNull;
    final of = things.where((t) => t.id == due?.assetId).firstOrNull;
    if (due == null || of == null) return null;
    final km = due.dueKm;
    return AssetProposal(
      act: AssetAct.reminder,
      partIndex: 0,
      span: _span,
      words: '',
      wordsAt: -1,
      prepared: true,
      saved: (name: null, kind: due.kind, due: due.dueDate),
      fields: [
        savedField(
          'thing',
          ChoiceSpec(
            [assetOptionOf(of.id)],
            names: {assetOptionOf(of.id): of.name, of.id: of.name},
          ),
          of.id,
        ),
        savedField('reminder', const ChoiceSpec(assetReminderKinds), due.kind),
        savedField('due', const DaySpec(), due.dueDate),
        savedField(
          'km',
          const QuantitySpec(['km']),
          km == null ? null : Quantity(km, 'km'),
        ),
      ],
    );
  }
}
