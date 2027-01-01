import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as digest;
import 'package:hive_ce/hive.dart';
import 'package:path/path.dart' as p;

import 'package:lifeos/core/database/db_factory.dart' show appSchemaVersion;
import 'package:lifeos/core/database/encrypted_migration_guard.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/transfer/set_aside_folders.dart';
import 'package:lifeos/core/transfer/transfer_database.dart';
import 'package:lifeos/core/transfer/transfer_export_service.dart'
    show TransferLiveData;
import 'package:lifeos/core/transfer/transfer_format.dart';
import 'package:lifeos/core/transfer/transfer_keys.dart';
import 'package:lifeos/core/transfer/transfer_refusal_log.dart';

enum TransferRestoreFailure {
  /// Paket reddedildi (yanlış kod / kesik / kurcalanmış / yeni / geçersiz).
  /// Ayrıntı [TransferRestoreException.packageFailure].
  packageRejected,

  /// `keys.json` eksik/bozuk.
  keysInvalid,

  /// Paketteki veri tabanı paket anahtarıyla açılmıyor/bozuk.
  databaseInvalid,

  /// Paketteki Hive kutusu paket anahtarıyla açılmıyor.
  hiveInvalid,

  /// Bu telefonda okunabilir ve DOLU (ya da emin olunamayan) veri var: hiçbir
  /// şey değiştirilmedi.
  alreadyHasData,

  /// Güvenli depo okunamadı (geçici hata): "anahtar yok" sayılmaz, durulur.
  keyUnavailable,

  /// Yerleştirme tamamlanamadı; işaret ve hazırlık dizini kalır, sürdürülebilir.
  placementFailed,

  /// Yarım kalmış bir geri yükleme var; önce [TransferRestoreService
  /// .resumeIfNeeded] ya da [TransferRestoreService.abandonPending].
  resumePending,
}

class TransferRestoreException implements Exception {
  const TransferRestoreException(this.failure, {this.packageFailure});
  final TransferRestoreFailure failure;
  final TransferFailure? packageFailure;

  @override
  String toString() =>
      'TransferRestoreException(${failure.name}'
      '${packageFailure == null ? '' : ', ${packageFailure!.name}'})';
}

/// Başarılı geri yükleme sonucu. Uygulama YENİDEN BAŞLATILMALIDIR: bağlantılar
/// ve önbellekler eski veriye aittir.
final class TransferRestoreResult {
  const TransferRestoreResult({
    required this.setAside,
    required this.yanaDocuments,
    required this.yanaSupport,
  });

  /// Silinmeden yana alınan dosya adları (belgeler + destek).
  final List<String> setAside;
  final Directory? yanaDocuments;
  final Directory? yanaSupport;
}

enum TransferHiveContent {
  /// Kullanıcı verisi yok (yalnız sistem kutuları).
  empty,

  /// En az bir kutuda kullanıcı verisi var.
  hasData,

  /// Kutu verilen anahtarla (ya da şifresiz) açılamadı.
  unreadable,
}

/// Hive kutularını doğrular/inceler. [dir] çağıranın KOPYASIDIR (açmak dosyayı
/// sıkıştırabilir); kalıcı dosyalara dokunulmaz.
abstract interface class TransferHiveValidator {
  /// Her kutu [key] ile açılıyor mu; açılmazsa istisna.
  Future<void> validate(Directory dir, List<String> boxNames, Uint8List key);

  /// Mevcut (yerel) kutularda kullanıcı verisi var mı.
  Future<TransferHiveContent> inspect(
    Directory dir,
    List<String> boxNames,
    Uint8List key,
  );
}

/// Varsayılan: genel [Hive]'ı kopya dizinde açar. Çağıran, uygulamanın kendi
/// Hive kutularını önce kapatmış olmalıdır (`TransferLiveData.close`).
class HiveBoxTransferValidator implements TransferHiveValidator {
  const HiveBoxTransferValidator();

  /// Veri sayılmayan sistem kutuları (işaret, kayıt defteri).
  ///
  /// `app_meta` BU LİSTEDE DEĞİLDİR (LIFE-226 gözden geçiren ÖNEMLİ-1): ayar
  /// bayrakları yanında kullanıcı verisi de tutar (profil, OKR, PERMA, SWLS,
  /// hatırlatıcılar …); içeriğe göre sayılır ([appMetaSystemKeys]). `secure_settings`
  /// de BU LİSTEDE DEĞİLDİR (LIFE-226 #19): kullanıcının kendi ayarları yanında
  /// başarısız önyükleme sayacını da tutar; içeriğe göre sayılır
  /// ([secureSettingsSystemKeys]).
  static const Set<String> systemBoxes = {
    'box_cipher_registry',
    'hive_encryption_migration',
    // LIFE-142 PR3 (gözden geçiren ÖNEMLİ-4): her açılışta (göç, açılış günlüğü)
    // kendiliğinden yazılan kayıtlar kullanıcı verisi DEĞİLDİR; taze kurulum
    // "bu telefonda zaten veri var" diye reddedilmesin.
    'app_health_logs',
    'restore_intent_v1',
  };

  static const String appMetaBox = 'app_meta';

