/// L2-054 — the strip on a surface: the hook a surface calls right after
/// routeMessage ([StorySurface.onRouted]) and the host widget that shows the
/// strip and sets the hook while it is on screen. Used only while the story
/// slice is on; nothing here writes (writes happen on choose in the strip).
library;

import 'package:flutter/widgets.dart';
import 'package:lifeos/application/story/no_confirm.dart' show StoryReading;
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_view.dart';
import 'package:lifeos/features/story/story_strip_assembly.dart'
    show StoryStripSources;
import 'package:lifeos/features/story/story_surface.dart';
import 'package:uuid/uuid.dart';

// A surface that already imports this file builds its strip with it.
export 'package:lifeos/features/story/story_strip_assembly.dart'
    show buildStoryStrip;

/// Makes the [StoryInput] of a sent text for [ownerRef].
typedef StoryInputOf = StoryInput Function(String text, String ownerRef);

/// The hook: the parts some kind takes go to [strip] as open items; the
/// answer is the text of the record parts no kind took ('' when every part
/// was taken, null when the strip took nothing).
StoryRoutedHook confirmStripHook({
  required ConfirmStrip strip,
  required String Function() ownerRefNow,
  required StoryInputOf inputOf,
  DateTime Function()? clock,
}) => (RoutedMessage routed, String text) async {
  if (strip.kinds.all.isEmpty) return null;
  final owner = ownerRefNow();
  final items = proposeStory(
    inputOf(text, owner),
    strip.kinds.all,
    now: (clock ?? DateTime.now)(),
  );
  if (items.isEmpty) return null;
  // Read by the rule path from the words alone (no model rows).
  await strip.add(items, ownerRef: owner, reading: StoryReading.words);
  final taken = {
    for (final i in items)
      if (i.proposal.partIndex >= 0) i.proposal.partIndex,
  };
  if (taken.isEmpty) return null;
  return untakenText(routed, taken) ?? '';
};

/// A typed input: a new id at send (a raw draft id of L2-056 replaces it).
StoryInput typedStoryInput(
  String text,
  String ownerRef, {
  required String? appLanguage,
  String? profileCurrency,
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
  });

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
    // open item. The strip has no example mode: an example bubble puts the
    // example story's words into the composer (never written by itself).
    return ListenableBuilder(
      listenable: widget.strip,
      builder: (context, _) {
        final owner = widget.ownerRefNow();
        final bubbles = widget.strip.itemsOf(owner).isEmpty
            ? StorySurface.suggestions?.call(
                context,
                ownerRef: owner,
                onExample: (example) => fill(example.text),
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
