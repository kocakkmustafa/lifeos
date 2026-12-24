import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/database/finance_rollback_point.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/finance/data/finance_export_owner_scope.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';

const _a = 'owner-A';
const _b = 'owner-B';
final _refA = FinanceOwnerRefs.forScope(_a);
final _refB = FinanceOwnerRefs.forScope(_b);

/// Sahip sütunlu tablolar: 7 finans + yakalama aday/taslakları (ham metin).
final _ownedTables = [
  ...financeRollbackTables,
  'capture_candidates',
  'pending_capture_drafts',
];
const _rowBoxes = [
  'finance_daily_entries',
  'finance_portfolio_assets',
  'finance_rules',
  'finance_bridge_journal',
];

Map<String, String> _unzip(List<int> bytes) => {
  for (final f in ZipDecoder().decodeBytes(bytes).files)
    if (f.isFile) f.name: utf8.decode(f.content as List<int>),
};

/// Her finans tablosuna sahip başına bir satır; metin sütunları sahibe özgü.
Future<void> _seedFinance(AppDatabase db, String ref, int n) async {
  await db.customStatement('PRAGMA foreign_keys = OFF');
  for (final name in _ownedTables) {
    final cols = await db.customSelect('PRAGMA table_info("$name")').get();
    final names = <String>[];
    final vals = <String>[];
    for (final c in cols) {
      final col = c.read<String>('name');
      final type = c.read<String>('type').toUpperCase();
      final isPk = c.read<int>('pk') > 0;
      if (col == 'owner_ref') {
        names.add('"owner_ref"');
        vals.add("'$ref'");
        continue;
      }
      if (!isPk && c.readNullable<String>('dflt_value') != null) continue;
      names.add('"$col"');
      if (type.contains('INT') || type.contains('BOOL')) {
        vals.add(isPk ? '$n' : '1');
      } else if (type.contains('REAL') || type.contains('DOUBLE')) {
        vals.add('$n.5');
      } else if (type.contains('BLOB')) {
        vals.add("x'0102'");
      } else {
        vals.add("'SECRET-$ref-$name'");
      }
    }
    await db.customStatement(
      'INSERT INTO "$name" (${names.join(',')}) VALUES (${vals.join(',')})',
    );
  }
}

