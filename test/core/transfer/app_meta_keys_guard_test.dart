import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';

import '../../helpers/meta_write_scanner.dart';

/// LIFE-226 koruması: "yerel veri var mı" denetimi `app_meta` ve `secure_settings`
/// kutularını İÇERİĞE göre sayar ([HiveBoxTransferValidator.appMetaHoldsUserData],
/// [HiveBoxTransferValidator.secureSettingsHoldsUserData]). İlk sürümün sözü
/// "yeni anahtar eklenirse test düşer"di, ama o test yalnız elle kurulmuş bir
/// açılışın yazdıklarına bakıyordu; açılış adımlarından biri
/// (`entitlementScopeAdopted`) o kurulumda hiç koşmadığı için kaçtı. Bu test
/// anahtarları KODDAN türetir (tarama: `test/helpers/meta_write_scanner.dart`;
/// kaçakları yakalayan sentetik testler: `meta_write_scanner_test.dart`).
///
///  * `app_meta`: `lib/` altındaki her `writeAppMeta(...)`,
///    `writeScopedMeta(...)`, `updateScopedMeta(...)` çağrısının harita
///    anahtarları (string sabitleri ve `const` sabitleri çözülerek).
///  * `secure_settings`: her `HiveService.writeSecureSetting(anahtar, değer)` ve
///    `FailureJournal._writeRaw(anahtar, değer)` çağrısının anahtarı.
///
/// Bulunan her anahtar SİSTEM ya da KULLANICI listesinde olmalı; ikisinde de
/// olmayan anahtar bu testi düşürür. Anahtarı çözülemeyen ya da dolaylı
/// (değişkenle verilen) çağrılar aşağıdaki incelenmiş listelerde tek tek,
/// dosya + ifade ile yazılı olmalı; yeni bir dolaylı çağrı da testi düşürür.

/// İncelenmiş dolaylı `app_meta` çağrıları: "dosya::ifade" → yazdığı anahtarlar.
/// Şu an BOŞ: silme yolunun `writeAppMeta(kept)` çağrısı (`kept = <String,
/// dynamic>{for (final key in _appMetaKeysSurvivingWipe) …, 'scopes': …}`) önceki
/// tarayıcıda tür argümanlı literal (`<String, dynamic>{`) görülmediği için
/// "yeni anahtar üretmez" diye incelenmiş sayılıyordu; tarayıcı artık haritayı ve
/// `for (… in SABİT_KÜME)` ögesini kendisi açar ve anahtarlar listelerle
/// sınanır (`migrationVersion` bu yolla yakalandı ve bilerek sınıflandırıldı).
///
/// YENİ-10a: `_migrateUserProfile` eski `userProfile` anahtarını bir kopyadan
/// ÇIKARIR (yeni anahtar üretmez; yalnız mevcut anahtarlar korunur).
///
/// YENİ-10e: `TodayFocusBox.write` kapsam diliminden eski `todayFocusAreas`
/// anahtarını ÇIKARIP aynı dilimi geri yazar (yeni anahtar üretmez).
const Map<String, Set<String>> _reviewedIndirect = {
  'lib/core/storage/hive_service.dart::writeAppMeta(rest)': {},
  'lib/core/storage/today_focus_box.dart::writeScopedMeta(meta)': {},
  // YENİ-10g: `PersonalMetaBox.remove` eski düz kalıntıyı bir kopyadan ÇIKARIR
  // (yeni anahtar üretmez).
  'lib/core/storage/personal_meta_box.dart::writeAppMeta(next)': {},
};

/// İncelenmiş dolaylı `secure_settings` çağrıları.
const Map<String, Set<String>> _reviewedIndirectSecure = {
  // `FailureJournal._writeRaw(String key, Object? value)` yalnız kendi
  // çağıranlarının anahtarını iletir; çağıranlar (`_writeRaw(_keyRetryCount, …)`
  // vb.) ayrıca taranır, anahtar orada görünür. Silme (`_delete`) değeri null
  // verir, anahtar yazmaz.
  'lib/core/integrity/failure_journal.dart::writeSecureSetting(key)':
      <String>{},
};

/// `secure_settings` içinde SİSTEM kaydı olan anahtarlar BİLEREK burada ayrıca
/// yazılı (doğrulayıcının kendi listesinden türetilmez): hata sayacının üç anahtarı.
const Set<String> _expectedSecureSystemKeys = {
  'integrity_retry_count',
  'integrity_last_failure_type',
  'integrity_last_failure_time',
};

