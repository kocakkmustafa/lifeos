/// L2-055 — the stored "ask before every write" switch of each owner.
///
/// Kept per owner in the personal meta of its scope (key [storyAskFirstKey],
/// encrypted box `app_meta_personal`). Absent, unreadable or a closed box
/// all mean true: the person is asked.
library;

import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/data/story/story_origin_memory.dart' show storyScopeOf;

/// Personal meta key. Value: a bool, true = ask before every write.
const String storyAskFirstKey = 'story_ask_first';

class StoryConfirmSwitchStore {
  const StoryConfirmSwitchStore({
    this.read = PersonalMetaBox.read,
    this.write = PersonalMetaBox.write,
    this.isOpen = _boxOpen,
    this.ensureOpen = PersonalMetaBox.ensureOpen,
  });

  /// [PersonalMetaBox.read]; tests give their own.
  final Map<String, dynamic> Function({String? scope}) read;

  /// [PersonalMetaBox.write]; tests give their own.
  final Future<void> Function(Map<String, dynamic> data, {String? scope}) write;

  /// Whether the box is open; closed = ask.
  final bool Function() isOpen;

  /// Asked when the box is closed; false = it does not open now.
  final Future<bool> Function() ensureOpen;

  static bool _boxOpen() => Hive.isBoxOpen(PersonalMetaBox.boxName);

  /// True unless the owner stored false. Never throws.
  Future<bool> askFirst(String ownerRef) async {
    try {
      if (!isOpen() && !await ensureOpen()) return true;
      return read(scope: storyScopeOf(ownerRef))[storyAskFirstKey] != false;
    } catch (_) {
      return true;
    }
  }

  Future<void> setAskFirst(String ownerRef, bool v) async {
    if (!isOpen() && !await ensureOpen()) {
      throw StateError('Personal meta box is not open.');
    }
    await write({storyAskFirstKey: v}, scope: storyScopeOf(ownerRef));
  }
}
