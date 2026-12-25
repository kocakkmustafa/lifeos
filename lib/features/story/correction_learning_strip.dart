/// L2-085 — the strip uses the rules learned from corrections: before the
/// items of a new story reach the strip, each one's shown proposal gets the
/// values the owner's active rules give, read from the words of ITS OWN part
/// of the story (never the whole story). Each value is put in as a fix of
/// the strip (checked again, shown, nothing written). Nothing while
/// [kCorrectionLearning] is off; the engine itself reads the learning switch
/// and the area's memory permission again.
library;

import 'package:lifeos/application/story/correction_learning.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_kind.dart' show KindPrepare;
import 'package:lifeos/domain/story/story_origin.dart' show originRefOf;
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/shared/widgets/correction_learning_ui.dart'
    show correctionLearningOn;
import 'package:lifeos/shared/widgets/story_history_screen.dart'
    show storyHistoryNow;

bool _same(Object? a, Object? b) =>
    a is num && b is num ? a.toDouble() == b.toDouble() : a == b;

/// [items] with the learned values of [ownerRef]'s rules. A failure leaves
/// an item as it was (the person sees and fixes what was said).
///
/// [prepared]: which items take their rules in this call. A kind with a
/// prepare step builds some fields only there (the person's card), so its
/// items take their rules once, right after the strip's first prepare
/// (`true`); the others take them before the strip (`false`); `null` = all.
Future<List<StripItem>> learnedStripItems(
  List<StripItem> items, {
  required String ownerRef,
  required String Function() activeOwner,
  required StoryCommit commit,
  required DateTime now,
  StoryKinds? kinds,
  CorrectionLearning? learning,
  bool? prepared,
}) async {
  if (!correctionLearningOn || items.isEmpty) return items;
  final l =
      learning ??
      switch (storyHistoryNow(activeOwner: activeOwner, kinds: kinds)) {
        null => null,
        final h => CorrectionLearning(history: h, activeOwner: activeOwner),
      };
  if (l == null) return items;
  final out = <StripItem>[];
  for (final item in items) {
    var it = item;
    try {
      final hasPrepare =
          (kinds ?? commit.kinds).byId(item.proposal.kindId) is KindPrepare;
      if ((prepared == null || prepared == hasPrepare) &&
          item.source == null &&
          item.input.ownerRef == ownerRef &&
          item.state == StripItemState.open &&
          item.origin != StoryOrigin.example &&
          item.input.origin != StoryOrigin.example) {
        final p = item.proposal;
        final adjusted = await l.adjust(ownerRef, p, originRefOf(item).words);
        if (!identical(adjusted, p)) {
          for (final f in adjusted.fields) {
            if (_same(p.field(f.key)?.value, f.value)) continue;
            it = commit.fix(it, f.key, f.value, now);
          }
        }
      }
    } on Object {
      it = item;
    }
    out.add(it);
  }
  return out;
}
