/// L2-062 — the places a story surface (chat, Nehir) gives to other rows.
/// L2-066 fills [StorySurface.suggestions]; no row edits the chat or Nehir
/// pages for it.
library;

import 'package:flutter/widgets.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// Builds the suggestion bubbles of a surface. [onExample] shows an example
/// story (never written); [onFill] puts text into the composer.
typedef StorySuggestionsBuilder =
    Widget Function(
      BuildContext context, {
      required String ownerRef,
      required void Function(StoryInput example) onExample,
      required void Function(String text) onFill,
    });

/// What the story strip took of a routed message.
class StoryTaken {
  const StoryTaken(this.rest, this.parts);

  /// The text of the record parts no kind took (today's path handles it);
  /// '' when every record part was taken.
  final String rest;

  /// The indexes of the parts some kind took (of any route). The surface
  /// answers none of them again: one input has one answer.
  final Set<int> parts;
}

/// A routed message of a surface goes to the story strip first. Null when
/// the strip took nothing.
typedef StoryRoutedHook =
    Future<StoryTaken?> Function(RoutedMessage routed, String text);

/// Runs a command a surface handed over: [say] puts one answer line into the
/// surface. Asking the person (a yes before a change) is the command's own.
typedef SurfaceCommandRun =
    Future<void> Function(BuildContext context, void Function(String) say);

/// A sent sentence a surface hands over before it routes it: null = not a
/// command (the sentence goes on as before), else the run that answers it.
/// Reading whether it is one may look at local stores, never the network.
typedef SurfaceCommandHook =
    Future<SurfaceCommandRun?> Function(BuildContext context, String text);

abstract final class StorySurface {
  /// Set once at start (L2-096 memory commands, with their switch); null =
  /// every sentence goes the old way. One call in the chat, before a sent
  /// sentence becomes a draft, after the crisis check.
  static SurfaceCommandHook? get onCommand {
    final own = _onCommand, first = onSwitchCommand;
    if (first == null) return own;
    return (context, text) async {
      final run = await first(context, text);
      if (run != null || own == null || !context.mounted) return run;
      return own(context, text);
    };
  }

  static set onCommand(SurfaceCommandHook? hook) => _onCommand = hook;
  static SurfaceCommandHook? _onCommand;

  /// The spoken confirm switch, asked before [onCommand]'s own hook. Set at
  /// start beside the strip's sources (`story_strip_binding.dart`).
  static SurfaceCommandHook? onSwitchCommand;

  /// Set by the strip (L2-054) at start; read only while the story slice is
  /// on (one call in each surface, right after routeMessage).
  static StoryRoutedHook? onRouted;

  /// Tests only: a hook read although the slice is off, so the surface
  /// branches after the strip are proved. Nothing in lib sets it.
  @visibleForTesting
  static StoryRoutedHook? debugRouted;

  /// The hook a surface calls right after routeMessage.
  static StoryRoutedHook? routedHook({required bool sliceOn}) =>
      debugRouted ?? (sliceOn ? onRouted : null);

  /// Null = no bubbles. Set once at start by L2-066, read only while the
  /// story slice is on.
  static StorySuggestionsBuilder? suggestions;
}
