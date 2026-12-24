import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/core/database/finance_rollback_point.dart';
import 'package:lifeos/core/export/export_value_codec.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/today/domain/models/daily_models.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';

const _secretSentinel = 'SENTINEL-SECRET-VALUE-91827';

class _NoJson {
  _NoJson(this.x);
  final int x;
}

/// Her tabloya (PRAGMA table_info ile) n satır yazar: sütun tipine göre
/// benzersiz değer. Dönen: tablo → satır sayısı.
Future<Map<String, int>> _fill(GeneratedDatabase db) async {
  await db.customStatement('PRAGMA foreign_keys = OFF');
  final counts = <String, int>{};
  var i = 0;
  for (final t in db.allTables) {
    final name = t.actualTableName;
    final n = (i++ % 3) + 1;
    final cols = await db.customSelect('PRAGMA table_info("$name")').get();
    for (var r = 1; r <= n; r++) {
      final names = <String>[];
      final vals = <String>[];
      for (final c in cols) {
        final type = (c.read<String>('type')).toUpperCase();
        final isPk = c.read<int>('pk') > 0;
        // Varsayılanı olan sütunu veri tabanına bırak (CHECK kısıtları).
        if (!isPk && c.readNullable<String>('dflt_value') != null) continue;
        names.add('"${c.read<String>('name')}"');
        if (type.contains('INT') || type.contains('BOOL')) {
          vals.add(isPk ? '$r' : '1');
        } else if (type.contains('REAL') || type.contains('DOUBLE')) {
          vals.add('$r.5');
        } else if (type.contains('BLOB')) {
          vals.add("x'0102'");
        } else {
          vals.add("'v${name}_$r'");
        }
      }
      await db.customStatement(
        'INSERT INTO "$name" (${names.join(',')}) VALUES (${vals.join(',')})',
      );
    }
    counts[name] = n;
  }
  return counts;
}

Map<String, String> _unzip(List<int> bytes) => {
  for (final f in ZipDecoder().decodeBytes(bytes).files)
    if (f.isFile) f.name: utf8.decode(f.content as List<int>),
};

