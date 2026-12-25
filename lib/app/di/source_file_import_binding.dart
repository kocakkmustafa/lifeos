/// L2-156, L2-157, L2-159 — binds the one way in for a file of another app
/// ([SourceFileImports.current]): the strip over the live sources, the
/// stored source status, the journal's source memory, the owner keys of the
/// secure store, the Day One zone data and the undo of a whole run. Bound at
/// the write gate start whatever the switch says; while `kSourceStrip` is
/// off, or the file adapters' release is off, [Sources.live] gives none of
/// them, so the import screen keeps its own path and nothing is read here.
library;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:lifeos/app/di/bank_statement_binding.dart';
import 'package:lifeos/app/di/dayone_binding.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart'
    show BankStatementPorts;
import 'package:lifeos/application/sources/dayone_adapter.dart'
    show DayOnePorts;
import 'package:lifeos/application/sources/import_run_undo.dart';
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/data/sources/secure_source_row_keys.dart';
import 'package:lifeos/domain/compute/import_parsers/dayone_parser.dart'
    show ZoneOffsets;
import 'package:lifeos/domain/sources/source_types.dart' show SourceRowKeys;
import 'package:lifeos/features/story/story_strip_assembly.dart';

/// Binds [SourceFileImports.current] and the ports its adapters read; the
/// named parts only for tests.
void bindSourceFileImport(
  AppDatabase db, {
  @visibleForTesting Sources? sources,
  @visibleForTesting StoryKinds? kinds,
  @visibleForTesting SourceStatusStore? status,
  @visibleForTesting SourceRowKeys? keys,
  @visibleForTesting ZoneOffsets? zones,
  @visibleForTesting RunUndoStore? undoStore,
  @visibleForTesting String Function()? activeOwner,
  @visibleForTesting DateTime Function()? clock,
}) {
  final rowKeys = keys ?? SecureSourceRowKeys();
  // The adapters read the owner key and the zone data through these ports.
  bindBankStatementPorts(keys: rowKeys);
  bindDayOnePorts(zones: zones);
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
    keys: rowKeys,
  );
  SourceFileImports.current = SourceFileImport(
    sources: live,
    strip: strip,
    undoer: ImportRunUndo(
      kinds: k,
      store: undoStore ?? const PersonalMetaRunUndoStore(),
      activeOwner: owner,
    ),
    activeOwner: owner,
    clock: clock,
  );
}

/// Drops the binding and its ports (a new database, a test).
void unbindSourceFileImport() {
  SourceFileImports.current = null;
  BankStatementPorts.keys = null;
  BankStatementPorts.pdf = null;
  DayOnePorts.zones = null;
}
