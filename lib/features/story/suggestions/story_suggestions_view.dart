/// L2-066 — the bubbles of a story surface (chat, Nehir), given to the
/// surface through `StorySurface.suggestions`. Read only while the story
/// slice is on; [installStorySuggestions] is called once at start.
library;

import 'package:flutter/material.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/features/story/suggestions/bubble_memory.dart';
import 'package:lifeos/features/story/suggestions/story_bubbles.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Sets the bubbles of every story surface. [now] is the clock of the example
/// stories (tests give a fixed one).
void installStorySuggestions({
  BubbleMemory memory = const PersonalMetaBubbleMemory(),
  DateTime Function() now = DateTime.now,
}) {
  StorySurface.suggestions =
      (context, {required ownerRef, required onExample, required onFill}) =>
          StorySuggestions(
            // A new owner gets a new state (bubbles closed here stay theirs).
            key: ValueKey(ownerRef),
            ownerRef: ownerRef,
            memory: memory,
            now: now,
            onExample: onExample,
            onFill: onFill,
          );
}

class StorySuggestions extends StatefulWidget {
  const StorySuggestions({
    super.key,
    required this.ownerRef,
    required this.memory,
    required this.onExample,
    required this.onFill,
    this.now = DateTime.now,
  });

  final String ownerRef;
  final BubbleMemory memory;
  final void Function(StoryInput example) onExample;
  final void Function(String text) onFill;
  final DateTime Function() now;

  @override
  State<StorySuggestions> createState() => _StorySuggestionsState();
}

class _StorySuggestionsState extends State<StorySuggestions> {
  /// Closed in this view before the memory answered: never shown twice, even
  /// when the write of the memory fails.
  final Set<String> _closedHere = {};

  Future<void> _close(String id) async {
    setState(() => _closedHere.add(id));
    try {
      await widget.memory.close(widget.ownerRef, id);
    } on Object {
      // The bubble stays closed in this view; the next start may show it
      // again. Nothing else depends on it, and no text of it is logged.
    }
  }

  void _use(StoryBubble b) {
    switch (b.act) {
      case BubbleAct.example:
        widget.onExample(
          exampleInput(
            b,
            ownerRef: widget.ownerRef,
            now: widget.now(),
            appLanguage: Localizations.localeOf(context).languageCode,
          ),
        );
      case BubbleAct.fill:
        widget.onFill(b.text);
    }
    _close(b.id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final shown = visibleBubbles(storyBubbles(l), {
      ...widget.memory.closed(widget.ownerRef),
      ..._closedHere,
    });
    if (shown.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final b in shown)
          InputChip(
            key: ValueKey('story-bubble-${b.id}'),
            avatar: b.act == BubbleAct.example
                ? const Icon(Icons.visibility_outlined, size: 18)
                : null,
            label: Text(
              b.act == BubbleAct.example
                  ? l.storyBubbleExample(b.text)
                  : b.text,
              softWrap: true,
            ),
            onPressed: () => _use(b),
            onDeleted: () => _close(b.id),
            deleteButtonTooltipMessage: l.storyBubbleClose,
          ),
      ],
    );
  }
}
