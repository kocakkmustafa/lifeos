/// L2-161 — an undo of a whole import that was cut goes on by itself: once
/// the write gate's start has ended, and after every account change, the
/// open plans of the owner who is active now are carried on
/// ([ImportRunUndo.resume]). The plans of a file and of the phone's health
/// source lie in the same store, so the one bound undoer does both. No
/// switch is asked: the person asked for this undo while it was on. Without
/// a plan nothing is read from the journal and nothing is written. A store
/// that is closed is not opened here: the plan waits for the next start.
library;

import 'dart:async';

import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/sources/import_run_undo.dart';
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';

ImportUndoResume? _bound;

/// Binds the resume of this start; it does nothing before
/// [ImportUndoResume.start]. [log] gets counts only.
ImportUndoResume bindImportUndoResume(void Function(String line) log) {
  unbindImportUndoResume();
  return _bound = ImportUndoResume._(log);
}

/// Drops the binding with its listener (a new database, a test).
void unbindImportUndoResume() {
  _bound?._drop();
  _bound = null;
}

class ImportUndoResume {
  ImportUndoResume._(this._log);

  final void Function(String line) _log;
  bool _dropped = false;

  /// Carries on now and after every account change. Never throws. A binding
  /// dropped while the start still ran does nothing.
  Future<void> start() async {
    if (_dropped) return;
    ScopeService.changes.addListener(_onChange);
    await _run();
  }

  void _drop() {
    _dropped = true;
    ScopeService.changes.removeListener(_onChange);
  }

  // After every other listener of the change has seen the new account.
  void _onChange() => unawaited(Future<void>.microtask(_run));

  Future<void> _run() async {
    final undoer = SourceFileImports.current?.undoer;
    if (_dropped || undoer == null) return;
    // Every start opens it before the gate; closed now, it failed to open or
    // the app is closing its storage.
    if (!Hive.isBoxOpen(PersonalMetaBox.boxName)) return;
    try {
      final done = await undoer.resume(
        ownerRefNow: RecordErasureHook.currentOwnerRef(),
      );
      if (done.isEmpty) return;
      int sum(int Function(RunUndoReport r) of) =>
          done.fold(0, (n, r) => n + of(r));
      _log(
        'import_undo: plans=${done.length} undone=${sum((r) => r.undone)} '
        'kept=${sum((r) => r.keptChanged)} open=${sum((r) => r.open)}',
      );
    } on Object catch (e) {
      // The plans stay; the next start or sign-in goes on.
      _log('import_undo: error ${e.runtimeType}');
    }
  }
}
