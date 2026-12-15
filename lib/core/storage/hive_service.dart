// ignore_for_file: unused_element
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/core/health/logging_policy.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/security/hive_key_cross_guard.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/today/domain/models/daily_models.dart';
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/legacy_plain_migration.dart';
import 'package:lifeos/core/storage/personal_boxes.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/storage/resync_backup_store.dart';
import 'package:lifeos/core/storage/sync_meta_sanitizer.dart';
import 'package:lifeos/core/storage/today_focus_box.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/journal_store.dart';
import 'package:lifeos/core/storage/profile_streak_adoption.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';
import 'package:lifeos/core/storage/user_profile_store.dart';

final class HiveWipeIncomplete implements Exception {
  const HiveWipeIncomplete(this.failedSteps);
  final int failedSteps;
  @override
  String toString() => 'Hive erasure incomplete ($failedSteps steps)';
}

final class _HiveWipeProgress {
  int failures = 0;
  Future<void> attempt(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      failures++;
    }
  }
}

class HiveService {
  static bool _initialized = false;
  static bool get isInitialized => _initialized;

  /// Test seam: lets a suite reproduce "storage is not open yet", which is the
  /// state LifeOSApp.initState actually runs in (BootScreen owns init() and is
  /// built later). Nothing in production resets this.
  @visibleForTesting
  static void debugResetInitializedForTesting() {
    _initialized = false;
  }

  /// LIFE-142: closes every Hive box and marks storage "not open" so a
  /// phone-transfer export (consistent copy) or restore can touch the files.
  /// [init] opens everything again; the cached cipher is dropped so a key
  /// replaced by a restore is read fresh.
  static Future<void> closeForTransfer() async {
    await Hive.close();
    _initialized = false;
    _appHealthLogsBox = _conflictAuditsBox = null;
    _cipher = null;
  }

  static void Function()? _onDataChanged;
  static const String _legacyBoxName = 'lifeos_daily';
  static const String _categoriesBoxName = 'lifeos_categories';
  static const String _entriesBoxName = 'lifeos_category_entries';
  static const String _plansBoxName = 'lifeos_category_plans';
  // v2 L-089: legacy 'lifeos_daily_notes' kutusu söküldü — hiçbir mağaza
  // build'i o kutuya yazmadı; günlüğün tek kaynağı ana kutudaki
  // `journal_entries`. Eski yedeklerin 'notes' bölümü restore sınırında
  // journal girdisine çevrilir.
  static const String _tombstonesBoxName = 'lifeos_tombstones';
  static const String _metaBoxName = 'app_meta';
  static const String _appHealthLogsBoxName = 'app_health_logs';
  static const String _appHealthLogsKey = 'logs';
  static const int _appHealthLogsMax = 200;
  static const String _conflictAuditsBoxName = 'conflict_audits';
  static const String _conflictAuditsKey = 'audits';
  static const int _conflictAuditsMax = 500;
  static const String _lifestyleBoxName = 'lifeos_lifestyle';
  static const String _aiContextBoxName = 'ai_summary_cache';
  static const String _weeklyInsightsBoxName = 'weekly_insights';

  static const String _dailyLogEntriesBoxName = 'daily_log_entries';
  static const String _healthInventoryBoxName = 'health_inventory';
  static const String _userIdentityBoxName = 'user_identity';
  static const String _onboardingBoxName = 'onboarding_flags';
  static const String _healthV2CacheBoxName = 'health_v2_cache';
  static const String _dailySummariesBoxName = 'daily_summaries';
  static const String _healthDailyEntriesBoxName = 'health_daily_entries';
  static const String _educationTasksBoxName = 'education_tasks';
  static const String _educationDailyProgressBoxName =
      'education_daily_progress';
  static const String _educationDailyCompletionBoxName =
      'education_daily_completion';
  static const String _financeDailyEntriesBoxName = 'finance_daily_entries';
  static const String _financePortfolioAssetsBoxName =
      'finance_portfolio_assets';
  static const String _financePortfolioSnapshotsBoxName =
      'finance_portfolio_snapshots';
  static const String _lifeCenterEntriesBoxName = 'lifecenter_entries';
  static const String _lifeCenterAlignmentSnapshotsBoxName =
      'lifecenter_alignment_snapshots';
  static const String _streakDayStatusesBoxName = 'streak_day_statuses';
  static const String _streakUserStatusBoxName = 'streak_user_status';

  /// 30-day rolling health baselines (HRV/RMSSD, resting HR, sleep, steps
  /// history). Raw biometrics → must be encrypted at rest. Values are
  /// `List<dynamic>` (not Map), so this box is opened untyped.
  static const String _healthBaselinesRollingBoxName =
      'health_baselines_rolling';

  /// Vehicle records (make/model/mileage, insurance expiry, service dates,
  /// expense history). Reveals ownership + financial/PII info → encrypted.
  static const String _vehiclesDataBoxName = 'vehicles_data';

  /// "Z raporu" voice-journal entries — transcripts + AI summaries of the
  /// user's day. Personal narrative content → encrypted.

  /// AI Companion long-term memory cards — small JSON-ish records the AI
  /// references for continuity. Encrypted because facts can be sensitive
  /// (allergies, medications, relationships).
  static const String _aiMemoryFactsBoxName = 'ai_memory_facts';

  /// Finance auto-categorisation rules ("merchant contains X → category Y").
  /// Encrypted because merchant lists reveal lifestyle.
  static const String _financeRulesBoxName = 'finance_rules';

  /// Encrypted settings/preferences box. Replaces SharedPreferences for
  /// anything that ends up on disk — persona selection, failure journal,
  /// and other low-volume but potentially sensitive flags.
  static const String _secureSettingsBoxName = 'secure_settings';

  /// Unscoped (pre-UI-09a) key of the chat's pending notes; also the prefix of
  /// the scoped key. Owned here so account erasure can reach it without
  /// importing the chat feature.
  static const String chatPendingNotesBaseKey = 'chat_pending_notes_v1';

  /// The chat's pending-notes key for [scope] (`<base>::<scope>`).
  static String chatPendingNotesKeyFor(String scope) =>
      '$chatPendingNotesBaseKey::$scope';

  static Box<dynamic>? _appHealthLogsBox;
  static Box<dynamic>? _conflictAuditsBox;

  /// AES cipher for encrypting sensitive Hive boxes.
  /// Initialised during [init] and passed to [_openAllBoxes].
  static HiveAesCipher? _cipher;

  /// Test seam for [init]'s key read (host tests otherwise always get the
  /// macOS debug key). Production leaves it null.
  @visibleForTesting
  static Future<HiveAesCipher> Function()? debugCipherProvider;

  /// v2 P0 (adversarial tur sonrası, 2026-07-28) — `'lifeos'` ANA KUTUSU
  /// HİÇBİR SÜRÜMDE AÇILMAMIŞTI.
  ///
  /// `readBox`/`writeBox` bu kutuya `Hive.box('lifeos')` ile erişiyor ama
  /// `_openAllBoxes` onu hiç açmıyordu (`git log -S "openBox('lifeos')"` →
  /// 0 sonuç). Sonuç: kutu bulunamıyor →
  ///   • `readBox` `catch → null` (sessiz)
  ///   • `writeBox` L-046'dan beri FIRLATIYOR
  /// Yani GÜNLÜK ÖZELLİĞİ HİÇ KALICI OLMADI — L-046 sessizliği kapattı ama
  /// kök neden buydu. Yeni başarı-yolu testi (`silent_write_loss_l046_test`)
  /// bunu yakaladı; iki adversarial skeptik de kaçırmıştı çünkü ikisi de
  /// yalnız init-ÖNCESİ yolu sınamıştı.
  ///
  /// Kutu hiç var olmadığı için mevcut kullanıcıda içinde veri YOK →
  /// şifreli açmak migration riski taşımaz (günlük metni kişisel veridir).
  static const String _mainBoxName = 'lifeos';

  /// Box names that contain sensitive user data and must be encrypted.
  static const Set<String> _sensitiveBoxNames = {
    _mainBoxName,
    _dailySummariesBoxName,
    _healthV2CacheBoxName,
    _healthDailyEntriesBoxName,
    _financeDailyEntriesBoxName,
    _financePortfolioAssetsBoxName,
    _financePortfolioSnapshotsBoxName,
    _educationTasksBoxName,
    _educationDailyProgressBoxName,
    _educationDailyCompletionBoxName,
    _entriesBoxName,
    _tombstonesBoxName,
    _lifeCenterEntriesBoxName,
    _lifeCenterAlignmentSnapshotsBoxName,
    _userIdentityBoxName,
    _aiContextBoxName,
    _dailyLogEntriesBoxName,
    _healthInventoryBoxName,
    _secureSettingsBoxName,
    _aiMemoryFactsBoxName,
    _financeRulesBoxName,
    _healthBaselinesRollingBoxName,
    _vehiclesDataBoxName,
  };

  /// Sensitive boxes whose on-disk value type is NOT `Box<Map>`.
  /// [_migrateUnencryptedBoxes] must open these untyped (`Box<dynamic>`) so the
  /// legacy-format read does not trip Hive's value-type guard.
  /// - [_healthBaselinesRollingBoxName] stores `List<dynamic>` values.
  static const Set<String> _sensitiveDynamicBoxNames = {
    _healthBaselinesRollingBoxName,
    _mainBoxName,
  };

  static Future<void> init() async {
    if (_initialized) return;
    ProfileStreakAdoption.resetQueue();
    HealthEntryStore.resetQueue();
    JournalStore.resetQueue();
    try {
      WidgetsFlutterBinding.ensureInitialized();
      final dir = await getApplicationSupportDirectory();
      debugPrint("Hive DB Path: ${dir.path}");
      Hive.init(dir.path);
      _hiveDirPath = dir.path;

      // Hive.close() closes boxes, but preserves the process-wide adapters.
      // Interrupted recovery can initialize these stores again without exit.
      void register<T>(TypeAdapter<T> adapter) {
        if (!Hive.isAdapterRegistered(adapter.typeId)) {
          Hive.registerAdapter<T>(adapter);
        }
      }

      register(DailyHealthDataAdapter());
      register(DailyMealAdapter());
      register(WorkoutExerciseAdapter());
      register(DailyMedAdapter());
      register(DailyEducationDataAdapter());
      register(DailyTaskAdapter());
      register(DailyFinanceDataAdapter());
      register(DailyLifeDataAdapter());
      register(DailySummaryAdapter());

      // V3 Event Sourcing Adapters (Legacy/Intermediate)
      register(TrackedValueAdapter());
      register(ComputedStressAdapter());
      register(StressFactorAdapter());

      // V2 Offline-First Adapters (New Architecture)
      // JSON Storage used for V2, no adapters needed for these models.
      // Hive.registerAdapter(LifeOSSourceAdapter());

      // Obtain the AES cipher for encrypting sensitive boxes.
      //
      // ⚠️ v2 P0-1 ikizi (adversarial tur 2026-07-29): eskiden hata yutulup
      // `_cipher = null` yapılıyor ve 22 HASSAS kutu DÜZ açılıyordu. Mevcut
      // kullanıcıda o kutular ŞİFRELİ olduğu için düz açmak = Hive'ın
      // "Recovering corrupted box" yoluyla içeriği SESSİZCE SİLMESİ
      // (L-091). Yani "şifresiz de olsa açalım" davranışı, korumaya
      // çalıştığı veriyi yok ediyordu.
      //
      // Doğrusu: anahtar alınamıyorsa şifreli depoya HİÇ dokunma; hatayı
      // yukarı taşı — BootScreen bunu yakalayıp kurtarma ekranı gösterir
      // (kullanıcı verisi diskte, şifreli ve BOZULMAMIŞ hâlde kalır).
      //
      // LIFE-142: diskte ŞİFRELİ veri varken anahtar HİÇ yoksa (telefon
      // değişimi) yeni anahtar üretilmez; bkz. [LocalDataKeyMissingException].
      _cipher = debugCipherProvider != null
          ? await debugCipherProvider!()
          : await HiveEncryptionService.getEncryptionCipher(
              // LIFE-228: Hive kutuları boş olsa da DB dosyası dolu + DB
              // anahtarı yoksa anahtar kaybıdır; bkz. [HiveKeyCrossGuard].
              encryptedDataPresent: await HiveKeyCrossGuard.hiveKeyLossEvidence(
                boxDataPresent: encryptedBoxDataPresent(dir.path),
              ),
            );

      await _openV2Boxes();
      await _migrateUnencryptedBoxes();
      await _openAllBoxes();
    } catch (e) {
      if (e is FileSystemException && e.message.contains('lock failed')) {
        debugPrint('Hive lock failed. Attempting self-healing...');
        await _releaseLocks();
        await _openAllBoxes();
      } else {
        rethrow;
      }
    }
    // v2 L-088: HiveService'in şifreli açtığı kutular EncryptedBoxOpener
    // defterine işlenir. Bir feature repo aynı kutuyu boot yarışında
    // açıcıdan isterse düz-metin denemesi yapılmaz — Hive yanlış cipher'da
    // FIRLATMAYIP "Recovering corrupted box" ile içeriği SİLDİĞİ için bu
    // kayıt veri koruması demektir.
    if (_cipher != null) {
      await EncryptedBoxOpener.registerExternallyEncrypted(_sensitiveBoxNames);
    }
    await _migrateUnscopedToGuest();
    _initialized = true;
    try {
      // Şifre anahtarı yokken göç yok (düz kutu açılmaz, eski kopya kalır).
      if (_cipher != null) await _migrateUserProfile();
      if (_cipher != null) await _migrateResyncBackups();
    } catch (e) {
      debugPrint('HiveService: profile migration deferred: $e');
    }
    try {
      // Ayrı blok: profil/yedek göçü düşse de ham hata metni temizliği koşar.
      await _migrateAppMetaRest();
    } catch (e) {
      debugPrint('HiveService: app_meta migration deferred: $e');
    }
    // LO-T3-D07: a restore interrupted by a crash/kill is rolled back to its
    // exact pre-restore content before anything reads these boxes.
    try {
      await recoverInterruptedRestore();
    } catch (e) {
      debugPrint('HiveService: interrupted restore recovery deferred: $e');
    }
  }

  /// LIFE-142: true only when this install provably ran the encryption setup
  /// before (the plain `hive_encryption_migration` marker box file exists —
  /// it is created AFTER the key is minted) AND at least one sensitive box
  /// file is non-empty. A clean first install, a pre-encryption upgrade (no
  /// marker yet) and the state after a full reset (every `.hive` file is
  /// deleted by [wipeAllDeviceBoxes]) are all false, so they still mint.
  @visibleForTesting
  static bool encryptedBoxDataPresent(String hivePath) {
    try {
      final marker = File('$hivePath/hive_encryption_migration.hive');
      if (!marker.existsSync()) return false;
      for (final name in _sensitiveBoxNames) {
        final file = File('$hivePath/$name.hive');
        if (file.existsSync() && file.lengthSync() > 0) return true;
      }
    } on FileSystemException {
      // Unknown ⇒ fail CLOSED: an I/O error must not be the reason a key is
      // minted over data we could not inspect. (Only matters when the key is
      // also absent; with a key present this flag is never consulted.)
      return true;
    }
    return false;
  }

  /// Same check for callers that run without [init] having recorded the path
  /// (e.g. [EncryptedBoxOpener] on a cold cipher cache).
  static Future<bool> encryptedBoxDataPresentOnDisk() async {
    final path = _hiveDirPath ?? (await getApplicationSupportDirectory()).path;
    return encryptedBoxDataPresent(path);
  }