  /// `app_meta` içindeki tek kayıt (`meta` haritası) ve onun üst düzey
  /// anahtarlarından, kullanıcı içeriği taşımayan sistem/ayar anahtarları.
  /// Gerçek açılış kodunun taze kurulumda yazdıkları ölçüldü
  /// (`transfer_restore_first_launch_test`: schemaVersion, deviceId,
  /// lastMigrationAt, lastSelfCheckAt, lastSelfCheckSummary, onboardingCompleted,
  /// onboardingExitMode, entitlementAdoptedBy) ve kullanıcının geri yüklemeden
  /// önce dokunabildiği tercihler (dil, tema, hareket, tıbbi uyarı onayı, tanılama,
  /// çökme raporu rızası). LİSTEDE OLMAYAN HER ANAHTAR kullanıcı verisi sayılır
  /// (belirsiz → dolu; yeni bir sistem anahtarı eklenirse test düşer ve liste
  /// bilerek güncellenir).
  static const Set<String> appMetaSystemKeys = {
    'schemaVersion',
    'deviceId',
    'lastMigrationAt',
    'lastSelfCheckAt',
    'lastSelfCheckSummary',
    'onboardingCompleted',
    'onboardingExitMode',
    // Eski (kapsam öncesi) abonelik kaydının hesap kapsamına taşındığının
    // işareti; `BootScreen` her açılışta, devralınacak bir şey yokken bile
    // yazar (premium_service.dart:655-663). KURULUMU anlatır, kişiyi değil;
    // `entitlementAdoptedBy` ile yan yana "kurulumu anlatır" diye silmeden
    // korunur (hive_service.dart `_appMetaKeysSurvivingWipe`).
    'entitlementScopeAdopted',
    'entitlementAdoptedBy',
    // LIFE-245: profil/seri sahiplenme işareti; açılışta, devralınacak bir
    // şey yokken bile yazılır. KURULUMU anlatır, kişiyi değil (aynı gerekçe,
    // `_appMetaKeysSurvivingWipe`).
    'profileStreakScopeAdopted',
    'profileStreakAdoptedBy',
    // LIFE-246: sağlık günlüğü sahiplenme işareti; aynı gerekçe (kurulumu
    // anlatır, kişiyi değil; açılışta devralınacak bir şey yokken de yazılır).
    'healthEntriesScopeAdopted',
    'healthEntriesAdoptedBy',
    // LIFE-247: misafir verisinin cihazın İLK hesabına bir kez geçtiğinin
    // kaydı (sahip kapsamı + birim durumları); kurulumu anlatır, kişiyi değil;
    // aynı gerekçeyle silmede korunur (`_appMetaKeysSurvivingWipe`).
    'guestDataClaim',
    // L2-225: when that happened; lives with it (`GuestDataClaim.claimedAtKey`).
    'guestDataClaimedAt',
    // L2-225: an account was here behind the age lock; names nobody
    // (`GuestDataClaim.behindLockKey`).
    'accountSeenBehindLock',
    // YENI-78: beyin eski-hücre sahiplik kararı; aynı gerekçe (kurulumu
    // anlatır, silmede korunur: `GuestDataClaim.installMetaKeys`).
    'brainLegacyClaim',
    // YENI-80a: the same decision for AI memory facts written before
    // per-account keys; describes the install, survives a wipe
    // (`GuestDataClaim.installMetaKeys`).
    'memoryLegacyClaim',
    // LIFE-249: günlük (`journal_entries`) sahiplenme işareti; aynı gerekçe
    // (kurulumu anlatır; `JournalStore.adopt` yazar, silmede korunur).
    'journalScopeAdopted',
    'journalAdoptedBy',
    'medicalDisclaimerAccepted',
    // LIFE-036: 18+ kapısı yalnız SONUCU ('adult'|'under18') saklar; kurulumun
    // erişim durumunu anlatır, kişiyi değil (yaş/ay saklanmaz). Geri yüklemeden
    // önce zorunlu olarak yazıldığı için "yerel veri var" sayılmamalı.
    'ageDeclaration',
    'uiLocaleTag',
    'appearanceTheme',
    'reduceGlass',
    'reduceMotion',
    'diagnosticsVerbosity',
    'crashReportingEnabled',
  };

  /// `scopes` altında (hesap başına) yalnız bu anahtarlar kullanıcı verisi
  /// sayılmaz: mağaza abonelik önbelleği.
  static const Set<String> appMetaSystemScopedKeys = {'entitlement'};

  /// `app_meta` üst düzey anahtarlarından KİŞİYİ ANLATANLAR (kullanıcı verisi
  /// ya da kullanıcı girdisi): bunlardan biri varsa yerel veri "dolu" sayılır
  /// (zaten listede olmayan her anahtar gibi). Liste karar vermek için DEĞİL,
  /// `app_meta_keys_guard_test.dart` kodda yazılan her anahtarın bilerek
  /// sınıflandırıldığını (sistem YA DA kullanıcı) doğrulasın diye tutulur.
  ///
  /// Gerekçe (kurulumu mu kişiyi mi anlatır): hepsi kişinin girdisini, seçimini
  /// ya da kullanım geçmişini taşır (profil, hedefler, hatırlatıcılar, PERMA/
  /// SWLS/OKR/alışkanlık kayıtları, sağlık eşitleme zamanı, inceleme istemi
  /// sayacı, sağlayıcı/yerel yapay zekâ rızası) ya da yalnız E2E kancasıdır
  /// (`e2eAuthUser`: yalnız `kE2E` derlemesinde yazılır, üretimde yazılamaz).
  /// YENİ-10h'den beri `PersonalMetaBox.keys` içindeki her anahtar (su
  /// hedefi/hatırlatma, sağlık eşitleme zamanı, inceleme sayacı, yerel yapay
  /// zekâ rızası, geliştirici kancası ve önceki dilimlerin anahtarları)
  /// şifreli `app_meta_personal` kutusuna yazılır; eski 1.6.x verisi için
  /// burada kalır; belirsizde "kişiyi
  /// anlatır" seçilir çünkü yanlış yön veriyi ezmek olur.
  static const Set<String> appMetaUserKeys = {
    'userProfile',
    'hydrationGoalMl',
    'hydrationReminderMin',
    'reminders',
    'permaScores',
    'swlsAssessments',
    'okrCycles',
    'okrObjectives',
    'okrKeyResults',
    'okrHealthChecks',
    'okrMetricLinks',
    'habitLogs',
    'habitStacks',
    // L2-063: kaydın geldiği cümle (kişinin kendi sözleri).
    'story_origins',
    'lastHealthSyncTime',
    'reviewActiveDays',
    'reviewLastPromptAt',
    'reviewPromptCount',
    'providerCredentialDenied',
    'providerCredentialAccountBinding',
    'gemmaDownloadConsentV1',
    'debugPremiumOverride',
    'source_status',
    // L2-066: kapatılan öneri balonları (kişinin seçimi).
    'story_bubbles_closed',
    // L2-055: kişinin "her yazımdan önce sor" seçimi.
    'story_ask_first',
    // L2-164: kişinin iki asistan izni (kayıt, hafıza sorusu).
    'assistant_save_allowed',
    'assistant_memory_allowed',
    // L2-224d: kişinin haftalık izlemek için seçtikleri.
    'weekly_goals',
    // L2-224a: kişinin onayıyla başlattığı kişisel deney.
    'experiments',
    // L2-161: içe aktarma geri alma planları (kişinin kararı).
    'import_undo',
    // L2-085: düzeltmeden öğrenilen kurallar (kişinin kararı).
    'correction_rules',
    // L2-190: kişinin dış anlam hizmetine ayrı izni.
    'meaning_consent',
    // L2-102: kişinin sabah ve akşam ritüeli günleri ve kapatma seçimi.
    'ritual_days',
    'own_marks',
    'nutrition_targets',
    'sick_day_answer',
    'e2eAuthUser',
    // Eski sürümlerin `schemaVersion` takma adı: bugün hiçbir kod yazmaz, yalnız
    // silme yolu (`_appMetaKeysSurvivingWipe`) varsa kopyalar. Bekçi taraması
    // (LIFE-226 #19) bunu görünce bilerek sınıflandırıldı: belirsiz → dolu, yani
    // davranış DEĞİŞMEDİ (listede olmayan her anahtar zaten dolu sayılır).
    'migrationVersion',
  };

