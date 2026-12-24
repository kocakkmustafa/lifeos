/// L2-066 — the first story and the suggestion bubbles of a story surface.
///
/// A bubble either SHOWS an example story ([BubbleAct.example]: the story
/// runs through the confirm strip as `StoryOrigin.example`, so the person sees
/// what would happen, and nothing is ever written) or FILLS the composer with
/// a sentence the person may change and send themselves ([BubbleAct.fill]).
/// A bubble never writes a record.
///
/// A bubble the person closed or used is not shown again for that owner
/// (`BubbleMemory`); every bubble id appears at most once.
library;

import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';

enum BubbleAct { example, fill }

class StoryBubble {
  const StoryBubble(this.id, this.act, this.text);

  /// Stable over versions and languages: it is what the memory keeps.
  final String id;
  final BubbleAct act;

  /// The sentence, in the app language.
  final String text;
}

/// Id of the first story: an example with two areas (money and sleep).
const String firstStoryBubbleId = 'first_story';

/// The first story: two existing chat examples of two areas in one sentence,
/// so every language shows the same two items ("120 € groceries, slept 7
/// hours"). Built from texts the parser test of the chat examples already
/// proves in every language.
String firstStoryText(AppLocalizations l) =>
    '${l.chatExampleExpense}, ${l.chatExampleSleep}';

/// Every bubble in the order a surface shows them; ids are unique.
List<StoryBubble> storyBubbles(AppLocalizations l) => [
  StoryBubble(firstStoryBubbleId, BubbleAct.example, firstStoryText(l)),
  StoryBubble('fill_water', BubbleAct.fill, l.chatExampleWater),
  StoryBubble('fill_expense', BubbleAct.fill, l.chatExampleExpense),
  StoryBubble('fill_sleep', BubbleAct.fill, l.chatExampleSleep),
  StoryBubble('fill_mood', BubbleAct.fill, l.chatExampleMood),
];

/// The bubbles to show: closed ones never, each id once, at most [max].
/// The first story stays first while it is open, so an empty surface always
/// starts with it.
List<StoryBubble> visibleBubbles(
  List<StoryBubble> all,
  Set<String> closed, {
  int max = 3,
}) {
  final seen = <String>{};
  return [
    for (final b in all)
      if (!closed.contains(b.id) && seen.add(b.id)) b,
  ].take(max).toList();
}

/// The example story of [bubble]. Its origin is [StoryOrigin.example]: the
/// strip shows its items and cannot choose them; the commit refuses them.
StoryInput exampleInput(
  StoryBubble bubble, {
  required String ownerRef,
  required DateTime now,
  String? appLanguage,
}) {
  if (bubble.act != BubbleAct.example) {
    throw ArgumentError.value(bubble.id, 'bubble', 'not an example bubble');
  }
  return StoryInput(
    // One id per showing: two showings are two stories, neither is written.
    inputId: 'example:${bubble.id}:${now.microsecondsSinceEpoch}',
    text: bubble.text.trim(),
    ownerRef: ownerRef,
    writtenAt: now,
    origin: StoryOrigin.example,
    appLanguage: appLanguage,
  );
}
