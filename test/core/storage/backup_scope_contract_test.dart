import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_file_wipe.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/storage/personal_boxes.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';

// YENİ-31 · yedek / taşıma / dışa aktarma KAPSAM SÖZLEŞMESİ.
//
// Veri türleri kaynaktan toplanır (Drift tabloları, Hive kutuları, veri tabanı
// dosyaları, kalıcı dizinler) ve aşağıdaki AÇIK listelerle karşılaştırılır.
// Kaynakta yeni bir tür belirirse bu test DÜŞER: tür ya "kapsanıyor" ya da
// gerekçeli "kapsam dışı" listesine bilerek eklenmeden geçmez. Amaç, yeni bir
// tablonun/kutunun yedek-taşıma yollarından sessizce düşmesini PR'da yakalamak.
//
// Üç yol:
//  • JSON yedek  (HiveService.exportBackupMap): yalnız izleyici + günlük.
//  • Taşıma paketi (lib/core/transfer): iki veri tabanı dosyası + supportDir'deki
//    TÜM `.hive` dosyaları + anahtarlar; tür başına liste gerekmez, dosya
//    düzeyinde kopya (yapı aşağıda kaynaktan doğrulanır).
//  • Kullanıcı dışa aktarımı (CSV/JSON ekranı): yalnız izleyici girdileri.
//
// "Eski sürüm örneği boş cihazda" geri yükleme kanıtı H1'dir: doğrulanmadı.

enum Scope { covered, outOfScope, missing }

class Decision {
  const Decision(this.scope, this.note);
  final Scope scope;
  final String note;
}

const Decision _viaTransfer = Decision(
  Scope.covered,
  'taşıma paketi: lifeos_encrypted.sqlite dosya kopyası '
  '(lib/core/transfer/transfer_export_service.dart)',
);

/// AppDatabase (lifeos_encrypted.sqlite) tabloları. Hepsi taşıma paketinde,
/// dosya düzeyinde; JSON yedekte ve dışa aktarımda YOK (bkz. [_gaps]).
const Map<String, Decision> _mainTables = {
  'UserProfiles': _viaTransfer,
  'AppSettings': _viaTransfer,
  'HealthProfiles': _viaTransfer,
  'WorkoutPrograms': _viaTransfer,
  'WorkoutExercises': _viaTransfer,
  'DietTargets': _viaTransfer,
  'HydrationTargets': _viaTransfer,
  'SleepTargets': _viaTransfer,
  'SupplementLists': _viaTransfer,
  'HealthDailyLogs': _viaTransfer,
  'EducationProfiles': _viaTransfer,
  'StudyPrograms': _viaTransfer,
  'StudyDailyLogs': _viaTransfer,
  'FinanceProfiles': _viaTransfer,
  'Courses': _viaTransfer,
  'Assets': _viaTransfer,
  'FinanceTransactions': _viaTransfer,
  'PortfolioSnapshots': _viaTransfer,
  'FinanceBudgets': _viaTransfer,
  'FinanceGoals': _viaTransfer,
  'Subscriptions': _viaTransfer,
  'PhysicalAssets': _viaTransfer,
  'AssetMaintenanceRecords': _viaTransfer,
  'AssetReminders': _viaTransfer,
  'LifeProfiles': _viaTransfer,
  'LongTermGoals': _viaTransfer,
  'GoalProgressLogs': _viaTransfer,
  'DailyAlignmentLogs': _viaTransfer,
  'Routines': _viaTransfer,
  'RoutineLogs': _viaTransfer,
  'Programs': _viaTransfer,
  'ProgramDays': _viaTransfer,
  'ProgramEnrollments': _viaTransfer,
  'DailyEntries': _viaTransfer,
  'LegacyWeeklySummaries': _viaTransfer,
  'LegacyMonthlySummaries': _viaTransfer,
  'DailyStatus': _viaTransfer,
  'OnboardingStates': _viaTransfer,
  'TodayCardConfigs': _viaTransfer,
  'WeeklySummaries': _viaTransfer,
  'MonthlySummaries': _viaTransfer,
  'AlignmentDays': _viaTransfer,
  'CaptureCandidates': _viaTransfer,
  'PendingCaptureDrafts': _viaTransfer,
  // LIFE-099b: yazım günlüğü YALNIZ YEREL. Dosya kopyası (taşıma) ile aynı
  // şifreli veritabanında gider; tam dışa aktarımda ve eşitlemede YOKTUR
  // (FullExportService.excludedTables; aşağıdaki test doğrular).
  'WriteJournals': _viaTransfer,
  'WriteJournalSteps': _viaTransfer,
  // L2-038: the new record store (empty until it is switched on). Records and
  // the protected area are exported by owner; the outbox is a local queue.
  'Records': _viaTransfer,
  'RecordOutbox': _viaTransfer,
  'LegacyHolds': _viaTransfer,
  // L2-045: progress of the copy (counts and digests, no value of a person);
  // local only, like the journal.
  'LegacyCopyRuns': _viaTransfer,
  // L2-132: the sync state of the records; local only. The phone that gets a
  // copied file writes under a name of its own (`RecordSyncPlaces.phone`).
  'RecordSync': _viaTransfer,
  'RecordSyncNames': _viaTransfer,
  'RecordSyncPlaces': _viaTransfer,
};

/// Yalnız yerel günlük tabloları: dışa aktarım/eşitleme dışı olmak ZORUNDA.
const Set<String> _localOnlyTables = {
  'write_journals',
  'write_journal_steps',
  'record_outbox',
  'legacy_copy_runs',
  'record_sync',
  'record_sync_names',
  'record_sync_places',
};

