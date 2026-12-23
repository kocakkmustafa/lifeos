import 'package:flutter/foundation.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/integrity/recovery_orchestrator.dart';

/// Opens the database and journals the outcome.
///
/// L2-013-R1: every call really tries. The guard used to refuse after three
/// journaled failures, so a fault that had passed (storage full, key store not
/// readable) ended in a screen where only erasing worked. The count never saw a
/// crash (it is written after a returned error), so refusing protected nothing;
/// it stays as a diagnostic.
class DbOpenGuard {
  static Future<DbBootStatus> open(AppDatabase db) async {
    DbBootStatus status;
    Object? error;
    try {
      status = await DatabaseBootManager.bootstrap(db);
      error = DatabaseBootManager.lastError;
    } catch (e) {
      debugPrint('[Integrity] Critical open failure: $e');
      status = DbBootStatus.failedUnknown;
      error = e;
    }
    // Best effort: with the storage full the journal cannot be written either,
    // and that must not hide the outcome (the screen would load forever).
    try {
      if (status == DbBootStatus.success) {
        await FailureJournal.reset();
      } else if (!RecoveryOrchestrator.isLocalDataKeyMissing(error)) {
        // LIFE-142: "data present, key never recorded" is a known state, not a
        // flaky open.
        await FailureJournal.recordFailure(status.toString());
      }
    } catch (e) {
      debugPrint('[Integrity] Failure journal not written: ${e.runtimeType}');
    }
    return status;
  }
}
