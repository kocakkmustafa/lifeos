/// L2-062 — the places a story surface (chat, Nehir) gives to other rows.
/// L2-066 fills [StorySurface.suggestions]; no row edits the chat or Nehir
/// pages for it.
library;

import 'package:flutter/foundation.dart';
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

/// A routed message of a surface goes to the story strip first. Returns the
/// text of the record parts no kind took (today's path handles it), '' when
/// every part was taken, null when the strip took nothing.
typedef StoryRoutedHook =
    Future<String?> Function(RoutedMessage routed, String text);

abstract final class StorySurface {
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