/// BrainDatabase (brain.sqlite) tabloları.
const Map<String, Decision> _brainTables = {
  'Cells': Decision(
    Scope.covered,
    'taşıma paketi: brain.sqlite dosya kopyası (isteğe bağlı dosya)',
  ),
  'Edges': Decision(Scope.covered, 'taşıma paketi: brain.sqlite'),
  'Vectors': Decision(Scope.covered, 'taşıma paketi: brain.sqlite'),
};

/// Veri tabanı dosyaları (DatabaseFileWipe.fileNames'ten, yan dosyalar hariç).
const Map<String, Decision> _dbFiles = {
  'lifeos_encrypted.sqlite': Decision(
    Scope.covered,
    'taşıma: TransferExportService.mainDbName',
  ),
  'brain.sqlite': Decision(
    Scope.covered,
    'taşıma: TransferExportService.brainDbName',
  ),
  'lifeos_drift.sqlite': Decision(
    Scope.outOfScope,
    'eski düz metin dosya; şifreli göçten sonra silinir, taşınmaz',
  ),
  'lifeos_encrypted.pre-v22.sqlite': Decision(
    Scope.outOfScope,
    'yerel geri dönüş noktası (FinanceRollbackPoint); geçici, taşınmaz',
  ),
  'lifeos_encrypted.pre-upgrade.sqlite': Decision(
    Scope.outOfScope,
    'şema yükseltmesi öncesi şifreli yedek (EncryptedMigrationGuard, YENİ-11); '
    'geçici, taşınmaz',
  ),
  'lifeos_migration_temp.sqlite': Decision(
    Scope.outOfScope,
    'yarım kalmış göçün geçici dosyası',
  ),
};

enum BoxClass { user, cache, system }

/// Hive kutuları: sınıf. Taşıma paketi supportDir'deki TÜM `.hive` dosyalarını
/// kopyaladığı için her kutu taşımada vardır (yapı testte doğrulanır).
/// Sınıf yalnız "kullanıcı verisi mi" sorusunu yanıtlar; kullanıcı verisi
/// olan her kutunun JSON yedek / dışa aktarım durumu [_jsonBackupBoxes] ve
/// [_exportBoxes] ile ayrıca açıktır.
const Map<String, BoxClass> _boxes = {
  'lifeos': BoxClass.user, // ana kutu: günlük (journal_entries anahtarı) vb.
  'lifeos_categories': BoxClass.user,
  'lifeos_category_entries': BoxClass.user,
  'lifeos_category_plans': BoxClass.user,
  'lifeos_tombstones': BoxClass.user,
  'lifeos_daily': BoxClass.user, // eski kutu; taşımada dosya olarak gider
  'lifeos_lifestyle': BoxClass.user,
  'lifeos_events': BoxClass.user,
  'lifeos_snapshots': BoxClass.user,
  'app_meta': BoxClass.user, // profil, OKR, ayarlar (sistem anahtarları da var)
  'secure_settings': BoxClass.user,
  'onboarding_flags': BoxClass.user,
  'user_identity': BoxClass.user,
  'user_profile': BoxClass.user, // YENİ-10: profil, şifreli kutu
  // YENİ-10d: "yeniden eşitle" öncesi ham tracker/kayıt kopyaları (kişisel
  // veri), `ResyncBackupStore` şifreli kutusu; eskiden app_meta içindeydi.
  'resync_backups': BoxClass.user,
  // YENİ-10e: "Bugün odak alanları" tercihi (kullanıcının seçtiği alan
  // kimlikleri, hesap kapsamlı), `TodayFocusBox` şifreli kutusu.
  'today_focus': BoxClass.user,
  // YENİ-10f: eski `app_meta.meta` üst düzey KİŞİSEL anahtarları
  // (hatırlatıcılar, PERMA/SWLS/OKR/alışkanlık kayıtları), `PersonalMetaBox`
  // şifreli kutusu; anahtarlar hesap kapsamlı değil (eskiden de değildi).
  'app_meta_personal': BoxClass.user,
  'weekly_insights': BoxClass.user,
  'daily_log_entries': BoxClass.user,
  'daily_summaries': BoxClass.user,
  'health_daily_entries': BoxClass.user,
  'health_inventory': BoxClass.user,
  'health_v2_cache': BoxClass.user, // L2-018
  'health_baselines_rolling': BoxClass.user,
  'bloodwork_entries': BoxClass.user,
  'education_tasks': BoxClass.user,
  'education_daily_progress': BoxClass.user,
  'education_daily_completion': BoxClass.user,
  'education_plans': BoxClass.user,
  'education_routine_templates': BoxClass.user,
  'education_settings': BoxClass.user,
  'education_task_entities': BoxClass.user,
  'education_trackers': BoxClass.user,
  'finance_daily_entries': BoxClass.user,
  'finance_portfolio_assets': BoxClass.user,
  'finance_portfolio_snapshots': BoxClass.user,
  'finance_rules': BoxClass.user,
  'finance_prefs': BoxClass.user,
  'finance_bridge_journal': BoxClass.user,
  'lifecenter_entries': BoxClass.user,
  'lifecenter_alignment_snapshots': BoxClass.user,
  'life_habits': BoxClass.user,
  'life_habit_logs': BoxClass.user,
  'quarterly_plans': BoxClass.user,
  'nutrition_meal_entries': BoxClass.user,
  'nutrition_daily_goals': BoxClass.user,
  'streak_day_statuses': BoxClass.user,
  'streak_user_status': BoxClass.user,
  'vehicles_data': BoxClass.user,
  'ai_memory_facts': BoxClass.user,
  'ai_feedback': BoxClass.user,
  'brain_hidden_insights': BoxClass.user,
  'l3_capture_events': BoxClass.user,
  // Önbellek: yeniden üretilebilir ama TÜRETİLMİŞ KİŞİSEL VERİ tutabilir
  // (bkz. [_cacheNote]); taşımada dosya olarak gider.
  'ai_summary_cache': BoxClass.cache,
  // Sistem/işletim kayıtları: kullanıcı verisi değil (taşıma doğrulayıcısı da
  // bunları veri saymaz: HiveBoxTransferValidator.systemBoxes).
  'box_cipher_registry': BoxClass.system,
  'hive_encryption_migration': BoxClass.system,
  'restore_intent_v1': BoxClass.system,
  'app_health_logs': BoxClass.system,
  'conflict_audits': BoxClass.system,
};

