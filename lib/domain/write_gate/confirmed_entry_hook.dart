/// L2-220a — tells the counting of the first month that a person confirmed a
/// new record. Carries nothing: no kind, no id, no content, no time.
///
/// The composition root binds [onCreated] only while counting is switched on
/// (`lib/app/di/usage_counting_binding.dart`); null = nobody listens.
library;

import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart' show TxWrite;
import 'package:lifeos/domain/write_gate/write_types.dart';

abstract final class ConfirmedEntryHook {
  static void Function()? onCreated;

  /// Sources where a person said or confirmed the record. An import, an
  /// automatic step and a sync are no entry of the person.
  static const _byPerson = {
    WriteSource.chat,
    WriteSource.ai,
    WriteSource.siri,
    WriteSource.widget,
    WriteSource.ui,
  };

  /// Called by `commitPlan` with its result; never throws.
  static void afterCommit(JournalEntry journal, WriteResult result) {
    if (journal.undoOf != null) return;
    _heard(journal.op, journal.origin, journal.source, result);
  }

  /// Called by the gate of the main database with its result; never throws.
  static void afterDatabaseWrite(TxWrite w, WriteResult result) =>
      _heard(w.op, w.origin, w.source, result);

  static void _heard(
    WriteOp op,
    WriteOrigin origin,
    WriteSource source,
    WriteResult result,
  ) {
    final listener = onCreated;
    if (listener == null || !result.ok || result.duplicate) return;
    if (op != WriteOp.create ||
        origin != WriteOrigin.confirmed ||
        !_byPerson.contains(source)) {
      return;
    }
    try {
      listener();
    } catch (_) {
      // Counting never changes the outcome of a write.
    }
  }
}
