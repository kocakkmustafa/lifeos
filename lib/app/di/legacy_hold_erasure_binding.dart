/// L2-045 — an erased record leaves the protected copy of the old store too.
/// Bound at the start whatever the copy's switch says: with no copy there is
/// nothing to find, and a copy made before the switch was closed is cleaned.
library;

import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_brain.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_hold_erasure.dart';
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/finance/domain/finance_story_expense.dart'
    show storyRecordIdOfTx;

/// Sets [RecordErasureHook.copyHandler] and widens
/// [RecordErasureHook.pendingFilter] by the records the copy still holds.
/// Must run AFTER the filter of the gate is set.
void bindLegacyHoldErasure(AppDatabase db) {
  final eraser = LegacyHoldEraser(
    db,
    live: LegacyLiveValues(db).read,
    ownsUnclaimed: (owner) => OwnedBox.ownsBare(
      owner == 'guest'
          ? ScopeService.guestScope
          : owner.substring('acct:'.length),
    ),
  );
  RecordErasureHook.copyHandler = (id, owner) async {
    await eraser.erase(id, owner);
    // A story expense stands in the story's own entries under another id.
    final story = storyRecordIdOfTx(id);
    if (story != null && story != id) await eraser.erase(story, owner);
  };
  final inner = RecordErasureHook.pendingFilter;
  RecordErasureHook.pendingFilter = (ids) async => {
    ...inner == null ? ids : await inner(ids),
    ...await eraser.held(ids, RecordErasureHook.currentOwnerRef()),
  };
}

/// The old store as an erasure asks it: one value under one source ref.
final class LegacyLiveValues {
  const LegacyLiveValues(this.db);
  final AppDatabase db;

  /// The open brain, set where the app opens it; null = not wired.
  static BrainPersistenceOwner? Function()? brain;

  /// Null when the store of [sourceRef] cannot be read now.
  Future<LegacyLive?> read(String sourceRef) async {
    final [store, name, ...rest] = sourceRef.split('/');
    final key = rest.join('/');
    switch (store) {
      case 'hive':
        final box = _openBox(name);
        if (box == null) return null;
        return (value: HiveBoxCopySource(box).valueOf(sourceRef));
      case 'drift':
        final entry = legacyDriftEntry(name);
        final id = legacyDecode(key);
        if (entry == null || id is! List || id.length != 1) return null;
        return (
          value: await DriftTableCopySource(
            db,
            name,
            entry,
          ).rowOf('${id.single}'),
        );
      case 'brain':
        final owner = brain?.call();
        if (owner == null || owner.mode != BrainStorageMode.encrypted) {
          return null;
        }
        return (
          value: await BrainTableCopySource(owner.database, name).rowOf(key),
        );
    }
    return null;
  }

  /// The box when it is open with plain values; a closed one, or one of typed
  /// objects (the day summaries, which are computed), gives no answer.
  static Box<dynamic>? _openBox(String name) {
    if (!Hive.isBoxOpen(name)) return null;
    final tries = <Box<dynamic> Function()>[
      () => Hive.box<dynamic>(name),
      () => Hive.box<Map>(name),
      () => Hive.box<String>(name),
    ];
    for (final get in tries) {
      try {
        return get();
      } on HiveError catch (_) {}
    }
    return null;
  }
}