/// Kutu değil, ana kutunun ANAHTARI olan adlar (tarayıcı `…Box = '…'` olarak
/// yakalar). Kapsam: ana kutu 'lifeos' ile birlikte.
const Map<String, String> _notBoxKeys = {
  'journal_entries':
      "ana kutu 'lifeos' anahtarı; JSON yedeğe 'journal' bölümüyle girer",
  'journal':
      'L2-041: yazma kapısının Hive planında günlük listesinin mantıksal '
      "adı (TrackerHiveExecutor.journalBox); veri ana kutu 'lifeos' içinde "
      "'<kapsam>::journal_entries' anahtarında",
};

/// JSON yedeğin (HiveService.exportBackupMap) taşıdığı kutular.
const Set<String> _jsonBackupBoxes = {
  'lifeos_categories',
  'lifeos_category_entries',
  'lifeos_category_plans',
  'lifeos_tombstones',
};

/// Kullanıcı dışa aktarımının (export_screen) okuduğu kutular (kategori
/// girdileri `category_providers` üzerinden).
const Set<String> _exportBoxes = {'lifeos_category_entries'};

/// Kalıcı dizin kullanan dosyalar ve kararları. Listede olmayan yeni bir dosya
/// `getApplicationDocumentsDirectory` vb. kullanırsa test düşer: yeni bir ek /
/// dosya dizini açıldıysa yedek-taşıma kararı verilmeden geçmez.
/// (Kaynakta kullanıcı eki / fotoğraf / ses için kalıcı dizin YOKTUR: ses ve
/// fotoğraf geçici dizinde işlenir, kalıcı kaydı yalnız Drift/Hive'dadır.)
const Map<String, Decision> _persistentDirUsers = {
  'lib/features/system/recovery/boot_preparation.dart': Decision(
    Scope.outOfScope,
    'yalnız okur: Hive anahtarı yokken ana veri tabanı dolu mu (LIFE-228); '
    'dosya yazmaz',
  ),
  'lib/core/security/hive_key_cross_guard.dart': Decision(
    Scope.outOfScope,
    'yalnız okur: belge dizinindeki lifeos_encrypted.sqlite/brain.sqlite '
    'dolu mu (length) + anahtar kimliği kayıtlı mı (LIFE-228/243); dosya '
    'yazmaz/silmez, içerik okumaz, kişisel veri taşımaz; DB dosyalarının '
    'kendisi taşıma paketinde (db_factory/brain_database_factory)',
  ),
  'lib/main.dart': Decision(
    Scope.outOfScope,
    'BackupExclusion.applyTo: yedek klasörünü cihaz yedeğinden çıkarır',
  ),
  'lib/core/database/db_factory.dart': Decision(
    Scope.covered,
    'ana veri tabanı dosyası: taşıma paketi',
  ),
  'lib/core/database/database_file_wipe.dart': Decision(
    Scope.covered,
    'silme listesi: dosya adları _dbFiles ile eşleşir',
  ),
  'lib/core/storage/legacy_backup_cleanup.dart': Decision(
    Scope.outOfScope,
    'eski düz metin yedek dosyalarını siler',
  ),
  'lib/core/storage/hive_service.dart': Decision(
    Scope.covered,
    'Hive dizini (supportDir): taşıma paketi tüm .hive dosyaları',
  ),
  'lib/core/transfer/set_aside_folders.dart': Decision(
    Scope.outOfScope,
    'geri yüklemede kenara konan klasörler: bulur ve tam silmede siler, '
    'yeni kullanıcı verisi yazmaz',
  ),
  'lib/core/transfer/transfer_runtime.dart': Decision(
    Scope.covered,
    'taşıma paketinin kendi dizin bağlantısı',
  ),
  'lib/core/migration/migration_orchestrator.dart': Decision(
    Scope.outOfScope,
    'düz metin → şifreli göç; geçici dosya',
  ),
  'lib/core/storage/backup_lifecycle.dart': Decision(
    Scope.outOfScope,
    'lifeos_backups/: uygulamanın kendi yedek klasörü; yedeğin yedeği olmaz',
  ),
  'lib/core/services/account_deletion_service.dart': Decision(
    Scope.outOfScope,
    'hesap silme: yalnız siler',
  ),
  'lib/features/brain/data/brain_database_factory.dart': Decision(
    Scope.covered,
    'brain.sqlite dosyası: taşıma paketi',
  ),
};