  /// `scopes.<kapsam>` diliminde kişiyi anlatan anahtarlar (aynı amaç ve aynı
  /// gerekçe: eşitleme tercihi/durumu/günlüğü, yedek yolu, tracker silme
  /// beklemesi, kategori kimliği hesabın kullanımını anlatır).
  static const Set<String> appMetaUserScopedKeys = {
    'syncEnabled',
    'encryptedSyncEnabled',
    'syncStatus',
    'syncLogs',
    'lastSyncAtEpochMs',
    'encryptedPullAfter',
    'encryptedPullRefused',
    'lastSyncError',
    'lastBackupPath',
    'lastBackupAtEpochMs',
    'trackerErasurePending',
    'trackerErasureReadPlace',
    'uncategorizedCategoryId',
    // LIFE-230 birleşmesi: main'e özgü yazıcıların kapsam anahtarları. Hepsi
    // hesabın kullanımını anlatır (eşitleme kota bekletmesi, bugün odağı
    // seçimi, silinmiş kayıtların geri dirilmesini tutan harita, yeniden
    // eşitleme yedek kaydı): belirsiz → dolu, davranış DEĞİŞMEDİ (listede
    // olmayan her anahtar zaten dolu sayılır).
    'syncQuotaBlockedAtEpochMs',
    // L2-223: the server stopped sync for a while; the same kind of wait as
    // the quota block, for this account only.
    'syncServicePausedAtEpochMs',
    'todayFocusAreas',
    'syncResurrectionHeld',
    // L2-131: ids of the records whose send waits (no content).
    'syncSendQueue',
    'syncRunAtEpochMs',
    'syncSeenChange',
    'syncSentVersions',
    'syncOldCopiesTimed',
    'syncPullRefusals',
    'syncResyncBackup',
    // L2-026: "eski açık yedekler şimdilik kalsın" kararı ve zamanı. Kişinin
    // seçimidir, kurulumu anlatmaz: hesabın diliminde durur, başka hesabın
    // yerine geçmez. Kararın süresi taşınınca yeniden başlamaz; 30 gün dolunca
    // ya da bu telefondan herhangi bir hesap silinince biter.
    'legacyBackupKeep',
  };

  static const String secureSettingsBox = 'secure_settings';

  /// `secure_settings` (şifreli ayar kutusu) içinde SİSTEM kaydı olan TEK anahtar
  /// kümesi: başarısız önyükleme sayacı (`FailureJournal`: deneme sayısı, son
  /// hata türü, son hata zamanı). Bunları `DbOpenGuard` veri tabanı açılışı
  /// BAŞARISIZ olunca yazar; yani anahtarı yitik / açılamayan telefonda,
  /// kullanıcı hata ekranından «Yedeğim var»a ulaştığında kutu bunlarla dolu
  /// olabilir (LIFE-226 envanter #19). Kurulumu anlatır, kişiyi değil; kutu bu
  /// yüzden `systemBoxes`'a ALINMAZ (kullanıcının kendi ayarları da burada) ve
  /// `app_meta` gibi İÇERİĞE göre sayılır: bu üç anahtar dışındaki HER anahtar
  /// kullanıcı verisidir.
  static const Set<String> secureSettingsSystemKeys = {
    'integrity_retry_count',
    'integrity_last_failure_type',
    'integrity_last_failure_time',
  };

  /// `secure_settings` içinde KİŞİYİ anlatan anahtarlar (persona seçimi, sağlık
  /// bağlantısı tercihi, yerel yapay zekâ rızası). Liste karar vermek için
  /// DEĞİL; `app_meta_keys_guard_test.dart` kodda yazılan her anahtarın bilerek
  /// sınıflandırıldığını (sistem YA DA kullanıcı) doğrulasın diye tutulur.
  /// Listede olmayan HER anahtar zaten veri sayılır.
  static const Set<String> secureSettingsUserKeys = {
    'user.persona',
    'user.persona.dashboards',
    'user.persona.selectedAt',
    'mentor_persona_id',
    'health_connected',
    'on_device_llm_opt_in',
    // LIFE-155 (LIFE-230 birleşmesi): rıza kayıtları (R1–R4; hesaba bağlı),
    // okunamayan kaydın işareti ve sunucuyla eşitlenmiş rıza işareti. KİŞİYİ
    // anlatır (kimin neye izin verdiği); başka hesabın kaydı bu yüzden "dolu"
    // sayılır ve geri yükleme onu sessizce ezmez. Davranış DEĞİŞMEDİ.
    'consent.records.v1',
    'consent.records.v1.unreadable',
    'consent.server_synced.v1',
  };

  /// `secure_settings` kutusunda sayaç dışında HERHANGİ bir anahtar var mı?
  static bool secureSettingsHoldsUserData(Box<dynamic> box) =>
      secureSettingsOffendingNames(box).isNotEmpty;

  /// [secureSettingsHoldsUserData]'yı "dolu" yapan anahtarların ADI (değer
  /// DEĞİL; en çok 40 karakter).
  static List<String> secureSettingsOffendingNames(Box<dynamic> box) => [
    for (final k in box.keys)
      if (!secureSettingsSystemKeys.contains(k)) _clipName(k),
  ];

  static String _clipName(Object? name) {
    final s = '$name';
    return s.length > 40 ? s.substring(0, 40) : s;
  }

  /// Kutuyu [key] ile, olmazsa şifresiz açar ve [read] ile içeriğini okur.
  /// Açılamazsa `null`.
  Future<T?> _openAndRead<T>(
    Directory dir,
    String name,
    Uint8List key,
    T Function(Box<dynamic> box) read,
  ) async {
    for (final cipher in <HiveAesCipher?>[HiveAesCipher(key), null]) {
      try {
        final box = await Hive.openBox<dynamic>(
          name,
          encryptionCipher: cipher,
          crashRecovery: false,
        );
        final result = read(box);
        await box.close();
        return result;
      } catch (_) {
        try {
          await Hive.close();
        } catch (_) {}
        Hive.init(dir.path);
      }
    }
    return null;
  }

  Future<int?> _openAndCount(Directory dir, String name, Uint8List key) =>
      _openAndRead<int>(dir, name, key, (box) => box.length);

  /// `app_meta` kutusunda sistem/ayar anahtarları dışında HERHANGİ bir şey var
  /// mı? Beklenmedik biçim (harita değil, ikinci kayıt, bilinmeyen anahtar,
  /// bilinmeyen kapsam anahtarı) → evet.
  static bool appMetaHoldsUserData(Box<dynamic> box) =>
      appMetaOffendingNames(box).isNotEmpty;

