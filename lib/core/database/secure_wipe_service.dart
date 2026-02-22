import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../storage/hive_service.dart';
import 'encryption_key_manager.dart';

/// Service responsible for destructive local data reset.
class SecureWipeService {
  /// Completely wipes all local data and restarts the encryption cycle.
  static Future<void> wipeAllData() async {
    if (kDebugMode) {
      debugPrint('[SecureWipe] Starting full data wipe...');
    }

    try {
      // 1. Reset Onboarding in Hive (Keep app stable but reset flags)
      await HiveService.writeOnboardingCompleted(false);
      
      // 2. Delete Database files
      final dbFolder = await getApplicationDocumentsDirectory();
      final filesToDelete = [
        'lifeos_drift.sqlite',
        'lifeos_drift.sqlite-wal',
        'lifeos_drift.sqlite-shm',
        'lifeos_drift.sqlite.backup',
        'lifeos_encrypted.sqlite',
        'lifeos_encrypted.sqlite-wal',
        'lifeos_encrypted.sqlite-shm',
      ];

      for (final fileName in filesToDelete) {
        final file = File(p.join(dbFolder.path, fileName));
        if (await file.exists()) {
          await file.delete();
          if (kDebugMode) debugPrint('[SecureWipe] Deleted: $fileName');
        }
      }

      // 3. Reset Encryption Keys
      await EncryptionKeyManager.resetAllKeys();
      
      // 4. Generate fresh v1 key
      await EncryptionKeyManager.getOrGenerateKey();

      if (kDebugMode) {
        debugPrint('[SecureWipe] Wipe completed successfully.');
      }
    } catch (e) {
      debugPrint('[SecureWipe] ERROR during wipe: $e');
      rethrow;
    }
  }
}
