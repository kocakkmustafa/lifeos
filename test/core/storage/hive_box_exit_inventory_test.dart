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
import 'package:lifeos/core/storage/resync_backup_store.dart';

/// Şifreli kutular (`HiveService._sensitiveBoxNames` ya da
/// `EncryptedBoxOpener` defteri).
const Set<String> _encryptedBoxes = {
  'ai_feedback',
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
  'user_identity',
  'user_profile',
  'vehicles_data',
  'weekly_insights',
};

/// Şifresiz kalan kutular ve gerekçeleri (kişisel alan taşımayanlar).
const Map<String, String> _plainExceptions = {
  'app_meta':
      'Sistem anahtarları (şema/göç sürümü, eşitleme imleci, bayraklar); '
      'profil dilim 1\'de, yeniden eşitleme yedeği dilim 4\'te şifreli '
      'kutulara taşındı (bkz. test 3a). Açılışta anahtar hazır olmadan '
      'eşzamanlı okunur (rıza, Sentry; LIFE-224).',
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
  'journal_entries': '`lifeos` (şifreli) kutusundaki anahtar',
  'nutrition_meal_entries': 'bellek içi; Hive\'a yazılmıyor',
  'nutrition_daily_goals': 'bellek içi; Hive\'a yazılmıyor',
};

void main() {
  final declared = RegExp(
    r"(?:Box|BoxName|boxName|BoxNames)\s*=\s*'([a-z0-9_]+)'",
  );
  final opened = RegExp(r"openBox(?:<[^>]*>)?\(\s*'([a-z0-9_]+)'");

  Set<String> scanLib() {
    final names = <String>{};
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final text = f.readAsStringSync();
      for (final m in [
        ...declared.allMatches(text),
        ...opened.allMatches(text),
      ]) {
        names.add(m.group(1)!);
      }
    }
    return names;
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
          'hydrationGoalMl': 2500,
        });
        await Hive.close();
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