  /// [appMetaHoldsUserData]'yı "dolu" yapan HER şeyin ADI (değer DEĞİL; kapsam
  /// kimliği de yazılmaz: `scopes.*.<anahtar>`). Boşsa kutu veri taşımıyor.
  static List<String> appMetaOffendingNames(Box<dynamic> box) {
    String clip(Object? name) {
      final s = '$name';
      return s.length > 40 ? s.substring(0, 40) : s;
    }

    final names = <String>[];
    for (final k in box.keys) {
      if (k != 'meta') names.add('box-key:${clip(k)}');
    }
    final meta = box.get('meta');
    if (meta == null) return names;
    if (meta is! Map) return [...names, 'meta:not-a-map'];
    for (final entry in meta.entries) {
      if (entry.key == 'scopes') {
        final scopes = entry.value;
        if (scopes is! Map) {
          names.add('scopes:malformed');
          continue;
        }
        for (final slice in scopes.values) {
          if (slice is! Map) {
            names.add('scopes.*:malformed');
            continue;
          }
          for (final k in slice.keys) {
            if (!appMetaSystemScopedKeys.contains(k)) {
              names.add('scopes.*.${clip(k)}');
            }
          }
        }
        continue;
      }
      if (!appMetaSystemKeys.contains(entry.key)) {
        names.add(clip(entry.key));
      }
    }
    return names;
  }

  /// Yerel kutularda "dolu" hükmünü doğuran ADLAR (kutu adı; `app_meta` için
  /// anahtar adları). Yalnız ret günlüğü içindir; hata durumunda boş döner.
  Future<List<String>> explainFull(
    Directory dir,
    List<String> boxNames,
    Uint8List key,
  ) async {
    Hive.init(dir.path);
    final out = <String>[];
    try {
      for (final name in boxNames) {
        final List<String>? why = await _openAndRead<List<String>>(
          dir,
          name,
          key,
          (box) {
            if (name == appMetaBox) {
              return [
                for (final n in appMetaOffendingNames(box)) 'app_meta:$n',
              ];
            }
            if (name == secureSettingsBox) {
              return [
                for (final n in secureSettingsOffendingNames(box))
                  'secure_settings:$n',
              ];
            }
            return box.length > 0 && !systemBoxes.contains(name)
                ? ['box:$name']
                : <String>[];
          },
        );
        if (why == null) {
          out.add('box:$name:unreadable');
        } else {
          out.addAll(why);
        }
      }
    } catch (_) {
      // Açıklama yalnız günlük içindir.
    } finally {
      try {
        await Hive.close();
      } catch (_) {}
    }
    return out;
  }

  @override
  Future<void> validate(
    Directory dir,
    List<String> boxNames,
    Uint8List key,
  ) async {
    Hive.init(dir.path);
    try {
      for (final name in boxNames) {
        if (await _openAndCount(dir, name, key) == null) {
          throw const TransferRestoreException(
            TransferRestoreFailure.hiveInvalid,
          );
        }
      }
    } finally {
      await Hive.close();
    }
  }

  @override
  Future<TransferHiveContent> inspect(
    Directory dir,
    List<String> boxNames,
    Uint8List key,
  ) async {
    Hive.init(dir.path);
    var result = TransferHiveContent.empty;
    try {
      for (final name in boxNames) {
        // `app_meta` karışıktır (ayar bayrağı + kullanıcı verisi): içeriğe göre
        // karar verilir. Diğer kutular için ad listesi yeter.
        final bool? hasData = await _openAndRead<bool>(dir, name, key, (box) {
          if (name == appMetaBox) return appMetaHoldsUserData(box);
          if (name == secureSettingsBox) {
            return secureSettingsHoldsUserData(box);
          }
          return box.length > 0 && !systemBoxes.contains(name);
        });
        // YENİ-10c: günlük kutusu şifreli; okunamaması kullanıcı verisi değil.
        if (hasData == null && systemBoxes.contains(name)) continue;
        if (hasData == null) return TransferHiveContent.unreadable;
        if (hasData) result = TransferHiveContent.hasData;
      }
      return result;
    } finally {
      await Hive.close();
    }
  }
}

/// Taşıma paketini bu telefona yerleştirir (LIFE-142, A-küçük, md.3).
///
/// Sıra: her şey hazırlık dizininde doğrulanır (başlık, her parça etiketi,
/// son parça, sha256, veri tabanları ve Hive kutuları PAKET anahtarıyla) →
/// ancak sonra kalıcı yere dokunulur. Yanlış kod / kesik / kurcalanmış /
/// yeni şemalı paket → HİÇBİR ŞEY yazılmaz.
///
/// - Okunabilir ve DOLU mevcut veri (SQLite ya da Hive) ya da emin olunamayan
///   durum → EZİLMEZ ([TransferRestoreFailure.alreadyHasData]).
/// - Okunamayan (anahtar kayıtlı değil ya da yanlış) ya da okunabilir-ama-boş
///   mevcut dosya → SİLİNMEZ; `lifeos_yana_<tarih>` dizinine YANA ALINIR,
///   otomatik silinmez. Eski/üretilmiş anahtar da silinmez: yedek adla
///   (`lifeos_yana_<tarih>_<ad>`) kalır.
/// - Anahtarlar EN SON, dosyalar yerleştirildikten sonra yazılır.
/// - Paket anahtarları (`keys.json`) diske YAZILMAZ: bellekte tutulur; sürdürme
///   için yalnız güvenli depoda (`lifeos_transfer_pending_keys`) beklerler.
/// - Kalıcı işaret (`tasima_geri_yukleme.json`) yarıda kesilmede sürdürmeyi
///   sağlar; her adım yeniden çalıştırılabilir (idempotent). İşaretin sonu
///   `done` aşamasıdır: hazırlık dizini silinirken kesilirse takılmaz.
///
/// Başarıda ve yerleştirme başarısızlığında `live` KAPALI bırakılır: çağıran
/// (açılış kapısı) normal açılışa geçmeden önce uygulamayı yeniden
/// başlatmalı / [resumeIfNeeded] çalıştırmalıdır. Yalnız yerleştirmeye
/// başlanmadan önceki başarısızlıklarda `live.reopen()` çağrılır.
class TransferRestoreService {
  TransferRestoreService({
    required this.documentsDir,
    required this.supportDir,
    required this.keyStore,
    required this.live,
    this.hiveValidator = const HiveBoxTransferValidator(),
    // LIFE-230: main'in şeması = appSchemaVersion (AppDatabase.schemaVersion);
    // 1.6.x'te 22'ydi. Sabit tekrar yazılmaz (LIFE-099b: 24 → 25 unutuldu).
    // "default schema constants match the real databases" testi bunu bekçiler.
    this.appDbSchema = appSchemaVersion,
    this.brainDbSchema = 1,
    DateTime Function()? now,
    void Function()? afterKeysWritten,
    Future<void> Function(List<String> names)? refusalLog,
  }) : _now = now ?? DateTime.now,
       _refusalLog = refusalLog ?? TransferRefusalLog.write,
       _afterKeysWritten =
           afterKeysWritten ??
           HiveEncryptionService.forgetCachedCipherAfterErasure;

