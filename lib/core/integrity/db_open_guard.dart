import 'package:flutter/foundation.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/integrity/recovery_orchestrator.dart';

class DbOpenGuard {
  static const int maxRetries = 3;

  static Future<DbBootStatus> open(AppDatabase db) async {
    final retryCount = await FailureJournal.getRetryCount();

    if (retryCount >= maxRetries) {
      debugPrint('[Integrity] Max retries reached ($retryCount). Forced recovery.');
      return DbBootStatus.failedUnknown; // BootScreen will show recovery
    }

    try {
      final status = await DatabaseBootManager.bootstrap(db);
      
      if (status == DbBootStatus.success) {
        await FailureJournal.reset();
      } else if (!RecoveryOrchestrator.isLocalDataKeyMissing(
        DatabaseBootManager.lastError,
      )) {
        // LIFE-142: "data present, key never recorded" is a known state, not a
        // flaky open. Counting it would lock the screen into the generic
        // forced-recovery text after three launches and hide the real cause.
        await FailureJournal.recordFailure(status.toString());
      }
      
      return status;
    } catch (e) {
      debugPrint('[Integrity] Critical open failure: $e');
      await FailureJournal.recordFailure(e.toString());
      return DbBootStatus.failedUnknown;
    }
  }
}
