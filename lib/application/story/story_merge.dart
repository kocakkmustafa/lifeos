/// L2-062 — items of a new input against the open strip and the saved
/// records (requests/L2-062.md section 14 point 9). Called by the strip state
/// of L2-054.
library;

import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart'
    show DuplicateVerdict;
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';

/// [incoming] merged into [open]: an item whose kind's `sameProposal` holds
/// for a still-open item of the same owner becomes an alternative of it;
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
    final day = item.proposal.field('day')?.value;
    ExistingRecord? twin;
    if (day is String && item.input.ownerRef == ownerRef) {
      for (final e in await dup.existingOn(ownerRef, day)) {
        if (dup.same(item.proposal, e)) {
          twin = e;
          break;
        }
      }
    }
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
