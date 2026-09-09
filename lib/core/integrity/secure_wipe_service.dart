import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:lifeos/core/database/database_file_wipe.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

class SecureWipeService {
  /// [documentsDir]/[tempDir] are test-only injection points — production
  /// callers never pass them and get the real platform directories.
  static Future<void> wipeAllData({
    @visibleForTesting Directory? documentsDir,
    @visibleForTesting Directory? tempDir,
  }) => BackupLifecycle.wipe(() async {
    debugPrint('[Wipe] Starting secure wipe protocol...');
    await FailureJournal.setWipeState('started');

    try {
      await BackupLifecycle.deleteManagedFiles(documentsDir: documentsDir);
      // 1. Delete DB files (main Drift + Brain — see DatabaseFileWipe for
      // why this list lives in one shared place).
      final deleted = await DatabaseFileWipe.deleteAll(
        documentsDir: documentsDir,
      );
      debugPrint('[Wipe] Deleted $deleted database file(s).');

      // 2. Clear Secure Storage (Keys)
      const storage = FlutterSecureStorage();
      await storage.deleteAll();
      debugPrint('[Wipe] Cleared all secure storage keys.');

      // 3. Clear Caches
      final cacheDir = tempDir ?? await getTemporaryDirectory();
      if (await cacheDir.exists()) {
        await cacheDir.delete(recursive: true);
        debugPrint('[Wipe] Cleared temporary cache.');
      }

      // 4. Mark as completed
      await FailureJournal.setWipeState('completed');
      await FailureJournal.reset();
      debugPrint('[Wipe] Secure wipe protocol completed successfully.');
    } catch (e) {
      debugPrint('[Wipe] ERROR during wipe: $e');
      // If failed, we don't mark as completed so it resumes on next boot
      rethrow;
    }
  });

  static Future<void> checkAndResumeWipe() async {
    final state = await FailureJournal.getWipeState();
    if (state == 'started') {
      debugPrint('[Wipe] Detected interrupted wipe! Resuming...');
      await wipeAllData();
    }
  }
}