Map<String, String> _libSources() => {
  for (final f
      in Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where(
            (f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'),
          ))
    f.path: f.readAsStringSync(),
};

void main() {
  late Map<String, String> sources;
  late ConstTable consts;

  setUpAll(() {
    sources = _libSources();
    consts = ConstTable.from(sources);
  });

  test('app_meta/kapsam yazımlarının her anahtarı sistem ya da kullanıcı '
      'listesinde (koddan türetilmiş)', () {
    final scan = scanMapWriters(sources, consts);

    final system = HiveBoxTransferValidator.appMetaSystemKeys;
    final user = HiveBoxTransferValidator.appMetaUserKeys;
    final unknownTop = {
      for (final k in scan.found.keys)
        if (!system.contains(k) && !user.contains(k) && k != 'scopes')
          k: scan.found[k]!.toList()..sort(),
    };
    final sysScoped = HiveBoxTransferValidator.appMetaSystemScopedKeys;
    final userScoped = HiveBoxTransferValidator.appMetaUserScopedKeys;
    final unknownScoped = {
      for (final k in scan.foundScoped.keys)
        if (!sysScoped.contains(k) && !userScoped.contains(k))
          k: scan.foundScoped[k]!.toList()..sort(),
    };
    final unreviewedIndirect =
        scan.noNewKeys.where((i) => !_reviewedIndirect.containsKey(i)).toList()
          ..sort();

    printOnFailure(
      'bulunan üst düzey anahtarlar: ${scan.found.keys.toList()..sort()}',
    );
    printOnFailure(
      'bulunan kapsam anahtarları: ${scan.foundScoped.keys.toList()..sort()}',
    );
    expect(
      {
        'listede olmayan app_meta anahtarı': unknownTop,
        'listede olmayan kapsam anahtarı': unknownScoped,
        'çözülemeyen anahtar': scan.unresolved.toList()..sort(),
        'incelenmemiş dolaylı yazım': unreviewedIndirect,
      }..removeWhere((_, v) => (v as dynamic).isEmpty as bool),
      isEmpty,
    );
    for (final e in _reviewedIndirect.entries) {
      expect(scan.noNewKeys, contains(e.key), reason: 'eskimiş inceleme kaydı');
      for (final k in e.value) {
        expect(
          system.contains(k) ||
              user.contains(k) ||
              sysScoped.contains(k) ||
              userScoped.contains(k),
          isTrue,
          reason: 'incelenmiş dolaylı anahtar listede yok: $k',
        );
      }
    }
    // Listeler kodda gerçekten yazılan anahtarlarla örtüşmeli: ölü giriş yok.
    // (Sistem anahtarlarından bazıları yalnız dolaylı yazılır; o yüzden yalnız
    // bilinen doğrudan yazımların listede olduğu doğrulanır, tersi aranmaz.)
  });

  test('YENİ-10f: kişisel anahtarlar app_meta\'ya bir daha yazılmaz '
      '(şifreli kutuya gider)', () {
    final scan = scanMapWriters(sources, consts);
    final written = {...scan.found.keys, ...scan.foundScoped.keys};
    final personal = {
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
      // L2-063: kaydın geldiği cümle.
      'story_origins',
      // YENİ-10g: sağlayıcı kimlik bilgisi defteri.
      'providerCredentialDenied',
      'providerCredentialAccountBinding',
      // YENİ-10h: kalan kullanıcı sınıfı anahtarlar.
      'hydrationGoalMl',
      'hydrationReminderMin',
      'lastHealthSyncTime',
      'reviewActiveDays',
      'reviewLastPromptAt',
      'reviewPromptCount',
      'gemmaDownloadConsentV1',
      'debugPremiumOverride',
      // L2-151: status rows of the sources.
      'source_status',
      // L2-066: kapatılan öneri balonları.
      'story_bubbles_closed',
      // L2-055: her yazımdan önce sor seçimi.
      'story_ask_first',
      // L2-164: the two assistant permissions.
      'assistant_save_allowed',
      'assistant_memory_allowed',
      // L2-224d: the goals watched week by week.
      'weekly_goals',
      // L2-224a: the personal experiment.
      'experiments',
      // L2-161: undo plans of import runs.
      'import_undo',
      // L2-085: rules learned from a correction.
      'correction_rules',
      // L2-190: the meaning consent.
      'meaning_consent',
      // L2-102: the ritual's days (started, finished, asked) and its off switch.
      'ritual_days',
      // L2-225: whose the ownerless places of the phone are.
      'own_marks',
      // L2-103: the person's own food target and the sick day answer.
      'nutrition_targets',
      'sick_day_answer',
    };
    expect(written.intersection(personal), isEmpty);
    // Şifreli kutunun anahtar kümesi bu listeyle birebir aynı.
    expect(PersonalMetaBox.keys, personal);
    // Eski (1.6.x) veri yine "dolu" sayılır: sınıflandırma listesi korunur.
    expect(
      HiveBoxTransferValidator.appMetaUserKeys.containsAll(personal),
      isTrue,
    );
  });

  test('app_meta kutusuna yazan TEK çıkış HiveService\'tir (başka bir yoldan '
      'yazım, taramayı atlatamaz)', () {
    // `Hive.box/openBox(<'app_meta' ya da onu taşıyan const>)` çağrıları ve
    // onların takma adı (`_metaBox`) ya da zinciri üstünden her yazma yöntemi.
    expect(boxExits(sources, consts, 'app_meta'), [
      'lib/core/storage/hive_service.dart:Hive.box(app_meta)',
      'lib/core/storage/hive_service.dart:put',
    ]);
  });

  test('secure_settings yazımlarının her anahtarı sistem ya da kullanıcı '
      'listesinde (koddan türetilmiş)', () {
    final scan = scanKeyWriters(
      sources,
      consts,
      writers: const {'writeSecureSetting', '_writeRaw'},
    );
    final system = HiveBoxTransferValidator.secureSettingsSystemKeys;
    final user = HiveBoxTransferValidator.secureSettingsUserKeys;

    final unknown = {
      for (final k in scan.found.keys)
        if (!system.contains(k) && !user.contains(k))
          k: scan.found[k]!.toList()..sort(),
    };
    final unreviewedIndirect =
        scan.noNewKeys
            .where((i) => !_reviewedIndirectSecure.containsKey(i))
            .toList()
          ..sort();
    printOnFailure(
      'bulunan secure_settings anahtarları: ${scan.found.keys.toList()..sort()}',
    );
    expect(
      {
        'listede olmayan secure_settings anahtarı': unknown,
        'çözülemeyen çağrı': scan.unresolved.toList()..sort(),
        'incelenmemiş dolaylı yazım': unreviewedIndirect,
      }..removeWhere((_, v) => (v as dynamic).isEmpty as bool),
      isEmpty,
    );
    for (final e in _reviewedIndirectSecure.entries) {
      expect(scan.noNewKeys, contains(e.key), reason: 'eskimiş inceleme kaydı');
    }
    // Sayaç anahtarları kodda GERÇEKTEN yazılıyor (yeniden adlandırılırsa
    // yeni ad "listede olmayan anahtar" olur, bu da testi düşürür).
    expect(scan.found.keys, containsAll(_expectedSecureSystemKeys));
  });

  test('secure_settings: sistem kaydı TAM OLARAK hata sayacının üç anahtarı; '
      'kullanıcı anahtarı sistem listesine girmez', () {
    final system = HiveBoxTransferValidator.secureSettingsSystemKeys;
    final user = HiveBoxTransferValidator.secureSettingsUserKeys;
    expect(system, _expectedSecureSystemKeys);
    expect(system.intersection(user), isEmpty);
    // Koddan türetilmiş her kullanıcı anahtarı kullanıcı listesinde ve sistem
    // listesinde DEĞİL.
    final scan = scanKeyWriters(
      sources,
      consts,
      writers: const {'writeSecureSetting', '_writeRaw'},
    );
    for (final k in scan.found.keys) {
      if (_expectedSecureSystemKeys.contains(k)) continue;
      expect(user, contains(k), reason: '$k kullanıcı verisi sayılmalı');
      expect(system, isNot(contains(k)), reason: '$k sistem sayılamaz');
    }
  });

  // YENİ-66c (L2-021): `CaptureEraseIntents` anahtarı çalışma anında kurar
  // (`capture_erase_v1::<kapsam>::<işlem>`) ve kapsamın anahtarlarını listeler;
  // `writeSecureSetting` bunu veremez. İzin TEK dosyaya, bilinen çağrı sayısıyla
  // ve sınıfı belli tek önekedir: başka yazan ya da bu dosyada yeni bir çağrı
  // testi düşürür.
  test('secure_settings: silme niyeti öneki KULLANICI verisi sayılır ve o '
      'dosyanın tek anahtar kaynağıdır', () {
    const file = 'lib/core/storage/capture_erase_intents.dart';
    final code = sources[file]!;
    expect(code, contains("static const _base = 'capture_erase_v1';"));
    expect(
      code,
      contains(r"static String _prefix(String scope) => '$_base::$scope::';"),
    );
    expect(code, contains(r"final key = '${_prefix(scope)}$now-${_seq++}';"));
    expect(
      RegExp(r'box\.put\(\s*(\w+)').allMatches(code).map((m) => m.group(1)),
      ['key', 'key'],
    );
    // Hesaba bağlı ve bitmemiş işi anlatır: sistem kaydı sayılmaz, geri
    // yükleme onu sessizce ezmez.
    expect(
      HiveBoxTransferValidator.secureSettingsSystemKeys.where(
        (k) => k.startsWith('capture_erase'),
      ),
      isEmpty,
    );
  });

  test('secure_settings kutusuna yazan çıkışlar yalnız HiveService.'
      'writeSecureSetting ve silme niyeti deposudur', () {
    expect(boxExits(sources, consts, 'secure_settings'), [
      for (var i = 0; i < 3; i++)
        'lib/core/storage/capture_erase_intents.dart:Hive.box(secure_settings)',
      for (var i = 0; i < 2; i++)
        'lib/core/storage/capture_erase_intents.dart:delete',
      for (var i = 0; i < 2; i++)
        'lib/core/storage/capture_erase_intents.dart:put',
      'lib/core/storage/hive_service.dart:Hive.box(secure_settings)',
      'lib/core/storage/hive_service.dart:Hive.openBox(secure_settings)',
      'lib/core/storage/hive_service.dart:delete',
      'lib/core/storage/hive_service.dart:put',
    ]);
  });
}