  /// Ret anında "dolu" hükmünü doğuran AD'lar (değer yok); veri açıkken değil,
  /// bağlantılar yeniden açıldıktan SONRA günlüğe yazılır.
  final Future<void> Function(List<String> names) _refusalLog;
  List<String> _fullReasons = const [];

  static const String markerName = SetAsideFolders.restoreMarkerName;
  static const String stagingPrefix = 'tasima_hazirlik_';
  static const String pendingKeysName = 'lifeos_transfer_pending_keys';
  static const String mainDbName = 'lifeos_encrypted.sqlite';
  static const String brainDbName = 'brain.sqlite';
  static const String _manifestName = '_manifest.json';
  static final RegExp _yanaPattern = SetAsideFolders.folderPattern;
  static final RegExp _stagingPattern = RegExp(r'^tasima_hazirlik_\d{1,20}$');

  final Directory documentsDir;
  final Directory supportDir;
  final TransferKeyStore keyStore;
  final TransferLiveData live;
  final TransferHiveValidator hiveValidator;
  final int appDbSchema;
  final int brainDbSchema;
  final DateTime Function() _now;
  final void Function() _afterKeysWritten;

  File get _marker => File(p.join(supportDir.path, markerName));

  bool get hasPendingResume => _marker.existsSync();

  // ── sürdürme ─────────────────────────────────────────────────────────

  /// Yarım kalmış bir geri yükleme varsa sürdürür; yoksa `null`.
  Future<TransferRestoreResult?> resumeIfNeeded() async {
    if (!_marker.existsSync()) {
      _sweepStaleStaging(keep: null);
      return null;
    }
    final marker = _readMarker();
    final staging = Directory(p.join(supportDir.path, marker.staging));
    _sweepStaleStaging(keep: marker.staging);
    await live.close();
    if (marker.done) {
      // Anahtarlar yazıldı; yalnız temizlik kalmıştı.
      return _finish(marker, const []);
    }
    try {
      final staged = _readStagedFromDisk(staging);
      final raw = await keyStore.read(pendingKeysName);
      if (raw == null) {
        throw const TransferRestoreException(
          TransferRestoreFailure.placementFailed,
        );
      }
      final keys = TransferKeys.parse(Uint8List.fromList(base64Decode(raw)));
      return await _place(staged, keys, marker);
    } on TransferRestoreException {
      rethrow; // live KAPALI kalır: yarım durumda normal açılış yapılmaz
    } catch (_) {
      throw const TransferRestoreException(
        TransferRestoreFailure.placementFailed,
      );
    }
  }

  /// Sürdürülemeyen (hazırlığı ya da bekleyen anahtarı kaybolmuş) yarım
  /// geri yüklemeyi bırakır: yalnız işareti, hazırlık dizinini ve bekleyen
  /// anahtar kaydını siler. Yerleşmiş dosyalar ve yana alınanlar OLDUĞU GİBİ
  /// kalır (yana alınanlar `lifeos_yana_*` altında, elle geri alınabilir).
  Future<void> abandonPending() async {
    if (!_marker.existsSync()) return;
    String? staging;
    try {
      staging = _readMarker().staging;
    } catch (_) {}
    if (staging != null) {
      _deleteDir(Directory(p.join(supportDir.path, staging)));
    }
    _sweepStaleStaging(keep: null);
    try {
      await keyStore.delete(pendingKeysName);
    } catch (_) {}
    _marker.deleteSync();
  }

  // ── geri yükleme ─────────────────────────────────────────────────────

  Future<TransferRestoreResult> restore({
    required File package,
    required List<int> code,
  }) async {
    // L2-013-R1: yarım kalmış sıfırlama sonraki açılışta her şeyi siler; geri
    // yüklenen veri de giderdi. (Ekran bu sırada geri yükleme zaten önermez;
    // işaret okunamadığında da.)
    if (_marker.existsSync() ||
        await SecureWipeService.isResetPending() == true) {
      throw const TransferRestoreException(
        TransferRestoreFailure.resumePending,
      );
    }
    _sweepStaleStaging(keep: null);
    var placing = false;
    var success = false;
    Directory? staging;
    // close() yarıda hata verirse de yeniden açılabilsin diye ÖNCE işaretlenir.
    var closed = true;
    try {
      await live.close();
      staging = Directory(
        p.join(
          supportDir.path,
          '$stagingPrefix${_now().microsecondsSinceEpoch}',
        ),
      )..createSync(recursive: true);

      // 1. Paket: başlık + etiketler + sha256 → hazırlık dizini (keys bellekte).
      final StagedTransfer staged;
      try {
        staged = await TransferFormat.stage(
          package: package,
          code: code,
          stagingDir: staging,
          maxDbSchema: appDbSchema,
          memoryEntries: const {TransferKeys.entryName},
        );
      } on TransferFormatException catch (e) {
        throw TransferRestoreException(
          TransferRestoreFailure.packageRejected,
          packageFailure: e.failure,
        );
      }

      // 2. İçerik doğrulaması (paket anahtarıyla), kalıcı yere yazmadan.
      final keys = await _validateStaged(staged, staging);

      // 3. Mevcut veri: DOLU/okunabilir ya da belirsizse DUR.
      await _refuseIfLocalDataFull(staging);

      // 4. Bekleyen anahtarlar (güvenli depoda) + kalıcı işaret + yerleştirme.
      final yanaName = _chooseYanaName();
      _writeStagedManifest(staged);
      await keyStore.write(
        pendingKeysName,
        base64Encode(staged.memory[TransferKeys.entryName]!),
      );
      final marker = _Marker(
        state: 'placing',
        staging: p.basename(staging.path),
        yana: yanaName,
        createdAt: _now().toUtc().toIso8601String(),
      );
      _writeMarker(marker);
      placing = true;
      final result = await _place(staged, keys, marker);
      success = true;
      return result;
    } finally {
      if (!success && !placing) {
        // Hiçbir şey yerleşmedi: hazırlığı sil, bekleyen anahtarı kaldır.
        _deleteDir(staging);
        try {
          await keyStore.delete(pendingKeysName);
        } catch (_) {}
        if (_marker.existsSync()) {
          try {
            _marker.deleteSync();
          } catch (_) {}
        }
        if (closed) await live.reopen();
        // Ret nedenleri (yalnız AD) bağlantılar açıldıktan sonra günlüğe.
        final reasons = _fullReasons;
        _fullReasons = const [];
        if (reasons.isNotEmpty) await _refusalLog(reasons);
      }
    }
  }