  static Future<void> _releaseLocks() async {
    try {
      await Hive.close();
      final appSupportDir = await getApplicationSupportDirectory();
      if (!appSupportDir.existsSync()) return;

      final files = appSupportDir.listSync();
      for (final file in files) {
        if (file.path.endsWith('.lock')) {
          debugPrint('Deleting lock file: ${file.path}');
          try {
            file.deleteSync();
          } catch (e) {
            debugPrint('Failed to delete lock file: $e');
          }
        }
      }
    } catch (e) {
      debugPrint('Error releasing locks: $e');
    }
  }

  /// Test entry point mirroring [init].
  ///
  /// Pass [cipher] to exercise the encrypted path exactly as production does.
  /// Registration is guarded on the cipher for the same reason production
  /// guards it: without a cipher the boxes are written in the CLEAR, and
  /// registering them would have the ledger claim 23 boxes are encrypted
  /// while their bytes say otherwise — a later `EncryptedBoxOpener.open()`
  /// then fails with a checksum error. R2 finding F10, 2026-08-19: the first
  /// version of this method registered unconditionally and diverged from
  /// production in the opposite direction to the bug it fixed.
  static Future<void> initForTesting(
    String path, {
    HiveAesCipher? cipher,
  }) async {
    if (_initialized) {
      await Hive.close();
      _initialized = false;
    }
    ProfileStreakAdoption.resetQueue();
    HealthEntryStore.resetQueue();
    JournalStore.resetQueue();
    Hive.init(path);
    _hiveDirPath = path;
    _cipher = cipher;
    // Same order as init(): the V2 string boxes open first. Omitting them
    // here was another way this harness diverged from production — anything
    // touching lifeos_events/lifeos_snapshots simply failed in tests.
    await _openV2Boxes();
    await _openAllBoxes();
    // Mirrors init()'s registration step. Without it this harness diverged
    // from production in a way that made wipe coverage unmeasurable: tests
    // that opened a box through EncryptedBoxOpener saw it registered (because
    // it was not already open), while production — where _openAllBoxes() runs
    // first — hits open()'s `isBoxOpen` short-circuit and registers nothing.
    if (_cipher != null) {
      await EncryptedBoxOpener.registerExternallyEncrypted(_sensitiveBoxNames);
    }
    await _migrateUnscopedToGuest();
    _initialized = true;
    if (_cipher != null) await _migrateUserProfile();
    if (_cipher != null) await _migrateResyncBackups();
    await _migrateAppMetaRest();
  }

  /// Directory passed to `Hive.init`. Recorded so a full wipe can enumerate
  /// box files from DISK rather than trusting any in-memory list — see
  /// [clearAllUserData].
  static String? _hiveDirPath;

  /// Every box that exists on disk, derived from the `.hive` files Hive
  /// writes. This is the wipe's authority instead of a hand-kept list or the
  /// EncryptedBoxOpener registry: both have already drifted once (L-145), and
  /// the registry structurally cannot see boxes HiveService opened itself.
  static List<String> _boxNamesOnDisk() {
    final path = _hiveDirPath;
    // Failing open here would silently under-delete: the wipe would report
    // success having skipped every box the registry cannot see. Both current
    // Hive.init call sites set this, so a null means a third one was added
    // without it — say so rather than quietly returning nothing.
    if (path == null) {
      debugPrint(
        'HiveService: _hiveDirPath is null; the wipe cannot enumerate '
        'boxes from disk and will only cover the registry.',
      );
      return const [];
    }
    final dir = Directory(path);
    if (!dir.existsSync()) return const [];
    final names = <String>[];
    for (final entity in dir.listSync(followLinks: false)) {
      if (entity is! File) continue;
      final base = entity.uri.pathSegments.last;
      if (!base.endsWith('.hive')) continue;
      names.add(base.substring(0, base.length - '.hive'.length));
    }
    return names;
  }

  /// Full corruption recovery, not account erasure: every local scope goes.
  /// Works before init/with an unreadable registry; direct disk inventory is
  /// authoritative. Only Hive files and their corresponding locks are selected.
  static Future<void> wipeAllDeviceBoxes({Directory? supportDir}) async {
    final root =
        supportDir ??
        (_hiveDirPath == null
            ? await getApplicationSupportDirectory()
            : Directory(_hiveDirPath!));
    final type = await FileSystemEntity.type(root.path, followLinks: false);
    if (type != FileSystemEntityType.directory &&
        type != FileSystemEntityType.notFound) {
      throw const HiveWipeIncomplete(1);
    }
    final progress = _HiveWipeProgress();
    // A box unregisters and closes its handles before deleting its lock file,
    // so a failed close (e.g. an undeletable lock) leaves only files behind:
    // the inventory below retries them and the wipe reports incomplete.
    await progress.attempt(Hive.close);
    _initialized = false;
    _appHealthLogsBox = _conflictAuditsBox = null;
    _cipher = null;
    if (type == FileSystemEntityType.notFound) {
      if (progress.failures != 0) throw HiveWipeIncomplete(progress.failures);
      return;
    }
    final files = await root.list(followLinks: false).toList();
    final boxNames = <String>{};
    for (final file in files) {
      final name = p.basename(file.path);
      if (name.endsWith('.hive')) {
        boxNames.add(name.substring(0, name.length - 5));
      }
      if (name.endsWith('.hivec')) {
        boxNames.add(name.substring(0, name.length - 6));
      }
    }
    for (final name in boxNames) {
      for (final extension in ['.hive', '.hivec', '.lock']) {
        final path = p.join(root.path, '$name$extension');
        await progress.attempt(() async {
          final kind = await FileSystemEntity.type(path, followLinks: false);
          if (kind == FileSystemEntityType.link) {
            await Link(path).delete();
          } else if (kind == FileSystemEntityType.file) {
            await File(path).delete();
          } else if (kind != FileSystemEntityType.notFound) {
            throw const HiveWipeIncomplete(1);
          }
          if (await FileSystemEntity.type(path, followLinks: false) !=
              FileSystemEntityType.notFound) {
            throw const HiveWipeIncomplete(1);
          }
        });
      }
    }
    if (progress.failures != 0) throw HiveWipeIncomplete(progress.failures);
  }

  /// Opens a [Box<Map>] with optional encryption if the box is in the
  /// sensitive set and a cipher is available.
  static Future<Box<Map>> _openMapBox(
    String name, {
    required bool Function(int, int) compactionStrategy,
  }) {
    // YENİ-10b: kişisel kutular defter göçüyle şifreli açılır (anahtar hazırsa).
    if (_cipher != null && PersonalBoxes.covers(name)) {
      return PersonalBoxes.open(name);
    }
    final cipher = _sensitiveBoxNames.contains(name) ? _cipher : null;
    return Hive.openBox<Map>(
      name,
      compactionStrategy: compactionStrategy,
      encryptionCipher: cipher,
      // L-091/F2: with recovery on, a wrong key makes Hive truncate the
      // encrypted box to zero bytes without throwing. Fail loudly instead;
      // BootScreen turns the HiveError into the recovery screen.
      crashRecovery: cipher == null,
    );
  }

  /// Opens an untyped [Box] with optional encryption if the box is in the
  /// sensitive set and a cipher is available. Used for sensitive boxes that
  /// store non-Map values (e.g. `List<dynamic>`).
  static Future<Box<dynamic>> _openDynamicBox(
    String name, {
    required bool Function(int, int) compactionStrategy,
  }) {
    final cipher = _sensitiveBoxNames.contains(name) ? _cipher : null;
    return Hive.openBox<dynamic>(
      name,
      compactionStrategy: compactionStrategy,
      encryptionCipher: cipher,
      // Same wrong-key truncation guard as [_openMapBox].
      crashRecovery: cipher == null,
    );
  }

  static Future<void> _openAllBoxes() async {
    // Compaction strategy: compact if > 50 entries and 20% deleted
    bool strategy(int entries, int deletedEntries) {
      return deletedEntries > 50 && deletedEntries / entries > 0.2;
    }

    await Future.wait([
      _openMapBox(_categoriesBoxName, compactionStrategy: strategy),
      _openMapBox(_entriesBoxName, compactionStrategy: strategy),
      _openMapBox(_plansBoxName, compactionStrategy: strategy),
      _openMapBox(_tombstonesBoxName, compactionStrategy: strategy),
      _openMapBox(_metaBoxName, compactionStrategy: strategy),
      _openMapBox(_lifestyleBoxName, compactionStrategy: strategy),
      _openMapBox(_aiContextBoxName, compactionStrategy: strategy),
      _openMapBox(_weeklyInsightsBoxName, compactionStrategy: strategy),
      _openMapBox(_dailyLogEntriesBoxName, compactionStrategy: strategy),
      _openMapBox(_healthInventoryBoxName, compactionStrategy: strategy),
      _openMapBox(_userIdentityBoxName, compactionStrategy: strategy),
      _openMapBox(_onboardingBoxName, compactionStrategy: strategy),
      _openMapBox(_healthV2CacheBoxName, compactionStrategy: strategy),
      Hive.openBox<DailySummary>(
        _dailySummariesBoxName,
        encryptionCipher: _sensitiveBoxNames.contains(_dailySummariesBoxName)
            ? _cipher
            : null,
        // v2 F2 (adversarial tur 2026-07-29): crashRecovery KAPALI.
        // Açık hâlde Hive, checksum uymayan (ör. yanlış/eksik cipher) kutuyu
        // FIRLATMADAN truncate(0) ediyor — sessiz veri imhası. Kapalıyken
        // HiveError fırlar; BootScreen bunu kurtarma ekranına çevirir.
        crashRecovery: false,
      ),
      _openMapBox(_healthDailyEntriesBoxName, compactionStrategy: strategy),
      _openMapBox(_educationTasksBoxName, compactionStrategy: strategy),
      _openMapBox(_educationDailyProgressBoxName, compactionStrategy: strategy),
      _openMapBox(
        _educationDailyCompletionBoxName,
        compactionStrategy: strategy,
      ),
      _openMapBox(_financeDailyEntriesBoxName, compactionStrategy: strategy),
      _openMapBox(_financePortfolioAssetsBoxName, compactionStrategy: strategy),
      _openMapBox(
        _financePortfolioSnapshotsBoxName,
        compactionStrategy: strategy,
      ),
      _openMapBox(_lifeCenterEntriesBoxName, compactionStrategy: strategy),
      _openMapBox(
        _lifeCenterAlignmentSnapshotsBoxName,
        compactionStrategy: strategy,
      ),
      _openMapBox(_streakDayStatusesBoxName, compactionStrategy: strategy),
      _openMapBox(_streakUserStatusBoxName, compactionStrategy: strategy),
      _openMapBox(_aiMemoryFactsBoxName, compactionStrategy: strategy),
      _openMapBox(_financeRulesBoxName, compactionStrategy: strategy),
      // health_baselines_rolling stores List<dynamic> values → untyped box.
      _openDynamicBox(
        _healthBaselinesRollingBoxName,
        compactionStrategy: strategy,
      ),
      // v2 P0: ana 'lifeos' kutusu — `readBox`/`writeBox`'ın hedefi.
      // Değerler List/Map karışık olduğu için untyped.
      _openDynamicBox(_mainBoxName, compactionStrategy: strategy),
      _openMapBox(_vehiclesDataBoxName, compactionStrategy: strategy),
      _openSecureSettingsBox(),
      _openAppHealthLogsBox(),
      _openConflictAuditsBox(),
      if (_cipher != null) PersonalBoxes.migrateLegacyDaily(),
    ]);
  }

  /// Read-side accessor for the AI memory facts box. Returns the box if open,
  /// else `null` — callers (e.g. `MemoryFactsService`) guard for cold-start.
  static Box<Map>? aiMemoryFactsBox() {
    if (!Hive.isBoxOpen(_aiMemoryFactsBoxName)) return null;
    return Hive.box<Map>(_aiMemoryFactsBoxName);
  }

  /// Read-side accessor for the finance rules box. Returns the box if open,
  /// else `null`.
  static Box<Map>? financeRulesBox() {
    if (!Hive.isBoxOpen(_financeRulesBoxName)) return null;
    return Hive.box<Map>(_financeRulesBoxName);
  }

  /// Encrypted settings box — uses the AES cipher when available. Values are
  /// primitives (String / int / bool / List<String>) to keep access cheap.
  static Future<Box<dynamic>> _openSecureSettingsBox() {
    return Hive.openBox<dynamic>(
      _secureSettingsBoxName,
      encryptionCipher: _cipher,
      // v2 F2: sessiz truncate yerine gürültülü hata (yukarıdaki not).
      crashRecovery: false,
    );
  }

  static Box<dynamic> get _secureSettingsBox =>
      Hive.box<dynamic>(_secureSettingsBoxName);

  // ── Secure settings (Hive-backed, encrypted) ──────────────────────
  // These accessors replace SharedPreferences for persona selection and
  // integrity/failure-journal state. They are scope-agnostic: the box is
  // shared across users because it stores device-level flags.

  /// LIFE-232: `secure_settings` şu an açık mı. Kapalıyken
  /// [readSecureSetting] her anahtar için `null` döner: "anahtar yok" ile
  /// "kutu okunamıyor" ayırt edilemez, bu yüzden silme doğrulaması önce buna
  /// bakar.
  static bool get isSecureSettingsOpen =>
      Hive.isBoxOpen(_secureSettingsBoxName);

  /// LIFE-232: kutu kapalıyken diskte dosyası var mı (okunamayan kutu veri
  /// tutuyor olabilir). Hive dizini bilinmiyorsa ya da dizin yoksa (doğrulanamaz)
  /// "var" sayılır (kapalı-başarısız).
  static bool get secureSettingsOnDisk {
    final dir = _hiveDirPath;
    if (dir == null || !Directory(dir).existsSync()) return true;
    // `.hivec`: yarım kalmış sıkıştırmadan sonra Hive kutuyu yalnız ondan
    // geri yükleyebilir; o da veri taşır.
    return File('$dir/$_secureSettingsBoxName.hive').existsSync() ||
        File('$dir/$_secureSettingsBoxName.hivec').existsSync();
  }

  /// Reads a raw value by [key], or `null` if missing.
  static Object? readSecureSetting(String key) {
    try {
      return _secureSettingsBox.get(key);
    } catch (_) {
      return null;
    }
  }

  /// Writes [value] under [key]. Pass `null` to delete.
  static Future<void> writeSecureSetting(String key, Object? value) async {
    try {
      if (value == null) {
        await _secureSettingsBox.delete(key);
      } else {
        await _secureSettingsBox.put(key, value);
      }
    } catch (_) {}
  }

  /// Deletes [key] from the secure settings box.
  static Future<void> deleteSecureSetting(String key) =>
      writeSecureSetting(key, null);

  static Future<void> _openAppHealthLogsBox() async {
    try {
      _appHealthLogsBox = await LegacyPlainMigration.openLog(
        _appHealthLogsBoxName,
        keyAvailable: _cipher != null,
      );
    } catch (error, stackTrace) {
      debugPrint('Failed to open app health logs box: $error');
      debugPrint(stackTrace.toString());
      _appHealthLogsBox = null;
    }
  }

  static Future<void> _openConflictAuditsBox() async {
    try {
      _conflictAuditsBox = await LegacyPlainMigration.openLog(
        _conflictAuditsBoxName,
        keyAvailable: _cipher != null,
      );
    } catch (error, stackTrace) {
      debugPrint('Failed to open conflict audits box: $error');
      debugPrint(stackTrace.toString());
      _conflictAuditsBox = null;
    }
  }

  static Future<void> _openV2Boxes() async {
    // V2 Boxes are storing JSON strings
    await Hive.openBox<String>('lifeos_events');
    await Hive.openBox<String>('lifeos_snapshots');
  }