void main() {
  late Directory tmp;
  late AppDatabase db;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('export_owner_test');
    Hive.init(tmp.path);
    // 59b: kutular uygulamanın tipiyle (Map) açılır (Hive CE katı tip).
    for (final box in _rowBoxes) {
      final b = await Hive.openBox<Map>(box);
      await b.put('e1', FinanceOwnerEnvelope.stamp({'n': 'A-$box'}, _refA));
      await b.put('e2', FinanceOwnerEnvelope.stamp({'n': 'B-$box'}, _refB));
      await b.put('e3', {'n': 'LEGACY-$box'});
    }
    final snaps = await Hive.openBox<Map>('finance_portfolio_snapshots');
    await snaps.put(FinanceOwnerEnvelope.qualifiedKey(_refA, 'd'), {
      'n': 'A-snap',
    });
    await snaps.put(FinanceOwnerEnvelope.qualifiedKey(_refB, 'd'), {
      'n': 'B-snap',
    });
    await snaps.put('2026-01-01', {'n': 'LEGACY-snap'});
    final prefs = await Hive.openBox<dynamic>('finance_prefs');
    await prefs.put(FinanceOwnerEnvelope.qualifiedKey(_refA, 'k'), 'PREF-A');
    await prefs.put(FinanceOwnerEnvelope.qualifiedKey(_refB, 'k'), 'PREF-B');
    await prefs.put('legacy_key', 'PREF-LEGACY');
  });

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await _seedFinance(db, _refA, 1);
    await _seedFinance(db, _refB, 2);
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  tearDownAll(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  FullExportService service() => FullExportService(
    databases: {'app_database': db},
    appVersion: '9.9.9',
    clock: () => DateTime.utc(2026, 12, 11),
    financeScope: FinanceExportOwnerScope.capture,
  );

  test(
    'dışa aktarım yalnız o anki finans sahibinin kayıtlarını verir',
    () async {
      ScopeService.setCurrentUserId(_a);
      final zip = _unzip(await service().buildZip());
      for (final name in _ownedTables) {
        final rows = jsonDecode(zip['db/$name.json']!) as List;
        expect(rows.length, 1, reason: name);
        expect(zip['db/$name.json'], contains('SECRET-$_refA-$name'));
      }
      for (final box in _rowBoxes) {
        final z = zip['boxes/$box.json']!;
        expect(jsonDecode(z) as List, hasLength(1), reason: box);
        expect(z, contains('A-$box'));
      }
      expect(zip['boxes/finance_portfolio_snapshots.json'], contains('A-snap'));
      final manifest = jsonDecode(zip['manifest.json']!) as Map;
      final files = {
        for (final f in manifest['files'] as List)
          f['path'] as String: f as Map,
      };
      expect(files['db/finance_transactions.json']!['owner_filtered'], true);
      expect(files['db/finance_transactions.json']!['owner_excluded_rows'], 1);
      expect(
        files['boxes/finance_daily_entries.json']!['owner_excluded_rows'],
        2,
      );
      expect(files['boxes/finance_prefs.json']!['owner_excluded_rows'], 2);
      expect(files['boxes/lifeos.json']!.containsKey('owner_filtered'), false);
      expect(zip['boxes/finance_prefs.json'], contains('PREF-A'));
      // Öbür sahibin ve sahipsiz arşivin benzersiz dizgeleri ZIP'te 0.
      for (final e in zip.entries) {
        for (final other in [
          'SECRET-$_refB',
          'B-finance_',
          'B-snap',
          'LEGACY-',
          'PREF-B',
          'PREF-LEGACY',
          'legacy_key',
        ]) {
          expect(e.value, isNot(contains(other)), reason: '${e.key} $other');
        }
      }
    },
  );

  // L2-083: the people cards of the main box go out only for their owner;
  // another account's, the guest's and the bare cards of the device never.
  test('people cards: only the current owner\'s are exported', () async {
    final main = Hive.isBoxOpen('lifeos')
        ? Hive.box<dynamic>('lifeos')
        : await Hive.openBox<dynamic>('lifeos');
    await main.put(PeopleCardKeys.keyOf(_a), ['PEOPLE-OWN']);
    await main.put(PeopleCardKeys.keyOf(_b), ['PEOPLE-OTHER']);
    await main.put(PeopleCardKeys.keyOf('guest'), ['PEOPLE-GUEST']);
    await main.put(PeopleCardKeys.legacyKey, ['PEOPLE-BARE']);
    addTearDown(() async {
      for (final k in [
        PeopleCardKeys.keyOf(_a),
        PeopleCardKeys.keyOf(_b),
        PeopleCardKeys.keyOf('guest'),
        PeopleCardKeys.legacyKey,
      ]) {
        await main.delete(k);
      }
    });
    // No readable decision about the old memory: the bare cards go to nobody.
    ScopeService.setCurrentUserId(_a);
    final zip = _unzip(await service().buildZip());
    expect(zip['boxes/lifeos.json'], contains('PEOPLE-OWN'));
    for (final e in zip.entries) {
      for (final other in ['PEOPLE-OTHER', 'PEOPLE-GUEST', 'PEOPLE-BARE']) {
        expect(e.value, isNot(contains(other)), reason: '${e.key} $other');
      }
    }
  });

  test('sahip yoksa finans türleri boş ve gerekçeli', () async {
    // Oturum yokken misafir alanı sahiptir; sahibi çözülemeyen durum için
    // kaynağı hazır olmayan duruma getir.
    final zip = _unzip(await service().buildZip());
    ScopeService.setCurrentUserId(null);
    final manifest = jsonDecode(zip['manifest.json']!) as Map;
    final f = (manifest['files'] as List).firstWhere(
      (f) => f['path'] == 'db/assets.json',
    );
    // Misafir: A ve B'nin satırı misafirin değildir.
    expect(zip['db/assets.json'], '[]');
    expect(f['owner_filtered'], true);
    expect(f['owner_excluded_rows'], 2);
    expect(zip['boxes/finance_daily_entries.json'], '[]');
    expect(zip['boxes/finance_prefs.json'], '[]');
  });

  test('süzgeç verilmezse finans boş (güvenli varsayılan)', () async {
    ScopeService.setCurrentUserId(_a);
    final bare = FullExportService(
      databases: {'app_database': db},
      appVersion: '9.9.9',
    );
    final zip = _unzip(await bare.buildZip());
    expect(zip['db/finance_transactions.json'], '[]');
    expect(zip['boxes/finance_daily_entries.json'], '[]');
  });

  test('sahip çözülemezse (hazır değil) finans boş + gerekçe', () async {
    final saved = FinanceOwner.source;
    FinanceOwner.source = _NotReady();
    addTearDown(() => FinanceOwner.source = saved);
    final zip = _unzip(await service().buildZip());
    final manifest = jsonDecode(zip['manifest.json']!) as Map;
    final f = (manifest['files'] as List).firstWhere(
      (f) => f['path'] == 'db/finance_goals.json',
    );
    expect(zip['db/finance_goals.json'], '[]');
    expect(f['owner_reason'], 'no_active_finance_owner');
    expect(f['owner_excluded_rows'], 2);
    expect(zip['boxes/finance_daily_entries.json'], '[]');
  });
}

class _NotReady implements FinanceOwnerResolutionSource {
  @override
  Object? currentResolution() => null;
}
