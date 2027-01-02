import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:path_provider/path_provider.dart';

import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/security/hive_key_cross_guard.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';
import 'package:lifeos/core/migrations/migration_runner.dart';
import 'package:lifeos/core/privacy/crash_reporting_gate.dart';
import 'package:lifeos/core/privacy/pending_withdrawal.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/age_lock.dart';
import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/kept_chat_photos.dart';
import 'package:lifeos/core/transfer/set_aside_folders.dart';
import 'package:lifeos/core/utils/startup_tracker.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';

/// [BootPreparation.run]ın nasıl bittiği.
enum BootPreparationStatus {
  /// Tüm adımlar koştu; veri tabanı açılışına (`DbOpenGuard.open`) geçilir.
  completed,

  /// Taşıma kapısı `proceed` dışında bir sonuç verdi; normal açılış YOK.
  transferGateStopped,

  /// Ekran adımlar sürerken kapandı; sessizce bırakılır.
  unmounted,
}

final class BootPreparationResult {
  const BootPreparationResult(
    this.status, [
    this.gate = TransferGateOutcome.proceed,
  ]);

  final BootPreparationStatus status;

  /// Yalnız [BootPreparationStatus.transferGateStopped] iken anlamlı.
  final TransferGateOutcome gate;
}

/// `BootScreen`in Hive/göç/ayar hazırlık adımları, TEK yerde.
///
/// LIFE-226: bu dizi daha önce `_BootScreenState._initializeApp` içindeydi.
/// "Temiz kurulumdaki ilk açılış yerel veriyi ne yapar" sorusunu yanıtlayan test
/// (`transfer_restore_first_launch_test.dart`) bu adımları elle kopyalamak yerine
/// BU işlevi çağırır; böylece açılışa eklenen her yan etkili adım testte de
/// kendiliğinden koşar. Davranış, taşınmadan önceki metotla birebir aynıdır
/// (adım sırası, hata yayılımı, `mounted` denetimleri); yalnızca ekran
/// durumuna (setState) dokunan kısımlar geri çağrı olarak dışarıda kalır.
///
/// Hata atılırsa çağıran açılışı `failedStorageInit` durumuna alır.
abstract final class BootPreparation {
  static Future<BootPreparationResult> run({
    required Future<TransferGateOutcome> Function() transferGate,
    required void Function() onTransferGateProceed,
    required bool Function() isMounted,
    required bool Function() hydrateAppearance,
    required bool Function() hydrateLocale,
    // LIFE-155 (LIFE-230 birleşmesi): izin kayıtlarının önbelleğini yenileyen
    // ve bekleyen rıza eşitlemesini yeniden deneyen adımlar `ref` ister; bu
    // yüzden çağıranın geri çağrısıdır. Hive açıldıktan SONRA, çökme raporu
    // kapısından SONRA, görünüm/dil okumasından ÖNCE çağrılır (main'deki sıra).
    void Function()? onConsentReadable,
  }) async {
    // L2-021: önceki oturumdan kalan geçici dosyalar, ekran kullanılabilir
    // olmadan önce (yeni bir seçim ya da kayıt henüz yok). Hata atmaz.
    await AppTempFiles.sweepAtStart();
    await SetAsideFolders.sweepAtStart();

    // LIFE-142 PR3: yarım kalmış bir taşıma geri yüklemesi, HİÇBİR veri
    // açılmadan önce sürdürülür; başarısızsa normal açılış yapılmaz.
    final gate = await transferGate();
    if (gate != TransferGateOutcome.proceed) {
      return BootPreparationResult(
        BootPreparationStatus.transferGateStopped,
        gate,
      );
    }
    onTransferGateProceed();
    await SecureWipeService.checkAndResumeWipe();

    // LIFE-225: yazılamayan bir geri çekme önceki oturumdan kaldıysa
    // (içeriksiz bayrak) izinler kapalı sayılır. Bayrak yalnız
    // SharedPreferences'a bağlıdır ve Hive açılmadan YÜKLENİR: Hive açıldıktan
    // sonra yüklense, aradaki aralıkta kök dinleyici (Sentry sahip eşitleyici)
    // izin kaydını bayraksız, yani diskteki eski "verildi" haliyle okurdu.
    await PendingWithdrawalFlag.load();

    // Move Hive Init and Migration here to not block main()
    try {
      await HiveService.init();
    } on LocalDataKeyMissingException {
      // LIFE-228: Hive kutularında şifreli kullanıcı verisi YOK, ama ana DB
      // dosyası dolu ve anahtar deposu boş (taze kurulum + anahtar deposu
      // silindi, ya da gerçek anahtar kaybı). Hive anahtarı ÜRETİLMEDİ
      // (çapraz koruma); burada ekranı «depolama açılamadı»ya düşürmek yerine
      // veri tabanı açılışına geçilir: o, aynı anahtar kaybıyla kesin başarısız
      // olur ve kurtarma ekranı «Yedeğim var» yolunu sunar. Hive kutularında
      // şifreli veri varsa ya da ana DB dolu değilse hata eskisi gibi yükselir.
      if (await HiveService.encryptedBoxDataPresentOnDisk()) rethrow;
      final docs = await getApplicationDocumentsDirectory();
      if (!HiveKeyCrossGuard.mainDbFilled(docs.path)) rethrow;
      debugPrint('BootPreparation: Hive anahtarı yok, DB açılışına bırakıldı.');
      return const BootPreparationResult(BootPreparationStatus.completed);
    }
    // Older releases kept the resume marker only in encrypted Hive. It was
    // invisible to the cold check above; adopt it before migrations/UI read
    // private data, then reopen the stores removed by the recovery.
    if (await SecureWipeService.checkAndResumeWipe()) {
      await HiveService.init();
    }
    // L2-056: kept chat photos an earlier erase left; the drafts that name
    // those of the others can be read only now (never throws).
    await KeptChatPhotos.finishAtStart();
    await AgeLock.restoreAfterErase();
    await MigrationRunner.run();
    // Owner rule 2026-10-23: crash reporting (incl. native handlers)
    // starts only now, when the stored consent can be read.
    // LIFE-155: kapı yerel bayrak VE güncel metne bağlı R3 rızasıdır
    // (`crashReportingAllowed`); yalnız bayrağı okumak rıza olmadan başlatırdı.
    unawaited(CrashReportingRuntime.apply(crashReportingAllowed()));
    if (!isMounted()) {
      return const BootPreparationResult(BootPreparationStatus.unmounted);
    }
    onConsentReadable?.call();
    if (!hydrateAppearance()) {
      throw StateError('Appearance preferences could not be loaded.');
    }
    if (!hydrateLocale()) {
      throw StateError('Locale preferences could not be loaded.');
    }
    // LIFEOS-P0-05: move a pre-scoping entitlement into the account scope.
    // HERE, not in LifeOSApp.initState, because this is the first point at
    // which the Hive boxes it reads and writes are actually open. The scope
    // was already set from the restored session in initState, so an
    // upgrading subscriber adopts their own entitlement; if Supabase was not
    // ready yet the record lands on 'guest' provisionally and the first real
    // account to sign in claims it.
    // Guarded on its own. This is the boot critical path: an exception here
    // lands in the outer catch, flips the screen to failedStorageInit and
    // the app never starts. _wipeAppMetaForCurrentScope type-guards this
    // exact hazard with a comment saying why ("nothing writes one today,
    // which is exactly why an unguarded cast here is the kind of thing that
    // only fails in the field") — a corrupt app_meta scopes slice must cost
    // an unadopted entitlement, recoverable on the next auth change, not a
    // bricked launch.
    try {
      await PremiumService.adoptLegacyEntitlementForCurrentScope();
    } catch (e) {
      debugPrint('BootScreen: legacy entitlement adoption failed: $e');
    }
    // L2-121: keys entered before they had an owner go to the signed-in
    // account now, not to whoever signs in next (never throws).
    await const HiveProviderBindingLedger().readCurrentBinding();
    // LIFE-245: kapsamsız profil/seri kayıtları etkin hesaba taşınır (kendi
    // hata yutması var; açılışı asla bloklamaz).
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    // Bulut eşzamanlama bu sürümde yok: eski sürümlerden kalan açık
    // tercih sıfırlanır (gizlilik politikasıyla uyum, kCloudSyncAvailable).
    try {
      await SyncService.dropUnavailableSyncPreference();
    } catch (e) {
      debugPrint('BootScreen: sync preference reset failed: $e');
    }
    StartupTracker.mark('T2.5: Hive & Migration done');
    return const BootPreparationResult(BootPreparationStatus.completed);
  }
}
