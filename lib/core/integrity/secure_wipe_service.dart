import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/database/database_file_wipe.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/transfer/set_aside_folders.dart';
import 'package:lifeos/core/utils/completion_tracker.dart';
import 'package:lifeos/core/storage/private_preferences_erasure.dart';

class SecureWipeService {
  static final CompletionTracker _wipes = CompletionTracker();

  /// LIFE-254: sürmekte olan silme işleri bitince tamamlanır (testler ekran
  /// yoklaması yerine işin kendisini bekler; üretim davranışı değişmez).
  @visibleForTesting
  static Future<void> get debugWipesSettled => _wipes.settled;

  /// Bir silme işi sürüyor mu (bkz. [debugWipesSettled]).
  @visibleForTesting
  static bool get debugWipeBusy => _wipes.isBusy;

  /// Şimdiye dek başlayan silme işi sayısı (işin başladığını görmek için).
  @visibleForTesting
  static int get debugWipesStarted => _wipes.startedCount;

  /// [documentsDir]/[tempDir]/[supportDir] are injection points for tests and
  /// for AccountDeletionService's test seam — production callers never pass
  /// them and get the real platform directories.
  ///
  /// Returns how many database files were deleted (LIFE-DEL-02: the account
  /// deletion receipt reports it). Throws unless every step is confirmed.
  static Future<int> wipeAllData({
    Directory? documentsDir,
    Directory? tempDir,
    Directory? supportDir,
    @visibleForTesting SupabaseClient? authClient,
  }) => _wipes.track(
    BackupLifecycle.wipe(() async {
      debugPrint('[Wipe] Starting secure wipe protocol...');
      await FailureJournal.setWipeState('started');
      var databaseFilesDeleted = 0;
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
        // YENİ-66a: güvenli silme beklemez (depolar kapandı, veri tümden
        // siliniyor); kuyruktaki eski hesap geçişleri düşer.
        AccountSwitchBarrier.switchTo(null, force: true);
        await BackupLifecycle.deleteManagedFiles(documentsDir: documentsDir);
        // Folders of a transfer restore, including its resume marker.
        await SetAsideFolders.eraseAll(
          documentsDir:
              documentsDir ?? await getApplicationDocumentsDirectory(),
          supportDir: supportDir ?? await getApplicationSupportDirectory(),
        );
        // 1. Delete DB files (main Drift + Brain — see DatabaseFileWipe for
        // why this list lives in one shared place).
        final deleted = await DatabaseFileWipe.deleteAll(
          documentsDir: documentsDir,
        );
        databaseFilesDeleted = deleted;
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
        // LIFE-225: bellekteki bekleyen rıza geri çekmeleri (silinen hesabın
        // kimliğini taşıyabilir) ve bayrak önbelleği de bırakılır; yoksa sonraki
        // izin yazımı onları temiz depoya geri yazardı.
        SecureSettingsConsentStore.forgetPendingAfterErasure();

        // 3. Clear Caches
        // The folders stay: the running app (account deletion) keeps using
        // them, and an OS-provided root is not recreated for it.
        await AppTempFiles.eraseAll(cacheDir: tempDir);
        debugPrint('[Wipe] Cleared temporary folders.');

        // 4. Mark as completed
        await FailureJournal.setWipeState('completed');
        await FailureJournal.reset();
        completed = true;
        debugPrint('[Wipe] Secure wipe protocol completed successfully.');
        return databaseFilesDeleted;
      } catch (e) {
        debugPrint('[Wipe] ERROR during wipe: $e');
        // If failed, we don't mark as completed so it resumes on next boot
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
    }),
  );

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