  // ── doğrulama ────────────────────────────────────────────────────────

  Future<TransferKeys> _validateStaged(
    StagedTransfer staged,
    Directory staging,
  ) async {
    const reject = TransferRestoreException(
      TransferRestoreFailure.packageRejected,
      packageFailure: TransferFailure.manifestInvalid,
    );
    var hasMain = false;
    final boxNames = <String>[];
    for (final e in staged.entries) {
      if (e.name == mainDbName) {
        hasMain = true;
      } else if (e.name == brainDbName || e.name == TransferKeys.entryName) {
        // tanınan
      } else if (e.name.endsWith('.hive') && e.name.length > 5) {
        boxNames.add(e.name.substring(0, e.name.length - 5));
      } else {
        throw reject; // tanınmayan giriş: sessizce yerleştirilmez
      }
    }
    final keyBytes = staged.memory[TransferKeys.entryName];
    if (!hasMain || keyBytes == null) {
      throw const TransferRestoreException(TransferRestoreFailure.keysInvalid);
    }
    final TransferKeys keys;
    try {
      keys = TransferKeys.parse(keyBytes);
    } on TransferKeysException {
      throw const TransferRestoreException(TransferRestoreFailure.keysInvalid);
    }
    try {
      final version = TransferDatabase.inspect(
        staged.fileOf(mainDbName),
        keys.activeDbKey,
      );
      if (version > appDbSchema) {
        throw const TransferRestoreException(
          TransferRestoreFailure.packageRejected,
          packageFailure: TransferFailure.newerFormat,
        );
      }
      if (staged.has(brainDbName)) {
        final brain = TransferDatabase.inspect(
          staged.fileOf(brainDbName),
          keys.activeDbKey,
        );
        if (brain > brainDbSchema) {
          throw const TransferRestoreException(
            TransferRestoreFailure.packageRejected,
            packageFailure: TransferFailure.newerFormat,
          );
        }
      }
    } on TransferDatabaseException {
      throw const TransferRestoreException(
        TransferRestoreFailure.databaseInvalid,
      );
    }
    if (boxNames.isNotEmpty) {
      // Açmak dosyayı sıkıştırabilir: kopyada çalış.
      final check = Directory(p.join(staging.path, '_hive_check'))
        ..createSync();
      for (final name in boxNames) {
        staged.fileOf('$name.hive').copySync(p.join(check.path, '$name.hive'));
      }
      try {
        await hiveValidator.validate(check, boxNames, keys.hiveKeyBytes);
      } on TransferRestoreException {
        rethrow;
      } catch (_) {
        throw const TransferRestoreException(
          TransferRestoreFailure.hiveInvalid,
        );
      } finally {
        _deleteDir(check);
      }
    }
    return keys;
  }

  /// Yerel anahtar: kayıtlı değilse `null`; deponun OKUNAMAMASI "yok" sayılmaz.
  Future<({String? dbKey, String? hiveKey})> _currentLocalKeys() async {
    try {
      final id = await keyStore.read(TransferKeys.activeIdName);
      final dbKey = id == null
          ? null
          : await keyStore.read('${TransferKeys.dbKeyPrefix}$id');
      final hiveKey = await keyStore.read(TransferKeys.hiveKeyName);
      return (dbKey: dbKey, hiveKey: hiveKey);
    } catch (_) {
      throw const TransferRestoreException(
        TransferRestoreFailure.keyUnavailable,
      );
    }
  }

  Future<void> _refuseIfLocalDataFull(Directory staging) async {
    const full = TransferRestoreException(
      TransferRestoreFailure.alreadyHasData,
    );
    final local = await _currentLocalKeys();
    // "Dolu" hükmünü doğuran AD'lar (değer yok): ret günlüğü için.
    final reasons = <String>[];
    Never refuse() {
      _fullReasons = List.unmodifiable(reasons);
      throw full;
    }

    for (final name in [mainDbName, brainDbName]) {
      // LIFE-226: yalnız ANA veri tabanında, ilk açılışın yazdığı tamamlanmamış
      // varsayılan onboarding satırı veri sayılmaz; her şey yine yana alınır.
      final state = TransferDatabase.classify(
        File(p.join(documentsDir.path, name)),
        local.dbKey,
        pristineOnboardingIsEmpty: name == mainDbName,
        onFullBecause: reasons.add,
      );
      if (state == TransferDbState.readableFull) refuse();
    }
    // Hive: kullanıcı verisinin büyük kısmı burada. Yerel Hive anahtarı kayıtlı
    // DEĞİLSE kutular zaten okunamaz (yana alınır). Anahtar VARSA kutular
    // açılıp bakılır; veri var ya da açılamıyorsa (belirsiz) DUR.
    final boxes = supportDir
        .listSync(followLinks: false)
        .whereType<File>()
        .where((f) => f.path.endsWith('.hive') && f.lengthSync() > 0)
        .toList();
    if (boxes.isEmpty || local.hiveKey == null) return;
    final Uint8List hiveKey;
    try {
      hiveKey = Uint8List.fromList(base64Url.decode(local.hiveKey!));
    } catch (_) {
      reasons.add('hive:key-decode');
      refuse();
    }
    final check = Directory(p.join(staging.path, '_local_hive_check'))
      ..createSync();
    try {
      final names = <String>[];
      for (final box in boxes) {
        final base = p.basename(box.path);
        names.add(base.substring(0, base.length - 5));
        box.copySync(p.join(check.path, base));
      }
      final content = await hiveValidator.inspect(check, names, hiveKey);
      if (content != TransferHiveContent.empty) {
        final v = hiveValidator;
        reasons.addAll(
          v is HiveBoxTransferValidator
              ? await v.explainFull(check, names, hiveKey)
              : ['hive:content'],
        );
        if (reasons.isEmpty) reasons.add('hive:${content.name}');
        refuse();
      }
    } on TransferRestoreException {
      rethrow;
    } catch (_) {
      reasons.add('hive:check-error');
      refuse();
    } finally {
      _deleteDir(check);
    }
  }

  // ── yerleştirme (yeniden çalıştırılabilir) ───────────────────────────