/// EKSİK ve KAPSAM DARLIĞI kayıtları. Büyük düzeltmeler ayrı bilettir; bu
/// liste bilerek bırakılan boşlukların tek kaynağıdır. Kapsam değişirse
/// (ör. JSON yedek Drift'i de taşırsa) ilgili test düşer ve liste güncellenir.
const Map<String, Decision> _gaps = {
  'json_yedek': Decision(
    Scope.outOfScope,
    'şifresiz düz JSON; tam kopya şifreli taşıma paketinde; ekran kısmi '
    'diyor ve taşıma dosyasına yönlendiriyor (YENİ-58 kararı: kapsam '
    'genişletilmez)',
  ),
  // 'disa_aktarim' KAPANDI (YENİ-59 dilim 1): FullExportService tüm Drift +
  // Brain tablolarını ve kullanıcı kutularını okunabilir ZIP'e döker;
  // kapsam dışılar gerekçelidir. Bkz. 'tam dışa aktarım' testi.
};

/// Önbellek kutularının gerekçesi. "Kişisel veri taşımaz" DEĞİL: türetilmiş
/// kişisel veri tutabilirler.
const String _cacheNote =
    'türetilmiş kişisel veri; taşımada dosya olarak gider; silme ve dışa '
    'aktarım sınıflamasında kişisel sayılır';

