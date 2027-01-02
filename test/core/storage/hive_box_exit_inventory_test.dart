// YENİ-10 Evre 1 çıkış ölçütü: "uygulamanın açtığı HER Hive kutusu şifreli".
//
// 1) Eşitlik sözleşmesi: `lib/` içindeki kutu adları (sabit tanımları ve
//    `openBox('ad')` sabit adları) bu dosyadaki envanterle BİREBİR aynıdır.
//    Yeni bir kutu eklenip buraya yazılmazsa test düşer.
// 2) Her şifreli kutu için: bilinen düz işaret yazılır, kapatılır; ham
//    baytlarda işaret YOK ve anahtarsız/düz açma 0 başarı.
// 3) Her istisna gerekçesiyle durur; `app_meta` içinde kişisel alan kalmadığı
//    ham bayt testiyle gösterilir.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/legacy_plain_migration.dart';
import 'package:lifeos/core/storage/personal_boxes.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/storage/resync_backup_store.dart';
import 'package:lifeos/core/storage/today_focus_box.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';

/// Şifreli kutular (`HiveService._sensitiveBoxNames` ya da
/// `EncryptedBoxOpener` defteri).
const Set<String> _encryptedBoxes = {
  'ai_feedback',
  'app_meta_personal',
  'ai_memory_facts',
  'ai_summary_cache',
  'app_health_logs',
  'bloodwork_entries',
  'brain_hidden_insights',
  'conflict_audits',
  'daily_log_entries',
  'daily_summaries',
  'education_daily_completion',
  'education_daily_progress',
  'education_plans',
  'education_routine_templates',
  'education_settings',
  'education_task_entities',
  'education_tasks',
  'education_trackers',
  'finance_bridge_journal',
  'finance_daily_entries',
  'finance_portfolio_assets',
  'finance_portfolio_snapshots',
  'finance_prefs',
  'finance_rules',
  'health_baselines_rolling',
  'health_daily_entries',
  'health_inventory',
  'health_v2_cache',
  'l3_capture_events',
  'nutrition_meal_entries',
  'nutrition_daily_goals',
  'life_habit_logs',
  'life_habits',
  'lifecenter_alignment_snapshots',
  'lifecenter_entries',
  'lifeos',
  'lifeos_categories',
  'lifeos_category_entries',
  'lifeos_category_plans',
  'lifeos_daily',
  'lifeos_lifestyle',
  'lifeos_tombstones',
  'onboarding_flags',
  'quarterly_plans',
  'restore_intent_v1',
  'resync_backups',
  'secure_settings',
  'streak_day_statuses',
  'streak_user_status',
  'today_focus',
  'user_identity',
  'user_profile',
  'vehicles_data',
  'weekly_insights',
};

