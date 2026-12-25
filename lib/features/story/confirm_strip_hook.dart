/// L2-054 — the strip on a surface: the hook a surface calls right after
/// routeMessage ([StorySurface.onRouted]) and the host widget that shows the
/// strip and sets the hook while it is on screen. Used only while the story
/// slice is on; nothing here writes (writes happen on choose in the strip).
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:lifeos/application/story/no_confirm.dart' show StoryReading;
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_view.dart';
import 'package:lifeos/features/story/correction_learning_strip.dart';
import 'package:lifeos/features/story/story_strip_assembly.dart'
    show StoryStripSources;
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

// A surface that already imports this file builds its strip with it.
export 'package:lifeos/features/story/story_strip_assembly.dart'
    show buildStoryStrip;

/// Makes the [StoryInput] of a sent text for [ownerRef]. May wait (the
/// profile currency is read from storage): the text is read only after it.
typedef StoryInputOf =
    FutureOr<StoryInput> Function(String text, String ownerRef);

/// The hook: the parts some kind takes go to [strip] as open items; the
/// answer names them and the text of the record parts no kind took (''
/// when every record part was taken); null when the strip took nothing.
StoryRoutedHook confirmStripHook({
  required ConfirmStrip strip,
  required String Function() ownerRefNow,
  required StoryInputOf inputOf,
  DateTime Function()? clock,
}) => (RoutedMessage routed, String text) async {
  if (strip.kinds.all.isEmpty) return null;
  final owner = ownerRefNow();
  final now = (clock ?? DateTime.now)();
  final input = await inputOf(text, owner);
  // Another owner meanwhile: nothing of this text goes to the strip.
  if (ownerRefNow() != owner) return null;
  // L2-085: the owner's learned values, each item by its own words: a kind
  // without a prepare step here, one with it right after the strip's first
  // prepare (its fields, such as the person's card, exist only then).
  Future<List<StripItem>> learn(List<StripItem> of, {required bool prepared}) =>
      learnedStripItems(
        of,
        ownerRef: owner,
        activeOwner: ownerRefNow,
        commit: strip.commit,
        now: now,
        kinds: strip.kinds,
        prepared: prepared,
      );
  final items = await learn(
    proposeStory(input, strip.kinds.all, now: now),
    prepared: false,
  );
  if (items.isEmpty) return null;
  // Read by the rule path from the words alone (no model rows).
  await strip.add(
    items,
    ownerRef: owner,
    reading: StoryReading.words,
    afterPrepare: (of) => learn(of, prepared: true),
  );
  final taken = {
    for (final i in items)
      if (i.proposal.partIndex >= 0) i.proposal.partIndex,
  };
  if (taken.isEmpty) return null;
  return StoryTaken(untakenText(routed, taken) ?? '', taken);
};

/// A typed input: a new id at send (a raw draft id of L2-056 replaces it).
StoryInput typedStoryInput(
  String text,
  String ownerRef, {
  required String? appLanguage,
  String? profileCurrency,
  bool currencyChosen = true,
  DateTime? now,
  String? inputId,
  bool temporary = false,
}) => StoryInput(
  inputId: inputId ?? const Uuid().v4(),
  text: text.trim(),
  ownerRef: ownerRef,
  writtenAt: now ?? DateTime.now(),
  appLanguage: appLanguage,
  profileCurrency: profileCurrency,
  currencyChosen: currencyChosen,
  // A date like 03/04 is asked, never guessed.
  dayFirst: null,
  temporary: temporary,
);

/// Shows [strip] and sets [StorySurface.onRouted] while it is mounted; takes
/// the hook away again only when it is still its own.
class ConfirmStripHost extends StatefulWidget {
  const ConfirmStripHost({
    super.key,
    required this.strip,
    required this.ownerRefNow,
    required this.inputOf,
    this.onFill,
    @visibleForTesting this.clock,
  });

  /// The clock of the hook's reading and of an example (now by default).
  final DateTime Function()? clock;

