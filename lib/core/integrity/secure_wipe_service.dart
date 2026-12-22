import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/database/database_file_wipe.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/private_preferences_erasure.dart';
import 'package:lifeos/core/transfer/set_aside_folders.dart';

class SecureWipeService {
  /// [documentsDir]/[tempDir] are test-only injection points — production
  /// callers never pass them and get the real platform directories.
  static Future<void> wipeAllData({
    @visibleForTesting Directory? documentsDir,
    @visibleForTesting Directory? tempDir,
    @visibleForTesting Directory? supportDir,
    @visibleForTesting SupabaseClient? authClient,
  }) => BackupLifecycle.wipe(() async {
    debugPrint('[Wipe] Starting secure wipe protocol...');

    // LIFE-229A: anahtar silindikten sonra silme başarısız olursa `reopenAll`
    // denenmez (anahtarsız yeniden açma asıl hatayı örter).
    var keysDeleteAttempted = false;
    var completed = false;
    try {
      try {
        await PrivateDataResources.closeAll();
      } catch (e) {
        // Kapatma hatası silmeyi durdurmaz: kaynaklar tek tek denendi, dosyalar
        // yine silinir (kullanıcı kurtarma ekranında takılmaz).
        debugPrint('[Wipe] Close failure isolated: ${e.runtimeType}');
      }
      final client = authClient ?? SupabaseService.clientOrNull;
      if (client != null) {
        try {
          // Installed GoTrue clears the local session before network revocation
          // and guards in-flight refresh by session version. No other-device logout.
          await client.auth
              .signOut(scope: SignOutScope.local)
              .timeout(const Duration(seconds: 10));
        } catch (_) {
          // Network revocation is not proof of local erasure. Check local state
          // separately and still clear durable credentials below when it is gone.
        }
        if (client.auth.currentSession != null) {
          throw StateError('Recovery session erasure was not confirmed');
        }
      }
      ScopeService.setCurrentUserId(null);
      await _markStarted();
      await BackupLifecycle.deleteManagedFiles(documentsDir: documentsDir);
      // A half-done transfer restore must not resume; its folders go last.
      await SetAsideFolders.dropRestoreMarker(supportDir: supportDir);
      // 1. Delete DB files (main Drift + Brain — see DatabaseFileWipe for
      // why this list lives in one shared place).
      final deleted = await DatabaseFileWipe.deleteAll(
        documentsDir: documentsDir,
      );
      debugPrint('[Wipe] Deleted $deleted database file(s).');

      // Hive lives in Application Support, not in the SQLite documents folder.
      // Close/remove every device scope before destroying its shared cipher key.
      await HiveService.wipeAllDeviceBoxes(supportDir: supportDir);

      // 2. Clear Secure Storage (Keys)
      const storage = FlutterSecureStorage(
        aOptions: AndroidOptions(resetOnError: false),
      );
      keysDeleteAttempted = true;
      await storage.deleteAll();
      if ((await storage.readAll()).isNotEmpty) {
        throw StateError('Recovery secure-storage erasure was not confirmed');
      }
      HiveEncryptionService.forgetCachedCipherAfterErasure();
      debugPrint('[Wipe] Cleared all secure storage keys.');
      // Old plaintext journal entries must not migrate back after recovery.
      await const GratitudeJournalStore().deleteAll();
      await PrivatePreferencesErasure.wipe(fullDevice: true);

      // 3. Temporary files and set-aside folders, after the live data. An
      // entry that cannot be deleted never fails the wipe: these steps
      // remember it and every start tries again.
      await AppTempFiles.eraseAll(cacheDir: tempDir);
      await SetAsideFolders.eraseAll(
        documentsDir: documentsDir,
        supportDir: supportDir,
      );

      // 4. Mark as completed
      await FailureJournal.setWipeState('completed');
      await FailureJournal.reset();
      completed = true;
      debugPrint('[Wipe] Secure wipe protocol completed successfully.');
    } catch (e) {
      debugPrint('[Wipe] ERROR during wipe: $e');
      // If failed, we don't mark as completed so it resumes on next boot.
      rethrow;
    } finally {
      try {
        // Interrupted recovery can resume in the same process at boot, without
        // an exit. The boot-owned Brain connection must be usable afterward.
        if (completed || !keysDeleteAttempted) {
          await PrivateDataResources.reopenAll();
        }
      } finally {
        PrivateDataResources.invalidateAll();
      }
    }
  });

  /// İşaret İLK silmeden hemen önce yazılır (L2-013-R1): daha önce duran bir
  /// sıfırlama iz bırakmaz, geri alınacak bir işaret de olmaz. Yazım diske
  /// inmezse silme başlamaz; başarısız yazımın bellekte bıraktığı «started»
  /// geri alınır (yarım kalmış eski bir sıfırlamanınki hariç).
  static Future<void> _markStarted() async {
    final resuming = await FailureJournal.getWipeState() == 'started';
    try {
      await FailureJournal.setWipeState('started');
    } catch (_) {
      if (!resuming) {
        try {
          await FailureJournal.setWipeState('aborted');
        } catch (_) {
          // Önbellek yine de değişti; diskte «started» hiç yoktu.
        }
      }
      rethrow;
    }
  }

  /// Silmesi başlamış ama bitmemiş bir sıfırlama var mı: sonraki açılış onu
  /// sürdürür, bu yüzden bu sırada geri yükleme önerilmez. `null`: okunamadı.
  static Future<bool?> isResetPending() async {
    try {
      return await FailureJournal.getWipeState() == 'started';
    } catch (_) {
      return null;
    }
  }

  static Future<bool> checkAndResumeWipe() async {
    final state = await FailureJournal.getWipeState();
    if (state == 'started') {
      debugPrint('[Wipe] Detected interrupted wipe! Resuming...');
      await wipeAllData();
      return true;
    }
    return false;
  }
}