/// Şifresiz kalan kutular ve gerekçeleri (kişisel alan taşımayanlar).
const Map<String, String> _plainExceptions = {
  'app_meta':
      'Ham sağlık/tıbbi/finans değeri YOK: profil dilim 1\'de, yeniden '
      'eşitleme yedeği dilim 4\'te, `todayFocusAreas` dilim 5\'te şifreli '
      'kutulara, hatırlatıcı/PERMA/SWLS/OKR/alışkanlık anahtarları dilim '
      '6\'da, sağlayıcı kimlik bilgisi defteri (`providerCredentialDenied`, '
      '`providerCredentialAccountBinding`) dilim 7a\'da, su hedefi/hatırlatma, '
      'sağlık eşitleme zamanı, inceleme istemi sayaçları, yerel yapay zekâ '
      'rızası ve geliştirici kancası (`debugPremiumOverride`) dilim 7b\'de '
      '`app_meta_personal` kutusuna taşındı (test 3a; yazıcıların hepsi '
      '`PersonalMetaBox`). `e2eAuthUser` yalnız `kE2E` derlemesinde '
      'çalışan sahte oturum kancasıdır (üretimde yazılamaz; '
      'auth_e2e_user_exception_test.dart sabitler) ve gerçek kimlik '
      'taşımaz: gerekçeli sistem istisnası. Hesap kapsamlı kalanlar tür '
      'gerekçesiyle (kod okunarak): `syncEnabled`, `encryptedSyncEnabled`, '
      '`trackerErasurePending`, `syncOldCopiesTimed` bool; `lastSyncAtEpochMs`, '
      '`syncQuotaBlockedAtEpochMs`, `syncRunAtEpochMs` (son eksiksiz '
      'eşitlemenin saati) zaman damgası; `encryptedPullAfter` yarıda '
      'kalan çekimin sunucu sıra sayısı, `encryptedPullRefused` onun tür '
      'başına ret sayısı; `trackerErasureReadPlace` silme sonrası bakılan son '
      'sunucu sıra sayısı, zamanı ve silinen kimliklerin özeti, içerik yok; '
      '`syncSentVersions` izci, plan ve silme kimliği → '
      'zamanı, son eksiksiz eşitlemenin sunucu sıra sayısı, zamanı ve girdi '
      'sayıları, cihaz kimliğinin kısa özeti, içerik yok; `syncStatus` sabit durum '
      'dizgisi; `uncategorizedCategoryId` opak UUID (data_self_check.dart); '
      '`syncResurrectionHeld` kayıt kimliği → zaman damgası haritası, içerik '
      'yok (sync_service.dart); `syncSendQueue` gönderimi bekleyen kayıtların '
      'kimliği, türü, zamanı ve sabit nedeni, içerik yok '
      '(sync_send_queue.dart); `syncSeenChange` sunucu sıra sayısı, '
      '`syncPullRefusals` tür başına sayı; `lastBackupPath`/`lastBackupAtEpochMs` yalnız '
      'null yazılır (legacy_backup_cleanup.dart), yeni yazıcı yok. Ayrıca '
      'şema/göç sürümü, eşitleme imleci, yetki kaydı. `syncLogs` ve '
      '`lastSyncError` dilim 5\'ten beri yalnız sabit hata KODU taşır '
      '(sync_error_code.dart; ham `error.toString()` yazılmaz, eski kayıtlar '
      'açılışta temizlenir). Açılışta anahtar hazır olmadan eşzamanlı okunur '
      '(rıza, Sentry; LIFE-224).',
  'box_cipher_registry':
      'Defter: yalnız kutu adı → biçim/göç durumu; kullanıcı verisi yok.',
  'hive_encryption_migration':
      'Göç işareti: tek anahtar `migrated` = `v1`; kullanıcı verisi yok.',
  'lifeos_events':
      'lib\'de yazıcısı yok (yalnız açılır/silinir); boş kalır (bkz. test 3b). '
      'Yazıcı doğarsa test düşer ve şifreli deftere alınır.',
  'lifeos_snapshots': 'lifeos_events ile aynı: yazıcısı yok, boş.',
};

/// Kutu adı gibi görünen ama Hive kutusu OLMAYAN sabitler (tarama yanlış
/// pozitifi): hepsi şifreli `lifeos` kutusundaki anahtar ya da kalıcı olmayan
/// bellek içi ad.
const Map<String, String> _notBoxes = {
  'journal':
      'L2-041: TrackerHiveExecutor.journalBox, yazma kapısının Hive planında '
      "günlük listesinin mantıksal adı; veri ana kutu 'lifeos' içinde, yeni "
      'kutu açılmaz',
};

