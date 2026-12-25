/// L2-220a — tells the counting of the first month that a person confirmed a
/// new record. Carries nothing: no kind, no id, no content, no time.
///
/// The composition root binds [onCreated] only while counting is switched on
/// (`lib/app/di/usage_counting_binding.dart`); null = nobody listens.
library;

import 'package:lifeos/domain/write_gate/journal_entry.dart';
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
    final listener = onCreated;
    if (listener == null || !result.ok || result.duplicate) return;
    if (journal.op != WriteOp.create ||
        journal.origin != WriteOrigin.confirmed ||
        journal.undoOf != null ||
        !_byPerson.contains(journal.source)) {
      return;
    }
    try {
      listener();
    } catch (_) {
      // Counting never changes the outcome of a write.
    }
  }
}
