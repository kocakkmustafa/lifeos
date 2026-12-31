/// L2-067, L2-080 — the rows of the asset family as the asset kind sees them,
/// its port, and the correction or deletion of ONE saved row.
library;

import 'package:lifeos/application/story/circumflex.dart';
import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/finance_story_words.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// A thing of the owner as the asset screens read it (not deleted).
class AssetThing {
  const AssetThing({
    required this.id,
    required this.name,
    required this.kind,
    this.warrantyUntil,
    this.purchaseDate,
  });
  final String id;
  final String name;
  final String kind;
  final String? warrantyUntil;
  final String? purchaseDate;
}

/// An open reminder of a thing of the owner (not deleted).
class AssetDue {
  const AssetDue({
    required this.id,
    required this.assetId,
    required this.kind,
    this.dueDate,
    this.dueKm,
  });
  final String id;
  final String assetId;
  final String kind;
  final String? dueDate;
  final double? dueKm;
}

/// The asset family of L2-042 seen by this kind. The app binds it at start;
/// null = not bound (the writer answers noGate). Every method serves
/// [ownerRef] only and throws for another active owner; the three writes run
/// inside the gate's transaction only.
abstract interface class AssetStoryPort {
  Future<List<AssetThing>> things(String ownerRef);
  Future<List<AssetDue>> reminders(String ownerRef);

  /// A new thing [id]; no cost (the cost is the expense's).
  Future<void> createThing(
    String ownerRef,
    String id, {
    required String name,
    required String kind,
    String? purchaseDate,
    String? warrantyUntil,
  });

  /// The warranty date of the owner's thing [assetId].
  Future<void> setWarranty(String ownerRef, String assetId, String day);

  /// Reminder [row]: a new row, or ([create] false) the due of that row.
  Future<void> putReminder(
    String ownerRef,
    AssetDue row, {
    required bool create,
  });
}

/// L2-080 — what the asset family offers the history beside its port: the
/// change and the deletion of ONE standing row of [ownerRef], found by its
/// id, inside the gate's transaction only. A port without it takes neither.
abstract interface class AssetRowStory {
  /// Name, class, purchase and warranty day of thing [row]; the rest stays.
  Future<void> amendThing(String ownerRef, AssetThing row);

  /// Marks thing [id] deleted; throws [AssetInUse] when something hangs on it.
  Future<void> removeThing(String ownerRef, String id);

  /// A reminder or a maintenance record of thing [id] stands.
  Future<bool> thingInUse(String ownerRef, String id);

  /// Kind and due of reminder [row]; its thing and the rest stay.
  Future<void> amendReminder(String ownerRef, AssetDue row);

  /// Marks reminder [id] deleted.
  Future<void> removeReminder(String ownerRef, String id);
}

/// A thing with standing records or reminders is not deleted from the
/// history: they would be left without their thing.
class AssetInUse implements Exception {
  const AssetInUse();
}

class _ThingRows implements StoryRowEditor<AssetThing> {
  const _ThingRows(this.rows);
  final AssetRowStory rows;
  @override
  Future<void> amend(String ownerRef, String recordId, AssetThing row) =>
      rows.amendThing(ownerRef, row);
  @override
  Future<void> remove(String ownerRef, String recordId) =>
      rows.removeThing(ownerRef, recordId);
}

class _ReminderRows implements StoryRowEditor<AssetDue> {
  const _ReminderRows(this.rows);
  final AssetRowStory rows;
  @override
  Future<void> amend(String ownerRef, String recordId, AssetDue row) =>
      rows.amendReminder(ownerRef, row);
  @override
  Future<void> remove(String ownerRef, String recordId) =>
      rows.removeReminder(ownerRef, recordId);
}

abstract final class AssetStoryPorts {
  static AssetStoryPort? current;
}

/// A correction or a deletion of the saved thing or reminder [c] names.
Future<KindWriteResult> assetRowChange(
  AssetProposal p,
  KindWriteContext c,
  AssetStoryPort port,
  String Function() activeOwner,
) async {
  KindWriteResult refused(String why) => KindWriteResult(
    StoryWriteStatus.rejected,
    recordId: c.recordId,
    error: why,
  );
  final rows = port is AssetRowStory ? port as AssetRowStory : null;
  // A warranty date is a value of its thing, no record of its own.
  if (rows == null || p.act == AssetAct.warranty) return refused('op');
  if (p.act == AssetAct.reminder) {
    return storyRowChange<AssetDue>(
      c,
      kind: assetReminderJournalKind,
      editor: _ReminderRows(rows),
      activeOwner: activeOwner,
      row: c.op == WriteOp.delete
          ? null
          : AssetDue(
              id: c.recordId,
              assetId: p.thingId!,
              kind: p.reminderKind!,
              dueDate: p.dueDay,
              dueKm: p.dueKm,
            ),
      taken: () async => nameTakenBy(
        await port.reminders(c.ownerRef),
        c.recordId,
        idOf: (d) => d.id,
        keyOf: (d) => (d.assetId, d.kind),
        key: (p.thingId, p.reminderKind),
      ),
    );
  }
  if (c.op == WriteOp.delete) {
    try {
      if (await rows.thingInUse(c.ownerRef, c.recordId)) {
        return refused('inUse');
      }
    } on Object catch (e) {
      return KindWriteResult(
        StoryWriteStatus.failed,
        recordId: c.recordId,
        error: e.runtimeType.toString(),
      );
    }
  }
  return storyRowChange<AssetThing>(
    c,
    kind: assetJournalKind,
    editor: _ThingRows(rows),
    activeOwner: activeOwner,
    row: c.op == WriteOp.delete
        ? null
        : AssetThing(
            id: c.recordId,
            name: p.name!,
            kind: p.thingKind!,
            purchaseDate: p.purchaseDay,
            warrantyUntil: p.warrantyUntil,
          ),
    taken: () async =>
        nameTakenBy(
          await port.things(c.ownerRef),
          c.recordId,
          idOf: (t) => t.id,
          keyOf: (t) => assetNameKey(t.name),
          key: assetNameKey(p.name!),
        ) ||
        nameTakenBy(
          await port.things(c.ownerRef),
          c.recordId,
          idOf: (t) => t.id,
          keyOf: (t) => spelledKey(t.name),
          key: spelledKey(p.name!),
        ),
  );
}
