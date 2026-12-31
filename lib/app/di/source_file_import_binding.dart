/// L2-156, L2-157, L2-159 — binds the one way in for a file of another app
/// ([SourceFileImports.current]): the strip over the live sources, the
/// stored source status, the journal's source memory, the owner keys of the
/// secure store, the Day One zone data and the undo of a whole run; for a
/// statement (L2-155, L2-160) the finance import run, which also tells the
/// strip the rows the owner holds and the runs they took back. Bound at
/// the write gate start whatever the switch says; while `kSourceStrip` is
/// off, or the file adapters' release is off, [Sources.live] gives none of
/// them, so the import screen keeps its own path and nothing is read here.
library;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:lifeos/app/di/bank_statement_binding.dart';
import 'package:lifeos/app/di/dayone_binding.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart'
    show BankStatementPorts, StatementTextPort;
import 'package:lifeos/application/sources/bank_statement_run.dart';
import 'package:lifeos/application/sources/dayone_adapter.dart'
    show DayOnePorts;
import 'package:lifeos/application/sources/import_run_undo.dart';
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/kinds/finance_story_words.dart'
    show activeFinanceOwner;
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/finance_import_run_store.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/data/sources/secure_source_row_keys.dart';
import 'package:lifeos/domain/compute/import_parsers/dayone_parser.dart'
    show ZoneOffsets;
import 'package:lifeos/domain/sources/source_types.dart' show SourceRowKeys;
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart'
    show FinancePlanningRepository;
import 'package:lifeos/features/story/story_strip_assembly.dart';

/// Binds [SourceFileImports.current] and the ports its adapters read; the
/// named parts only for tests.
void bindSourceFileImport(
  AppDatabase db, {
  @visibleForTesting Sources? sources,
  @visibleForTesting StoryKinds? kinds,
  @visibleForTesting SourceStatusStore? status,
  @visibleForTesting SourceRowKeys? keys,
  @visibleForTesting StatementTextPort? pdf,
  @visibleForTesting ZoneOffsets? zones,
  @visibleForTesting RunUndoStore? undoStore,
  @visibleForTesting String Function()? activeOwner,
  @visibleForTesting DateTime Function()? clock,
}) {
  final rowKeys = keys ?? SecureSourceRowKeys();
  // The adapters read the owner key and the zone data through these ports.
  bindBankStatementPorts(keys: rowKeys, pdf: pdf);
  bindDayOnePorts(zones: zones);
  final live = sources ?? Sources.live();
  final k = kinds ?? StoryKinds.live();
  final owner = activeOwner ?? RecordErasureHook.currentOwnerRef;
  // One status store for the strip and the run: the run marks its rows
  // there and the memory reads the marks (an undone row stays known).
  final rows = status ?? const PersonalMetaSourceStatusStore();
  final runs = FinanceImportRunStore(db, () {
    final o = FinanceOwner.capture();
    return (ref: o.ref, check: o.check);
  });
  final planning = FinancePlanningRepository(db);
  final strip = SourceStrip(
    sources: live,
    kinds: k,
    status: rows,
    commit: StoryCommit(
      kinds: k,
      activeOwner: owner,
      isUndone: (journalId) {
        final read = StoryStripSources.isUndone;
        if (read == null) throw UnsupportedError('journal reader');
        return read(journalId);
      },
    ),
    memory: RunHeldSourceMemory(
      JournalSourceMemory(db),
      runs,
      status: rows,
      undone: (o, ids) => undoneJournalIds(db, o, ids),
    ),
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
    statements: BankStatementRun(
      writer: runs,
      keys: rowKeys,
      status: rows,
      // The currency the finance screens keep the owner's amounts in (USD
      // without a profile), as the expense port reads it.
      profileCurrency: (o) async => o == activeFinanceOwner()
          ? await planning.profileCurrency() ?? 'USD'
          : null,
      clock: clock,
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
