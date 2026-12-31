import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/database/database_file_wipe.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/crash_reporting_gate.dart';
import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';
import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/transfer/set_aside_folders.dart';
import 'package:lifeos/core/utils/completion_tracker.dart';
import 'package:lifeos/core/storage/private_preferences_erasure.dart';
import 'package:lifeos/data/search/meaning_forget_debts.dart';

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

  /// Kaç silme gerçekten silmeye BAŞLADI. Silmeden duran bir sıfırlama
  /// saymaz: veri hâlâ telefondadır.
  static int get deletionsStarted => _deletionsStarted;
  static int _deletionsStarted = 0;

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
      // L2-198: the erase switches crash reporting off first, while the stored
      // consent is still there; nothing can start it again in between.
      await CrashReportingRuntime.suspend();
      var databaseFilesDeleted = 0;
      // LIFE-229A, L2-013: silme başladıktan sonra başarısız olursa `reopenAll`
      // denenmez. Anahtarsız yeniden açma asıl hatayı örter; anahtarı yitik
      // telefonda beyin açıcısı, silinemeyen eski Hive dosyalarının yanına yeni
      // bir anahtar yazardı. Sürdürülen silme önceki açılışta başlamıştır.
      var deletionStarted = await isResetPending() == true;
      var completed = false;
      // L2-190: the consent records go below; what the outside meaning
      // service still owes for their accounts is kept.
      await MeaningForgetDebts.noteAll();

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
        await _markStarted();
        deletionStarted = true;
        _deletionsStarted++;
        // A half-done transfer restore must not resume: the next start looks at
        // it before it finishes this wipe. Its folders go last.
        await SetAsideFolders.dropRestoreMarker(supportDir: supportDir);
        // Kurulu bildirimler ve ana ekran özeti veri tabanından
        // uzun yaşar. Burada durduğu için her silmede koşar: kurtarma ekranları,
        // hesap silme ve açılışta sürdürülen silme.
        await _clearSystemSurfaces();
        await BackupLifecycle.deleteManagedFiles(documentsDir: documentsDir);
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
        await _eraseSecureStorage();
        HiveEncryptionService.forgetCachedCipherAfterErasure();
        debugPrint('[Wipe] Cleared all secure storage keys.');
        // Old plaintext journal entries must not migrate back after recovery.
        await const GratitudeJournalStore().deleteAll();
        await PrivatePreferencesErasure.wipe(fullDevice: true);
        // LIFE-225: bellekteki bekleyen rıza geri çekmeleri (silinen hesabın
        // kimliğini taşıyabilir) ve bayrak önbelleği de bırakılır; yoksa sonraki
        // izin yazımı onları temiz depoya geri yazardı.
        SecureSettingsConsentStore.forgetPendingAfterErasure();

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
        completed = true;
        try {
          await FailureJournal.reset();
        } catch (e) {
          // The counters are diagnostics; the wipe itself is done.
          debugPrint('[Wipe] Failure journal not reset: ${e.runtimeType}');
        }
        debugPrint('[Wipe] Secure wipe protocol completed successfully.');
        return databaseFilesDeleted;
      } catch (e) {
        debugPrint('[Wipe] ERROR during wipe: $e');
        // If failed, we don't mark as completed so it resumes on next boot.
        rethrow;
      } finally {
        // L2-198: an erase that began and did not end keeps reporting off until
        // it is finished or the app starts anew. One that stopped before the
        // first deletion leaves the consent, so that decides again.
        if (completed || !deletionStarted) {
          CrashReportingRuntime.resume();
          if (!completed && crashReportingAllowed()) {
            unawaited(CrashReportingRuntime.apply(true));
          }
        }
        try {
          // Interrupted recovery can resume in the same process at boot, without
          // an exit. The boot-owned Brain connection must be usable afterward.
          if (completed || !deletionStarted) {
            await PrivateDataResources.reopenAll();
          }
        } finally {
          PrivateDataResources.invalidateAll();
        }
      }
    }),
  );

  static const _surfaceLimit = Duration(seconds: 5);

  /// İkisi de hatasını yutar; takılan bir eklenti silmeyi bekletmez.
  static Future<void> _clearSystemSurfaces() async {
    await AwesomeRoutineNotificationService.cancelEverything().timeout(
      _surfaceLimit,
      onTimeout: () {},
    );
    await HomeWidgetService.clearStored().timeout(
      _surfaceLimit,
      onTimeout: () {},
    );
  }

  static Future<void> _eraseSecureStorage() async {
    const storage = FlutterSecureStorage(
      aOptions: AndroidOptions(resetOnError: false),
    );
    Future<void> erase() async {
      await storage.deleteAll();
      if ((await storage.readAll()).isNotEmpty) {
        throw StateError('Recovery secure-storage erasure was not confirmed');
      }
    }

    try {
      await erase();
    } on PlatformException {
      if (defaultTargetPlatform != TargetPlatform.android) rethrow;
      // Android anahtar deposu bozuksa eklenti her çağrıyı, silmeyi de, daha
      // başlarken reddeder. Kullanıcı silmeyi sözcüğü yazarak onayladı ve veri
      // dosyaları gitti: bozuk depo anahtarı burada bırakılır. Ayrı ön ek, bu
      // seçeneğin yalnız bu çağrıda kalmasını sağlar; asıl depo hatada
      // kendiliğinden silmeyen ayarını korur. SINIR: eklenti (11.2.0) yalnız
      // anahtar uyuşmazlığını (BadPadding, InvalidKey, IllegalBlockSize ve
      // algoritma değişimi) böyle onarır. Öbür depo hatalarında silme yarım
      // kalır, her açılışta sürdürülür; onları ancak uygulamayı kaldırıp yeniden
      // kurmak çözer.
      await const FlutterSecureStorage(
        aOptions: AndroidOptions(
          resetOnError: true,
          preferencesKeyPrefix: 'lifeos_reset',
        ),
      ).readAll();
      await erase();
    }
  }

  /// İşaret İLK silmeden hemen önce yazılır (L2-013-R1): daha önce duran bir
  /// sıfırlama iz bırakmaz, geri alınacak bir işaret de olmaz. Yazım diske
  /// inmezse silme başlamaz; başarısız yazımın bellekte bıraktığı «started»
  /// geri alınır (yarım kalmış eski bir sıfırlamanınki hariç).
  static Future<void> _markStarted() async {
    final previous = await FailureJournal.getWipeState();
    final resuming = previous == 'started';
    try {
      await FailureJournal.setWipeState('started');
    } catch (_) {
      if (!resuming) {
        try {
          // The earlier value comes back (an account deletion's own marker
          // must not turn into 'aborted'); none: 'aborted'.
          await FailureJournal.setWipeState(previous ?? 'aborted');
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