  Future<TransferRestoreResult> _place(
    StagedTransfer staged,
    TransferKeys keys,
    _Marker marker,
  ) async {
    final yanaDocuments = Directory(p.join(documentsDir.path, marker.yana));
    final yanaSupport = Directory(p.join(supportDir.path, marker.yana));
    final moved = <String>[];

    try {
      // YENI-11: eski şema-yükseltme yedeği, geri yüklenen ana dosyanın
      // üzerine sonradan geri konmasın.
      EncryptedMigrationGuard.discardBackups(documentsDir);

      // a. Mevcut dosyaları yana al (paketle aynı olanlar zaten yerleşmiş).
      final expected = {for (final e in staged.entries) e.name: e.sha256};
      for (final name in [mainDbName, brainDbName]) {
        final same = _sameSha(
          File(p.join(documentsDir.path, name)),
          expected[name],
        );
        for (final suffix in ['', '-wal', '-shm']) {
          _setAside(
            File(p.join(documentsDir.path, '$name$suffix')),
            yanaDocuments,
            keep: suffix == '' && same,
            moved: moved,
          );
        }
      }
      final files = supportDir.listSync(followLinks: false).whereType<File>();
      final hiveStems = {
        for (final f in files)
          if (f.path.endsWith('.hive'))
            p.basename(f.path).substring(0, p.basename(f.path).length - 5),
      };
      for (final entity in files.toList()) {
        final base = p.basename(entity.path);
        final isHive = base.endsWith('.hive');
        final isSide = base.endsWith('.hivec') || base.endsWith('.lock');
        if (!isHive && !isSide) continue;
        final stem = base.substring(0, base.lastIndexOf('.'));
        // Yan dosyalar yalnız bir .hive kutusuna bağlıysa yana alınır.
        if (isSide && !hiveStems.contains(stem)) continue;
        _setAside(
          entity,
          yanaSupport,
          keep: isHive && _sameSha(entity, expected[base]),
          moved: moved,
        );
      }

      // b. Paket dosyalarını yerleştir: .tmp + atomik yeniden adlandırma.
      for (final entry in staged.entries) {
        if (entry.name == TransferKeys.entryName) continue;
        final destDir = entry.name.endsWith('.hive')
            ? supportDir
            : documentsDir;
        final target = File(p.join(destDir.path, entry.name));
        if (_sameSha(target, entry.sha256)) continue;
        final tmp = File('${target.path}.tmp');
        if (tmp.existsSync()) tmp.deleteSync();
        staged.fileOf(entry.name).copySync(tmp.path);
        if (!_sameSha(tmp, entry.sha256)) {
          tmp.deleteSync();
          throw const TransferRestoreException(
            TransferRestoreFailure.placementFailed,
          );
        }
        tmp.renameSync(target.path);
      }

      // c. Anahtarlar EN SON: önce eski/üretilmiş olanı yedek adla sakla.
      final stamp = marker.yana.substring('lifeos_yana_'.length);
      for (final name in keys.values.keys) {
        // Journal lines never overwrite a line here (see _placeJournalLine):
        // no copy of the person's text under a key backup name.
        if (TransferKeys.isJournalName(name)) continue;
        final old = await keyStore.read(name);
        if (old == null || old == keys.values[name]) continue;
        var n = 0;
        while (true) {
          final backup = 'lifeos_yana_${stamp}_${n == 0 ? '' : '${n}_'}$name';
          final existing = await keyStore.read(backup);
          if (existing == old) break; // yeniden çalıştırma: zaten yedekli
          if (existing == null) {
            await keyStore.write(backup, old);
            break;
          }
          n++;
        }
      }
      // The journal lines are data: written before the keys, like the files,
      // so that a cut before the first key leaves a restore that resumes.
      for (final line in keys.journalLines.entries) {
        await _placeJournalLine(line.key, line.value);
      }
      final ordered = [
        ...keys.values.keys.where(
          (n) => n.startsWith(TransferKeys.dbKeyPrefix),
        ),
        TransferKeys.activeIdName,
        TransferKeys.hiveKeyName,
      ];
      for (final name in ordered) {
        await keyStore.write(name, keys.values[name]!);
      }
      _afterKeysWritten();
    } on TransferRestoreException {
      rethrow;
    } catch (_) {
      // İşaret, hazırlık dizini ve bekleyen anahtar KALIR: sürdürülebilir.
      throw const TransferRestoreException(
        TransferRestoreFailure.placementFailed,
      );
    }

    // d. Anahtarlar yazıldı: önce işareti `done` yap (temizlikte kesilirse
    // sürdürme takılmaz), sonra temizle.
    final done = marker.copyWith(state: 'done');
    _writeMarker(done);
    final result = await _finish(done, moved);
    return TransferRestoreResult(
      setAside: List.unmodifiable(result.setAside),
      yanaDocuments: yanaDocuments.existsSync() ? yanaDocuments : null,
      yanaSupport: yanaSupport.existsSync() ? yanaSupport : null,
    );
  }

  /// L2-050: one gratitude journal line of the package. A line of this phone
  /// is never written over: when the phone holds another text under the same
  /// name (a line left by an earlier install or written before the restore),
  /// it stays, and the package's line is kept beside it under a free set-aside
  /// name of the journal (`gratitude_aside<k>_<day>_l<n>`), so no text is lost
  /// and a wipe erases both. Running it again (resume) writes nothing new.
  Future<void> _placeJournalLine(String name, String value) async {
    final local = await keyStore.read(name);
    if (local == value) return;
    // An empty line holds no text (the journal saves all three lines of a day
    // together): the package's line takes its place.
    if (local == null || local.trim().isEmpty) {
      await keyStore.write(name, value);
      return;
    }
    final rest = name.substring(TransferKeys.journalPrefix.length);
    for (var k = 1; ; k++) {
      final aside = '${TransferKeys.journalPrefix}aside${k}_$rest';
      if (!TransferKeys.isJournalName(aside)) {
        // The day part is too long for one more mark: no free name exists.
        throw const TransferRestoreException(
          TransferRestoreFailure.placementFailed,
        );
      }
      final existing = await keyStore.read(aside);
      if (existing == value) return;
      if (existing == null) {
        await keyStore.write(aside, value);
        return;
      }
    }
  }