/// Hive kutu açma çağrılarında adı sabit dizge olmayan (değişken, enterpolasyon,
/// parametre) bilinen yerler: `dosya::argüman` → gerekçe. Burada olmayan yeni
/// bir dinamik ad testi düşürür (adın hangi kutuya çıkacağı bilinemez).
///
/// Her istisna bir ÇAĞRI SAYISIYLA sınırlıdır: dosyada o argümanlı çağrı sayısı
/// tam eşit olmalı; yeni bir `name` çağrısı eklenirse test düşer ve yeni çağrı
/// bilinçle gözden geçirilir.
const Map<String, ({int count, String reason})> _dynamicBoxExceptions = {
  "lib/core/security/encrypted_box_opener.dart::'\${name}__enc'": (
    count: 2,
    reason:
        'hazırlık kutusu: asıl adın şifreli kopyası; asıl ad kendi '
        'çağrısında sınıflı (taşıma tüm .hive dosyalarını alır); ikinci '
        'çağrı YENİ-10 dilim 2 `_verifyStaging`: aynı hazırlık kutusunu '
        'aynı anahtarla geri okuyup doğrular, yeni kutu yaratmaz',
  ),
  'lib/core/security/encrypted_box_opener.dart::name': (
    count: 6,
    reason:
        'genel açıcı: ad çağıran sabitlerden gelir (her sabit _boxes\'ta); '
        'LIFE-234 anahtarsız düz açılış çağrısını kaldırdı (7 → 6)',
  ),
  'lib/core/security/encrypted_box_opener.dart::key': (
    count: 1,
    reason: '`_open<T>(key)`: key = name.toLowerCase(); asıl ad sınıflı',
  ),
  'lib/core/storage/owned_boxes.dart::name': (
    count: 2,
    reason:
        'yalnız okur: HiveService.allAccountScopedBoxNames sabitleri için '
        'açık kutuda başka hesabın anahtarı var mı bakar; kutu açmaz',
  ),
  'lib/features/templates/screens/template_preview_screen.dart::c.url!': (
    count: 1,
    reason: 'Hive DEĞİL: URL açan özel `_open(String url)` (ad çakışması)',
  ),
  'lib/core/security/encrypted_box_opener.dart::stagingName': (
    count: 1,
    reason: 'hazırlık kutusu adı (`<ad>__enc`); asıl ad sınıflı',
  ),
  'lib/core/storage/personal_boxes.dart::name': (
    count: 1,
    reason:
        'YENİ-10 dilim 2 `PersonalBoxes.open`: ad PersonalBoxes.names ya da '
        'legacyDaily sabitinden gelir; hepsi _boxes\'ta kullanıcı sınıfı '
        '(testte eşleşir)',
  ),
  'lib/core/storage/owned_box.dart::name': (
    count: 1,
    reason:
        'L2-018 OwnedBox: name of a store in OwnedBoxes.names (all in _boxes); '
        'reads a box that is already open, the store itself opens it by '
        'constant',
  ),
  'lib/app/di/legacy_copy_runtime.dart::name': (
    count: 4,
    reason:
        'L2-045 copy: loop over the box names of the kind map (all in _boxes); '
        'reads a box that is already open with each value type it may have '
        '(dynamic, Map, String, DailySummary); opens none',
  ),
  'lib/app/di/legacy_hold_erasure_binding.dart::name': (
    count: 3,
    reason:
        'L2-045 erasure in the copy: the box a held source ref names (written '
        'by the copy from the kind map, all in _boxes); reads a box that is '
        'already open with each plain value type; opens none',
  ),
  'lib/core/export/full_export_service.dart::name': (
    count: 2,
    reason:
        'YENİ-59 okunabilir dışa aktarım: ad FullExportService.userBoxes '
        'listesinden gelir (tümü _boxes\'ta, testte eşleşir)',
  ),
  'lib/core/storage/hive_service.dart::boxName': (
    count: 5,
    reason:
        '_backupSectionBoxes değerleri (JSON yedek bölümleri, testte eşleşir; '
        '3 çağrı) ve _scopedBoxNames döngüleri (hesap kapsamlı sabitler, '
        'tümü _boxes\'ta; 2 çağrı). YENİ-10c: eski göç döngüsünün `boxName` '
        'çağrıları LegacyPlainMigration\'a taşındı',
  ),
  'lib/core/storage/hive_service.dart::entry.value': (
    count: 1,
    reason:
        '_backupSectionBoxes değerleri: JSON yedek bölümleri, testte eşleşir',
  ),
  'lib/core/storage/hive_service.dart::name': (
    count: 5,
    reason:
        '`_openMapBox` ve `_openDynamicBox` gövdeleri (ad çağıran '
        'hive_service `_…BoxName` sabitlerinden) ve YENİ-10c '
        '`_migrateUnencryptedBoxes` openTyped (3 çağrı; adlar '
        '_sensitiveBoxNames sabitleri): tümü _boxes\'ta',
  ),
  'lib/core/storage/profile_streak_adoption.dart::HealthEntryStore.boxName': (
    count: 1,
    reason:
        'LIFE-247 misafir verisi sahiplenme: sağlık kutusunu yalnız OKUR '
        '(hesabın kendi kaydı var mı kararı); ad `HealthEntryStore.boxName` '
        'derleme zamanı sabiti = health_daily_entries, _boxes\'ta kullanıcı '
        'sınıfı, yedeğe girer (taşıma paketi); yeni kutu yaratmaz',
  ),
  'lib/data/sources/old_entries_search_source.dart::HealthEntryStore.boxName': (
    count: 1,
    reason:
        'L2-093 search over the saved day entries: only reads the box, and '
        'only when it is already open; the name is the constant '
        'health_daily_entries (in _boxes, in the backup); opens none',
  ),
  'lib/core/storage/legacy_plain_migration.dart::name': (
    count: 3,
    reason:
        'YENİ-10c `LegacyPlainMigration.openLog`: ad yalnız hive_service '
        'günlük kutu sabitlerinden (app_health_logs, conflict_audits = '
        'logBoxNames); ikisi de _boxes\'ta',
  ),
  'lib/features/finance/data/finance_owner_purge.dart::name': (
    count: 12,
    reason:
        'silme yardımcısı: ad çağıran sabitlerden gelir (finans kutuları); '
        'L2-225: başka sahibin kaydı var mı sorusu aynı iki sabit kümeyi okur '
        '(+3); sahibi yazılmamış kayıtların silinmesi de aynı iki küme (+2)',
  ),
  'lib/core/storage/hive_service_tracker_scoped.dart::HiveService._mainBoxName': (
    count: 4,
    reason:
        "L2-041: günlük listesi ana kutu 'lifeos' içinde okunur, yazılır ve "
        'silinir; L2-093 r7: kayıt araması kişi kartları için aynı kutuyu '
        'yalnız açıksa okur; ad HiveService\'in sabiti (kendi dosyasında '
        'sınıflı); part dosyası sabiti çözemediği için dinamik görünür, yeni '
        'kutu açmaz',
  ),
  'lib/core/storage/hive_service_tracker_scoped.dart::HiveService._financeDailyEntriesBoxName': (
    count: 1,
    reason:
        "L2-093 r7: kayıt araması 'finance_daily_entries' satırlarını yalnız "
        'kutu açıksa ve sahibin zarfıyla okur; ad HiveService\'in sabiti '
        '(kendi dosyasında sınıflı); part dosyası sabiti çözemediği için '
        'dinamik görünür, yeni kutu açmaz',
  ),
  'lib/core/storage/hive_service_tracker_scoped.dart::HiveService._streakUserStatusBoxName':
      (
        count: 1,
        reason:
            'L2-041: türetilmiş güncel seri durumu kapsamla yazılır; ad '
            'HiveService\'in sabiti (kendi dosyasında sınıflı); part dosyası '
            'sabiti çözemediği için dinamik görünür, yeni kutu açmaz',
      ),
  'lib/core/storage/hive_service_tracker_scoped.dart::HiveService._streakDayStatusesBoxName': (
    count: 1,
    reason:
        'L2-041: izci kapsamlı yazıcının seri gün kutusu; ad HiveService\'in '
        'sabiti (streak_day_statuses, kendi dosyasında sınıflı); part '
        'dosyası sabiti çözemediği için dinamik görünür, yeni kutu açmaz',
  ),
};

