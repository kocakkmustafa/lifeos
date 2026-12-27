/// L2-164 — the two permissions of the system assistant (Siri, Shortcuts),
/// stored per owner: one to save words said to it, one to ask it a memory
/// question. They are separate and both off until the owner turns one on.
///
/// Kept in the personal meta of the owner's scope (encrypted box
/// `app_meta_personal`). Absent, unreadable or a closed box all mean off.
library;

import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';

/// Personal meta key. Value: a bool, true = the assistant may hand over
/// words to save (they still go through the chat's confirm).
const String assistantSaveKey = 'assistant_save_allowed';

/// Personal meta key. Value: a bool, true = the assistant may hand over a
/// memory question (answered only with proof).
const String assistantMemoryKey = 'assistant_memory_allowed';

/// What an assistant intent asks for.
enum AssistantPermission {
  save(assistantSaveKey),
  memory(assistantMemoryKey);

  const AssistantPermission(this.key);
  final String key;
}

class AssistantPermissionStore {
  const AssistantPermissionStore({
    this.read = PersonalMetaBox.read,
    this.write = PersonalMetaBox.write,
    this.isOpen = _boxOpen,
    this.ensureOpen = PersonalMetaBox.ensureOpen,
  });

  /// [PersonalMetaBox.read]; tests give their own.
  final Map<String, dynamic> Function({String? scope}) read;

  /// [PersonalMetaBox.write]; tests give their own.
  final Future<void> Function(Map<String, dynamic> data, {String? scope}) write;

  /// Whether the box is open; closed = off.
  final bool Function() isOpen;

  /// Asked when the box is closed; false = it does not open now.
  final Future<bool> Function() ensureOpen;

  static bool _boxOpen() => Hive.isBoxOpen(PersonalMetaBox.boxName);

  /// True only when the owner of [scope] stored true. Never throws.
  bool allowed(AssistantPermission permission, {required String scope}) {
    try {
      if (!isOpen()) return false;
      return read(scope: scope)[permission.key] == true;
    } catch (_) {
      return false;
    }
  }

  Future<void> set(
    AssistantPermission permission,
    bool value, {
    required String scope,
  }) async {
    if (!isOpen() && !await ensureOpen()) {
      throw StateError('Personal meta box is not open.');
    }
    await write({permission.key: value}, scope: scope);
  }
}