void main() {
  late Directory tmp;
  late AppDatabase main_;
  late BrainDatabase brain;
  late Map<String, int> counts;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('full_export_test');
    Hive.init(tmp.path);
    // Uygulama bu kutuları `Box<Map>` açar; dışa aktarım da Map tipiyle açar.
    final entries = await Hive.openBox<Map>('lifeos_category_entries');
    await entries.put('guest::e1', {
      'title': 'koşu',
      'at': DateTime.utc(2026, 1, 2),
    });
    await entries.put('guest::e2', {'title': 'okuma'});
    final meta = await Hive.openBox<Map>('app_meta');
    await meta.put('bloodType', {'v': 'AB-negatif-benzersiz'});
    await meta.put('api_key', {'v': _secretSentinel});
    final secure = await Hive.openBox<dynamic>('secure_settings');
    await secure.put('anything', _secretSentinel);
    final reg = await Hive.openBox<dynamic>('box_cipher_registry');
    await reg.put('app_meta', true);
  });

  setUp(() async {
    main_ = AppDatabase.forTesting(NativeDatabase.memory());
    brain = BrainDatabase(NativeDatabase.memory());
    counts = {...await _fill(main_), ...await _fill(brain)};
  });

  tearDown(() async {
    await main_.close();
    await brain.close();
  });

  tearDownAll(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  FullExportService service({int pageSize = 500}) => FullExportService(
    databases: {'app_database': main_, 'brain_database': brain},
    appVersion: '9.9.9',
    pageSize: pageSize,
    clock: () => DateTime.utc(2026, 12, 11),
    brainCellIds: (_) async => null, // synthetic rows: explicitly unfiltered
  );

  test(
    'her tablonun satır sayısı = JSON dizi uzunluğu (sayfalı okuma)',
    () async {
      // pageSize 1: tablo başına birden çok sayfa.
      final zip = _unzip(await service(pageSize: 1).buildZip());
      final planned = service().plannedTables();
      expect(planned.length, greaterThan(40));
      for (final t in planned) {
        final arr = jsonDecode(zip['db/${t.table}.json']!) as List;
        // Finans tabloları sahip süzgecinden geçer: _fill satırları sahipsiz
        // (owner_ref '') arşivdir, dışa aktarıma girmez (bkz. owner testi).
        final financeTable =
            t.source == 'app_database' &&
            (financeRollbackTables.contains(t.table) ||
                t.table == 'capture_candidates' ||
                t.table == 'pending_capture_drafts');
        // Rows of a person: this test has no ownership record, so the rows
        // without an owner are nobody's (`owned_rows_test` covers them).
        final owned = t.source == 'app_database' && OwnedRows.covers(t.table);
        expect(
          arr.length,
          financeTable || owned ? 0 : counts[t.table],
          reason: t.table,
        );
      }
      expect(zip.containsKey('db/vectors.json'), isFalse);
      // Satır içeriği gerçekten yazılmış (yalnız sayı değil).
      const firstTable = 'programs';
      expect(zip['db/$firstTable.json'], contains(firstTable));
    },
  );

  test('manifest dosyaları = ZIP dosyaları; kapsam dışı gerekçeli', () async {
    final zip = _unzip(await service().buildZip());
    final manifest = jsonDecode(zip['manifest.json']!) as Map;
    expect(manifest['format_version'], 1);
    expect(manifest['app_version'], '9.9.9');
    expect(manifest['exported_at'], '2026-12-11T00:00:00.000Z');
    expect(manifest['restorable'], false);
    final listed = {for (final f in manifest['files'] as List) f['path']};
    final inZip = zip.keys
        .where((k) => k.startsWith('db/') || k.startsWith('boxes/'))
        .toSet();
    expect(listed, inZip);
    for (final f in manifest['files'] as List) {
      final arr = jsonDecode(zip[f['path']]!) as List;
      expect(f['rows'], arr.length, reason: f['path'] as String);
    }
    final out = manifest['out_of_scope'] as List;
    expect(out.map((e) => e['name']).toSet(), {
      ...FullExportService.excludedBoxes.keys,
      ...FullExportService.excludedTables.keys,
    });
    for (final e in out) {
      expect((e['reason'] as String).trim(), isNotEmpty);
    }
    expect(
      zip['README.txt'],
      allOf(contains('UNENCRYPTED'), contains('ŞİFRESİZ')),
    );
  });

  test('ZIP içinde sır yok: sır kutuları ve anahtar adları 0', () async {
    final zip = _unzip(await service().buildZip());
    for (final name in FullExportService.excludedBoxes.keys) {
      expect(zip.containsKey('boxes/$name.json'), isFalse, reason: name);
    }
    expect(zip.keys.any((k) => k.contains('secure_settings')), isFalse);
    expect(zip.keys.any((k) => k.contains('box_cipher_registry')), isFalse);
    for (final e in zip.entries) {
      if (e.key == 'manifest.json' || e.key == 'README.txt') continue;
      expect(e.value, isNot(contains(_secretSentinel)), reason: e.key);
      expect(e.value, isNot(contains('api_key')), reason: e.key);
    }
    final meta = jsonDecode(zip['boxes/app_meta.json']!) as List;
    expect(meta.map((e) => e['key']), isNot(contains('api_key')));
    final fileMeta =
        (jsonDecode(zip['manifest.json']!) as Map)['files'] as List;
    final m = fileMeta.firstWhere((f) => f['path'] == 'boxes/app_meta.json');
    expect(m['redacted_keys'], 1);
  });

  test(
    'Hive: Map olduğu gibi, toJson\'suz tip işaretlenir, eksik kutu boş',
    () async {
      final zip = _unzip(await service().buildZip());
      final entries =
          jsonDecode(zip['boxes/lifeos_category_entries.json']!) as List;
      expect(entries.length, 2);
      final e1 = entries.firstWhere((e) => e['key'] == 'guest::e1');
      expect(e1['value'], {'title': 'koşu', 'at': '2026-01-02T00:00:00.000Z'});
      final manifest = jsonDecode(zip['manifest.json']!) as Map;
      final files = manifest['files'] as List;
      final absent = files.firstWhere(
        (f) => f['path'] == 'boxes/lifeos_tombstones.json',
      );
      expect(absent['present_on_device'], false);
      expect(zip['boxes/lifeos_tombstones.json'], '[]');
      // 51: YENİ-10f `app_meta_personal` (app_meta'dan taşınan kişisel veri).
      // 52: L2-018 `health_v2_cache`.
      expect(FullExportService.userBoxes.length, 52);
    },
  );

  test(
    'kodlayıcı: toJson\'suz tip sessizce düşmez, işaretlenir ve sayılır',
    () {
      final codec = ExportValueCodec();
      final out = codec.encode({
        'obj': _NoJson(3),
        'list': [1, 2.5, double.nan],
        'bytes': Uint8List.fromList([1, 2]),
      });
      expect(out, {
        'obj': {r'$unserializable': '_NoJson'},
        'list': [1, 2.5, 'NaN'],
        'bytes': {r'$blob_base64': 'AQI='},
      });
      expect(codec.unserializable, 1);
      expect(jsonEncode(out), isNotEmpty);
    },
  );

  test('kodlayıcı: toJson içinde herhangi bir hata değeri işaretler', () {
    final codec = ExportValueCodec();
    final out = codec.encode({'a': _ThrowingJson(), 'ok': 1});
    expect(out, {
      'a': {r'$unserializable': '_ThrowingJson', 'error': 'FormatException'},
      'ok': 1,
    });
    expect(codec.unserializable, 1);
    expect(jsonEncode(out), isNot(contains('MESAJ-SIZMAMALI')));
  });

  test('sır adı süzgeci: yeni adlar yakalanır, masum adlar geçer', () {
    final codec = ExportValueCodec();
    for (final k in [
      'token',
      'authToken',
      'auth_token',
      'id_token',
      'secret',
      'clientSecret',
      'credentials',
      'bearer',
      'jwt',
      'private_key',
    ]) {
      expect(codec.isSensitiveKey(k), isTrue, reason: k);
    }
    for (final k in ['pinned', 'bearing', 'title', 'jwtx', 'tokenless']) {
      expect(codec.isSensitiveKey(k), isFalse, reason: k);
    }
  });

  test('Drift satırında sır adlı sütun süzülür; manifestte sayılır', () async {
    await main_.customStatement(
      'CREATE TABLE probe_secrets (id INTEGER, name TEXT, auth_token TEXT, '
      'refreshToken TEXT)',
    );
    await main_.customStatement(
      "INSERT INTO probe_secrets VALUES (1, 'ad1', '$_secretSentinel', 'x1')",
    );
    await main_.customStatement(
      "INSERT INTO probe_secrets VALUES (2, 'ad2', '$_secretSentinel', 'x2')",
    );
    final dump = await service().dumpTable(main_, 'probe_secrets');
    expect(dump.rows, 2);
    expect(dump.redacted, 4);
    expect(dump.json, isNot(contains(_secretSentinel)));
    expect(dump.json, isNot(contains('auth_token')));
    expect(dump.json, contains('ad1'));
    // Gerçek tablolar da manifestte `redacted_keys` taşır (sütun yoksa 0).
    final zip = _unzip(await service().buildZip());
    final files = (jsonDecode(zip['manifest.json']!) as Map)['files'] as List;
    final t = files.firstWhere((f) => f['type'] == 'drift_table');
    expect(t['redacted_keys'], 0);
    expect(t['unserializable_values'], 0);
  });

  test(
    r'DailySummary gerçek nesnesi serileşir, $unserializable DEĞİL',
    () async {
      final summary = DailySummary(
        health: const DailyHealthData(
          fitnessProgramName: 'PPL',
          fitnessProgress: 0.5,
          isFitnessCompleted: false,
          caloriesConsumed: TrackedValue(manual: 1800),
          caloriesGoal: 2200,
          waterIntakeMl: TrackedValue(auto: 900),
          nextMeal: 'akşam',
          dietProgress: 0.7,
          sleepDuration: TrackedValue(),
          sleepEfficiency: TrackedValue(),
          sleepTargetMet: true,
          stress: ComputedStress(score: 40, label: 'orta', breakdown: []),
          meds: [],
        ),
        education: const DailyEducationData(
          focusedMinutes: 30,
          goalMinutes: 60,
          activeTasks: [
            DailyTask(
              title: 'okuma-benzersiz',
              progress: 0.2,
              isCompleted: false,
            ),
          ],
          completedTasks: [],
        ),
        finance: const DailyFinanceData(
          todayNetChange: 1,
          todayIncome: 2,
          todayExpense: 1,
          todaySavings: 1,
          intradayTrend: [1.0, 2.0],
        ),
        life: const DailyLifeData(alignmentScore: 77, aiComment: 'yorum'),
        date: DateTime.utc(2026, 12, 10),
      );
      final svc = FullExportService(
        databases: const {},
        appVersion: '9.9.9',
        boxOpener: (name) async => name == 'daily_summaries'
            ? _FakeBox({'guest::2026-12-10': summary})
            : null,
      );
      final zip = _unzip(await svc.buildZip());
      final json = zip['boxes/daily_summaries.json']!;
      expect(json, isNot(contains('unserializable')));
      final item = (jsonDecode(json) as List).single as Map;
      final v = item['value'] as Map;
      expect(v['date'], '2026-12-10T00:00:00.000Z');
      expect((v['life'] as Map)['alignmentScore'], 77);
      expect((v['finance'] as Map)['todayIncome'], 2);
      expect(json, contains('okuma-benzersiz'));
      expect((v['health'] as Map)['fitnessProgramName'], 'PPL');
      final files = (jsonDecode(zip['manifest.json']!) as Map)['files'] as List;
      final f = files.firstWhere(
        (f) => f['path'] == 'boxes/daily_summaries.json',
      );
      expect(f['unserializable_values'], 0);
    },
  );

  test(
    'dışa aktarım önceden açık kutuyu kapatmaz; kendi düz açtığını kapatır',
    () async {
      EncryptedBoxOpener.debugCipherProvider = () async => null;
      addTearDown(() => EncryptedBoxOpener.debugCipherProvider = null);
      final pre = await Hive.openBox<Map>('lifeos_lifestyle');
      await pre.put('guest::k', {'x': 'v'});
      await pre.close();
      expect(Hive.isBoxOpen('lifeos_lifestyle'), isFalse);

      final zip = _unzip(await service().buildZip());
      expect(zip['boxes/lifeos_lifestyle.json'], contains('"v"'));
      // Kendi açtığı kapandı; zaten açık olan (app_meta) açık kaldı.
      expect(Hive.isBoxOpen('lifeos_lifestyle'), isFalse);
      expect(Hive.isBoxOpen('app_meta'), isTrue);
      await Hive.deleteBoxFromDisk('lifeos_lifestyle');
    },
  );

  test(
    'şifreli user_profile kutusu (kan grubu, kronik hastalık) ZIP dökümünde',
    () async {
      EncryptedBoxOpener.debugCipherProvider = () async =>
          HiveAesCipher(List<int>.generate(32, (i) => i + 1));
      addTearDown(() => EncryptedBoxOpener.debugCipherProvider = null);
      final pre = await EncryptedBoxOpener.open<dynamic>('user_profile');
      await pre.put('guest::profile', {
        'name': 'Ada',
        'bloodType': '0-profil-benzersiz',
        'chronicDiseases': ['astim-benzersiz'],
        'allergies': 'fistik',
        'heightCm': 170.5,
      });
      await pre.close();
      expect(
        await EncryptedBoxOpener.registeredBoxNames(),
        contains('user_profile'),
      );

      final zip = _unzip(await service().buildZip());
      final json = zip['boxes/user_profile.json']!;
      final item = (jsonDecode(json) as List).single as Map;
      expect(item['key'], 'guest::profile');
      final v = item['value'] as Map;
      expect(v['bloodType'], '0-profil-benzersiz');
      expect(v['chronicDiseases'], ['astim-benzersiz']);
      expect(v['heightCm'], 170.5);
      final files = (jsonDecode(zip['manifest.json']!) as Map)['files'] as List;
      final f = files.firstWhere((f) => f['path'] == 'boxes/user_profile.json');
      expect(f['rows'], 1);
      expect(f['redacted_keys'], 0);
      // Dışa aktarım kutuyu kapatmaz (#432 kuralı); deleteBoxFromDisk kapatır.
      expect(Hive.isBoxOpen('user_profile'), isTrue);
      // Uygulamanın tipiyle (UserProfileStore: dynamic) açık kaldı, Map değil.
      expect(Hive.box<dynamic>('user_profile') is Box<Map>, isFalse);
      await Hive.deleteBoxFromDisk('user_profile');

      // Uygulama kutuyu dynamic açık tutarken dışa aktarım hata vermez.
      final live = await EncryptedBoxOpener.open<dynamic>('user_profile');
      await live.put('guest::profile', {'bloodType': 'canli-benzersiz'});
      final zip2 = _unzip(await service().buildZip());
      expect((jsonDecode(zip2['manifest.json']!) as Map)['errors'], isEmpty);
      expect(zip2['boxes/user_profile.json'], contains('canli-benzersiz'));
      await Hive.deleteBoxFromDisk('user_profile');
    },
  );

  test('şifreli app_meta_personal (hatırlatıcı, OKR) ZIP dökümünde; '
      'app_meta\'dan taşınan kişisel veri dışa aktarımdan düşmez', () async {
    EncryptedBoxOpener.debugCipherProvider = () async =>
        HiveAesCipher(List<int>.generate(32, (i) => i + 1));
    addTearDown(() => EncryptedBoxOpener.debugCipherProvider = null);
    addTearDown(() => Hive.deleteBoxFromDisk('app_meta_personal'));
    final box = await EncryptedBoxOpener.open<dynamic>('app_meta_personal');
    await box.put('guest::reminders', [
      {'title': 'hatirlatici-benzersiz'},
    ]);
    await box.put('guest::okrObjectives', [
      {'title': 'okr-benzersiz'},
    ]);

    final zip = _unzip(await service().buildZip());
    final json = zip['boxes/app_meta_personal.json']!;
    expect(json, contains('hatirlatici-benzersiz'));
    expect(json, contains('okr-benzersiz'));
    final files = (jsonDecode(zip['manifest.json']!) as Map)['files'] as List;
    final f = files.firstWhere(
      (f) => f['path'] == 'boxes/app_meta_personal.json',
    );
    expect(f['rows'], 2);
    expect((jsonDecode(zip['manifest.json']!) as Map)['errors'], isEmpty);
    // Uygulamanın tipiyle (PersonalMetaBox: dynamic) açık kaldı, Map değil.
    expect(Hive.box<dynamic>('app_meta_personal') is Box<Map>, isFalse);
  });

  test('hesap kapsamı anahtarlı kutular (yeniden eşitleme yedeği, bugün odak '
      'alanları): yalnız geçerli hesabın kaydı dökülür', () async {
    EncryptedBoxOpener.debugCipherProvider = () async =>
        HiveAesCipher(List<int>.generate(32, (i) => i + 1));
    addTearDown(() => EncryptedBoxOpener.debugCipherProvider = null);
    ScopeService.setCurrentUserId('hesap-a');
    addTearDown(() => ScopeService.setCurrentUserId(null));
    const names = ['resync_backups', 'today_focus'];
    for (final name in names) {
      addTearDown(() => Hive.deleteBoxFromDisk(name));
      final box = await EncryptedBoxOpener.open<dynamic>(name);
      await box.put('hesap-a', {'r1': 'a-$name-benzersiz'});
      await box.put('hesap-b', {'r1': 'b-$name-benzersiz'});
      await box.put(ScopeService.guestScope, {'r1': 'misafir-benzersiz'});
    }

    final zip = _unzip(await service().buildZip());
    final files = (jsonDecode(zip['manifest.json']!) as Map)['files'] as List;
    for (final name in names) {
      final json = zip['boxes/$name.json']!;
      expect(json, contains('a-$name-benzersiz'), reason: name);
      expect(json, isNot(contains('b-$name-benzersiz')), reason: name);
      expect(json, isNot(contains('misafir-benzersiz')), reason: name);
      final f = files.firstWhere((f) => f['path'] == 'boxes/$name.json');
      expect(f['rows'], 1, reason: name);
      expect(Hive.box<dynamic>(name) is Box<Map>, isFalse, reason: name);
    }
  });

  // LIFE-245: `<scope>::` anahtarlı hesap kapsamlı kutular (kategoriler,
  // kayıtlar, planlar, profil, seri...) yalnız geçerli hesabın kaydını döker.
  test(
    'hesap kapsamlı kutular: başka hesap, misafir ve kapsamsız kayıt ZIP\'te '
    'yok; yalnız geçerli hesabınki var',
    () async {
      EncryptedBoxOpener.debugCipherProvider = () async =>
          HiveAesCipher(List<int>.generate(32, (i) => i + 1));
      addTearDown(() => EncryptedBoxOpener.debugCipherProvider = null);
      ScopeService.setCurrentUserId('hesap-b');
      addTearDown(() => ScopeService.setCurrentUserId(null));
      final names = HiveService.allAccountScopedBoxNames
          .intersection(FullExportService.userBoxes.toSet())
          // Not boxes of maps: covered by `owned_record_stores_test` and
          // `owned_archive_stores_test`.
          .difference({'daily_summaries', 'lifeos_events', 'lifeos_snapshots'})
          .toList();
      expect(names, isNotEmpty);
      expect(
        names,
        containsAll([
          'user_profile',
          'streak_day_statuses',
          'health_daily_entries', // LIFE-246
        ]),
      );
      final expectedExcluded = <String, int>{};
      for (final name in names) {
        final Box<dynamic> box;
        if (Hive.isBoxOpen(name)) {
          box = Hive.box<Map>(name);
        } else {
          addTearDown(() async {
            await Hive.deleteBoxFromDisk(name);
            // The file is gone, so its mark in the registry goes too.
            final registry = Hive.box<dynamic>('box_cipher_registry');
            await registry.delete(name.toLowerCase());
          });
          // Uygulamanın tipiyle aç (dışa aktarım aynı tiple açık kutuyu alır).
          box = FullExportService.boxValueType(name) == 'dynamic'
              ? await EncryptedBoxOpener.open<dynamic>(name)
              : await EncryptedBoxOpener.open<Map>(name);
        }
        final before = box.length;
        await box.put('hesap-a::x', {'r': 'a-$name-benzersiz'});
        await box.put('hesap-b::x', {'r': 'b-$name-benzersiz'});
        await box.put('guest::x', {'r': 'misafir-$name-benzersiz'});
        await box.put('kapsamsiz', {'r': 'eski-$name-benzersiz'});
        addTearDown(() async {
          for (final k in [
            'hesap-a::x',
            'hesap-b::x',
            'guest::x',
            'kapsamsiz',
          ]) {
            await box.delete(k);
          }
        });
        expectedExcluded[name] = before + 3;
      }

      final zip = _unzip(await service().buildZip());
      final files = (jsonDecode(zip['manifest.json']!) as Map)['files'] as List;
      for (final name in names) {
        final json = zip['boxes/$name.json'];
        expect(json != null, isTrue, reason: '$name ${zip['manifest.json']}');
        expect(json, contains('b-$name-benzersiz'), reason: name);
        expect(json, isNot(contains('a-$name-benzersiz')), reason: name);
        expect(json, isNot(contains('misafir-$name-benzersiz')), reason: name);
        expect(json, isNot(contains('eski-$name-benzersiz')), reason: name);
        final f = files.firstWhere((f) => f['path'] == 'boxes/$name.json');
        expect(f['rows'], 1, reason: name);
        expect(f['scope_excluded_rows'], expectedExcluded[name], reason: name);
      }
    },
  );

  test(
    'dışa aktarım deftersiz düz kutuyu şifreli göce SOKMAZ (yazma yok)',
    () async {
      // Anahtar var: eski varsayılan açıcı düz kutuyu göçe sokardı.
      EncryptedBoxOpener.debugCipherProvider = () async =>
          HiveAesCipher(List<int>.generate(32, (i) => i + 1));
      addTearDown(() => EncryptedBoxOpener.debugCipherProvider = null);
      for (final name in ['lifeos_daily', 'lifeos_events']) {
        final pre = await Hive.openBox<dynamic>(name);
        // lifeos_events uygulamada String değerli açılır (boxValueType).
        await pre.put(
          'guest::k1',
          name == 'lifeos_events'
              ? '$name-benzersiz'
              : {'v': '$name-benzersiz'},
        );
        await pre.close();
      }

      final zip = _unzip(await service().buildZip());
      expect(
        zip['boxes/lifeos_daily.json'],
        contains('lifeos_daily-benzersiz'),
      );
      expect(
        zip['boxes/lifeos_events.json'],
        contains('lifeos_events-benzersiz'),
      );

      for (final name in ['lifeos_daily', 'lifeos_events']) {
        // Göç izi yok: hazırlık kopyası yok, deftere işlenmedi.
        expect(await Hive.boxExists('${name}__enc'), isFalse);
        expect(
          await EncryptedBoxOpener.registeredBoxNames(),
          isNot(contains(name)),
        );
        // LIFE-257: kendi düz açtığı kutuyu kapatır; uygulamanın açtığı
        // biçimde (düz) yeniden aç: veri aynı.
        expect(Hive.isBoxOpen(name), isFalse);
        final again = await Hive.openBox<dynamic>(name, crashRecovery: false);
        expect(
          again.get('guest::k1'),
          name == 'lifeos_events'
              ? '$name-benzersiz'
              : {'v': '$name-benzersiz'},
        );
        await again.close();
        await Hive.deleteBoxFromDisk(name);
      }
    },
  );

  test('kutu açılışı hata verirse döküm tamamlanır: complete=false', () async {
    final svc = FullExportService(
      databases: {'app_database': main_},
      appVersion: '9.9.9',
      boxOpener: (name) async {
        if (name == 'lifeos_daily') {
          throw StateError('MESAJ-SIZMAMALI $_secretSentinel');
        }
        return null;
      },
    );
    final zip = _unzip(await svc.buildZip());
    final manifest = jsonDecode(zip['manifest.json']!) as Map;
    expect(manifest['complete'], false);
    expect(manifest['errors'], [
      {'name': 'lifeos_daily', 'type': 'hive_box', 'error_type': 'StateError'},
    ]);
    expect(zip.containsKey('boxes/lifeos_daily.json'), isFalse);
    expect(zip.values.join(), isNot(contains('MESAJ-SIZMAMALI')));
    expect(zip['README.txt'], contains('INCOMPLETE'));
    // Hatasız dökümde complete=true ve errors boş.
    final ok = jsonDecode(_unzip(await service().buildZip())['manifest.json']!);
    expect(ok['complete'], true);
    expect(ok['errors'], isEmpty);
  });
}

class _ThrowingJson {
  Object toJson() => throw const FormatException('MESAJ-SIZMAMALI');
}

/// Yalnız `keys`/`get`/`close` uygulanan sahte kutu.
class _FakeBox implements Box<dynamic> {
  _FakeBox(this._m);
  final Map<dynamic, dynamic> _m;

  @override
  Iterable<dynamic> get keys => _m.keys;

  @override
  dynamic get(dynamic key, {dynamic defaultValue}) => _m[key] ?? defaultValue;

  @override
  Future<void> close() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