  /// Migrates existing unencrypted sensitive boxes to encrypted ones.
  ///
  /// For each sensitive box that already exists on disk without encryption,
  /// this method opens it unencrypted, copies all data, deletes the
  /// unencrypted box, and then the box will be re-opened with encryption
  /// in [_openAllBoxes].
  ///
  /// YENİ-10c: göç [LegacyPlainMigration] ile defterden yürür; şifreli kopya
  /// doğrulanmadan düz kaynak silinmez, `v1` işareti tek başına atlatmaz.
  static Future<void> _migrateUnencryptedBoxes() => LegacyPlainMigration.run(
    names: _sensitiveBoxNames,
    keyAvailable: _cipher != null,
    openTyped: (name) => name == _dailySummariesBoxName
        ? EncryptedBoxOpener.open<DailySummary>(name)
        : _sensitiveDynamicBoxNames.contains(name)
        ? EncryptedBoxOpener.open<dynamic>(name)
        : EncryptedBoxOpener.open<Map>(name),
  );

  static Future<void> _migrateUnscopedToGuest() async {
    await _migrateBoxToGuest(_categoriesBox);
    await _migrateBoxToGuest(_entriesBox);
    await _migrateBoxToGuest(_plansBox);
    await _migrateBoxToGuest(_tombstonesBox);
    await _migrateBoxToGuest(_lifestyleBox);
  }

  static Future<void> _migrateBoxToGuest(Box<Map> box) async {
    final keys = box.keys.toList();
    for (final key in keys) {
      final keyStr = key.toString();
      if (!keyStr.contains('::')) {
        final value = box.get(key);
        if (value != null) {
          await box.delete(key);
          await box.put(_scopedKey(ScopeService.guestScope, keyStr), value);
        }
      }
    }
  }

  static void setOnDataChanged(void Function() callback) {
    _onDataChanged = callback;
  }

  static void removeOnDataChanged(void Function() callback) {
    if (identical(_onDataChanged, callback)) _onDataChanged = null;
  }

  /// Test seam. Production removes the exact callback when its app UI detaches.
  @visibleForTesting
  static void debugClearOnDataChangedForTesting() {
    _onDataChanged = null;
  }

