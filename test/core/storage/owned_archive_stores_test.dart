// L2-018: records without a screen and the settings record keep their owner in
// the export, the move to the first account and the account deletion.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/today/data/capture_event_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  final key = List<int>.generate(32, (i) => (i * 5 + 3) % 256);

  const names = [
    'nutrition_meal_entries',
    'nutrition_daily_goals',
    'l3_capture_events',
    'health_baselines_rolling',
    'vehicles_data',
    'lifeos_daily',
    'lifeos_events',
    'lifeos_snapshots',
  ];

  Object value(String name, String text) => switch (name) {
    'lifeos_events' || 'lifeos_snapshots' => jsonEncode({'text': text}),
    _ => {'text': text},
  };

  Box<dynamic> box(String name) => switch (name) {
    'lifeos_events' || 'lifeos_snapshots' => Hive.box<String>(name),
    'l3_capture_events' ||
    'health_baselines_rolling' => Hive.box<dynamic>(name),
    _ => Hive.box<Map>(name),
  };

  /// The app opens these three only when they exist.
  Future<void> openRest() async {
    await EncryptedBoxOpener.open<Map>('nutrition_meal_entries');
    await EncryptedBoxOpener.open<Map>('nutrition_daily_goals');
    await EncryptedBoxOpener.open<dynamic>('l3_capture_events');
    await EncryptedBoxOpener.open<Map>('lifeos_daily');
  }

  Future<void> boot() async {
    await HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));
    await openRest();
  }

  /// What the app does on an account change (`LifeOSApp`).
  Future<void> use(String? user) async {
    ScopeService.setCurrentUserId(user);
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
  }

  Future<Map<String, String>> exported() async {
    final bytes = await FullExportService(
      databases: const {},
      appVersion: 'test',
    ).buildZip();
    return {
      for (final f in ZipDecoder().decodeBytes(bytes).files)
        if (f.isFile) f.name: utf8.decode(f.content as List<int>),
    };
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_018_c_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    ScopeService.setCurrentUserId(null);
    await boot();
    await HiveService.writeAppMeta({});
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  for (final name in names) {
    group(name, () {
      test('bare records move to the first account, once', () async {
        // Earlier installs also used running numbers as keys.
        final Object bare = name == 'l3_capture_events' ? 0 : 'r';
        await box(name).put(bare, value(name, 'one'));
        await use('acct-a');
        expect(box(name).toMap(), {'acct-a::$bare': value(name, 'one')});
        await use('acct-b');
        await boot();
        await use('acct-b');
        expect(box(name).toMap(), {'acct-a::$bare': value(name, 'one')});
      });

      test('the export holds the records of the account only', () async {
        await use('acct-a');
        for (final (scope, text) in [
          ('acct-a', 'text-of-a'),
          ('acct-b', 'text-of-b'),
          ('guest', 'text-of-guest'),
        ]) {
          await box(name).put('$scope::r', value(name, text));
        }
        await use('acct-b');
        final json = (await exported())['boxes/$name.json'];
        expect(json, contains('text-of-b'));
        expect(json, isNot(contains('text-of-a')));
        expect(json, isNot(contains('text-of-guest')));
      });

      test('account deletion takes only its records', () async {
        await use('acct-a');
        await box(name).put('acct-a::r', value(name, 'one'));
        await box(name).put('acct-b::r', value(name, 'two'));
        await HiveService.clearScopeData('acct-a');
        expect(box(name).toMap(), {'acct-b::r': value(name, 'two')});
      });
    });
  }

  test('a capture event belongs to the account of the moment', () async {
    await use('acct-a');
    Future<void> log() => logCaptureEvent(
      parsed: 1,
      unknownCount: 0,
      lowConfidence: 0,
      removedByUser: 0,
      written: 1,
    );
    await log();
    await use('acct-b');
    await log();
    expect(
      [for (final k in box('l3_capture_events').keys) '$k'.split('::').first],
      ['acct-a', 'acct-b'],
    );
  });

  group('settings record in the export', () {
    const meta = {
      'schemaVersion': 7,
      'themeMode': 'dark',
      'guestDataClaim': {'owner': 'acct-a', 'profile': true},
      'journalAdoptedBy': 'acct-a',
      'entitlementAdoptedBy': 'acct-a',
      'userProfile': {'name': 'person-a'},
      'premiumTransactionId': 'purchase-a',
      'isPremium': true,
      'subscriptionTier': 'tier-a',
      'subscriptionProductId': 'product-a',
      'scopes': {
        'acct-a': {'lastBackupPath': 'path-a'},
        'acct-b': {'lastBackupPath': 'path-b'},
      },
    };

    Future<Map<String, dynamic>> record(String user) async {
      ScopeService.setCurrentUserId(user);
      await HiveService.writeAppMeta(
        jsonDecode(jsonEncode(meta)) as Map<String, dynamic>,
      );
      final rows = jsonDecode((await exported())['boxes/app_meta.json']!);
      return ((rows as List).single as Map)['value'] as Map<String, dynamic>;
    }

    test('a later account sees the device and its own slice', () async {
      final out = await record('acct-b');
      expect(out['schemaVersion'], 7);
      expect(out['themeMode'], 'dark');
      expect(out['scopes'], {
        'acct-b': {'lastBackupPath': 'path-b'},
      });
      expect(out, isNot(contains('isPremium')));
      final text = jsonEncode(out);
      for (final other in ['acct-a', 'person-a', 'purchase-a', 'path-a']) {
        expect(text, isNot(contains(other)));
      }
      for (final other in ['tier-a', 'product-a']) {
        expect(text, isNot(contains(other)));
      }
    });

    test('the first account sees its own values', () async {
      final out = await record('acct-a');
      expect(out['userProfile'], {'name': 'person-a'});
      expect(out['subscriptionTier'], 'tier-a');
      expect(out['guestDataClaim'], {'owner': 'acct-a', 'profile': true});
      expect(out['scopes'], {
        'acct-a': {'lastBackupPath': 'path-a'},
      });
    });
  });
}