void main() {
  final declared = RegExp(
    r"(?:Box|BoxName|boxName|BoxNames)\s*=\s*'([a-z0-9_]+)'",
  );
  // Açan çağrılar: sabit adla ya da bir tanımlayıcıyla.
  final opened = RegExp(
    r"(?:openBox|openLazyBox|EncryptedBoxOpener\.open|PersonalBoxes\.open)"
    r"(?:<[^>]*>)?\(\s*(?:'([a-z0-9_]+)'|([A-Za-z_]\w*))",
  );
  final constString = RegExp(r"const\s+String\s+(\w+)\s*=\s*'([a-z0-9_]+)'");

  Iterable<File> libFiles() => Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'));

  Set<String> scanLib() {
    final names = <String>{};
    for (final f in libFiles()) {
      final text = f.readAsStringSync();
      for (final m in declared.allMatches(text)) {
        names.add(m.group(1)!);
      }
      for (final m in opened.allMatches(text)) {
        if (m.group(1) != null) names.add(m.group(1)!);
      }
    }
    return names;
  }

  /// `HiveService._sensitiveBoxNames` bloğunun çözülmüş adları (özel; kaynaktan).
  Set<String> sensitiveFromSource(Map<String, Set<String>> consts) {
    final text = File('lib/core/storage/hive_service.dart').readAsStringSync();
    final start = text.indexOf('_sensitiveBoxNames = {');
    final block = text.substring(start, text.indexOf('};', start));
    final out = <String>{};
    for (final id in RegExp(r'(_\w+),').allMatches(block)) {
      out.addAll(consts[id.group(1)!] ?? {id.group(1)!});
    }
    return out;
  }

  test(
    '1 envanter lib kaynağıyla birebir aynı (yeni kutu listeye yazılmalı)',
    () {
      final inLib = scanLib();
      expect(inLib.length, greaterThan(30), reason: 'tarama bozulmuş olmasın');
      final inventory = {
        ..._encryptedBoxes,
        ..._plainExceptions.keys,
        ..._notBoxes.keys,
      };
      expect(
        _encryptedBoxes.intersection(_plainExceptions.keys.toSet()),
        isEmpty,
      );
      expect(
        inLib.difference(inventory),
        isEmpty,
        reason: 'lib\'de listede olmayan kutu: şifreli ya da gerekçeli istisna',
      );
      expect(
        inventory.difference(inLib),
        isEmpty,
        reason: 'listede olup lib\'de olmayan (ölü) kutu adı',
      );
    },
  );

  // Değişkenle açılan yerler ve besleyen sabit listeler (kaynak taramasıyla
  // çözülemeyen tanımlayıcı → burada belgeli):
  //  - lib/core/transfer/transfer_restore_service.dart:291 `_openAndRead`: adı
  //    dışa aktarma paketinden gelir; yalnız OKUR ve kapatır (anahtarlı, sonra
  //    düz deneme `crashRecovery:false`); kalıcı kutu yaratmaz.
  //  - lib/core/storage/legacy_plain_migration.dart:73,76 `openLog`: adlar
  //    `LegacyPlainMigration.logBoxNames` (app_health_logs, conflict_audits).
  //  - lib/core/storage/hive_service.dart `_openMapBox`/`_openDynamicBox`/
  //    `_openAllBoxes`/`_migrateUnencryptedBoxes`: adlar `_sensitiveBoxNames`
  //    (şifreli), `PersonalBoxes.names` (defter) ya da sabit tanımlayıcılar.
  //  - lib/core/security/encrypted_box_opener.dart: açıcının kendisi (adı
  //    çağırandan alır; çağıranlar bu taramada).
  //  - lib/features/finance/data/finance_owner_purge.dart `_openMap`/
  //    `_openDynamic`: finans kutu sabitleri (finance_* , 1. test envanteri).
  //  - lib/core/storage/personal_boxes.dart `open(name)`: `PersonalBoxes.names`.
  //  - lib/core/export/full_export_service.dart `_defaultBoxOpener` ve
  //    yardımcıları (YENİ-59): adlar `FullExportService.userBoxes` (sözleşme
  //    testinde `_boxes` ile eşleşir); yalnız diskte VAR OLAN kutuyu açar
  //    (`boxExists`), yaratmaz; defterde şifreli olan şifreli, deftersiz düz
  //    olan düz ve göçsüz okunur (şifreli kutuyu düzleştirmez).
  //  - lib/data/repositories/hive_data_executor.dart `_box(name)` (LIFE-099c2):
  //    tek yazma kapısının Hive yürütücüsü; ad, kapının `kutu/anahtar` hedefinden
  //    gelir (`parseTarget`: yalnız `[a-z0-9_]+`, büyük harf takma adı yok).
  //    Açıcı ZORUNLU ve enjekte edilir, varsayılanı yoktur; üretimde
  //    `EncryptedBoxOpener.open<String>` (şifreli). `read`, diskte olmayan
  //    kutuyu açmaz (yaratmaz). Ad çalışma zamanında gelir; bu tarama onu
  //    DENETLEMEZ: şifreleme güvencesi enjekte açıcıdadır. Bağlama dilimi
  //    (LIFE-099c2b) hedef kutunun şifreli envanterde olduğunu denetlemeli.
  test('1b açıcı kümeleri ve sabitle açılan adlar şifreli envanterde', () {
    final consts = <String, Set<String>>{};
    for (final f in libFiles()) {
      for (final m in constString.allMatches(f.readAsStringSync())) {
        (consts[m.group(1)!] ??= {}).add(m.group(2)!);
      }
    }
    final sensitive = sensitiveFromSource(consts);
    expect(sensitive.length, greaterThan(20), reason: 'ayrıştırma bozulmasın');
    expect(sensitive.difference(_encryptedBoxes), isEmpty);
    final personal = {
      ...PersonalBoxes.names,
      PersonalBoxes.legacyDaily,
      ...LegacyPlainMigration.logBoxNames,
    };
    expect(personal.difference(_encryptedBoxes), isEmpty);
    // Tanımlayıcıyla açılanlar: çözülenler şifreli ya da gerekçeli istisna.
    final inventory = {..._encryptedBoxes, ..._plainExceptions.keys};
    final unresolved = <String>{};
    for (final f in libFiles()) {
      for (final m in opened.allMatches(f.readAsStringSync())) {
        final id = m.group(2);
        if (id == null) continue;
        final names = consts[id];
        if (names == null) {
          unresolved.add('${f.path}:$id');
        } else {
          expect(names.difference(inventory), isEmpty, reason: '${f.path}:$id');
        }
      }
    }
    // The list is for whoever runs the test, not checked.
    // ignore: avoid_print
    print('değişkenle açılan (belgeli): ${unresolved.toList()..sort()}');
    for (final u in unresolved) {
      final file = u.split(':').first;
      expect(
        const {
          'lib/core/export/full_export_service.dart',
          'lib/core/security/encrypted_box_opener.dart',
          'lib/core/storage/hive_service.dart',
          'lib/core/storage/legacy_plain_migration.dart',
          'lib/core/storage/personal_boxes.dart',
          'lib/core/transfer/transfer_restore_service.dart',
          'lib/data/repositories/hive_data_executor.dart',
          'lib/features/finance/data/finance_owner_purge.dart',
        }.contains(file),
        isTrue,
        reason: 'belgesiz değişkenli açılış: $u',
      );
    }
  });

  group('diskte', () {
    late Directory tempDir;
    final key = List<int>.generate(32, (i) => (i * 17 + 9) % 256);
    const probe = 'DUZ_ISARET_PROBE_YENI10D';

    bool rawContains(String box, String needle) {
      final f = File('${tempDir.path}/${box.toLowerCase()}.hive');
      if (!f.existsSync()) return false;
      final bytes = f.readAsBytesSync();
      final p = utf8.encode(needle);
      for (var i = 0; i + p.length <= bytes.length; i++) {
        var ok = true;
        for (var j = 0; j < p.length; j++) {
          if (bytes[i + j] != p[j]) {
            ok = false;
            break;
          }
        }
        if (ok) return true;
      }
      return false;
    }

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('lifeos_yeni10d_exit_');
      EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
      await HiveService.initForTesting(
        tempDir.path,
        cipher: HiveAesCipher(key),
      );
    });

    tearDown(() async {
      EncryptedBoxOpener.debugCipherProvider = null;
      await Hive.close();
      if (tempDir.existsSync()) await tempDir.delete(recursive: true);
    });

    test('2 her şifreli kutu: ham baytta işaret yok, düz açma 0 başarı', () async {
      final written = <String>[];
      for (final name in _encryptedBoxes) {
        Box<dynamic>? box;
        if (Hive.isBoxOpen(name)) {
          // Açık kutunun çalışma zamanı türü (Map/dynamic/adaptörlü) bilinmez.
          try {
            box = Hive.box<Map>(name);
          } on HiveError {
            try {
              box = Hive.box<dynamic>(name);
            } on HiveError {
              continue; // adaptörlü kutu (daily_summaries): işaret yazılamaz
            }
          }
        } else {
          box = await EncryptedBoxOpener.open<dynamic>(name);
        }
        try {
          await box.put('probe', {'v': probe});
        } on TypeError {
          try {
            await box.put('probe', probe);
          } on TypeError {
            continue; // adaptörlü kutu: işaret yazılamaz; yalnız düz açma sınanır
          }
        }
        await box.flush();
        written.add(name);
      }
      expect(written.length, greaterThan(_encryptedBoxes.length ~/ 2));
      await Hive.close();
      final failures = <String>[];
      for (final name in written) {
        if (rawContains(name, probe)) failures.add('$name: ham baytta işaret');
        try {
          final plain = await Hive.openBox<dynamic>(name, crashRecovery: false);
          // Açıldıysa içerik okunabilir olmamalı (başarı = kusur).
          failures.add('$name: düz açıldı (${plain.length} kayıt)');
          await plain.close();
        } catch (_) {
          // beklenen: anahtarsız açılış başarısız
        }
      }
      expect(failures, isEmpty);
    });

    test(
      '3a app_meta kişisel alan taşımaz (profil dilim 1, yedek dilim 4)',
      () async {
        const profileProbe = 'KAN_PROBE_YENI10D_EXIT';
        await HiveService.writeUserProfile({'bloodType': profileProbe});
        await ResyncBackupStore.write({
          'run-1': {
            'at': 1,
            'records': {'a': probe},
          },
        });
        await HiveService.writeAppMeta({
          ...?HiveService.readAppMeta(),
          'reduceMotion': true,
        });
        // Dilim 5: hata iletisine işaret konur; yalnız kod yazılır. Odak
        // alanı değeri şifreli kutuya gider.
        const errProbe = 'SYNC_ERR_PROBE_YENI10E';
        const focusProbe = 'FOCUS_PROBE_YENI10E';
        await HiveService.appendSyncLog({
          'at': 1,
          'status': 'error',
          'code': classifySyncError(StateError(errProbe)),
        });
        await HiveService.updateScopedMeta({
          'syncStatus': 'error',
          'lastSyncError': classifySyncError(StateError(errProbe)),
        });
        await TodayFocusBox.write([focusProbe]);
        // Dilim 6: kişisel meta anahtarları şifreli kutuya gider.
        const personalProbe = 'PERSONAL_PROBE_YENI10F';
        await PersonalMetaBox.write({
          'permaScores': {
            'd': {'n': personalProbe},
          },
        });
        await Hive.close();
        expect(rawContains('app_meta', personalProbe), isFalse);
        expect(rawContains('app_meta', 'permaScores'), isFalse);
        expect(rawContains('app_meta_personal', personalProbe), isFalse);
        expect(rawContains('app_meta', errProbe), isFalse);
        expect(rawContains('app_meta', focusProbe), isFalse);
        expect(rawContains('app_meta', 'todayFocusAreas'), isFalse);
        expect(rawContains('today_focus', focusProbe), isFalse);
        expect(rawContains('app_meta', profileProbe), isFalse);
        expect(rawContains('app_meta', probe), isFalse);
        expect(rawContains('app_meta', 'bloodType'), isFalse);
        expect(rawContains('user_profile', profileProbe), isFalse);
        expect(rawContains('resync_backups', probe), isFalse);
      },
    );

    test('3b lifeos_events/lifeos_snapshots: yazıcı yok, boş kalır', () {
      expect(Hive.box<String>('lifeos_events').isEmpty, isTrue);
      expect(Hive.box<String>('lifeos_snapshots').isEmpty, isTrue);
      final all = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .map((f) => f.readAsStringSync());
      final writers = all.where(
        (t) => RegExp(
          r"Hive\.box<String>\(\s*'lifeos_(events|snapshots)'",
        ).hasMatch(t),
      );
      expect(writers, isEmpty, reason: 'bir yazıcı doğdu: şifreli deftere al');
    });
  });
}