  static void _notifyDataChanged() {
    if (_onDataChanged == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onDataChanged?.call();
    });
  }

  static Box<Map> get _categoriesBox => Hive.box<Map>(_categoriesBoxName);
  static Box<Map> get _entriesBox => Hive.box<Map>(_entriesBoxName);
  static Box<Map> get _plansBox => Hive.box<Map>(_plansBoxName);
  static Box<Map> get _tombstonesBox => Hive.box<Map>(_tombstonesBoxName);
  static Box<Map> get _metaBox => Hive.box<Map>(_metaBoxName);
  static Box<Map> get _lifestyleBox => Hive.box<Map>(_lifestyleBoxName);
  static Box<Map> get _aiContextBox => Hive.box<Map>(_aiContextBoxName);
  static Box<Map> get _weeklyInsightsBox =>
      Hive.box<Map>(_weeklyInsightsBoxName);
  static Box<Map> get _dailyLogEntriesBox =>
      Hive.box<Map>(_dailyLogEntriesBoxName);
  static Box<Map> get _healthInventoryBox =>
      Hive.box<Map>(_healthInventoryBoxName);
  static Box<Map> get _userIdentityBox => Hive.box<Map>(_userIdentityBoxName);

  static Map<String, dynamic>? readUserIdentity() {
    final scope = _scope();
    return _userIdentityBox
        .get(_scopedKey(scope, 'current'))
        ?.cast<String, dynamic>();
  }

  static Future<void> saveUserIdentity(Map<String, dynamic> data) async {
    final scope = _scope();
    await _userIdentityBox.put(_scopedKey(scope, 'current'), data);
    // Auto-mark onboarding as completed when identity is saved
    await writeOnboardingCompleted(true);
    _notifyDataChanged();
  }

  static Box<Map> get _onboardingBox => Hive.box<Map>(_onboardingBoxName);
  static Box<Map> get healthV2CacheBox => Hive.box<Map>(_healthV2CacheBoxName);
  static Box<DailySummary> get dailySummariesBox =>
      Hive.box<DailySummary>(_dailySummariesBoxName);

  /// Dışa aktarım için: kutuyu uygulamanın tipiyle (şifreli yoldan) açar.
  static Future<Box<DailySummary>> openDailySummariesTyped() =>
      EncryptedBoxOpener.open<DailySummary>(_dailySummariesBoxName);

  /// Dışa aktarım için: deftersiz düz kutuyu aynı tiple, göçsüz açar.
  static Future<Box<DailySummary>> openDailySummariesPlainTyped() =>
      Hive.openBox<DailySummary>(_dailySummariesBoxName, crashRecovery: false);

  // ── Health Inventory ──────────────────────────────────────────────

  static List<Map<String, dynamic>> readSupplementInventory() {
    return _scopedValues(_healthInventoryBox, _scope());
  }

  static Future<void> updateSupplementStock(String name, int change) async {
    final scope = _scope();
    final key = _scopedKey(scope, name);
    final existing = _healthInventoryBox.get(key);
    if (existing != null) {
      final current = existing['currentServings'] as int? ?? 0;
      final updated = Map<String, dynamic>.from(existing);
      updated['currentServings'] = (current + change).clamp(0, 10000);
      await _healthInventoryBox.put(key, updated);
      _notifyDataChanged();
    }
  }

  static Future<void> addSupplement(Map<String, dynamic> item) async {
    final name = item['name'] as String;
    await _healthInventoryBox.put(_scopedKey(_scope(), name), item);
    _notifyDataChanged();
  }

  static String _scope() => ScopeService.currentScope();
  static Box<Map> get _healthBox => Hive.box<Map>(_healthDailyEntriesBoxName);
  static String _scopedKey(String scope, String id) => '$scope::$id';
  static bool _isScopedKey(Object? key, String scope) =>
      key.toString().startsWith('$scope::');
  static String _stripScope(String key) => key.split('::').last;

  // ... (existing helper methods)

  // ── Daily Log Entries ──────────────────────────────────────────────

  static List<Map<String, dynamic>> readDailyLogs(DateTime date) {
    final scope = _scope();
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final allLogs = _scopedValues(_dailyLogEntriesBox, scope);
    return allLogs.where((log) {
      final timestamp = DateTime.tryParse(log['timestamp'] as String? ?? '');
      return timestamp != null &&
          timestamp.isAfter(startOfDay) &&
          timestamp.isBefore(endOfDay);
    }).toList();
  }

  static Future<void> addDailyLog(Map<String, dynamic> entry) async {
    final id =
        entry['id'] as String? ??
        DateTime.now().millisecondsSinceEpoch.toString();
    // Ensure timestamp is string for storage
    if (entry['timestamp'] is DateTime) {
      entry['timestamp'] = (entry['timestamp'] as DateTime).toIso8601String();
    }
    await _dailyLogEntriesBox.put(_scopedKey(_scope(), id), entry);
    _notifyDataChanged();
  }

  static Future<void> deleteDailyLog(String id) async {
    await _dailyLogEntriesBox.delete(_scopedKey(_scope(), id));
    _notifyDataChanged();
  }

  static Future<void> clearDailyLogsForDate(DateTime date) async {
    final logs = readDailyLogs(date);
    for (final log in logs) {
      final id = log['id'] as String?;
      if (id != null) {
        await _dailyLogEntriesBox.delete(_scopedKey(_scope(), id));
      }
    }
    _notifyDataChanged();
  }

  static Iterable<dynamic> _scopedKeys(Box<Map> box, String scope) {
    return box.keys.where((k) => _isScopedKey(k, scope));
  }

  static List<Map<String, dynamic>> _scopedValues(Box<Map> box, String scope) {
    final out = <Map<String, dynamic>>[];
    for (final key in _scopedKeys(box, scope)) {
      final value = box.get(key);
      if (value is Map) {
        out.add(Map<String, dynamic>.from(value));
      }
    }
    return out;
  }

  static Future<Box<Map>> openLegacyDailyBox() async {
    if (Hive.isBoxOpen(_legacyBoxName)) {
      return Hive.box<Map>(_legacyBoxName);
    }
    if (_cipher == null) throw StateError('lifeos_daily needs the key.');
    return PersonalBoxes.open(_legacyBoxName);
  }

  static List<String> trackerIds() {
    final scope = _scope();
    return _scopedKeys(
      _categoriesBox,
      scope,
    ).map((e) => _stripScope(e.toString())).toList();
  }

  static Map<String, dynamic>? readTracker(String id) {
    final value = _categoriesBox.get(_scopedKey(_scope(), id));
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  static List<Map<String, dynamic>> readTrackers() {
    return _scopedValues(_categoriesBox, _scope());
  }

  static Future<void> writeTracker(String id, Map<String, dynamic> data) async {
    _checkNotErased(id);
    await _categoriesBox.put(_scopedKey(_scope(), id), data);
    _notifyDataChanged();
  }

  /// One local transaction for a preflighted group; bind every key to one scope.
  static Future<void> writeTrackers(
    Map<String, Map<String, dynamic>> records,
  ) async {
    if (records.isEmpty) return;
    for (final id in records.keys) {
      _checkNotErased(id);
    }
    final scope = _scope();
    await _categoriesBox.putAll({
      for (final entry in records.entries)
        _scopedKey(scope, entry.key): entry.value,
    });
    _notifyDataChanged();
  }

  static Future<void> deleteTracker(String id) async {
    await _categoriesBox.delete(_scopedKey(_scope(), id));
    _notifyDataChanged();
  }

  static List<String> categoryIds() => trackerIds();
  static Map<String, dynamic>? readCategory(String id) => readTracker(id);
  static List<Map<String, dynamic>> readCategories() => readTrackers();
  static Future<void> writeCategory(String id, Map<String, dynamic> data) =>
      writeTracker(id, data);
  static Future<void> deleteCategory(String id) => deleteTracker(id);

  static List<String> entryIds() {
    final scope = _scope();
    return _scopedKeys(
      _entriesBox,
      scope,
    ).map((e) => _stripScope(e.toString())).toList();
  }

  static Map<String, dynamic>? readEntry(String id) {
    final value = _entriesBox.get(_scopedKey(_scope(), id));
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  static List<Map<String, dynamic>> readTrackerEntries() {
    return _scopedValues(_entriesBox, _scope());
  }

  static Future<void> writeTrackerEntry(
    String id,
    Map<String, dynamic> data, {
    bool? pendingSync,
    bool? locallyCreated,
    bool? createAttempted,
  }) async {
    _checkNotErased(id, trackerId: data['trackerId'] ?? data['categoryId']);
    // The intent and content share one durable Hive write. A wall-clock sync
    // timestamp cannot acknowledge a manual edit made during an HTTP await.
    // This local-only field is not part of TrackerEntryDto's remote payload.
    final stored = Map<String, dynamic>.from(data)
      ..remove('localSyncPending')
      ..remove('localSyncCreated')
      ..remove('localSyncCreateAttempted');
    final current = readEntry(id);
    if (pendingSync ?? current?['localSyncPending'] == true) {
      stored['localSyncPending'] = true;
      // Editing a legacy row does not authorize recreating an absent remote
      // row. Only an actual create/restore records that upload intent.
      if (locallyCreated ?? current?['localSyncCreated'] == true) {
        stored['localSyncCreated'] = true;
        if (createAttempted ?? current?['localSyncCreateAttempted'] == true) {
          stored['localSyncCreateAttempted'] = true;
        }
      }
    }
    await _entriesBox.put(_scopedKey(_scope(), id), stored);
    _notifyDataChanged();
  }

  static Future<void> deleteTrackerEntry(String id) async {
    await _entriesBox.delete(_scopedKey(_scope(), id));
    _notifyDataChanged();
  }

  static Future<void> deleteEntriesByTrackerId(String trackerId) async {
    final scope = _scope();
    final keysToDelete = <dynamic>[];
    for (final key in _scopedKeys(_entriesBox, scope)) {
      final raw = _entriesBox.get(key);
      if (raw is Map && raw['trackerId'] == trackerId) {
        keysToDelete.add(key);
      }
    }
    for (final key in keysToDelete) {
      await _entriesBox.delete(key);
    }
    if (keysToDelete.isNotEmpty) {
      _notifyDataChanged();
    }
  }

  static List<Map<String, dynamic>> readCategoryEntries() =>
      readTrackerEntries();
  static Future<void> writeCategoryEntry(
    String id,
    Map<String, dynamic> data,
  ) => writeTrackerEntry(id, data);
  static Future<void> deleteCategoryEntry(String id) => deleteTrackerEntry(id);
  static Future<void> deleteEntriesByCategoryId(String categoryId) =>
      deleteEntriesByTrackerId(categoryId);

  static Future<void> deleteEntriesByDateAndTracker({
    required DateTime entryDate,
    required String trackerId,
  }) async {
    final scope = _scope();
    final keysToDelete = <dynamic>[];
    final entryDateMs = DateTime(
      entryDate.year,
      entryDate.month,
      entryDate.day,
    ).millisecondsSinceEpoch;
    for (final key in _scopedKeys(_entriesBox, scope)) {
      final raw = _entriesBox.get(key);
      if (raw is Map &&
          raw['trackerId'] == trackerId &&
          raw['entryDateEpochMs'] == entryDateMs) {
        keysToDelete.add(key);
      }
    }
    for (final key in keysToDelete) {
      await _entriesBox.delete(key);
    }
    if (keysToDelete.isNotEmpty) {
      _notifyDataChanged();
    }
  }

  static List<Map<String, dynamic>> readTrackerPlans() {
    return _scopedValues(_plansBox, _scope());
  }

  static Map<String, dynamic>? readTrackerPlan(String id) {
    final value = _plansBox.get(_scopedKey(_scope(), id));
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  static Future<void> writeTrackerPlan(
    String id,
    Map<String, dynamic> data,
  ) async {
    _checkNotErased(id, trackerId: data['trackerId'] ?? data['categoryId']);
    await _plansBox.put(_scopedKey(_scope(), id), data);
    _notifyDataChanged();
  }

  static Future<void> deleteTrackerPlan(String id) async {
    await _plansBox.delete(_scopedKey(_scope(), id));
    _notifyDataChanged();
  }

  /// Şimdiki oturumun kapsamı (LIFE-099 c2b3: yazma kapısı hedefe yazılacak
  /// kapsamı çağrı anında buradan alıp hedefe gömer).
  static String currentScope() => _scope();

  /// Yazma kapısı için izci kutusu eşlemesi (LIFE-099 c2b3): mantıksal ad →
  /// iç kutu. Yalnız üç izci kutusu; başka ad ArgumentError.
  static Box<Map> _trackerBoxFor(String box) {
    switch (box) {
      case 'trackers':
        return _categoriesBox;
      case 'tracker_entries':
        return _entriesBox;
      case 'tracker_plans':
        return _plansBox;
    }
    throw ArgumentError.value(box, 'box', 'bilinmeyen izci kutusu');
  }

  /// Kapsamı AÇIKÇA verilen ham okuma (oturum kapsamına bakmaz).
  static Map<String, dynamic>? readTrackerRecordInScope(
    String box,
    String scope,
    String id,
  ) {
    final value = _trackerBoxFor(box).get(_scopedKey(scope, id));
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  /// Kapsamı açıkça verilen ham yazma: harita OLDUĞU GİBİ yazılır (localSync*
  /// alanları dahil; ayıklama/yeniden hesap yok). Kalıcı silinmiş kimlik
  /// reddedilir (`writeTracker`/`writeTrackerEntry`/`writeTrackerPlan` ile
  /// aynı denetim: izci kutusunda yalnız kimlik; kayıt ve plan kutusunda
  /// ayrıca bağlı izci kimliği).
  static Future<void> putTrackerRecordInScope(
    String box,
    String scope,
    String id,
    Map<String, dynamic> stored,
  ) async {
    final target = _trackerBoxFor(box);
    if (box == 'trackers') {
      _checkNotErased(id);
    } else {
      _checkNotErased(
        id,
        trackerId: stored['trackerId'] ?? stored['categoryId'],
      );
    }
    await target.put(_scopedKey(scope, id), stored);
    _notifyDataChanged();
  }

  /// Kapsamı açıkça verilen ham silme.
  static Future<void> deleteTrackerRecordInScope(
    String box,
    String scope,
    String id,
  ) async {
    await _trackerBoxFor(box).delete(_scopedKey(scope, id));
    _notifyDataChanged();
  }

  static Future<void> deletePlansByTrackerId(String trackerId) async {
    final scope = _scope();
    final keysToDelete = <dynamic>[];
    for (final key in _scopedKeys(_plansBox, scope)) {
      final raw = _plansBox.get(key);
      if (raw is Map && raw['trackerId'] == trackerId) {
        keysToDelete.add(key);
      }
    }
    for (final key in keysToDelete) {
      await _plansBox.delete(key);
    }
    if (keysToDelete.isNotEmpty) {
      _notifyDataChanged();
    }
  }

  static List<Map<String, dynamic>> readCategoryPlans() => readTrackerPlans();
  static Future<void> writeCategoryPlan(String id, Map<String, dynamic> data) =>
      writeTrackerPlan(id, data);
  static Future<void> deleteCategoryPlan(String id) => deleteTrackerPlan(id);
  static Future<void> deletePlansByCategoryId(String categoryId) =>
      deletePlansByTrackerId(categoryId);

  // Günlük: tek kaynak ana kutudaki liste (L-089; eski yedeğin 'notes'
  // bölümü restore sınırında çevrilir), `<scope>::journal_entries` ([JournalStore]).
  static const String _journalEntriesKey = JournalStore.baseKey;

  /// Geçerli hesabın günlük listesinin ham kopyası.
  static List<Map<String, dynamic>> readJournalEntriesRaw() =>
      readBox(JournalStore.key(_scope())) is List
      ? JournalStore.read(Hive.box<dynamic>(_mainBoxName), _scope())
      : const [];

  /// Günlüğü yazar; kapsam `await`ten ÖNCE yakalanır.
  static Future<void> writeJournalEntries(
    List<Map<String, dynamic>> d, {
    String? scope,
  }) => writeBox(JournalStore.key(scope ?? _scope()), d);

  /// Günlük girişi olan günlerin `YYYY-MM-DD` anahtarları (streak kaynağı).
  ///
  /// L-089'dan önce streak'in 'journal' kategorisi legacy kutuyu okuyordu —
  /// kutu hiç dolmadığı için günlük streak'i YAPISAL olarak hep 0'dı.
  static List<String> readJournalEntryDateKeys() =>
      JournalStore.dateKeys(readJournalEntriesRaw());

  static List<({String storageKey, Map<String, dynamic> value})>
  readTrackerRecords() {
    final scope = _scope();
    final out = <({String storageKey, Map<String, dynamic> value})>[];
    for (final key in _scopedKeys(_categoriesBox, scope)) {
      final raw = _categoriesBox.get(key);
      if (raw is Map) {
        out.add((
          storageKey: key.toString(),
          value: Map<String, dynamic>.from(raw),
        ));
      }
    }
    return out;
  }

  static List<({String storageKey, Map<String, dynamic> value})>
  readEntryRecords() {
    final scope = _scope();
    final out = <({String storageKey, Map<String, dynamic> value})>[];
    for (final key in _scopedKeys(_entriesBox, scope)) {
      final raw = _entriesBox.get(key);
      if (raw is Map) {
        out.add((
          storageKey: key.toString(),
          value: Map<String, dynamic>.from(raw),
        ));
      }
    }
    return out;
  }

  static List<({String storageKey, Map<String, dynamic> value})>
  readPlanRecords() {
    final scope = _scope();
    final out = <({String storageKey, Map<String, dynamic> value})>[];
    for (final key in _scopedKeys(_plansBox, scope)) {
      final raw = _plansBox.get(key);
      if (raw is Map) {
        out.add((
          storageKey: key.toString(),
          value: Map<String, dynamic>.from(raw),
        ));
      }
    }
    return out;
  }

  static Future<void> deleteTrackerByStorageKey(String key) async {
    await _categoriesBox.delete(key);
    _notifyDataChanged();
  }

  static Future<void> deleteEntryByStorageKey(String key) async {
    await _entriesBox.delete(key);
    _notifyDataChanged();
  }

  static Future<void> deletePlanByStorageKey(String key) async {
    await _plansBox.delete(key);
    _notifyDataChanged();
  }

  // ── Lifestyle Activities ───────────────────────────────────────────

  static List<Map<String, dynamic>> readLifestyleActivities() {
    return _scopedValues(_lifestyleBox, _scope());
  }

  static Future<void> writeLifestyleActivity(
    String id,
    Map<String, dynamic> data,
  ) async {
    await _lifestyleBox.put(_scopedKey(_scope(), id), data);
    _notifyDataChanged();
  }

  static Future<void> deleteLifestyleActivity(String id) async {
    await _lifestyleBox.delete(_scopedKey(_scope(), id));
    _notifyDataChanged();
  }

  static Future<String> getOrCreateDeviceId() async {
    return DeviceIdService.getOrCreateDeviceId();
  }

  static List<Map<String, dynamic>> readTombstones() {
    return _scopedValues(_tombstonesBox, _scope());
  }

  static Map<String, dynamic>? readTombstone(String id) {
    final value = _tombstonesBox.get(_scopedKey(_scope(), id));
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  static bool isPermanentlyErased(String id, {String? trackerId}) =>
      readTombstone(id)?['permanent'] == true ||
      (trackerId != null && readTombstone(trackerId)?['permanent'] == true);

  static void _checkNotErased(String id, {Object? trackerId}) {
    if (isPermanentlyErased(
      id,
      trackerId: trackerId is String ? trackerId : null,
    )) {
      throw StateError('Record was permanently erased');
    }
  }

  /// Durable intent precedes content deletion. One box transaction binds all
  /// identifiers to one account and carries no title, note or plan content.
  static Future<void> writePermanentErasures(Map<String, String> ids) async {
    if (ids.isEmpty) return;
    if (ids.entries.any(
      (e) =>
          e.key.isEmpty ||
          !const {'tracker', 'entry', 'plan'}.contains(e.value),
    )) {
      throw const FormatException('Invalid erasure intent');
    }
    final scope = _scope();
    final now = DateTime.now().millisecondsSinceEpoch;
    await _tombstonesBox.putAll({
      for (final e in ids.entries)
        if (!isPermanentlyErased(e.key))
          _scopedKey(scope, e.key): {
            'id': e.key,
            'entityType': e.value,
            'deletedAtEpochMs': now,
            'deviceId': null,
            'permanent': true,
          },
    });
    _notifyDataChanged();
  }

  static Future<void> writeTombstone({
    required String id,
    required String entityType,
    required String deviceId,
  }) async {
    if (isPermanentlyErased(id)) return;
    await _tombstonesBox.put(_scopedKey(_scope(), id), {
      'id': id,
      'entityType': entityType,
      'deletedAtEpochMs': DateTime.now().millisecondsSinceEpoch,
      'deviceId': deviceId,
    });
  }

  static Future<void> deleteTombstone(String id) async {
    if (isPermanentlyErased(id)) return;
    await _tombstonesBox.delete(_scopedKey(_scope(), id));
    _notifyDataChanged();
  }

  /// Generic Hive box read method.
  /// Reads a value from the main 'lifeos' box by key.
  static dynamic readBox(String key) {
    if (!_initialized) return null;
    try {
      final box = Hive.box<dynamic>(_mainBoxName);
      return box.get(key);
    } catch (_) {
      return null;
    }
  }

  /// Generic Hive box write method.
  /// Writes a value to the main 'lifeos' box by key.
  /// v2 L-046 — SESSİZ YAZMA KAYBI KAPANDI.
  ///
  /// Eski sürüm iki yerden birden susuyordu: `if (!_initialized) return;`
  /// (hiç yazmadan başarı gibi dönüyordu) ve `catch (_) {}`. Günlük
  /// kalıcılığı bu metodun ÜSTÜNDE duruyor: `JournalProvider.addEntry`
  /// zaten hatayı yakalayıp `state.error`'a yazacak şekilde yazılmıştı ama
  /// buradan hiçbir zaman istisna çıkmadığı için o dal HİÇ çalışmıyordu —
  /// kullanıcı "Günlüğe kaydedildi" görüyor, metin hiçbir yere yazılmıyordu.
  ///
  /// Artık başarısızlık YUKARI taşınır; çağıran karar verir.
  static Future<void> writeBox(String key, dynamic data) async {
    if (!_initialized) {
      throw StateError(
        'HiveService.writeBox("$key") called before init — nothing written.',
      );
    }
    final box = Hive.box<dynamic>(_mainBoxName);
    await box.put(key, data);
    _notifyDataChanged();
  }

  static Map<String, dynamic>? readAppMeta() {
    if (!_initialized) return null;
    final value = _metaBox.get('meta');
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  /// Sub-key of the per-scope `app_meta` slice holding the paid entitlement.
  ///
  /// LIFEOS-P0-05: the entitlement used to live at the TOP level of `app_meta`,
  /// next to `deviceId` and `schemaVersion`. That half of the map is
  /// device-wide on purpose — most of what it holds identifies the INSTALL —
  /// and the entitlement inherited that visibility, so the second account to
  /// sign in on a shared or resold phone read the first account's paid tier.
  ///
  /// The other half, `meta['scopes'][scope]`, already existed and is already
  /// handled correctly everywhere that matters: [_wipeAppMetaForCurrentScope]
  /// removes only the current scope's slice and leaves other accounts' alone.
  /// Putting the entitlement there rather than in a new parallel map means an
  /// account deletion cannot take every other account's entitlement with it.
  ///
  /// Nested under one sub-key rather than spread across the slice so it cannot
  /// collide with the other scoped-meta writers, and so a field added later
  /// lands inside the account boundary by construction.
  static const String _entitlementKey = 'entitlement';

  /// The current account's entitlement record, or null if it has none.
  ///
  /// There is deliberately NO fallback to the legacy top-level keys: a
  /// fallback read is exactly the leak this replaces, since every scope would
  /// fall back to the same map. Legacy state is MOVED once, by
  /// `PremiumService.adoptLegacyEntitlementForCurrentScope`.
  static Map<String, dynamic>? readEntitlement() {
    if (!_initialized) return null;
    final raw = readScopedMeta()[_entitlementKey];
    return raw is Map ? Map<String, dynamic>.from(raw) : null;
  }

  static Future<void> writeEntitlement(Map<String, dynamic> record) async {
    await updateScopedMeta({_entitlementKey: record});
    // writeAppMeta does NOT notify, so without this an entitlement confirmed
    // by the app-resume reconcile changes nothing on screen: the repair banner
    // keeps telling a user whose subscription the server has just confirmed
    // that it could not be confirmed. Notifying here rather than in
    // writeAppMeta keeps the churn to the one key that drives UI — deviceId
    // and migration bookkeeping share that map and rebuild nothing.
    _notifyDataChanged();
  }

  /// Reads another scope's entitlement. Used only by the guest-provisional
  /// claim in `PremiumService.adoptLegacyEntitlementForCurrentScope`, which is
  /// the one place a scope legitimately reaches across the boundary — it is
  /// moving a record it is about to own.
  static Map<String, dynamic>? readEntitlementForScope(String scope) {
    if (!_initialized) return null;
    final scopes = (readAppMeta()?['scopes'] as Map?) ?? {};
    final slice = scopes[scope];
    if (slice is! Map) return null;
    final raw = slice[_entitlementKey];
    return raw is Map ? Map<String, dynamic>.from(raw) : null;
  }

  static Future<void> clearEntitlementForScope(String scope) async {
    final meta = readAppMeta() ?? {};
    final rawScopes = meta['scopes'];
    if (rawScopes is! Map) return;
    final scopes = Map<String, dynamic>.from(rawScopes);
    final slice = scopes[scope];
    if (slice is! Map) return;
    final updated = Map<String, dynamic>.from(slice)..remove(_entitlementKey);
    scopes[scope] = updated;
    await writeAppMeta({...meta, 'scopes': scopes});
    _notifyDataChanged();
  }

  /// Kullanıcı profili (Ben → Kimliğin), hesaba bağlı şifreli kutuda
  /// (DEFTER L-023: ekran eskiden hiçbir şey yazmıyordu; Drift `userProfiles`
  /// kullanılmadı, L-022).
  static Map<String, dynamic>? readUserProfile() =>
      UserProfileStore.read(legacy: _legacyUserProfile);

  static String? _profileOwner() =>
      readAppMeta()?[ProfileStreakAdoption.adoptedByKey] as String?;

  /// Eski kopya yalnız sahiplenen kapsama salt-okur görünür (LIFE-245).
  static Map<String, dynamic>? _legacyUserProfile() =>
      _profileOwner() == _scope() ? _legacyUserProfileRaw() : null;

  static Map<String, dynamic>? _legacyUserProfileRaw() {
    final raw = readAppMeta()?['userProfile'];
    return raw is Map ? Map<String, dynamic>.from(raw) : null;
  }

  static Future<void> writeUserProfile(Map<String, dynamic> profile) =>
      UserProfileStore.write(profile);

  /// YENİ-10a: eski `app_meta.userProfile` → şifreli `user_profile` kutusu.
  static Future<void> _migrateUserProfile() => UserProfileStore.migrateFrom(
    readLegacy: _legacyUserProfileRaw,
    adoptedBy: _profileOwner,
    deleteLegacy: () async {
      final cur = readAppMeta() ?? {};
      final rest = Map<String, dynamic>.of(cur)..remove('userProfile');
      await writeAppMeta(rest);
      await _metaBox.compact(); // düz baytlar dosyadan da gitsin
    },
  );

  /// Veri anahtarı hazır mı (anahtarsızken şifreli kutuya yazılmaz).
  static bool get hasDataKey => _cipher != null;

  /// YENİ-10d: eski `app_meta` yeniden eşitleme yedeği → şifreli kutu.
  static Future<void> _migrateResyncBackups() =>
      ResyncBackupStore.migrateLegacy(
        readMeta: readAppMeta,
        writeMeta: writeAppMeta,
        compactMeta: () => _metaBox.compact(),
      );

  /// YENİ-10e: ham eşitleme hata metni → kod; odak alanları → şifreli kutu.
  static Future<void> _migrateAppMetaRest() => SyncMetaSanitizer.migrateAll(
    readMeta: readAppMeta,
    writeMeta: writeAppMeta,
    compactMeta: () => _metaBox.compact(),
    hasKey: _cipher != null,
  );

  /// Günlük su hedefi (ml). Varsayılan **2500** — onboarding ekran 5'teki
  /// "hedef 2.5 L" ifadesiyle aynı sayı (DEFTER L-019: uygulama 3000 ml
  /// gösterirken onboarding 2.5 L diyordu; ayrıca değer hiçbir ekrandan
  /// değiştirilemiyordu).
  static int readHydrationGoalMl() {
    final raw = PersonalMetaBox.read()['hydrationGoalMl'];
    if (raw is int && raw > 0) return raw;
    if (raw is num && raw > 0) return raw.toInt();
    return 2500;
  }

  /// YENİ-10h: şifreli `app_meta_personal` kutusuna yazar; anahtar yokken
  /// fırlatır (düz kutuya yazılmaz).
  static Future<void> writeHydrationGoalMl(int value) =>
      PersonalMetaBox.write({'hydrationGoalMl': value});

  static bool readReduceMotion() {
    final meta = readAppMeta();
    return meta?['reduceMotion'] == true;
  }

  static Future<void> writeReduceMotion(bool value) async {
    final meta = readAppMeta() ?? {};
    await writeAppMeta({...meta, 'reduceMotion': value});
  }

  static bool readOnboardingCompleted() {
    final meta = readAppMeta();
    return meta?['onboardingCompleted'] == true;
  }

  static Future<void> writeOnboardingCompleted(bool value) async {
    final meta = readAppMeta() ?? {};
    await writeAppMeta({...meta, 'onboardingCompleted': value});
  }

  /// Read the onboarding exit mode from the fast Hive cache.
  /// Returns 'none', 'completed', or 'finish_later'.
  static String readOnboardingExitMode() {
    final meta = readAppMeta();
    return (meta?['onboardingExitMode'] as String?) ?? 'none';
  }

  /// Whether the user has accepted the medical disclaimer modal.
  ///
  /// Consumed by the router redirect to gate the first-run disclaimer screen,
  /// and surfaced in Settings so users can review it again.
  static bool readMedicalDisclaimerAccepted() {
    final meta = readAppMeta();
    return meta?['medicalDisclaimerAccepted'] == true;
  }

  /// Persist the medical-disclaimer acceptance flag. Idempotent.
  static Future<void> writeMedicalDisclaimerAccepted(bool value) async {
    final meta = readAppMeta() ?? {};
    await writeAppMeta({...meta, 'medicalDisclaimerAccepted': value});
  }

  /// LIFE-036 18+ gate: the stored OUTCOME of the age declaration —
  /// `'adult'`, `'under18'` or `null` (not declared yet). Birth year/month are
  /// never persisted. Consumed by the router redirect.
  static String? readAgeDeclaration() {
    final meta = readAppMeta();
    final v = meta?['ageDeclaration'];
    return (v == 'adult' || v == 'under18') ? v as String : null;
  }

  /// Persist the age-declaration outcome (`'adult'` | `'under18'`).
  /// Touches no other key and deletes nothing.
  static Future<void> writeAgeDeclaration(String outcome) async {
    assert(outcome == 'adult' || outcome == 'under18');
    final meta = readAppMeta() ?? {};
    await writeAppMeta({...meta, 'ageDeclaration': outcome});
  }

  /// Write the onboarding exit mode to the Hive cache.
  static Future<void> writeOnboardingExitMode(String mode) async {
    final meta = readAppMeta() ?? {};
    await writeAppMeta({...meta, 'onboardingExitMode': mode});
  }

  static LogVerbosity readDiagnosticsVerbosity() {
    final meta = readAppMeta();
    final raw = meta?['diagnosticsVerbosity']?.toString();
    if (raw != null && raw.isNotEmpty) {
      return LoggingPolicy.fromString(raw);
    }
    final legacyEnabled = meta?['diagnosticsEnabled'];
    if (legacyEnabled is bool) {
      return legacyEnabled ? LogVerbosity.verbose : LogVerbosity.quiet;
    }
    return LoggingPolicy.defaultVerbosity();
  }

  static Future<void> writeDiagnosticsVerbosity(LogVerbosity value) async {
    final meta = readAppMeta() ?? {};
    await writeAppMeta({...meta, 'diagnosticsVerbosity': value.name});
  }

  /// Crash-reporting (Sentry) opt-in flag. Default FALSE (reporting OFF):
  /// LIFEOS-P0-01 — no telemetry may leave the device before the user has
  /// explicitly consented. Both the "never written yet" case and any read
  /// failure (e.g. the meta box not yet open during very early boot) resolve
  /// to OFF, so an uncertain state never accidentally starts transmitting.
  static bool readCrashReportingEnabled() {
    try {
      final v = readAppMeta()?['crashReportingEnabled'];
      return v is bool ? v : false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> writeCrashReportingEnabled(bool value) async {
    final meta = readAppMeta() ?? {};
    await writeAppMeta({...meta, 'crashReportingEnabled': value});
  }

  static Future<void> writeAppMeta(Map<String, dynamic> data) async {
    await _metaBox.put('meta', data);
  }

  static int readSchemaVersion() {
    final meta = readAppMeta();
    final raw = meta?['schemaVersion'] ?? meta?['migrationVersion'];
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    return 0;
  }

  static Future<void> writeSchemaVersion(int v) async {
    final meta = readAppMeta() ?? {};
    await writeAppMeta({...meta, 'schemaVersion': v});
  }

  static bool readDebugPremiumOverride() {
    return PersonalMetaBox.read()['debugPremiumOverride'] == true;
  }

  static Future<void> writeDebugPremiumOverride(bool value) =>
      PersonalMetaBox.write({'debugPremiumOverride': value});

  // ── AI Context (Smart Memory) ─────────────────────────────────────

  static List<Map<String, dynamic>> readAiContextSummaries() {
    return _scopedValues(_aiContextBox, _scope());
  }

  static Future<void> writeAiContextSummary(
    String id,
    Map<String, dynamic> data,
  ) async {
    await _aiContextBox.put(_scopedKey(_scope(), id), data);
    _notifyDataChanged();
  }

  static List<Map<String, dynamic>> readWeeklyInsights() {
    return _scopedValues(_weeklyInsightsBox, _scope());
  }

  static Future<void> writeWeeklyInsight(Map<String, dynamic> data) async {
    // storage key can be the 'week_start_date' or just auto-increment logic.
    // For now, let's use the startDate present in data as key, or a timestamp.
    final key = data['startDate'] ?? DateTime.now().toIso8601String();
    await _weeklyInsightsBox.put(_scopedKey(_scope(), key), data);
    _notifyDataChanged();
  }

  static Map<String, dynamic> readScopedMeta() {
    final meta = readAppMeta() ?? {};
    final scopes = (meta['scopes'] as Map?) ?? {};
    final scope = _scope();
    return Map<String, dynamic>.from(scopes[scope] ?? {});
  }

  static Future<void> writeScopedMeta(Map<String, dynamic> data) async {
    final meta = readAppMeta() ?? {};
    final scopes = Map<String, dynamic>.from((meta['scopes'] as Map?) ?? {});
    scopes[_scope()] = data;
    await writeAppMeta({...meta, 'scopes': scopes});
  }

  static Future<void> updateScopedMeta(Map<String, dynamic> data) async {
    final current = readScopedMeta();
    await writeScopedMeta({...current, ...data});
  }

  static Future<void> appendLog(Map<String, dynamic> entry) async {
    final box = _appHealthLogsBox;
    if (box == null) return;
    final level = entry['level']?.toString() ?? '';
    final verbosity = readDiagnosticsVerbosity();
    if (!LoggingPolicy.shouldLog(level, verbosity)) return;
    try {
      final logs = _readAppHealthLogs(box);
      logs.insert(0, Map<String, dynamic>.from(entry));
      if (logs.length > _appHealthLogsMax) {
        logs.removeRange(_appHealthLogsMax, logs.length);
      }
      await box.put(_appHealthLogsKey, logs);
    } catch (error, stackTrace) {
      debugPrint('Failed to append app health log: $error');
      debugPrint(stackTrace.toString());
    }
  }

  static List<Map<String, dynamic>> getRecentLogs(int limit) {
    if (limit <= 0) return const [];
    final box = _appHealthLogsBox;
    if (box == null) return const [];
    try {
      final logs = _readAppHealthLogs(box);
      if (logs.length <= limit) return logs;
      return logs.take(limit).toList();
    } catch (error, stackTrace) {
      debugPrint('Failed to read app health logs: $error');
      debugPrint(stackTrace.toString());
      return const [];
    }
  }

  static Future<List<String>> getRecentHealthLogJson({int limit = 300}) async {
    if (limit <= 0) return const [];
    final box = _appHealthLogsBox;
    if (box == null) return const [];
    try {
      final logs = _readAppHealthLogs(box);
      final items = logs.length <= limit ? logs : logs.take(limit).toList();
      return items.map((e) => jsonEncode(e)).toList();
    } catch (error, stackTrace) {
      debugPrint('Failed to read app health log json: $error');
      debugPrint(stackTrace.toString());
      return const [];
    }
  }

  static Future<void> clearHealthLogs() async {
    await clearLogs();
  }

  static Future<void> appendConflictAudit(Map<String, dynamic> audit) async {
    final box = _conflictAuditsBox;
    if (box == null) return;
    try {
      final existing = box.get(_conflictAuditsKey);
      final logs = <Map<String, dynamic>>[];
      if (existing is List) {
        for (final item in existing) {
          if (item is Map) logs.add(Map<String, dynamic>.from(item));
        }
      }
      logs.insert(0, Map<String, dynamic>.from(audit));
      if (logs.length > _conflictAuditsMax) {
        logs.removeRange(_conflictAuditsMax, logs.length);
      }
      await box.put(_conflictAuditsKey, logs);
    } catch (error, stackTrace) {
      debugPrint('Failed to append conflict audit: $error');
      debugPrint(stackTrace.toString());
    }
  }

  static List<Map<String, dynamic>> readConflictAudits({int limit = 200}) {
    if (limit <= 0) return const [];
    final box = _conflictAuditsBox;
    if (box == null) return const [];
    try {
      final existing = box.get(_conflictAuditsKey);
      if (existing is! List) return const [];
      final out = <Map<String, dynamic>>[];
      for (final item in existing) {
        if (item is Map) out.add(Map<String, dynamic>.from(item));
      }
      if (out.length <= limit) return out;
      return out.take(limit).toList();
    } catch (error, stackTrace) {
      debugPrint('Failed to read conflict audits: $error');
      debugPrint(stackTrace.toString());
      return const [];
    }
  }

  static Future<String> exportHealthLogsAsJson({int limit = 2000}) async {
    final logs = getRecentLogs(limit);
    return jsonEncode(logs);
  }

  static Future<Map<String, dynamic>> exportBackupMap({
    BackupOperation? operation,
  }) => BackupLifecycle.run((lease) async {
    final deviceId = await getOrCreateDeviceId();
    lease.checkCurrent();
    final schemaVersion = readSchemaVersion();
    final exportedAt = DateTime.now().toIso8601String();
    final categories = readTrackers();
    final entries = readTrackerEntries().map((entry) {
      return Map<String, dynamic>.from(entry)
        ..remove('localSyncPending')
        ..remove('localSyncCreated')
        ..remove('localSyncCreateAttempted');
    }).toList();
    final plans = readTrackerPlans();
    // v2 L-089: yedek artık GERÇEK günlüğü taşıyor (`journal_entries`).
    // Eski 'notes' bölümü legacy kutuyla birlikte söküldü; eski yedeklerin
    // 'notes' bölümü restore sınırında journal girdisine çevrilir.
    final journal = readJournalEntriesRaw();
    // Tombstones are deletion RECORDS, not deleted data. A backup without
    // them is a resurrection machine: restore onto a new device, sync, and
    // every entry the user deleted comes back, because the only evidence the
    // deletion happened lived in a box the backup skipped.
    final tombstones = readTombstones();
    final meta = <String, dynamic>{
      'schemaVersion': schemaVersion,
      'exportedAt': exportedAt,
      'platform': Platform.operatingSystem,
      'deviceId': deviceId,
      'counts': {
        'categories': categories.length,
        'entries': entries.length,
        'plans': plans.length,
        'journal': journal.length,
        'tombstones': tombstones.length,
      },
    };
    return {
      'meta': meta,
      'data': {
        'categories': categories,
        'entries': entries,
        'plans': plans,
        'journal': journal,
        'tombstones': tombstones,
      },
    };
  }, operation: operation);

  static Future<String> exportBackupJson({BackupOperation? operation}) =>
      BackupLifecycle.run((lease) async {
        final map = await exportBackupMap(operation: lease);
        lease.checkCurrent();
        return jsonEncode(map);
      }, operation: operation);

  static Future<BackupPreview> previewBackupFromJson(String json) async {
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map) {
        throw const FormatException('Backup is not a JSON object');
      }
      final map = Map<String, dynamic>.from(decoded);
      final meta = map['meta'] is Map
          ? Map<String, dynamic>.from(map['meta'])
          : {};
      final data = map['data'] is Map
          ? Map<String, dynamic>.from(map['data'])
          : {};
      final schemaVersion = _parseInt(meta['schemaVersion']) ?? 0;
      final exportedAt = meta['exportedAt']?.toString() ?? '-';
      final categories = _readList(data['categories']);
      final entries = _readList(data['entries']);
      final plans = _readList(data['plans']);
      // v2 L-089: yeni yedekler 'journal' taşır; ESKİ yedeklerin 'notes'
      // bölümü restore'da journal girdisine çevrildiği için önizlemede de
      // journal sayısına katılır.
      final journal = _readList(data['journal']);
      final legacyNotes = _readList(data['notes']);
      final invalidCount = _countInvalidRecords(
        categories,
        entries,
        plans,
        journal,
        legacyNotes,
      );
      return BackupPreview(
        schemaVersion: schemaVersion,
        exportedAt: exportedAt,
        appVersion: meta['appVersion']?.toString(),
        platform: meta['platform']?.toString(),
        deviceId: meta['deviceId']?.toString(),
        categoriesCount: categories.length,
        entriesCount: entries.length,
        plansCount: plans.length,
        journalCount: journal.length + legacyNotes.length,
        invalidCount: invalidCount,
      );
    } catch (error) {
      await _logHealth(
        'error',
        'backup_preview_failed',
        data: {'error': error.toString()},
      );
      rethrow;
    }
  }

  /// Backup section name -> the scoped box that section owns. Both
  /// [exportBackupMap] and restore's pre-restore clear derive from this one
  /// declaration, so restore can never clear more than it is able to put
  /// back. Adding a section to the backup means adding it here in the same
  /// change.
  ///
  /// The journal is deliberately absent: it lives under a single key in the
  /// main box and restore replaces it wholesale via writeBox().
  static const Map<String, String> _backupSectionBoxes = {
    'categories': _categoriesBoxName,
    'entries': _entriesBoxName,
    'plans': _plansBoxName,
    'tombstones': _tombstonesBoxName,
  };

  /// Clears the current scope's rows in the boxes owned by the sections this
  /// particular backup actually carries.
  ///
  /// Conditional on purpose. A backup written before a section existed cannot
  /// restore it, so clearing that box would delete data the file has no way
  /// to put back — the same mistake, one version later, that made restore
  /// call clearAllUserData().
  static Future<void> _clearBackupOwnedData(
    Set<String> restorableSections,
    BackupOperation operation,
  ) async {
    operation.checkCurrent();
    final scope = _scope();
    for (final entry in _backupSectionBoxes.entries) {
      if (!restorableSections.contains(entry.key)) continue;
      final box = Hive.box<Map>(entry.value);
      for (final key in _scopedKeys(box, scope)) {
        operation.checkCurrent();
        // Restore replaces content, not a prior explicit permanent-erasure
        // decision. Ordinary LWW tombstones keep their existing contract.
        if (entry.key == 'tombstones' && box.get(key)?['permanent'] == true) {
          continue;
        }
        await box.delete(key);
      }
    }
  }

  /// Restores a tombstone verbatim. Deliberately NOT [writeTombstone], which
  /// stamps deletedAtEpochMs with now() — that would reset every restored
  /// tombstone's ordering against concurrent edits from other devices.
  static Future<bool> writeTombstoneRaw(Map<String, dynamic> data) async {
    // A backup file is untrusted input. Only the fields a tombstone is
    // defined by are carried across, so a crafted file cannot smuggle extra
    // keys or wrong-typed values into the box and out again through sync.
    // The id is re-scoped by _scopedKey, so an id containing "::" cannot
    // reach another scope. R2 finding F12, 2026-08-19.
    final id = data['id'];
    final entityType = data['entityType'];
    final deletedAt = data['deletedAtEpochMs'];
    final deviceId = data['deviceId'];
    if (id is! String || id.isEmpty) return false;
    if (entityType is! String || entityType.isEmpty) return false;
    if (deletedAt is! int) return false;
    if (isPermanentlyErased(id)) return false;
    await _tombstonesBox.put(_scopedKey(_scope(), id), {
      'id': id,
      'entityType': entityType,
      'deletedAtEpochMs': deletedAt,
      'deviceId': deviceId is String ? deviceId : null,
    });
    _notifyDataChanged();
    return true;
  }

  /// LO-T3-D07: encrypted box holding at most one restore intent per scope:
  /// the raw pre-restore content of every restore-owned key (scoped tracker
  /// boxes + the journal) written in ONE put and flushed before the first
  /// destructive step. Present only while a restore is in flight.
  static const String restoreIntentBoxName = 'restore_intent_v1';

  /// Test-only seam: runs between restore steps; may throw to inject an IO
  /// fault (e.g. disk full) or [HiveRestoreSimulatedCrash].
  @visibleForTesting
  static Future<void> Function(String step)? debugRestoreFault;

  static Future<void> _restoreStep(String step) async {
    final fault = debugRestoreFault;
    if (fault != null) await fault(step);
  }

  static Future<Box<Map>> _restoreIntentBox() async =>
      Hive.isBoxOpen(restoreIntentBoxName)
      ? Hive.box<Map>(restoreIntentBoxName)
      : await EncryptedBoxOpener.open<Map>(restoreIntentBoxName);

  /// Raw content of every key a restore of [scope] may delete or overwrite.
  static Map<String, dynamic> _restoreSnapshot(String scope) => {
    for (final boxName in _backupSectionBoxes.values)
      boxName: {
        for (final key in _scopedKeys(Hive.box<Map>(boxName), scope))
          key.toString(): Hive.box<Map>(boxName).get(key),
      },
    _journalEntriesKey: Hive.box<dynamic>(
      _mainBoxName,
    ).get(JournalStore.key(scope)),
  };

  /// Puts [snapshot] back byte-for-byte with explicit keys, so it never
  /// depends on the current scope. Keys added by the interrupted restore are
  /// removed; nothing outside the snapshot's scope is touched.
  static Future<void> _rollbackRestore(
    String scope,
    Map<dynamic, dynamic> snapshot,
  ) async {
    for (final boxName in _backupSectionBoxes.values) {
      final box = Hive.box<Map>(boxName);
      final original = Map<dynamic, dynamic>.from(
        (snapshot[boxName] as Map?) ?? const {},
      );
      for (final key in _scopedKeys(box, scope).toList()) {
        if (!original.containsKey(key.toString())) await box.delete(key);
      }
      for (final entry in original.entries) {
        await box.put(
          entry.key,
          Map<dynamic, dynamic>.from(entry.value as Map),
        );
      }
      await box.flush();
    }
    final main = Hive.box<dynamic>(_mainBoxName);
    final journal = snapshot[_journalEntriesKey];
    if (journal == null) {
      await main.delete(JournalStore.key(scope));
    } else {
      await main.put(JournalStore.key(scope), journal);
    }
    await main.flush();
    _notifyDataChanged();
  }

  /// Rolls back any restore that a crash, kill or fault left unfinished.
  /// Safe to call at every start; returns how many scopes were recovered.
  /// An intent stays (and is retried) if its rollback cannot complete.
  static Future<int> recoverInterruptedRestore() async {
    final box = await _restoreIntentBox();
    var recovered = 0;
    for (final key in box.keys.toList()) {
      final intent = box.get(key);
      if (intent == null) continue;
      await _rollbackRestore(
        intent['scope'] as String,
        Map<dynamic, dynamic>.from(intent['snapshot'] as Map),
      );
      await box.delete(key);
      await box.flush();
      recovered++;
    }
    if (recovered != 0) await box.compact();
    return recovered;
  }

  static Future<void> restoreBackupFromJson(
    String json, {
    required RestoreMode mode,
    BackupOperation? operation,
  }) => BackupLifecycle.run((lease) async {
    final decoded = jsonDecode(json);
    if (decoded is! Map) {
      await _logHealth(
        'error',
        'backup_restore_failed',
        data: {'reason': 'invalid_json'},
      );
      throw const FormatException('Invalid backup JSON');
    }
    final map = Map<String, dynamic>.from(decoded);
    // LIFE-P0-06e: `data` anahtarı var, null değil ve Map değilse yedek
    // bozuktur; güvenlik yedeği/şema yazımından ÖNCE reddedilir. Anahtar yok
    // ya da null ise eski biçim yedekler için mevcut davranış korunur.
    if (map['data'] != null && map['data'] is! Map) {
      await _logHealth(
        'error',
        'backup_restore_failed',
        data: {'reason': 'invalid_data_section'},
      );
      throw const FormatException('Invalid backup JSON');
    }
    final meta = map['meta'] is Map
        ? Map<String, dynamic>.from(map['meta'])
        : {};
    // LIFE-142 PR3: geri yüklemeden önceki düz güvenlik kopyası kalktı; bu
    // yüzden `data` bölümü hiç olmayan bir dosya (boş bir "replace" gibi
    // davranıp veriyi silerdi) yıkıcı adımdan ÖNCE reddedilir.
    if (map['data'] is! Map) {
      await _logHealth(
        'error',
        'backup_restore_failed',
        data: {'reason': 'missing_data_section'},
      );
      throw const FormatException('Backup has no data section');
    }
    final data = Map<String, dynamic>.from(map['data'] as Map);
    final categories = _readList(data['categories']);
    final entries = _readList(data['entries']);
    final plans = _readList(data['plans']);
    // v2 L-089: yeni yedeklerde 'journal', eski yedeklerde 'notes' bölümü.
    final journal = _readList(data['journal']);
    final legacyNotes = _readList(data['notes']);
    final tombstones = _readList(data['tombstones']);

    lease.checkCurrent();

    // LIFE-142 PR3: no plain safety export is written any more (a plain JSON
    // copy of the user's data in app storage was the exposure PR3 removes);
    // the restore's own rollback intent covers a failed replace. Complete the
    // existing pure journal/legacy conversions before destructive replace. A legacy
    // epoch can be outside DateTime's range even when preview accepts its
    // dateKey/note. Keep the same valid/skipped rules; conversion errors must
    // leave current backup-owned content untouched rather than fail mid-apply.
    int skipped = 0;
    final restoredJournal = <Map<String, dynamic>>[];
    // v2 L-089: günlük tek listede yaşar — geçerli kayıtlar toplanıp
    // `journal_entries` anahtarına TEK yazımla konur (replace modu).
    for (final item in journal) {
      if (item is Map &&
          item['date'] is String &&
          DateTime.tryParse(item['date'] as String) != null) {
        restoredJournal.add(Map<String, dynamic>.from(item));
      } else {
        skipped++;
      }
    }
    // ESKİ yedeklerin 'notes' bölümü journal girdisine ÇEVRİLİR — bu,
    // `migrateLegacyNotes`'un doğru yeri: legacy verinin sisteme
    // girebildiği tek sınır artık burası. Deterministik id sayesinde
    // aynı yedeği iki kez geri yüklemek çift kayıt üretmez.
    for (final item in legacyNotes) {
      if (item is Map) {
        final mapItem = Map<String, dynamic>.from(item);
        final dateKey = mapItem['dateKey']?.toString();
        final note = mapItem['note']?.toString().trim();
        final date = dateKey == null ? null : DateTime.tryParse(dateKey);
        if (date != null && note != null && note.isNotEmpty) {
          final updatedAt = _parseInt(mapItem['updatedAtEpochMs']);
          final updatedIso =
              (updatedAt == null
                      ? DateTime.now()
                      : DateTime.fromMillisecondsSinceEpoch(updatedAt))
                  .toIso8601String();
          restoredJournal.add({
            'id': 'legacy-note-$dateKey',
            'date': date.toIso8601String(),
            'title': note.split('\n').first,
            'content': note,
            'sentiment': 'neutral',
            'tags': const <String>[],
            'createdAt': updatedIso,
            'updatedAt': updatedIso,
          });
        } else {
          skipped++;
        }
      } else {
        skipped++;
      }
    }
    // NOT clearAllUserData(). That primitive means "erase this account",
    // which is what its OTHER caller (AccountDeletionService) needs. Restore
    // means "replace what this backup carries" — and the backup carries only
    // the sections listed in _backupOwnedScopedBoxNames plus the journal.
    //
    // Restore used to call clearAllUserData() and got away with it while that
    // method touched five boxes. When L-145 (commit 05e0de4) correctly widened
    // it to every box for account deletion, restore silently became: delete
    // finance, education, habits, bloodwork, vehicles, brain memory and the
    // rest, then put back four sections. (Restore now writes no plain safety
    // export at all; the rollback intent below is the safety net.)
    // Keyed on RESTORABLE sections, not merely present ones. Presence is not
    // validity: `{"entries": {...}}` or `{"journal": "bozuk"}` satisfies
    // containsKey, so a malformed file used to clear the box and then restore
    // nothing — the same shape as the restore bug this method exists to fix,
    // one level down. _readList() yields const [] for a non-list, so a
    // section that is not a List can restore nothing and must clear nothing.
    // R2 finding F4, 2026-08-19.
    // Durable recovery intent BEFORE the first destructive step: raw content
    // of every restore-owned key, encrypted, one put + flush. If this cannot
    // be written (e.g. disk full) nothing has been changed yet.
    final scope = _scope();
    final intentBox = await _restoreIntentBox();
    lease.checkCurrent();
    await recoverInterruptedRestore();
    lease.checkCurrent();
    final snapshot = _restoreSnapshot(scope);
    await _restoreStep('intent');
    await intentBox.put(scope, {
      'scope': scope,
      'startedAt': DateTime.now().toUtc().toIso8601String(),
      'snapshot': snapshot,
    });
    await intentBox.flush();
    lease.checkCurrent();

    int restoredCategories = 0;
    int restoredEntries = 0;
    int restoredPlans = 0;
    int restoredTombstones = 0;
    try {
      await _clearBackupOwnedData({
        for (final entry in data.entries)
          if (entry.value is List) entry.key.toString(),
      }, lease);
      await _restoreStep('cleared');

      // YENI-30: ids the backup marks permanently erased (bool true only)
      // are not written back. The marker itself stays an ordinary tombstone;
      // a backup never grants permanent-erasure authority.
      final backupErased = <String>{
        for (final t in tombstones)
          if (t is Map && t['permanent'] == true && t['id'] is String)
            t['id'] as String,
      };

      for (final item in categories) {
        lease.checkCurrent();
        if (item is Map && item['id'] is String) {
          if (isPermanentlyErased(item['id'] as String) ||
              backupErased.contains(item['id'])) {
            skipped++;
            continue;
          }
          await writeTracker(
            item['id'] as String,
            Map<String, dynamic>.from(item),
          );
          restoredCategories++;
        } else {
          skipped++;
        }
      }
      await _restoreStep('categories');

      for (final item in entries) {
        lease.checkCurrent();
        if (item is Map && item['id'] is String) {
          final trackerId = item['trackerId'] ?? item['categoryId'];
          if (trackerId is String) {
            if (backupErased.contains(item['id']) ||
                backupErased.contains(trackerId) ||
                isPermanentlyErased(
                  item['id'] as String,
                  trackerId: trackerId,
                )) {
              skipped++;
              continue;
            }
            await writeTrackerEntry(
              item['id'] as String,
              Map<String, dynamic>.from(item),
            );
            restoredEntries++;
          } else {
            skipped++;
          }
        } else {
          skipped++;
        }
      }
      await _restoreStep('entries');

      for (final item in plans) {
        lease.checkCurrent();
        if (item is Map && item['id'] is String) {
          final trackerId = item['trackerId'] ?? item['categoryId'];
          if (trackerId is String) {
            if (backupErased.contains(item['id']) ||
                backupErased.contains(trackerId) ||
                isPermanentlyErased(
                  item['id'] as String,
                  trackerId: trackerId,
                )) {
              skipped++;
              continue;
            }
            await writeTrackerPlan(
              item['id'] as String,
              Map<String, dynamic>.from(item),
            );
            restoredPlans++;
          } else {
            skipped++;
          }
        } else {
          skipped++;
        }
      }
      await _restoreStep('plans');

      for (final item in tombstones) {
        lease.checkCurrent();
        // Counted on what was actually written: writeTombstoneRaw rejects a
        // malformed record, and reporting it as restored made the success log
        // over-report. R2 round-2 finding R6.
        if (item is Map &&
            await writeTombstoneRaw(Map<String, dynamic>.from(item))) {
          restoredTombstones++;
        } else {
          skipped++;
        }
      }

      // Same rule for the journal, which is replaced wholesale rather than
      // cleared per-box: only a section that could actually be read replaces
      // what is already there.
      await _restoreStep('tombstones');
      if (data['journal'] is List || restoredJournal.isNotEmpty) {
        lease.checkCurrent();
        await writeJournalEntries(restoredJournal, scope: scope);
      }
      await _restoreStep('journal');

      final schemaVersion = _parseInt(meta['schemaVersion']);
      if (schemaVersion != null) {
        lease.checkCurrent();
        await writeSchemaVersion(schemaVersion);
      }
    } on HiveRestoreSimulatedCrash {
      rethrow; // Test-only: the process "died"; the intent stays on disk.
    } catch (error, stack) {
      // Clear/apply failed part-way (IO error, disk full, cancellation).
      // Roll back to the exact pre-restore content unless an erasure is
      // running (it removes everything anyway; never resurrect). If the
      // rollback itself fails, the intent stays for recoverInterruptedRestore.
      if (!BackupLifecycle.isWiping) {
        try {
          await _rollbackRestore(scope, snapshot);
          await intentBox.delete(scope);
          await intentBox.flush();
        } catch (_) {}
      }
      await _logHealth('error', 'backup_restore_rolled_back');
      Error.throwWithStackTrace(error, stack);
    }
    await intentBox.delete(scope);
    await intentBox.flush();

    lease.checkCurrent();
    await selfCheckAndLog();
    lease.checkCurrent();
    await _logHealth(
      'info',
      'backup_restore_success',
      data: {
        'categories': restoredCategories,
        'entries': restoredEntries,
        'plans': restoredPlans,
        'journal': restoredJournal.length,
        'tombstones': restoredTombstones,
        'skipped': skipped,
      },
    );
  }, operation: operation);

  /// Boxes whose keys are prefixed by [ScopeService.currentScope()] — a
  /// single box can hold MULTIPLE scopes' data (e.g. guest-mode entries
  /// alongside a later-logged-in user's), so wiping "my data" means
  /// deleting only my scope's keys, never the whole box. Found 2026-08-19
  /// (LIFEOS-P0-03) by checking every box HiveService owns for
  /// ScopeService usage — [clearAllUserData] previously only knew about
  /// the first five; the other four (_aiContextBox/_weeklyInsightsBox/
  /// _dailyLogEntriesBox/_healthInventoryBox) are ALSO scoped but were
  /// never cleared, meaning a user's AI-summary cache, weekly insights,
  /// daily log entries, and health inventory all survived "delete my
  /// data" untouched.
  static const Set<String> _scopedBoxNames = {
    _categoriesBoxName,
    _entriesBoxName,
    _plansBoxName,
    _tombstonesBoxName,
    _lifestyleBoxName,
    _aiContextBoxName,
    _weeklyInsightsBoxName,
    _dailyLogEntriesBoxName,
    _healthInventoryBoxName,
    _healthDailyEntriesBoxName, // LIFE-246: '<scope>::<dateKey|id>'
    // Keyed '<scope>::current' (see readUserIdentity), so wholesale deletion
    // destroyed the guest scope's and every other user's identity along with
    // this one. R2 finding F7, 2026-08-19.
    _userIdentityBoxName,
  };

  /// [_scopedBoxNames] için herkese açık görünüm (tam dışa aktarım süzgeci).
  static const Set<String> scopeKeyedBoxNames = _scopedBoxNames;

  /// LIFE-245: hesaba bağlı (`<scope>::...`) ama [_scopedBoxNames]'e
  /// KATILMAYAN kutular: hesap silme yalnız kendi anahtarlarını siler,
  /// [clearAllUserData] eskisi gibi kutuyu TOPLUCA siler.
  static const Set<String> accountScopedPersonalBoxNames = {
    UserProfileStore.boxName,
    _streakDayStatusesBoxName,
    _streakUserStatusBoxName,
  };

  /// Dışa aktarımın `<scope>::` anahtarıyla süzdüğü tüm hesap kapsamlı kutular.
  static const Set<String> allAccountScopedBoxNames = {
    ..._scopedBoxNames,
    ...accountScopedPersonalBoxNames,
  };

  /// Eski/misafir profil, seri, sağlık → çağrı anındaki hesap (LIFE-245/6/7).
  static Future<void> adoptLegacyProfileAndStreakForCurrentScope() async {
    final scope = _scope();
    await ProfileStreakAdoption.run(
      scope: scope,
      ready: _initialized,
      readMeta: readAppMeta,
      writeMeta: writeAppMeta,
      streakBoxes: () => [
        Hive.box<Map>(_streakDayStatusesBoxName),
        Hive.box<Map>(_streakUserStatusBoxName),
      ],
      notify: _notifyDataChanged,
    );
    await HealthEntryStore.adopt(
      scope: scope,
      ready: _initialized,
      readMeta: readAppMeta,
      writeMeta: writeAppMeta,
      box: () => _healthBox,
      notify: _notifyDataChanged,
    );
    await JournalStore.adopt(
      scope: scope,
      ready: _initialized,
      readMeta: readAppMeta,
      writeMeta: writeAppMeta,
      box: () => Hive.box<dynamic>(_mainBoxName),
      notify: _notifyDataChanged,
    );
  }

  /// lifeos-02 account-only purge: deletes ONLY [scope]'s keys from the
  /// per-scope boxes and its app-meta scope slice, then compacts every box it
  /// changed so the deleted rows do not linger in the append-only box file.
  /// Other scopes, the guest area, unscoped legacy rows and every
  /// device-global box are left untouched — unlike [clearAllUserData], which
  /// assumes one scope per device and deletes device-global boxes wholesale.
  /// Returns how many keys were deleted; throws [HiveWipeIncomplete] if any
  /// of [scope]'s keys survived.
  static Future<int> clearScopeData(String scope) async {
    final progress = _HiveWipeProgress();
    var deleted = 0;
    for (final boxName in _scopedBoxNames) {
      await progress.attempt(() async {
        final box = Hive.box<Map>(boxName);
        final keys = _scopedKeys(box, scope).toList();
        for (final key in keys) {
          await box.delete(key);
          deleted++;
        }
        if (_scopedKeys(box, scope).isNotEmpty) {
          throw const HiveWipeIncomplete(1);
        }
        if (keys.isNotEmpty) await _compactSafely(box, progress);
      });
    }
    // LIFE-245: profil ve seri kutuları hesaba bağlı; yalnız bu hesabın
    // anahtarları (kapsamsız/başka hesap kalır).
    await progress.attempt(
      () async => deleted += await UserProfileStore.deleteScope(scope),
    );
    // Kutu ne açık ne diskte ise atlanır; diskte varsa ŞİFRELİ açıcıyla
    // açılıp silinir (anahtarsız/kurtarmalı düz açma kutuyu kırpabilir).
    Future<void> purgeStreak(String box) async {
      if (!Hive.isBoxOpen(box) && !await Hive.boxExists(box)) return;
      final b = await PersonalBoxes.open(box);
      deleted += await ScopeKeyMove.deleteScope(b, scope);
    }

    await progress.attempt(() => purgeStreak(_streakDayStatusesBoxName));
    await progress.attempt(() => purgeStreak(_streakUserStatusBoxName));
    await progress.attempt(
      () async => deleted += await TodayFocusBox.clearScope(scope),
    );
    await progress.attempt(
      () async => deleted += await JournalStore.deleteScope(
        Hive.box<dynamic>(_mainBoxName),
        scope,
      ),
    );
    await progress.attempt(() async {
      final meta = readAppMeta() ?? {};
      final rawScopes = meta['scopes'];
      if (rawScopes is! Map || !rawScopes.containsKey(scope)) return;
      final scopes = Map<String, dynamic>.from(rawScopes)..remove(scope);
      await writeAppMeta({...meta, 'scopes': scopes});
      deleted++;
    });
    // LIFE-DEL-01: `secure_settings` is device-global (not in
    // [_scopedBoxNames]) but holds ONE scope-keyed user-data key: the chat's
    // pending notes (plain text the user typed). Only this scope's key and the
    // pre-UI-09a unscoped legacy key are removed; every other key in the box
    // (persona, integrity journal, on-device-LLM opt-in, health-connect flag)
    // is a device/installation setting and stays.
    await progress.attempt(() async {
      if (!Hive.isBoxOpen(_secureSettingsBoxName)) {
        // Closed is only safe when nothing is on disk: an unreadable box
        // (corruption, cipher mismatch) may still hold the notes.
        final dir = _hiveDirPath;
        if (dir != null &&
            File('$dir/$_secureSettingsBoxName.hive').existsSync()) {
          throw const HiveWipeIncomplete(1);
        }
        return;
      }
      final box = _secureSettingsBox;
      final keys = [chatPendingNotesKeyFor(scope), chatPendingNotesBaseKey];
      var removed = 0;
      for (final key in keys) {
        if (!box.containsKey(key)) continue;
        await box.delete(key);
        removed++;
      }
      if (keys.any(box.containsKey)) throw const HiveWipeIncomplete(1);
      if (removed > 0) await _compactSafely(box, progress);
      deleted += removed;
    });
    await progress.attempt(() async {
      if (!Hive.isBoxOpen(restoreIntentBoxName)) return;
      final box = Hive.box<Map>(restoreIntentBoxName);
      if (!box.containsKey(scope)) return;
      await box.delete(scope);
      await box.compact();
      deleted++;
    });
    if (progress.failures != 0) throw HiveWipeIncomplete(progress.failures);
    _notifyDataChanged();
    return deleted;
  }

  /// Deletes ALL of the current scope's data — every Hive box, not just a
  /// hand-picked subset. Two complementary passes:
  ///  1. [_scopedBoxNames]: per-key deletion (only THIS scope's keys —
  ///     these boxes can hold other scopes' data too).
  ///  2. Every other box any feature has ever opened via
  ///     [EncryptedBoxOpener] (registry-driven, so new features are
  ///     covered automatically — see [EncryptedBoxOpener.registeredBoxNames]
  ///     doc comment for why this replaces a hand-maintained list) plus
  ///     [_onboardingBox], the one HiveService-owned box that's neither
  ///     scoped nor EncryptedBoxOpener-registered. These are wholesale-
  ///     deleted: single-scope-per-device today, so nothing else's data
  ///     is ever at risk from clearing them entirely.
  static Future<void> clearAllUserData() async {
    final progress = _HiveWipeProgress();
    final scope = _scope();
    for (final boxName in _scopedBoxNames) {
      await progress.attempt(() async {
        final box = Hive.box<Map>(boxName);
        // Snapshotted: box.keys is a LIVE view over the keystore, and delete()
        // inside the loop mutates it. Safe with the current skip-list at the
        // sizes measured (400 keys), but iterating a collection while mutating
        // it is not a property worth depending on.
        for (final key in _scopedKeys(box, scope).toList()) {
          await box.delete(key);
        }
        // Per-key deletion only reaches '<scope>::' keys, so a row written
        // without a scope prefix would survive every wipe forever. No code path
        // writes one today and _migrateUnscopedToGuest() covers 5 of these 10
        // boxes, so the invariant that makes this pass complete is unenforced —
        // enforce it here instead of trusting it. R2 round-2 finding R3.
        for (final key in box.keys.toList()) {
          if (!key.toString().contains('::')) {
            await box.delete(key);
          }
        }
        // A Hive box file is an append-only log: delete() APPENDS a deletion
        // record and leaves the original bytes in place. Without compaction the
        // wiped rows are still readable with a hex editor — and two of these
        // boxes (app_meta, lifeos_categories) are not in _sensitiveBoxNames, so
        // that residue is plaintext. For a privacy wipe "the getter returns
        // null" is not the bar.
        if (_scopedKeys(box, scope).isNotEmpty ||
            box.keys.any((key) => !key.toString().contains('::'))) {
          throw const HiveWipeIncomplete(1);
        }
        await _compactSafely(box, progress);
      });
      // These boxes are cleared per key, never deleted, so they never reach
      // _deleteBoxFromDiskSafely — their sidecars are only cleaned as a side
      // effect of compact(), which returns early when nothing was deleted. A
      // stale sidecar here is destroyed at the next open by Hive's own
      // cleanup, so this is belt-and-braces rather than a live fix.
      await _deleteCompactionSidecar(boxName, progress);
    }

    await progress.attempt(() async {
      await _onboardingBox.clear();
      if (_onboardingBox.isNotEmpty) throw const HiveWipeIncomplete(1);
      await _compactSafely(_onboardingBox, progress);
    });
    await _deleteCompactionSidecar(_onboardingBoxName, progress);

    // Union of two INDEPENDENT sources, because neither alone is complete:
    //  - the EncryptedBoxOpener registry sees boxes features opened through
    //    it, but structurally CANNOT see boxes HiveService opened itself
    //    (open() short-circuits on `isBoxOpen` before it registers);
    //  - the disk scan sees every box that actually exists, including ones
    //    written by a version of the app that no longer opens them.
    // Measured 2026-08-19: registry-only missed streak_day_statuses,
    // streak_user_status, lifeos_events and lifeos_snapshots in production.
    final wipeTargets = <String>{};
    await progress.attempt(() async {
      wipeTargets.addAll(await EncryptedBoxOpener.registeredBoxNames());
    });
    await progress.attempt(() async {
      wipeTargets.addAll(_boxNamesOnDisk());
    });
    for (final name in wipeTargets) {
      if (_scopedBoxNames.contains(name)) continue;
      if (_wipeExcludedBoxNames.contains(name)) continue;
      await _deleteBoxFromDiskSafely(name, progress);
    }

    // The registry survives a wipe. Reset pending migration phases only after
    // every file/compaction-sidecar deletion succeeded; reopening a missing
    // source in an ordinary interrupted migration must still fail closed.
    if (progress.failures == 0) {
      await progress.attempt(
        () => EncryptedBoxOpener.completeWipe(
          wipeTargets.where(
            (name) =>
                !_scopedBoxNames.contains(name) &&
                !_wipeExcludedBoxNames.contains(name),
          ),
        ),
      );
    }

    // Deleting a box from disk CLOSES it. Without reopening, the app is left
    // holding closed boxes and the next write anywhere throws
    // "HiveError: Box not found" — reachable in production because init()
    // returns early when _initialized is true, so nothing reopens them: delete
    // the account, land back on onboarding, write anything, crash. Found
    // 2026-08-19 by restoring a backup onto a wiped device in a test.
    //
    // Attempt independent cleanup even when a file failed. The final receipt
    // must still report that failure; continuing is not equivalent to success.
    await progress.attempt(() async {
      await _openV2Boxes();
    });
    await progress.attempt(() async {
      await _openAllBoxes();
    });

    // Inside best-effort handling for the same reason the reopen is: this is
    // the tail of the wipe, and anything that escapes here skips the caller's
    // remaining steps — key resets, widget and notification clears, the guest
    // scope pass and the receipt. R2 round-2 finding R2, 2026-08-19.
    await progress.attempt(() => _wipeAppMetaForCurrentScope(progress));
    _notifyDataChanged();
    if (progress.failures != 0) throw HiveWipeIncomplete(progress.failures);
  }

  /// app_meta keys that survive a wipe. An ALLOWLIST on purpose: a key added
  /// later is user data until someone argues otherwise, and the safe default
  /// for a privacy wipe is deletion.
  ///
  /// Both entries describe the INSTALLATION, not the person. Dropping the
  /// schema version would make the next launch believe it is at version 0 and
  /// re-run migrations against already-migrated storage.
  static const Set<String> _appMetaKeysSurvivingWipe = {
    'schemaVersion',
    'migrationVersion',
    // LIFEOS-P0-05 (R2 review): the one-shot legacy-entitlement adoption
    // marker. It describes the INSTALL — "the flat app_meta entitlement has
    // already been moved into a scope" — and that stays true after a wipe.
    // Dropping it re-arms the exact threat the one-shot exists to stop: a
    // restore from an old backup re-introduces the legacy keys, and whichever
    // account signs in next adopts them.
    'entitlementScopeAdopted',
    'entitlementAdoptedBy',
    // LIFE-245/246/247/249: profil/seri/sağlık/günlük sahiplenme işaretleri.
    ...GuestDataClaim.installMetaKeys,
    ...JournalStore.metaFlagKeys,
  };

  /// Clears this scope's app_meta slice AND every unscoped key that is not in
  /// [_appMetaKeysSurvivingWipe].
  ///
  /// The previous `writeScopedMeta({})` only ever emptied
  /// meta['scopes'][scope]. Everything at the top level survived — including
  /// `userProfile`, which holds the user's blood type and chronic conditions
  /// (see writeUserProfile), in a box that is not encrypted at rest. Found by
  /// independent review 2026-08-19 (R2 finding F1).
  static Future<void> _wipeAppMetaForCurrentScope(
    _HiveWipeProgress progress,
  ) async {
    final meta = readAppMeta() ?? {};
    // Type-checked rather than cast: a corrupt or hand-edited app_meta with a
    // non-Map under 'scopes' would otherwise throw a _TypeError out of the
    // wipe. Nothing writes one today, which is exactly why an unguarded cast
    // here is the kind of thing that only fails in the field.
    final rawScopes = meta['scopes'];
    final scopes = rawScopes is Map
        ? Map<String, dynamic>.from(rawScopes)
        : <String, dynamic>{};
    scopes.remove(_scope());

    final kept = <String, dynamic>{
      for (final key in _appMetaKeysSurvivingWipe)
        if (meta.containsKey(key)) key: meta[key],
      if (scopes.isNotEmpty) 'scopes': scopes,
    };
    await writeAppMeta(kept);
    final readback = readAppMeta() ?? {};
    final remainingScopes = readback['scopes'];
    if ((remainingScopes is Map && remainingScopes.containsKey(_scope())) ||
        readback.keys.any(
          (key) => key != 'scopes' && !_appMetaKeysSurvivingWipe.contains(key),
        )) {
      throw const HiveWipeIncomplete(1);
    }
    await _compactSafely(_metaBox, progress);
    await _deleteCompactionSidecar(_metaBoxName, progress);
  }

  /// Compaction is best-effort for the same reason deletion is: one box's
  /// failure must not abort the rest of the wipe.
  static Future<void> _compactSafely(Box box, _HiveWipeProgress progress) =>
      progress.attempt(box.compact);

  /// The scoped-box set, for tests that need to build a Hive world matching
  /// what this class expects to be open.
  ///
  /// Exposed because two test harnesses had hand-copied this list with a
  /// "mirrors HiveService's private _scopedBoxNames" comment, and adding a
  /// box here silently broke both. A duplicated list is the same failure mode
  /// this whole area keeps hitting; deriving it is the fix.
  @visibleForTesting
  static Set<String> get scopedBoxNamesForTesting => _scopedBoxNames;

  /// Boxes the wholesale disk pass must NOT delete, each for a stated reason.
  /// Anything not listed here is user data and gets deleted.
  static const Set<String> _wipeExcludedBoxNames = {
    // Holds EVERY scope's metadata under one 'scopes' map, so deleting the
    // file would destroy other users' metadata. This scope's slice is cleared
    // by the writeScopedMeta({}) call at the end of clearAllUserData.
    _metaBoxName,
    // Already emptied wholesale by _onboardingBox.clear() above.
    _onboardingBoxName,
    // NOT user data — bookkeeping whose loss is destructive. Deleting the
    // marker re-arms _migrateUnencryptedBoxes on the next cold start, and
    // that pass opens all 23 sensitive boxes; anything written between the
    // wipe and that restart would be destroyed by it.
    'hive_encryption_migration',
    // The ledger EncryptedBoxOpener exists to keep. Losing it means the next
    // plain open of a SURVIVING encrypted box destroys that box — the exact
    // scenario that class was written to prevent.
    'box_cipher_registry',
  };

  /// Best-effort delete: one box's failure (e.g. an unreadable/corrupted
  /// file) must not abort clearing every OTHER box in the same wipe.
  /// Deliberately does NOT try to reference/close the box itself first —
  /// boxes here were opened by many different callers with many different
  /// generic types (`Box<Map>`, `Box<String>`, ...), and asking Hive for a
  /// mismatched type on an already-open box throws. `deleteBoxFromDisk`
  /// closes an open box internally regardless of its type, so this stays
  /// type-agnostic by construction.
  static Future<void> _deleteBoxFromDiskSafely(
    String name,
    _HiveWipeProgress progress,
  ) async {
    await progress.attempt(() => Hive.deleteBoxFromDisk(name));
    // deleteBoxFromDisk branches on whether the box is OPEN. During a wipe
    // every box is open, so it takes the path that deletes ONLY the .hive and
    // leaves the .hivec compaction sidecar behind. On the next open Hive sees
    // no .hive but a .hivec, logs "Restoring compacted file." and RENAMES the
    // sidecar into place — so the deleted rows come back LIVE through the
    // normal API, not merely as bytes on disk. The post-wipe reopen triggers
    // that inside this very wipe, and the compaction pass above opens the
    // window for it. R2 round-2 finding R1, 2026-08-19.
    //
    // Stays filesystem-level, so this helper still never has to know a box's
    // generic type — the reason it does not close the box itself.
    await _deleteCompactionSidecar(name, progress);
    await progress.attempt(() async {
      final dir = _hiveDirPath;
      if (dir != null &&
          await FileSystemEntity.type('$dir/$name.hive', followLinks: false) !=
              FileSystemEntityType.notFound) {
        throw const HiveWipeIncomplete(1);
      }
    });
  }

  /// Removes an orphaned `<name>.hivec`.
  ///
  /// Deliberately NOT the `.lock`: Hive deletes that itself on both branches
  /// of deleteBoxFromDisk, so removing it here is a no-op in the happy path,
  /// and in the unhappy one (deleteBoxFromDisk threw and left the box open)
  /// it makes that box's eventual close() throw PathNotFoundException.
  static Future<void> _deleteCompactionSidecar(
    String name,
    _HiveWipeProgress progress,
  ) async {
    final dir = _hiveDirPath;
    if (dir == null) return;
    await progress.attempt(() async {
      final f = File('$dir/$name.hivec');
      if (f.existsSync()) await f.delete();
      if (await FileSystemEntity.type(f.path, followLinks: false) !=
          FileSystemEntityType.notFound) {
        throw const HiveWipeIncomplete(1);
      }
    });
  }

  static Future<void> selfCheckAndLog() async {
    final trackerCount = readTrackers().length;
    final entryCount = readTrackerEntries().length;
    final planCount = readTrackerPlans().length;
    final journalCount = readJournalEntriesRaw().length;
    final trackerIds = readTrackers()
        .map((e) => e['id'])
        .whereType<String>()
        .toSet();
    final entries = readTrackerEntries();
    int missingTracker = 0;
    for (final entry in entries) {
      final trackerId = entry['trackerId'] ?? entry['categoryId'];
      if (trackerId is String && !trackerIds.contains(trackerId)) {
        missingTracker++;
      }
    }
    await _logHealth(
      'info',
      'backup_self_check',
      data: {
        'categories': trackerCount,
        'entries': entryCount,
        'plans': planCount,
        'journal': journalCount,
        'missingTrackerRefs': missingTracker,
      },
    );
  }

  static List<dynamic> _readList(Object? value) {
    return value is List ? value : const [];
  }

  static int? _parseInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static int _countInvalidRecords(
    List<dynamic> categories,
    List<dynamic> entries,
    List<dynamic> plans,
    List<dynamic> journal,
    List<dynamic> notes,
  ) {
    int invalid = 0;
    for (final item in categories) {
      if (item is! Map || item['id'] is! String) invalid++;
    }
    for (final item in entries) {
      if (item is! Map || item['id'] is! String) {
        invalid++;
        continue;
      }
      final trackerId = item['trackerId'] ?? item['categoryId'];
      if (trackerId is! String) invalid++;
    }
    for (final item in plans) {
      if (item is! Map || item['id'] is! String) {
        invalid++;
        continue;
      }
      final trackerId = item['trackerId'] ?? item['categoryId'];
      if (trackerId is! String) invalid++;
    }
    for (final item in journal) {
      if (item is! Map ||
          item['date'] is! String ||
          DateTime.tryParse(item['date'] as String) == null) {
        invalid++;
      }
    }
    // Legacy 'notes' bölümü (eski yedekler) — restore'da journal'a çevrilir.
    for (final item in notes) {
      if (item is! Map || item['note'] == null) invalid++;
    }
    return invalid;
  }

  /// Test seam: redirects backup file writes away from the developer's real
  /// `~/Documents`. Plain backup files are no longer written (LIFE-142 PR3);
  /// the seam stays so legacy-file tests keep pointing at a temp folder
  /// instead of the home directory ("user data must not reach test
  /// artifacts", roadmap §8).
  @visibleForTesting
  static String? debugBackupExportDirectory;

  /// Exercises the real platform branch without overriding its destination.
  @visibleForTesting
  static String? debugBackupOperatingSystem;

  /// Keeps macOS fallback tests inside their own fixture directory.
  @visibleForTesting
  static String? debugBackupHomeDirectory;

  static bool get _usesMobileBackupPath {
    if (debugBackupExportDirectory != null) return false;
    final os = debugBackupOperatingSystem ?? Platform.operatingSystem;
    return os == 'ios' || os == 'android';
  }

  static String? _managedBackupRelativePath(String path) {
    if (!p.posix.isAbsolute(path) || p.posix.normalize(path) != path) {
      return null;
    }
    final parts = p.posix.split(path);
    if (parts.length < 4 ||
        parts.where((part) => part == 'lifeos_backups').length != 1 ||
        parts[parts.length - 3] != 'lifeos_backups' ||
        !RegExp(r'^export_[A-Za-z0-9_-]+$').hasMatch(parts[parts.length - 2]) ||
        !RegExp(
          r'^lifeos_backup_[0-9]{8}_[0-9]{6}\.json$',
        ).hasMatch(parts.last)) {
      return null;
    }
    return p.posix.joinAll(parts.sublist(parts.length - 3));
  }

  /// Only the app's exact mobile export layout can survive a container move.
  /// Explicit external imports and macOS user-owned exports are not relocated.
  static bool canResolveBackupHistoryPath(String path) =>
      _usesMobileBackupPath && _managedBackupRelativePath(path) != null;

  static Future<String> resolveBackupHistoryPath(
    String path, {
    required BackupOperation operation,
  }) async {
    operation.checkCurrent();
    if (!_usesMobileBackupPath) return path;
    final relative = _managedBackupRelativePath(path);
    if (relative == null) return path;
    final documents = await getApplicationDocumentsDirectory();
    operation.checkCurrent();
    final candidate = p.join(documents.path, relative);
    // No basename search, metadata rewrite, or following links out of the
    // managed root. A missing exact file leaves the historical path intact.
    final components = [
      BackupLifecycle.managedDirectory(documents).path,
      p.dirname(candidate),
      candidate,
    ];
    for (var index = 0; index < components.length; index++) {
      final type = await FileSystemEntity.type(
        components[index],
        followLinks: false,
      );
      operation.checkCurrent();
      if (type == FileSystemEntityType.link) {
        throw FileSystemException(
          'Managed backup path is a link',
          components[index],
        );
      }
      final expected = index == components.length - 1
          ? FileSystemEntityType.file
          : FileSystemEntityType.directory;
      if (type != expected) return path;
    }
    return candidate;
  }

  static Future<void> _logHealth(
    String level,
    String message, {
    Map<String, dynamic>? data,
  }) async {
    await appendLog({
      'level': level,
      'tag': 'backup',
      'message': message,
      'timestamp': DateTime.now().toIso8601String(),
      'data': ?data,
    });
  }

  static Future<void> clearLogs() async {
    final box = _appHealthLogsBox;
    if (box == null) return;
    try {
      await box.delete(_appHealthLogsKey);
    } catch (error, stackTrace) {
      debugPrint('Failed to clear app health logs: $error');
      debugPrint(stackTrace.toString());
    }
  }

  static List<Map<String, dynamic>> _readAppHealthLogs(Box<dynamic> box) {
    final raw = box.get(_appHealthLogsKey);
    if (raw is List) {
      final out = <Map<String, dynamic>>[];
      for (final item in raw) {
        if (item is Map) {
          out.add(Map<String, dynamic>.from(item));
        }
      }
      return out;
    }
    return [];
  }

  static List<Map<String, dynamic>> readSyncLogs() {
    final meta = readScopedMeta();
    final logs = meta['syncLogs'];
    if (logs is List) {
      return logs.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return const [];
  }

  static Future<void> clearLocalCache() async {
    final scope = _scope();
    for (final key in _scopedKeys(_categoriesBox, scope)) {
      await _categoriesBox.delete(key);
    }
    for (final key in _scopedKeys(_entriesBox, scope)) {
      await _entriesBox.delete(key);
    }
    for (final key in _scopedKeys(_plansBox, scope)) {
      await _plansBox.delete(key);
    }
    for (final key in _scopedKeys(_tombstonesBox, scope)) {
      if (_tombstonesBox.get(key)?['permanent'] == true) continue;
      await _tombstonesBox.delete(key);
    }
    _notifyDataChanged();
  }

  static Future<void> appendSyncLog(Map<String, dynamic> log) async {
    final meta = readScopedMeta();
    final logs = <Map<String, dynamic>>[];
    final existing = meta['syncLogs'];
    if (existing is List) {
      for (final item in existing) {
        if (item is Map) logs.add(Map<String, dynamic>.from(item));
      }
    }
    logs.insert(0, log);
    if (logs.length > 50) logs.removeRange(50, logs.length);
    await writeScopedMeta({...meta, 'syncLogs': logs});
  }

  // ── Module-specific entry accessors (for cross-domain analytics) ──
  static List<Map<String, dynamic>> readRecentHealthEntries(int days) {
    try {
      return HealthEntryStore.recent(_healthBox, _scope(), days);
    } catch (_) {
      return [];
    }
  }

  /// A/1: only the current finance owner's rows (legacy unclaimed and other
  /// owners' rows never count). Note: finance rows serialize `date`, not
  /// `dateKey`; that pre-existing contract gap is unchanged here.
  static List<Map<String, dynamic>> readRecentFinanceEntries(int days) {
    try {
      final owner = FinanceOwner.tryCapture();
      if (owner == null) return [];
      final ownerRef = owner.ref;
      final box = Hive.box<Map>(_financeDailyEntriesBoxName);
      final cutoff = DateTime.now().subtract(Duration(days: days));
      final cutoffStr = cutoff.toIso8601String().split('T')[0];
      return box.values
          .where((v) => FinanceOwnerEnvelope.owns(v, ownerRef))
          .map((v) => Map<String, dynamic>.from(v))
          .where(
            (e) => (e['dateKey'] as String? ?? '').compareTo(cutoffStr) >= 0,
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  static List<Map<String, dynamic>> readRecentEducationEntries(int days) {
    try {
      final box = Hive.box<Map>(_educationDailyProgressBoxName);
      final cutoff = DateTime.now().subtract(Duration(days: days));
      final cutoffStr = cutoff.toIso8601String().split('T')[0];
      return box.values
          .map((v) => Map<String, dynamic>.from(v))
          .where(
            (e) => (e['dateKey'] as String? ?? '').compareTo(cutoffStr) >= 0,
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Map<String, dynamic>? readHealthEntry(String dateKey) {
    try {
      return HealthEntryStore.get(_healthBox, _scope(), dateKey);
    } catch (_) {
      return null;
    }
  }

  static Future<void> writeHealthEntry(
    String dateKey,
    Map<String, dynamic> data, {
    String? scope,
  }) async {
    try {
      await _healthBox.put(_scopedKey(scope ?? _scope(), dateKey), data);
      _notifyDataChanged();
    } catch (_) {}
  }

  // ── Recovery-Aware Streak Status ──

  /// Read all day statuses (dateKey -> status string).
  /// Returns a map of dateKey -> UserStatus for days with declared statuses.
  static Map<String, dynamic> readStreakDayStatuses() {
    try {
      final box = Hive.box<Map>(_streakDayStatusesBoxName);
      final result = <String, dynamic>{};
      // LIFE-245: yalnız geçerli hesabın `<scope>::<dateKey>` kayıtları.
      for (final key in _scopedKeys(box, _scope())) {
        final value = box.get(key);
        if (value != null) {
          result[_stripScope(key.toString())] =
              value['status'] as String? ?? 'active';
        }
      }
      return result;
    } catch (_) {
      return {};
    }
  }

  /// Write a streak day status for a specific date.
  static Future<void> writeStreakDayStatus(
    String dateKey,
    dynamic status,
  ) async {
    try {
      final box = Hive.box<Map>(_streakDayStatusesBoxName);
      await box.put(_scopedKey(_scope(), dateKey), {
        'status': status.toString().split('.').last,
      });
      _notifyDataChanged();
    } catch (_) {}
  }

  /// Remove a streak day status for a specific date.
  static Future<void> removeStreakDayStatus(String dateKey) async {
    try {
      final box = Hive.box<Map>(_streakDayStatusesBoxName);
      await box.delete(_scopedKey(_scope(), dateKey));
      _notifyDataChanged();
    } catch (_) {}
  }

  /// Read the current user status (active, resting, sick, injured).
  static dynamic readCurrentUserStatus() {
    try {
      final box = Hive.box<Map>(_streakUserStatusBoxName);
      final value = box.get(_scopedKey(_scope(), 'current'));
      if (value == null) return null;
      final statusStr = value['status'] as String? ?? 'active';
      return statusStr;
    } catch (_) {
      return null;
    }
  }

  /// Write the current user status.
  static Future<void> writeCurrentUserStatus(dynamic status) async {
    try {
      final box = Hive.box<Map>(_streakUserStatusBoxName);
      await box.put(_scopedKey(_scope(), 'current'), {
        'status': status.toString().split('.').last,
      });
      _notifyDataChanged();
    } catch (_) {}
  }

  static Map<String, Map<String, dynamic>> exportAll() {
    final out = <String, Map<String, dynamic>>{};
    out['trackers'] = {
      for (final k in _categoriesBox.keys)
        k.toString(): Map<String, dynamic>.from(_categoriesBox.get(k) as Map),
    };
    out['tracker_entries'] = {
      for (final k in _entriesBox.keys)
        k.toString(): Map<String, dynamic>.from(_entriesBox.get(k) as Map),
    };
    out['tracker_plans'] = {
      for (final k in _plansBox.keys)
        k.toString(): Map<String, dynamic>.from(_plansBox.get(k) as Map),
    };
    // v2 L-089: 'daily_notes' bölümü kaldırıldı — legacy kutu söküldü,
    // günlük ana kutudaki `journal_entries` listesinde yaşıyor.
    out['tombstones'] = {
      for (final k in _tombstonesBox.keys)
        k.toString(): Map<String, dynamic>.from(_tombstonesBox.get(k) as Map),
    };
    out['app_meta'] = {
      for (final k in _metaBox.keys)
        k.toString(): Map<String, dynamic>.from(_metaBox.get(k) as Map),
    };
    return out;
  }
}

/// Test-only marker for a process death between restore steps: the restore
/// stops without its in-process rollback, leaving the durable intent.
@visibleForTesting
final class HiveRestoreSimulatedCrash extends Error {}
