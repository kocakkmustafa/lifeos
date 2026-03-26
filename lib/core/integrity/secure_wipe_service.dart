import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:lifeos/core/integrity/failure_journal.dart';

class SecureWipeService {
  static Future<void> wipeAllData() async {
    debugPrint('[Wipe] Starting secure wipe protocol...');
    await FailureJournal.setWipeState('started');

    try {
      // 1. Delete DB files
      final dbFolder = await getApplicationDocumentsDirectory();
      final dbFiles = [
        'lifeos_drift.sqlite',
        'lifeos_encrypted.sqlite',
        'lifeos_encrypted.sqlite-shm',
        'lifeos_encrypted.sqlite-wal',
      ];

      for (final fileName in dbFiles) {
        final file = File(p.join(dbFolder.path, fileName));
        if (await file.exists()) {
          await file.delete();
          debugPrint('[Wipe] Deleted: $fileName');
        }
      }

      // 2. Clear Secure Storage (Keys)
      const storage = FlutterSecureStorage();
      await storage.deleteAll();
      debugPrint('[Wipe] Cleared all secure storage keys.');

      // 3. Clear Caches
      final cacheDir = await getTemporaryDirectory();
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
  }

  static Future<void> checkAndResumeWipe() async {
    final state = await FailureJournal.getWipeState();
    if (state == 'started') {
      debugPrint('[Wipe] Detected interrupted wipe! Resuming...');
      await wipeAllData();
    }
  }
}