  /// Puts text into the composer. Without it no suggestion bubbles are shown.
  final void Function(String text)? onFill;

  final ConfirmStrip strip;
  final String Function() ownerRefNow;
  final StoryInputOf inputOf;

  @override
  State<ConfirmStripHost> createState() => _ConfirmStripHostState();
}

class _ConfirmStripHostState extends State<ConfirmStripHost> {
  StoryRoutedHook? _hook;

  @override
  void initState() {
    super.initState();
    _hook = confirmStripHook(
      strip: widget.strip,
      ownerRefNow: widget.ownerRefNow,
      inputOf: (t, o) => widget.inputOf(t, o),
      clock: widget.clock,
    );
    StorySurface.onRouted = _hook;
    _offerDailyHealth();
  }

  /// L2-154: the day before of the connected health source, before anything
  /// is typed (its items come first); each item asks, nothing is written
  /// by itself. A failure leaves the strip as it was: the chat asks.
  Future<void> _offerDailyHealth() async {
    final offer = StoryStripSources.dailyHealth;
    if (offer == null) return;
    final owner = widget.ownerRefNow();
    try {
      bool wanted() => mounted && widget.ownerRefNow() == owner;
      final items = await offer(owner, wanted: wanted);
      if (items.isEmpty || !wanted()) return;
      // Default reading (unknown): every item asks, none is saved by itself.
      await widget.strip.add(items, ownerRef: owner);
    } on Object {
      // The chat stays usable; the person says what the source would have.
    }
  }

  /// L2-066: an example story is shown in the strip as an example: its
  /// items carry [StoryOrigin.example], cannot be chosen, and the commit
  /// refuses them. It never goes through the composer, so no send, draft or
  /// other reading of the chat can make the person's record of it.
  Future<void> _showExample(StoryInput example) async {
    final owner = widget.ownerRefNow();
    if (example.origin != StoryOrigin.example || example.ownerRef != owner) {
      return;
    }
    final items = proposeStory(
      example,
      widget.strip.kinds.all,
      now: (widget.clock ?? DateTime.now)(),
    );
    if (items.isEmpty || !mounted || widget.ownerRefNow() != owner) return;
    // Default reading (unknown): nothing is saved without a tap, and the
    // example's items cannot be chosen at all.
    await widget.strip.add(items, ownerRef: owner);
  }

  static bool _isExample(StripItem i) =>
      i.input.origin == StoryOrigin.example || i.origin == StoryOrigin.example;

  @override
  void dispose() {
    if (identical(StorySurface.onRouted, _hook)) StorySurface.onRouted = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final view = ConfirmStripView(
      strip: widget.strip,
      ownerRefNow: widget.ownerRefNow,
    );
    final fill = widget.onFill;
    if (fill == null) return view;
    // L2-066: the suggestion bubbles of the surface while the strip has no
    // open item. An example bubble shows the example story in the strip,
    // marked as an example (never written); a fill bubble puts a sentence
    // into the composer that the person may change and send.
    return ListenableBuilder(
      listenable: widget.strip,
      builder: (context, _) {
        final owner = widget.ownerRefNow();
        // Example items the person dropped are gone for this surface: no
        // mark, and the bubbles come back.
        final mine = [
          for (final i in widget.strip.itemsOf(owner))
            if (!_isExample(i) || i.state == StripItemState.open) i,
        ];
        final example = mine.where(_isExample).firstOrNull;
        if (example != null) {
          // Said plainly above the strip, whose example items cannot be
          // chosen.
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(
                  context,
                )!.storyBubbleExample(example.input.text),
                key: const ValueKey('strip-example-mark'),
              ),
              view,
            ],
          );
        }
        final bubbles = mine.isEmpty
            ? StorySurface.suggestions?.call(
                context,
                ownerRef: owner,
                onExample: _showExample,
                onFill: fill,
              )
            : null;
        if (bubbles == null) return view;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [bubbles, view],
        );
      },
    );
  }
}
