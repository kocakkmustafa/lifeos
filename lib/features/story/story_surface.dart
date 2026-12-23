/// L2-062 — the places a story surface (chat, Nehir) gives to other rows.
/// L2-066 fills [StorySurface.suggestions]; no row edits the chat or Nehir
/// pages for it.
library;

import 'package:flutter/widgets.dart';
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

abstract final class StorySurface {
  /// Null = no bubbles. Set once at start by L2-066, read only while the
  /// story slice is on.
  static StorySuggestionsBuilder? suggestions;
}