  /// `done` aşaması: bekleyen anahtar kaydı, hazırlık dizini, işaret — bu sırayla.
  Future<TransferRestoreResult> _finish(
    _Marker marker,
    List<String> moved,
  ) async {
    try {
      await keyStore.delete(pendingKeysName);
    } catch (_) {
      // Silinemezse işaret KALIR; sonraki açılışta yeniden denenir.
      return TransferRestoreResult(
        setAside: moved,
        yanaDocuments: null,
        yanaSupport: null,
      );
    }
    _deleteDir(Directory(p.join(supportDir.path, marker.staging)));
    _sweepStaleStaging(keep: null);
    final yanaDocs = Directory(p.join(documentsDir.path, marker.yana));
    final yanaSup = Directory(p.join(supportDir.path, marker.yana));
    SetAsideFolders.markCompleted([yanaDocs, yanaSup], _now());
    if (_marker.existsSync()) _marker.deleteSync();
    return TransferRestoreResult(
      setAside: moved,
      yanaDocuments: yanaDocs.existsSync() ? yanaDocs : null,
      yanaSupport: yanaSup.existsSync() ? yanaSup : null,
    );
  }

  /// Dosyayı SİLMEDEN [yana] dizinine taşır. [keep] doğruysa dokunmaz.
  void _setAside(
    File file,
    Directory yana, {
    required bool keep,
    required List<String> moved,
  }) {
    if (keep || !file.existsSync()) return;
    yana.createSync(recursive: true);
    var target = File(p.join(yana.path, p.basename(file.path)));
    var n = 1;
    while (target.existsSync()) {
      target = File('${p.join(yana.path, p.basename(file.path))}.${n++}');
    }
    file.renameSync(target.path);
    moved.add(p.basename(file.path));
  }

  String _chooseYanaName() {
    final d = _now().toUtc();
    final date =
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    var name = 'lifeos_yana_$date';
    var n = 2;
    while (Directory(p.join(documentsDir.path, name)).existsSync() ||
        Directory(p.join(supportDir.path, name)).existsSync()) {
      name = 'lifeos_yana_${date}_${n++}';
    }
    return name;
  }

  // ── işaret ve hazırlık dizini ────────────────────────────────────────

  void _writeMarker(_Marker marker) =>
      _writeAtomic(_marker, utf8.encode(jsonEncode(marker.toJson())));

  _Marker _readMarker() {
    try {
      final json =
          jsonDecode(_marker.readAsStringSync()) as Map<String, dynamic>;
      final marker = _Marker(
        state: json['state'] as String,
        staging: json['staging'] as String,
        yana: json['yana'] as String,
        createdAt: json['createdAt'] as String,
      );
      // İşaret dışarıdan kurcalanmış olsa bile yol kaçamaz.
      if (!_stagingPattern.hasMatch(marker.staging) ||
          !_yanaPattern.hasMatch(marker.yana) ||
          (marker.state != 'placing' && marker.state != 'done')) {
        throw const FormatException('marker');
      }
      return marker;
    } catch (_) {
      throw const TransferRestoreException(
        TransferRestoreFailure.placementFailed,
      );
    }
  }

  /// İşaretin göstermediği artık hazırlık dizinlerini siler (çökme artığı).
  void _sweepStaleStaging({required String? keep}) {
    try {
      for (final entity in supportDir.listSync(followLinks: false)) {
        if (entity is! Directory) continue;
        final name = p.basename(entity.path);
        if (_stagingPattern.hasMatch(name) && name != keep) {
          _deleteDir(entity);
        }
      }
    } catch (_) {}
  }

  void _writeStagedManifest(StagedTransfer staged) {
    final json = jsonEncode({
      'header': utf8.decode(staged.header.toBytes()),
      'files': staged.entries.map((e) => e.toJson()).toList(),
    });
    _writeAtomic(
      File(p.join(staged.stagingDir.path, _manifestName)),
      utf8.encode(json),
    );
  }

  /// Hazırlık dizininden yeniden kurar. `keys.json` dizinde YOKTUR (bellekte
  /// taşındı); girişi atlanır, sha256 doğrulaması yalnız dosyalar için.
  StagedTransfer _readStagedFromDisk(Directory staging) {
    final file = File(p.join(staging.path, _manifestName));
    if (!staging.existsSync() || !file.existsSync()) {
      throw const TransferRestoreException(
        TransferRestoreFailure.placementFailed,
      );
    }
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final header = TransferHeader.parse(
      Uint8List.fromList(utf8.encode(json['header'] as String)),
    );
    final entries = <TransferEntryInfo>[
      for (final raw in json['files'] as List)
        TransferEntryInfo(
          name: (raw as Map<String, dynamic>)['name'] as String,
          size: raw['size'] as int,
          sha256: raw['sha256'] as String,
        ),
    ];
    final staged = StagedTransfer(
      header: header,
      entries: entries,
      stagingDir: staging,
    );
    for (final e in entries) {
      if (!TransferFormat.isSafeName(e.name)) {
        throw const TransferRestoreException(
          TransferRestoreFailure.placementFailed,
        );
      }
      if (e.name == TransferKeys.entryName) continue;
      if (!_sameSha(staged.fileOf(e.name), e.sha256)) {
        throw const TransferRestoreException(
          TransferRestoreFailure.placementFailed,
        );
      }
    }
    return staged;
  }

  // ── yardımcılar ──────────────────────────────────────────────────────

  static bool _sameSha(File file, String? sha) {
    if (sha == null || !file.existsSync()) return false;
    final out = _Collect();
    final input = digest.sha256.startChunkedConversion(out);
    final raf = file.openSync();
    try {
      while (true) {
        final block = raf.readSync(64 * 1024);
        if (block.isEmpty) break;
        input.add(block);
      }
    } finally {
      raf.closeSync();
    }
    input.close();
    return out.value.toString() == sha;
  }

  static void _writeAtomic(File target, List<int> bytes) {
    final tmp = File('${target.path}.tmp');
    tmp.writeAsBytesSync(bytes, flush: true);
    tmp.renameSync(target.path);
  }

  static void _deleteDir(Directory? dir) {
    try {
      if (dir != null && dir.existsSync()) dir.deleteSync(recursive: true);
    } catch (_) {}
  }
}

final class _Marker {
  const _Marker({
    required this.state,
    required this.staging,
    required this.yana,
    required this.createdAt,
  });

  /// `placing` | `done`.
  final String state;

  /// Hazırlık dizininin ADI (supportDir altında; mutlak yol tutulmaz).
  final String staging;
  final String yana;
  final String createdAt;

  bool get done => state == 'done';

  _Marker copyWith({String? state}) => _Marker(
    state: state ?? this.state,
    staging: staging,
    yana: yana,
    createdAt: createdAt,
  );

  Map<String, String> toJson() => {
    'state': state,
    'staging': staging,
    'yana': yana,
    'createdAt': createdAt,
  };
}

final class _Collect implements Sink<digest.Digest> {
  late digest.Digest value;
  @override
  void add(digest.Digest data) => value = data;
  @override
  void close() {}
}
