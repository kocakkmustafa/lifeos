/// L2-152, L2-153 — binds the way a person connects the phone's health
/// source ([HealthSourceConnects.current]): the strip over the live sources,
/// the stored source status, the journal's source memory, the owner keys of
/// the secure store and the undo of a whole run. Bound at the write gate
/// start whatever the switch says; while `kSourceStrip` or the health
/// adapters' release is off, [Sources.live] gives none, so
/// [HealthSourceConnect.offered] is null and the health card keeps its old
/// way.
library;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:lifeos/application/sources/health_source_connect.dart';
import 'package:lifeos/application/sources/import_run_undo.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/sources/health_read_port.dart';
import 'package:lifeos/data/sources/healthkit_adapter.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/data/sources/secure_source_row_keys.dart';
import 'package:lifeos/domain/sources/source_types.dart' show SourceRowKeys;
import 'package:lifeos/features/story/story_strip_assembly.dart';

/// Binds [HealthSourceConnects.current]; the named parts only for tests.
void bindHealthSourceConnect(
  AppDatabase db, {
  @visibleForTesting Sources? sources,
  @visibleForTesting StoryKinds? kinds,
  @visibleForTesting SourceStatusStore? status,
  @visibleForTesting SourceRowKeys? keys,
  @visibleForTesting String Function()? activeOwner,
  @visibleForTesting DateTime Function()? clock,
}) {
  final live = sources ?? Sources.live();
  final k = kinds ?? StoryKinds.live();
  final owner = activeOwner ?? RecordErasureHook.currentOwnerRef;
  final strip = SourceStrip(
    sources: live,
    kinds: k,
    status: status ?? const PersonalMetaSourceStatusStore(),
    commit: StoryCommit(
      kinds: k,
      activeOwner: owner,
      isUndone: (journalId) {
        final read = StoryStripSources.isUndone;
        if (read == null) throw UnsupportedError('journal reader');
        return read(journalId);
      },
    ),
    memory: JournalSourceMemory(db),
    keys: keys ?? SecureSourceRowKeys(),
  );
  HealthSourceConnects.current = HealthSourceConnect(
    sources: live,
    strip: strip,
    // The same stored plans as a file import's undo: one resume carries on
    // both.
    undoer: ImportRunUndo(
      kinds: k,
      store: const PersonalMetaRunUndoStore(),
      activeOwner: owner,
    ),
    activeOwner: owner,
    clock: clock,
    // Only the adapter of this phone's store: an Apple Health adapter on
    // Android would read nothing and say "no access".
    onThisPhone: (a) =>
        a is! HealthSourceAdapter ||
        a.platform == HealthReadPorts.current?.platform,
  );
}

/// Drops the binding (a new database, a test).
void unbindHealthSourceConnect() {
  HealthSourceConnects.current = null;
}