/// Kaynak metinde Hive kutu açma çağrılarını tarar. Adı sabit dizge ya da aynı
/// dosyadaki `const <ad> = '…'` olan çağrılar `names`e, geri kalanı
/// (`'x_$id'`, `Hive.box(değişken)`) `dynamicArgs`e (`dosya::argüman`) girer.
({Set<String> names, Map<String, int> dynamicArgs}) scanBoxCalls(
  String file,
  String source,
) {
  final text = source.replaceAll(RegExp(r'^\s*//.*$', multiLine: true), '');
  final consts = <String, String>{
    for (final m in RegExp(
      r"""const\s+(?:String\s+)?(\w+)\s*=\s*'([^'$]*)'""",
    ).allMatches(text))
      m.group(1)!: m.group(2)!,
  };
  // Doğrudan Hive çağrıları + lib/ içindeki özel kutu açma sarmalayıcıları
  // (hive_service `_openMapBox`/`_openDynamicBox`, finance_owner_purge
  // `_openMap`/`_openDynamic`, encrypted_box_opener `_open`). Yeni bir
  // sarmalayıcı eklenirse buraya da eklenmeli.
  final call = RegExp(
    r'(?:Hive\.(?:openBox|openLazyBox|box)|EncryptedBoxOpener\.open|'
    r'openEncryptedBox|(?<!\w)_open(?:MapBox|DynamicBox|Map|Dynamic)?)'
    r'\s*(?:<[^>]*>)?\(\s*([^,)]+)',
  );
  final declaration = RegExp(r'^(?:final\s+)?\w+(?:<[^>]*>)?\s+\w+$');
  final names = <String>{};
  final dynamicArgs = <String, int>{};
  void dyn(String arg) =>
      dynamicArgs.update('$file::$arg', (n) => n + 1, ifAbsent: () => 1);
  for (final m in call.allMatches(text)) {
    final arg = m.group(1)!.trim();
    // Sarmalayıcının kendi tanımı (`_openMap(String name)`): çağrı değil.
    if (declaration.hasMatch(arg)) continue;
    final literal = RegExp(r"""^(['"])(.*)\1$""").firstMatch(arg);
    if (literal != null) {
      final value = literal.group(2)!;
      if (value.contains(r'$')) {
        dyn(arg);
      } else {
        names.add(value);
      }
    } else if (consts.containsKey(arg)) {
      names.add(consts[arg]!);
    } else {
      dyn(arg);
    }
  }
  return (names: names, dynamicArgs: dynamicArgs);
}

String _read(String path) => File(path).readAsStringSync();

List<File> _dartFiles(String root) => [
  for (final f in Directory(root).listSync(recursive: true))
    if (f is File && f.path.endsWith('.dart')) f,
];

Set<String> _driftTables(String path, String db) {
  final m = RegExp(
    '@DriftDatabase\\(\\s*tables:\\s*\\[(.*?)\\]',
    dotAll: true,
  ).firstMatch(_read(path));
  if (m == null) {
    throw StateError('$db: @DriftDatabase(tables: …) bulunamadı');
  }
  return m
      .group(1)!
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toSet();
}

