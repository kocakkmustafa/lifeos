// L2-025 · Şifreli dosya envanteri: uygulamanın açtığı HER Hive kutusu ve veri
// tabanı dosyası KAYNAKTAN toplanır, nasıl açıldığına göre (şifreli/düz)
// ayrılır ve aşağıdaki iki listeyle birebir karşılaştırılır.
//
// `hive_box_exit_inventory_test.dart` yalnız ad kümesinin birliğini ve diskteki
// baytları sınar: kişisel bir kutu istisna listesine taşınsa ya da düz açılsa
// orada fark edilmez. Burada her adın BİÇİMİ de kaynaktan gelir. Denetim saf bir
// işlevdir; her bozma türü aşağıda kalıcı karşı örnektir.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_file_wipe.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/security/hive_key_cross_guard.dart';
import 'package:lifeos/core/storage/personal_boxes.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';

const Set<String> _encryptedBoxes = {
  'ai_feedback',
  'ai_memory_facts',
  'ai_summary_cache',
  'app_health_logs',
  'app_meta_personal',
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
  'nutrition_daily_goals',
  'nutrition_meal_entries',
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

/// Düz kalan kutular; her biri gerekçesiyle.
const Map<String, String> _plainBoxes = {
  'app_meta':
      'anahtar hazır olmadan okunur (rıza, çökme raporu; LIFE-224); kişisel '
      'anahtarlar app_meta_personal/user_profile kutularına taşındı',
  'box_cipher_registry': 'kutu adı → göç durumu; anahtardan önce okunur',
  'hive_encryption_migration': 'tek işaret: migrated = v1',
  'lifeos_events': 'yazıcısı yok, boş (hive_box_exit_inventory_test 3b)',
  'lifeos_snapshots': 'yazıcısı yok, boş (hive_box_exit_inventory_test 3b)',
};

/// Kullanıcı verisi sınıfındaki kutulardan düz kalmasına BİLEREK izin
/// verilenler. İçeriklerinin denetimi `hive_box_exit_inventory_test` 3a/3b.
const Set<String> _reviewedPlainUserBoxes = {
  'app_meta',
  'lifeos_events',
  'lifeos_snapshots',
};

/// Kullanıcının kutu listelerinde olmayan, ama kayıtlarının kopyasını taşıyan
/// sistem kutuları: bunlar da istisna listesine alınamaz.
const Set<String> _personalSystemBoxes = {
  'conflict_audits',
  'restore_intent_v1',
};

const Set<String> _encryptedDatabases = {
  'lifeos_encrypted.sqlite',
  'lifeos_encrypted.pre-v22.sqlite',
  'lifeos_encrypted.pre-upgrade.sqlite',
  'lifeos_encrypted.sqlite.restore.tmp',
  'lifeos_migration_temp.sqlite',
  'brain.sqlite',
};

const Map<String, String> _plainDatabases = {
  'lifeos_drift.sqlite':
      'şifreleme öncesi sürümün dosyası: yalnız şifreliye göçün kaynağı',
  'lifeos_drift.sqlite.backup':
      'eski sürümün kenara aldığı kopya; artık üretilmez, bildirilir ve '
      'yedek dışıdır (L2-026)',
};

/// `×n`: o dosyada aynı ifadeyle n açılış.
/// Adı çalışma zamanında gelen açılışlar: `dosya::ifade` → adların kaynağı.
/// Burada olmayan yeni bir değişkenli açılış testi düşürür.
const Map<String, String> _runtimeNames = {
  'lib/app/di/write_gate_runtime.dart::(işlev)':
      'tek yazma kapısı: EncryptedBoxOpener.open geçirilir',
  'lib/core/export/full_export_service.dart::name ×2':
      'FullExportService.userBoxes; yalnız var olan kutu, göçsüz',
  'lib/core/security/encrypted_box_opener.dart::name ×5': 'açıcının kendisi',
  'lib/core/security/encrypted_box_opener.dart::stagingName':
      'açıcının <ad>__enc hazırlık kutusu',
  "lib/core/security/encrypted_box_opener.dart::'\${name}__enc' ×2":
      'açıcının <ad>__enc hazırlık kutusu',
  'lib/core/storage/hive_service.dart::name ×6':
      '_openMapBox/_openDynamicBox gövdesi (çağrıları burada çözülür) ve '
      '_sensitiveBoxNames göçü',
  'lib/core/storage/legacy_plain_migration.dart::name ×3':
      'openLog gövdesi (çağrıları burada çözülür)',
  'lib/core/storage/personal_boxes.dart::name':
      'PersonalBoxes.open gövdesi (çağrıları burada çözülür)',
  'lib/core/transfer/transfer_restore_service.dart::name':
      'taşıma paketindeki kutu: geçici klasörde yalnız okunur',
  'lib/features/finance/data/finance_owner_purge.dart::name ×2':
      'finans kutusu sabitleri; EncryptedBoxOpener ile',
};

/// Şifreli bir kutunun bilerek düz açıldığı tek yer.
const Set<String> _plainOpensOfEncrypted = {
  // Dışa aktarım, henüz göç etmemiş düz kutuyu göçsüz okur.
  'lib/core/storage/hive_service.dart::daily_summaries',
};

class _Inventory {
  final encrypted = <String>{};
  final plain = <String>{};
  final plainSites = <String>{};
  final runtime = <String>{};
  final sensitive = <String>{};
  final databases = <String>{};
  final errors = <String>[];
}

String _withoutComments(String source) =>
    source.replaceAll(RegExp(r'^\s*//.*$', multiLine: true), '');

/// [open] konumundaki `(` ile eşi arasındaki metin.
String _arguments(String text, int open) {
  var depth = 0;
  for (var i = open; i < text.length; i++) {
    if (text[i] == '(') depth++;
    if (text[i] == ')' && --depth == 0) return text.substring(open + 1, i);
  }
  throw StateError('kapanmayan parantez');
}

/// Üst düzey ilk virgüle kadar olan ifade.
String _first(String arguments) {
  var depth = 0;
  for (var i = 0; i < arguments.length; i++) {
    final c = arguments[i];
    if ('([{'.contains(c)) depth++;
    if (')]}'.contains(c)) depth--;
    if (c == ',' && depth == 0) return arguments.substring(0, i).trim();
  }
  return arguments.trim();
}

_Inventory _scan(Map<String, String> sources) {
  final out = _Inventory();
  final code = {
    for (final e in sources.entries) e.key: _withoutComments(e.value),
  };
  final constant = RegExp(r"const\s+(?:String\s+)?(\w+)\s*=\s*'([^'$]*)'");
  final local = <String, Map<String, String>>{};
  final global = <String, Set<String>>{};
  code.forEach((path, text) {
    for (final m in constant.allMatches(text)) {
      (local[path] ??= {})[m.group(1)!] = m.group(2)!;
      (global[m.group(1)!] ??= {}).add(m.group(2)!);
    }
  });

  String? resolve(String path, String expression) {
    final literal = RegExp(r"^'([^'$]*)'$").firstMatch(expression);
    if (literal != null) return literal.group(1);
    if (!RegExp(r'^[\w.]+$').hasMatch(expression)) return null;
    final id = expression.split('.').last;
    final here = local[path]?[id];
    if (here != null) return here;
    final anywhere = global[id];
    return anywhere?.length == 1 ? anywhere!.single : null;
  }

  const hiveService = 'lib/core/storage/hive_service.dart';
  final service = code[hiveService] ?? '';
  final start = service.indexOf('_sensitiveBoxNames = {');
  if (start >= 0) {
    final block = service.substring(start, service.indexOf('};', start));
    for (final m in RegExp(r"(_\w+|'\w+'),").allMatches(block)) {
      final name = resolve(hiveService, m.group(1)!);
      if (name == null) {
        out.errors.add('çözülemeyen hassas ad: ${m.group(1)}');
      } else {
        out.sensitive.add(name);
      }
    }
  }

  // 1: şifreli açıcılar · 2: ham Hive · 3: HiveService/günlük yardımcıları.
  final opener = RegExp(
    r'(?:(EncryptedBoxOpener|PersonalBoxes)\s*\.\s*open'
    r'|(Hive)\s*\.\s*open(?:Lazy)?Box'
    r'|\b(_openMapBox|_openDynamicBox|LegacyPlainMigration\.openLog))\b'
    r'(?:<[^;(]*>)?\s*(\(?)',
  );
  final runtimeCounts = <String, int>{};
  code.forEach((path, text) {
    if (RegExp(r'IsolatedHive\.|BoxCollection\.').hasMatch(text)) {
      out.errors.add('$path: taranmayan Hive API');
    }
    for (final m in opener.allMatches(text)) {
      if (m.group(4)!.isEmpty) {
        out.runtime.add('$path::(işlev)');
        if (m.group(2) != null) {
          out.errors.add('$path: ham Hive açıcısı işlev olarak geçirildi');
        }
        continue;
      }
      // `_openMapBox(String name, {` tanımın kendisi.
      final arguments = _arguments(text, m.end - 1);
      final expression = _first(arguments);
      if (expression.startsWith('String ')) continue;
      final raw = m.group(2) != null;
      final cipher = arguments.contains('encryptionCipher:');
      if (raw &&
          cipher &&
          !RegExp(
            r'crashRecovery:\s*(false|cipher == null)',
          ).hasMatch(arguments)) {
        out.errors.add('$path::$expression: şifreli açılış kurtarma açık');
      }
      final name = resolve(path, expression);
      if (name == null) {
        runtimeCounts.update(
          '$path::$expression',
          (n) => n + 1,
          ifAbsent: () => 1,
        );
        continue;
      }
      final helper = m.group(3);
      final encrypted = raw
          ? cipher
          : helper == null || helper.startsWith('Legacy')
          ? true
          : out.sensitive.contains(name) || PersonalBoxes.covers(name);
      (encrypted ? out.encrypted : out.plain).add(name);
      if (!encrypted) out.plainSites.add('$path::$name');
    }

    // Veri tabanları: adlar + anahtarsız açılış.
    for (final m in RegExp(
      r"'([\w.-]+\.(?:sqlite3?|db)(?:[.-][\w.-]+)?)'",
    ).allMatches(text)) {
      final name = m.group(1)!;
      if (!RegExp(r'(-wal|-shm|-journal|\.sqlite\.tmp)$').hasMatch(name)) {
        out.databases.add(name);
      }
    }
    for (final m in RegExp(
      r'NativeDatabase(?:\.\w+)?\s*\(|sqlite3\.open\s*\(',
    ).allMatches(text)) {
      final call = m.group(0)!;
      if (call.contains('.memory')) continue;
      final arguments = _arguments(text, m.end - 1);
      final keyed = call.startsWith('sqlite3')
          ? text.contains("PRAGMA key = '")
          : arguments.contains("PRAGMA key = '");
      if (!keyed && _first(arguments) != 'plaintextFile') {
        out.errors.add('$path: anahtarsız veri tabanı (${_first(arguments)})');
      }
    }
  });
  // Sayı da sınanır: belgeli bir dosyada aynı değişken adıyla yeni açılış.
  runtimeCounts.forEach(
    (site, n) => out.runtime.add(n == 1 ? site : '$site ×$n'),
  );
  return out;
}

/// Kaynak ile listeler arasındaki her fark için bir satır; boşsa eşit.
List<String> _problems(
  Map<String, String> sources, {
  Set<String> encrypted = _encryptedBoxes,
  Map<String, String> plain = _plainBoxes,
  Set<String> encryptedDbs = _encryptedDatabases,
  Map<String, String> plainDbs = _plainDatabases,
}) {
  final found = _scan(sources);
  final personal = {
    ...FullExportService.userBoxes,
    ...PersonalBoxes.names,
    ...found.sensitive,
    ..._personalSystemBoxes,
  };
  final unexpectedPlain = {
    for (final site in found.plainSites)
      if (!plain.containsKey(site.split('::').last) &&
          !_plainOpensOfEncrypted.contains(site))
        site,
  };
  return [
    ...found.errors,
    for (final n in found.encrypted.difference(encrypted))
      'şifreli açılan kutu listede yok: $n',
    for (final n in encrypted.difference(found.encrypted))
      'şifreli listede ama şifreli açan yok: $n',
    for (final n in unexpectedPlain) 'düz açılan kutu istisna değil: $n',
    for (final n in plain.keys.toSet().difference(found.plain))
      'istisna listesinde ama düz açan yok: $n',
    for (final n in found.sensitive.difference(found.encrypted))
      'hassas ad hiç şifreli açılmıyor: $n',
    for (final n in plain.keys)
      if (personal.contains(n) && !_reviewedPlainUserBoxes.contains(n))
        'kişisel kutu istisna listesinde: $n',
    for (final e in [...plain.entries, ...plainDbs.entries])
      if (e.value.trim().length < 20) 'gerekçesiz istisna: ${e.key}',
    for (final n in encrypted.intersection(plain.keys.toSet()))
      'iki listede birden: $n',
    for (final n in found.runtime.difference(_runtimeNames.keys.toSet()))
      'belgesiz değişkenli açılış: $n',
    for (final n in _runtimeNames.keys.toSet().difference(found.runtime))
      'belgeli değişkenli açılış artık yok: $n',
    for (final n in found.databases.difference({
      ...encryptedDbs,
      ...plainDbs.keys,
    }))
      'veri tabanı dosyası listede yok: $n',
    for (final n in {
      ...encryptedDbs,
      ...plainDbs.keys,
    }.difference(found.databases))
      'listede olup kaynakta olmayan veri tabanı: $n',
  ];
}

void main() {
  // Hive ya da SQLite'a hiç değinmeyen dosyalar taranmaz (süre).
  final relevant = RegExp(r'Hive|BoxOpener|PersonalBoxes|[Ss]qlite|\.db');
  final sources = <String, String>{};
  for (final f in Directory('lib').listSync(recursive: true)) {
    if (f is! File || !f.path.endsWith('.dart')) continue;
    if (f.path.startsWith('lib/l10n/')) continue;
    final text = f.readAsStringSync();
    if (text.contains(relevant)) sources[f.path] = text;
  }

  test('şifreli ve istisna adları kaynakla birebir eşit', () {
    expect(_problems(sources), isEmpty);
  });

  test('anahtar kaybı denetiminin düz kutu listesi aynı', () {
    expect(HiveKeyCrossGuard.plainBoxNames, _plainBoxes.keys.toSet());
  });

  test('içeriksiz sayılan kutular taşımada da sistem kutusudur', () {
    expect(
      HiveBoxTransferValidator.systemBoxes,
      containsAll(HiveKeyCrossGuard.contentFreeBoxNames),
    );
  });

  test('her veri tabanı dosyası tam silme listesinde', () {
    expect(
      DatabaseFileWipe.fileNames,
      containsAll({..._encryptedDatabases, ..._plainDatabases.keys}),
    );
  });

  group('karşı örnek: bozma yakalanır', () {
    Map<String, String> plus(String code) => {
      ...sources,
      'lib/features/x/yeni.dart': code,
    };
    Map<String, String> edited(String path, String from, String to) {
      expect(sources[path], contains(from));
      return {...sources, path: sources[path]!.replaceFirst(from, to)};
    }

    void expectOnly(List<String> problems, Pattern pattern) {
      expect(problems, isNotEmpty);
      expect(problems, everyElement(contains(pattern)));
    }

    test('iki listede de olmayan yeni kutu (şifreli, düz, sabitle)', () {
      expectOnly(
        _problems(plus("f() => EncryptedBoxOpener.open<Map>('yeni_kutu');")),
        'şifreli açılan kutu listede yok: yeni_kutu',
      );
      expectOnly(
        _problems(plus("f() => Hive.openBox<Map>('yeni_kutu');")),
        'düz açılan kutu istisna değil',
      );
      expectOnly(
        _problems(
          plus("const _k = 'yeni_kutu';\nf() => Hive.openLazyBox(\n  _k,\n);"),
        ),
        'düz açılan kutu istisna değil',
      );
    });

    test('adı çalışma zamanında gelen yeni açılış', () {
      expectOnly(
        _problems(plus(r"f(id) => EncryptedBoxOpener.open('kutu_$id');")),
        'belgesiz değişkenli açılış',
      );
    });

    test('belgeli dosyada aynı değişken adıyla bir açılış daha', () {
      const path = 'lib/core/storage/hive_service.dart';
      expectOnly(
        _problems({
          ...sources,
          path: '${sources[path]!}\nf(name) => Hive.openBox(name);',
        }),
        'hive_service.dart::name ×',
      );
    });

    test('kayıt kopyası taşıyan sistem kutusu listede taşınır', () {
      for (final name in _personalSystemBoxes) {
        expect(
          _problems(
            sources,
            encrypted: _encryptedBoxes.difference({name}),
            plain: {..._plainBoxes, name: 'yeterince uzun ama yanlış gerekçe'},
          ),
          contains('kişisel kutu istisna listesinde: $name'),
        );
      }
    });

    test('kimsenin açmadığı ad (iki listede de)', () {
      expectOnly(
        _problems(sources, encrypted: {..._encryptedBoxes, 'olu_kutu'}),
        'şifreli listede ama şifreli açan yok: olu_kutu',
      );
      expectOnly(
        _problems(
          sources,
          plain: {..._plainBoxes, 'olu_kutu': 'yeterince uzun bir gerekçe'},
        ),
        'istisna listesinde ama düz açan yok: olu_kutu',
      );
    });

    test('kişisel kutu düz açılıp istisna listesine taşınır', () {
      final path = sources.keys.singleWhere(
        (k) => k.endsWith('/finance_prefs_store.dart'),
      );
      final problems = _problems(
        edited(
          path,
          'EncryptedBoxOpener.open(financePrefsBoxName)',
          'Hive.openBox(financePrefsBoxName)',
        ),
        encrypted: _encryptedBoxes.difference({'finance_prefs'}),
        plain: {
          ..._plainBoxes,
          'finance_prefs': 'yeterince uzun ama yanlış bir gerekçe',
        },
      );
      expect(problems, ['kişisel kutu istisna listesinde: finance_prefs']);
    });

    test('kişisel kutu yalnız listede taşınır', () {
      expect(
        _problems(
          sources,
          encrypted: _encryptedBoxes.difference({'bloodwork_entries'}),
          plain: {
            ..._plainBoxes,
            'bloodwork_entries': 'yeterince uzun ama yanlış bir gerekçe',
          },
        ),
        contains('kişisel kutu istisna listesinde: bloodwork_entries'),
      );
    });

    test('hassas ad HiveService kümesinden düşer → düz açılırdı', () {
      final problems = _problems(
        edited(
          'lib/core/storage/hive_service.dart',
          '    _financeRulesBoxName,\n    _healthBaselinesRollingBoxName,',
          '    _healthBaselinesRollingBoxName,',
        ),
      );
      expect(
        problems,
        contains('şifreli listede ama şifreli açan yok: finance_rules'),
      );
      expect(problems, contains(contains('düz açılan kutu istisna değil')));
    });

    test('gerekçesiz istisna', () {
      expectOnly(
        _problems(sources, plain: {..._plainBoxes, 'app_meta': ''}),
        'gerekçesiz istisna: app_meta',
      );
    });

    test('şifreli açılışta Hive kurtarması açık bırakılır', () {
      expectOnly(
        _problems(plus("f(c) => Hive.openBox('lifeos', encryptionCipher: c);")),
        'şifreli açılış kurtarma açık',
      );
    });

    test('yeni ya da anahtarsız veri tabanı', () {
      expect(
        _problems(plus("f(d) => NativeDatabase(File('\$d/' 'notlar.db'));")),
        containsAll([
          'veri tabanı dosyası listede yok: notlar.db',
          contains('anahtarsız veri tabanı'),
        ]),
      );
    });
  });
}
