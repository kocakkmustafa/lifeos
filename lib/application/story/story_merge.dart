/// L2-062 — items of a new input against the open strip and the saved
/// records (requests/L2-062.md section 14 point 9). Called by the strip state
/// of L2-054.
library;

import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart'
    show DuplicateVerdict;
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// [incoming] merged into [open]: an item whose kind's `sameProposal` holds
/// for a still-open item of the same owner from ANOTHER input becomes an
/// alternative of it (two parts of one story are two records, never one;
/// [splitAlternative] takes a merged one out again, so both can be kept);
/// one whose kind's `same` holds for a saved record of [ownerRef] becomes a
/// conflict item (keep the existing by default). The rest are added. Nothing
/// is ever merged by itself into a saved record.
Future<List<StripItem>> mergeIncoming(
  List<StripItem> open,
  List<StripItem> incoming, {
  required StoryKinds kinds,
  required String ownerRef,
  required DateTime now,
}) async {
  final out = [...open];
  for (final item in incoming) {
    final kind = kinds.byId(item.proposal.kindId);
    final dup = kind is KindDuplicates ? kind as KindDuplicates : null;
    if (dup == null) {
      out.add(item);
      continue;
    }
    final at = out.indexWhere(
      (o) =>
          o.state == StripItemState.open &&
          item.origin != StoryOrigin.example &&
          o.origin != StoryOrigin.example &&
          item.input.origin != StoryOrigin.example &&
          o.input.origin != StoryOrigin.example &&
          o.alternatives.every((a) => a.input.inputId != item.input.inputId) &&
          o.input.ownerRef == ownerRef &&
          item.input.ownerRef == ownerRef &&
          o.proposal.kindId == item.proposal.kindId &&
          dup.sameProposal(o.proposal, item.proposal),
    );
    if (at >= 0) {
      final o = out[at];
      out[at] = o.copyWith(
        alternatives: [...o.alternatives, ...item.alternatives],
      );
      continue;
    }
    final twin =
        item.input.ownerRef == ownerRef &&
            item.origin != StoryOrigin.example &&
            item.input.origin != StoryOrigin.example
        ? await savedTwin(dup, item.proposal, ownerRef)
        : null;
    out.add(
      twin == null
          ? item
          : item.copyWith(
              duplicate: DuplicateVerdict.likely,
              existing: twin,
              conflict: ConflictChoice.keepExisting,
            ),
    );
  }
  return out;
}

/// Takes alternative [index] of a merged [item] out as an item of its own
/// (the person says the two are different records): the rest keeps the item
/// id, the taken one gets an id of its own, so each has its own write key.
/// Only an open item with more than one alternative is split; the caller
/// checks both again ([StoryCommit.split] does both steps).
(StripItem, StripItem)? splitAlternative(StripItem item, int index) {
  if (item.state != StripItemState.open ||
      item.alternatives.length < 2 ||
      index < 0 ||
      index >= item.alternatives.length) {
    return null;
  }
  final taken = item.alternatives[index];
  final rest = [...item.alternatives]..removeAt(index);
  final shown = item.shown == index
      ? 0
      : (item.shown > index ? item.shown - 1 : item.shown);
  return (
    item.copyWith(alternatives: rest, shown: shown),
    item.copyWith(
      itemId: '${item.itemId}~${taken.input.inputId}',
      alternatives: [taken],
      shown: 0,
    ),
  );
}
