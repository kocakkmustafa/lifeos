/// L2-151 — the confirm strip of a surface, complete: its commit reads the
/// real write journal for "was this undone", its origins are the bound
/// origin store, its confirm switch is the stored one. The sources are set
/// at start by `lib/app/di/story_strip_binding.dart`; this file knows no
/// data class.
library;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_pipeline.dart' show StripItem;
import 'package:lifeos/domain/story/story_switch.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/shared/widgets/story_history_screen.dart'
    show storyHistoryNow;

/// What the app gives the strip at start; null = not bound.
abstract final class StoryStripSources {
  /// An undo row exists for the journal id (the real journal).
  static Future<bool> Function(String journalId)? isUndone;

  /// The stored "ask before every write" switch of an owner.
  static Future<bool> Function(String ownerRef)? askFirst;

  /// Stores the switch of an owner; throws when it could not be kept or that
  /// owner is no longer the active one (`ConfirmSwitch.set` calls it).
  static Future<void> Function(String ownerRef, bool askFirst)? setAskFirst;

  /// L2-154: the items of the daily health suggestion of an owner (empty
  /// when there is nothing to offer, after the first ask of a day, or while
  /// the source strip is switched off). [wanted] is asked when the read
  /// ends; no = the items are not taken and the day stays unasked.
  static Future<List<StripItem>> Function(
    String ownerRef, {
    bool Function()? wanted,
  })?
  dailyHealth;

  /// Tests only: the kinds of a switched build, so a real surface (the chat
  /// page) runs the slice while [kStorySlice] is off. Nothing in lib sets
  /// it; [clear] keeps it (the start clears the sources).
  @visibleForTesting
  static StoryKinds? debugKinds;

  /// Whether a surface shows the strip: the slice is on (or a test gave the
  /// kinds of a switched build).
  static bool get sliceOn => kStorySlice || debugKinds != null;

  /// The history of what the story saved, over the kinds a surface shows;
  /// null while none is live or its sources are not bound.
  static StoryHistory? history(String Function() activeOwner) =>
      storyHistoryNow(
        activeOwner: activeOwner,
        kinds: debugKinds ?? StoryKinds.live(),
      );

  static void clear() {
    isUndone = null;
    askFirst = null;
    setAskFirst = null;
    StorySurface.onSwitchCommand = null;
    dailyHealth = null;
  }
}

/// Builds the strip of a surface. Without a bound journal [isUndone] throws,
/// so a repeated key is never answered "saved". [kinds], [isUndone] and
/// [askFirst] are injectable for tests. [clock]: the moment the strip reads
/// and writes at (now by default); a surface that dates its answers on
/// another day than the wall's (the ritual after midnight) passes its own.
ConfirmStrip buildStoryStrip({
  required String Function() activeOwner,
  @visibleForTesting StoryKinds? kinds,
  @visibleForTesting Future<bool> Function(String journalId)? isUndone,
  @visibleForTesting Future<bool> Function(String ownerRef)? askFirst,
  DateTime Function()? clock,
}) {
  final k = kinds ?? StoryStripSources.debugKinds ?? StoryKinds.live();
  return ConfirmStrip(
    commit: StoryCommit(
      kinds: k,
      activeOwner: activeOwner,
      isUndone: (journalId) {
        final read = isUndone ?? StoryStripSources.isUndone;
        if (read == null) throw UnsupportedError('journal reader');
        return read(journalId);
      },
    ),
    kinds: k,
    askFirst: (owner) async =>
        await (askFirst ?? StoryStripSources.askFirst)?.call(owner) ?? true,
    clock: clock,
  );
}