void main() {
  final mainRegistered = _driftTables(
    'lib/data/database/app_database.dart',
    'AppDatabase',
  );
  final brainRegistered = _driftTables(
    'lib/features/brain/data/brain_database.dart',
    'BrainDatabase',
  );

  test('Drift tabloları: kayıtlı küme = sözleşme listesi (ana DB)', () {
    expect(mainRegistered.length, greaterThan(30));
    expect(
      mainRegistered,
      _mainTables.keys.toSet(),
      reason:
          'AppDatabase tablo listesi değişti: yeni tabloyu _mainTables\'a '
          '(kapsanıyor / gerekçeli kapsam dışı) ekle.',
    );
  });

  test('Drift tabloları: Brain DB = sözleşme listesi', () {
    expect(brainRegistered, _brainTables.keys.toSet());
  });

  test(
    'Table alt sınıfı olup hiçbir veri tabanına kayıtlı olmayan sınıf yok',
    () {
      final declared = <String>{};
      final re = RegExp(r'^class (\w+) extends Table\b', multiLine: true);
      for (final f in _dartFiles('lib')) {
        for (final m in re.allMatches(f.readAsStringSync())) {
          declared.add(m.group(1)!);
        }
      }
      expect(declared, {...mainRegistered, ...brainRegistered});
    },
  );

  test(
    'veri tabanı dosyaları: silme listesindeki asıl dosyalar sözleşmede',
    () {
      final base = DatabaseFileWipe.fileNames.where(
        (n) => !RegExp(r'(-wal|-shm|-journal|\.backup|\.tmp)$').hasMatch(n),
      );
      expect(base.toSet(), _dbFiles.keys.toSet());
    },
  );

  test('taşıma paketi: iki veri tabanı + tüm .hive dosyaları (yapı)', () {
    final src = _read('lib/core/transfer/transfer_export_service.dart');
    expect(src, contains("mainDbName = 'lifeos_encrypted.sqlite'"));
    expect(src, contains("brainDbName = 'brain.sqlite'"));
    expect(src, contains('for (final name in [mainDbName, brainDbName])'));
    // Kutu başına liste yok: supportDir'deki her .hive dosyası.
    expect(src, contains("where((f) => p.extension(f.path) == '.hive')"));
    expect(src, contains('supportDir'));
    // Dosya adları fabrikalardaki gerçek adlarla aynı.
    expect(
      _read('lib/core/migration/migration_orchestrator.dart'),
      contains("'lifeos_encrypted.sqlite'"),
    );
    expect(
      _read('lib/features/brain/data/brain_database_factory.dart'),
      contains("'brain.sqlite'"),
    );
  });

  final dynamicBoxArgs = <String, int>{};

  Set<String> collectBoxNames() {
    final declared = RegExp(
      r"(?:Box|BoxName|boxName|BoxNames)\s*=\s*'([^'$]+)'",
    );
    final names = <String>{};
    dynamicBoxArgs.clear();
    for (final f in _dartFiles('lib')) {
      if (f.path.contains('lib/core/transfer/')) continue;
      final text = f.readAsStringSync();
      for (final m in declared.allMatches(text)) {
        names.add(m.group(1)!);
      }
      final scan = scanBoxCalls(f.path, text);
      names.addAll(scan.names);
      scan.dynamicArgs.forEach(
        (k, v) => dynamicBoxArgs.update(k, (n) => n + v, ifAbsent: () => v),
      );
    }
    return names;
  }

  test('Hive kutu açma çağrılarında dinamik ad yalnız bilinen istisnalarda', () {
    collectBoxNames();
    expect(
      dynamicBoxArgs,
      {for (final e in _dynamicBoxExceptions.entries) e.key: e.value.count},
      reason:
          'Adı sabit dizge olmayan yeni Hive çağrısı (ya da çağrı sayısı '
          'değişti): kutu hangi türe çıkıyor bilinemez. Sabit ad kullan ya da '
          'gerekçeyle/sayıyla _dynamicBoxExceptions\'a ekle.',
    );
    for (final e in _dynamicBoxExceptions.values) {
      expect(e.reason.trim(), isNotEmpty);
    }
    // PersonalBoxes'un dinamik adları yalnız sınıflı kullanıcı kutuları.
    for (final n in {...PersonalBoxes.names, PersonalBoxes.legacyDaily}) {
      expect(_boxes[n], BoxClass.user, reason: n);
    }
  });

  test(
    'dinamik ad tarayıcısı: örnek kaynakta enterpolasyon/değişken yakalanır',
    () {
      const fixture = r'''
      // Hive.box(yorumdaki_degisken);
      const sabit = 'ek_siz_ad';
      Future<void> f(String id, String degisken) async {
        await Hive.openBox('hesap_$id');
        await Hive.openBox<Map>("hesap2_${id}x");
        Hive.box<Map>(degisken);
        await Hive.openLazyBox(degisken2);
        await EncryptedBoxOpener.open<Map>(sabit);
        await Hive.openBox<Map>('duz_ad');
        await _openMapBox('sarmal_duz', compactionStrategy: s);
        await _openDynamicBox(sabit, compactionStrategy: s);
        await _openMapBox(degisken3, compactionStrategy: s);
        await _openMapBox('sarmal_$id', compactionStrategy: s);
        await _openMap(degisken3);
      }
      static Future<Box<Map>> _openMapBox(
        String name, {
        required bool Function(int, int) compactionStrategy,
      }) {}
      static Future<Box<Map>> _openMap(String name) async => null;
    ''';
      final scan = scanBoxCalls('fixture.dart', fixture);
      expect(scan.names, {'ek_siz_ad', 'duz_ad', 'sarmal_duz'});
      expect(scan.dynamicArgs, {
        "fixture.dart::'hesap_\$id'": 1,
        'fixture.dart::"hesap2_\${id}x"': 1,
        'fixture.dart::degisken': 1,
        'fixture.dart::degisken2': 1,
        'fixture.dart::degisken3': 2,
        "fixture.dart::'sarmal_\$id'": 1,
      });
    },
  );

  test('Decision kayıtları: gerekçeler dolu, EKSİK yalnız _gaps\'te', () {
    final all = <String, Map<String, Decision>>{
      'tablo': _mainTables,
      'brain': _brainTables,
      'dbDosya': _dbFiles,
      'dizin': _persistentDirUsers,
    };
    for (final group in all.entries) {
      for (final e in group.value.entries) {
        expect(
          e.value.note.trim(),
          isNotEmpty,
          reason: '${group.key}/${e.key}: gerekçe boş',
        );
        expect(
          e.value.scope,
          isNot(Scope.missing),
          reason: '${group.key}/${e.key}: EKSİK yalnız _gaps\'te tutulur',
        );
      }
    }
    // YENİ-59 dışa aktarım boşluğunu kapattı; YENİ-58 JSON yedeği gerekçeli
    // kapsam dışına aldı.
    expect(_gaps.keys.toSet(), {'json_yedek'});
    expect(_gaps['json_yedek']!.scope, Scope.outOfScope);
    for (final e in _gaps.entries) {
      expect(e.value.note.trim(), isNotEmpty);
    }
    // Önbellek gerekçesi "kişisel veri taşımaz" DEMEZ.
    expect(_cacheNote, contains('türetilmiş kişisel veri'));
    expect(_cacheNote, isNot(contains('taşımaz')));
    // Cache sınıflı her kutunun gerekçesi _cacheNote'tur.
    final cacheBoxes = {
      for (final e in _boxes.entries)
        if (e.value == BoxClass.cache) e.key: _cacheNote,
    };
    expect(cacheBoxes.keys, {'ai_summary_cache'});
    for (final note in cacheBoxes.values) {
      expect(note, contains('türetilmiş kişisel veri'));
    }
  });

  test('Hive kutuları: kaynakta bulunan her kutu sözleşmede sınıflı', () {
    final found = collectBoxNames()..removeAll(_notBoxKeys.keys);
    expect(found.length, greaterThan(40));
    expect(
      found,
      _boxes.keys.toSet(),
      reason:
          'Kutu kümesi değişti: yeni kutuyu _boxes\'a sınıfıyla ekle '
          '(user ise JSON yedek / dışa aktarım durumu da bilinçli olsun).',
    );
  });

  test('JSON yedek: bölüm → kutu eşlemesi sözleşmeyle aynı', () {
    final src = _read('lib/core/storage/hive_service.dart');
    final consts = <String, String>{
      for (final m in RegExp(
        r"static const String (_\w+)\s*=\s*'([^']+)'",
      ).allMatches(src))
        m.group(1)!: m.group(2)!,
    };
    final block = RegExp(
      r'_backupSectionBoxes = \{(.*?)\};',
      dotAll: true,
    ).firstMatch(src);
    expect(block, isNotNull);
    final boxes = <String>{
      for (final m in RegExp(r"'\w+':\s*(_\w+),").allMatches(block!.group(1)!))
        consts[m.group(1)!]!,
    };
    expect(boxes, _jsonBackupBoxes);
    // Günlük ana kutudan, ayrı bölümle.
    expect(src, contains("'journal': journal"));
    expect(src, contains('readJournalEntriesRaw()'));
    expect(_jsonBackupBoxes.every(_boxes.containsKey), isTrue);
  });

  test('dışa aktarım: yalnız kategori girdileri; Drift/Brain okumaz', () {
    final src = _read('lib/features/export/presentation/export_providers.dart');
    expect(src, contains('category_providers.dart'));
    expect(src, isNot(contains('AppDatabase')));
    expect(src, isNot(contains('BrainDatabase')));
    expect(_exportBoxes.every(_jsonBackupBoxes.contains), isTrue);
  });

  test('tam dışa aktarım (YENİ-59): kutu ve tablo kapsamı = kaynak', () async {
    final covered = FullExportService.userBoxes.toSet();
    final excluded = FullExportService.excludedBoxes.keys.toSet();
    expect(
      covered.length,
      FullExportService.userBoxes.length,
      reason: 'tekrar',
    );
    expect(covered.intersection(excluded), isEmpty);
    expect(
      {...covered, ...excluded},
      _boxes.keys.toSet(),
      reason: 'Yeni kutu: dışa aktarıma ekle ya da gerekçeyle dışla.',
    );
    // Dışlanan: yalnız önbellek/sistem sınıfı ya da sır kutusu.
    for (final name in excluded) {
      expect(
        _boxes[name] != BoxClass.user || name == 'secure_settings',
        isTrue,
        reason: '$name: kullanıcı kutusu gerekçesiz dışlanamaz',
      );
      expect(FullExportService.excludedBoxes[name]!.trim(), isNotEmpty);
    }
    expect(
      covered,
      _boxes.entries
          .where((e) => e.value == BoxClass.user && e.key != 'secure_settings')
          .map((e) => e.key)
          .toSet(),
    );

    String snake(String s) => s
        .replaceAllMapped(RegExp(r'(?<=[a-z0-9])([A-Z])'), (m) => '_${m[1]}')
        .toLowerCase();
    final main = AppDatabase.forTesting(NativeDatabase.memory());
    final brain = BrainDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await main.close();
      await brain.close();
    });
    final planned = FullExportService(
      databases: {'app_database': main, 'brain_database': brain},
      appVersion: 'test',
    ).plannedTables().map((t) => t.table).toSet();
    final contract = {
      for (final n in [..._mainTables.keys, ..._brainTables.keys]) snake(n),
    }..removeAll(FullExportService.excludedTables.keys);
    expect(planned, contract);
    for (final r in FullExportService.excludedTables.values) {
      expect(r.trim(), isNotEmpty);
    }
  });

  test(
    'G3 yazım günlüğü yalnız yerel: dışa aktarım ve eşitlemede yok',
    () async {
      expect(
        FullExportService.excludedTables.keys.toSet().containsAll(
          _localOnlyTables,
        ),
        isTrue,
      );
      final main = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(main.close);
      final planned = FullExportService(
        databases: {'app_database': main},
        appVersion: 'test',
      ).plannedTables().map((t) => t.table).toSet();
      expect(planned.intersection(_localOnlyTables), isEmpty);
      // Eşitleme Drift tablolarını okumaz ve günlüğe değinmez.
      for (final f in _dartFiles('lib/core/sync')) {
        final src = f.readAsStringSync();
        expect(src.contains('AppDatabase'), isFalse, reason: f.path);
        expect(src.contains('write_journal'), isFalse, reason: f.path);
        expect(src.contains('WriteJournal'), isFalse, reason: f.path);
      }
    },
  );

  test(
    'kalıcı dizin kullanan dosyalar sözleşmede (ek dizini sızıntısı yok)',
    () {
      final re = RegExp(
        'getApplicationDocumentsDirectory|getApplicationSupportDirectory|'
        'getExternalStorage|getLibraryDirectory|getDownloadsDirectory|'
        'getApplicationCacheDirectory',
      );
      final users = <String>{
        for (final f in _dartFiles('lib'))
          if (re.hasMatch(f.readAsStringSync())) f.path,
      };
      expect(
        users,
        _persistentDirUsers.keys.toSet(),
        reason:
            'Yeni kalıcı dizin kullanıcısı: yedek/taşıma kararı ver ve '
            '_persistentDirUsers\'a ekle.',
      );
    },
  );

  test(
    'kullanıcı verisi kutuları: taşımada tam, JSON/dışa aktarımda dar (EKSİK kayıtlı)',
    () {
      final user = _boxes.entries
          .where((e) => e.value == BoxClass.user)
          .map((e) => e.key)
          .toSet();
      final jsonMissing = user.difference(_jsonBackupBoxes);
      // Boşluk gerçek ve kayıtlı: kapanınca bu test düşer, _gaps güncellenir.
      expect(jsonMissing, isNotEmpty);
      expect(_gaps['json_yedek']!.scope, Scope.outOfScope);
      // Tam dışa aktarım (YENİ-59) kapsadığı için 'disa_aktarim' boşluğu yok.
      expect(_gaps.containsKey('disa_aktarim'), isFalse);
      // Sınıflı kutu sayısı sabit değil, ama her sınıf dolu olmalı.
      expect(_boxes.values.toSet(), BoxClass.values.toSet());
    },
  );
}
