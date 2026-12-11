import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/export/export_value_codec.dart';
import 'package:lifeos/core/export/full_export_service.dart';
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
    final entries = await Hive.openBox<dynamic>('lifeos_category_entries');
    await entries.put('e1', {'title': 'koşu', 'at': DateTime.utc(2026, 1, 2)});
    await entries.put('e2', {'title': 'okuma'});
    final meta = await Hive.openBox<dynamic>('app_meta');
    await meta.put('bloodType', 'AB-negatif-benzersiz');
    await meta.put('api_key', _secretSentinel);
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
        expect(arr.length, counts[t.table], reason: t.table);
      }
      expect(zip.containsKey('db/vectors.json'), isFalse);
      // Satır içeriği gerçekten yazılmış (yalnız sayı değil).
      final firstTable = planned.first.table;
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
      final e1 = entries.firstWhere((e) => e['key'] == 'e1');
      expect(e1['value'], {'title': 'koşu', 'at': '2026-01-02T00:00:00.000Z'});
      final manifest = jsonDecode(zip['manifest.json']!) as Map;
      final files = manifest['files'] as List;
      final absent = files.firstWhere(
        (f) => f['path'] == 'boxes/lifeos_tombstones.json',
      );
      expect(absent['present_on_device'], false);
      expect(zip['boxes/lifeos_tombstones.json'], '[]');
      expect(FullExportService.userBoxes.length, 47);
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
}
