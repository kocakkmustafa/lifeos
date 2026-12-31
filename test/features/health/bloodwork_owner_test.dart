// L2-018: records keep their owner.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/bloodwork_entry_store.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import '../../helpers/health_value_gate_fake.dart';

const _box = 'bloodwork_entries';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = List<int>.generate(32, (i) => (i * 7 + 5) % 256);
  late Directory dir;
  late AppDatabase db;
  late ProviderContainer c;

  Future<void> boot() =>
      HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_018_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    ScopeService.setCurrentUserId(null);
    await boot();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    c = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    c.dispose();
    await db.close();
    await Hive.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  Map<String, dynamic> row(String id) => {
    'id': id,
    'markerId': 'hb',
    'value': 13.5,
    'date': '2026-11-08',
  };

  Future<void> save(String id) =>
      c.read(healthWriteRepositoryProvider).saveBloodworkEntry(row(id));

  /// What the app does on an account change (`LifeOSApp`).
  Future<void> use(String? user) async {
    ScopeService.setCurrentUserId(user);
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    c.read(appRefreshProvider.notifier).bump();
  }

  Future<List<Object?>> screen() async => [
    for (final e in await c.read(bloodworkEntriesProvider.future)) e['id'],
  ];

  test('L2-173: without the consent no blood value is kept', () async {
    bindFakeHealthGate();
    await expectLater(save('lab'), throwsA(isA<HealthValueNotAllowed>()));
    expect(await screen(), isEmpty);
  });

  test('each account and the guest see their own rows', () async {
    await use('acct-a');
    await save('lab-a');
    c.invalidate(bloodworkEntriesProvider);
    expect(await screen(), ['lab-a']);
    await use(null);
    expect(await screen(), isEmpty);
    await save('lab-guest');
    await use('acct-b');
    expect(await screen(), isEmpty);
    await save('lab-b');
    c.invalidate(bloodworkEntriesProvider);
    expect(await screen(), ['lab-b']);
    await use('acct-a');
    expect(await screen(), ['lab-a']);
    await use(null);
    expect(await screen(), ['lab-guest']);
  });

  Box<Map> box() => Hive.box<Map>(_box);

  /// Rows whose key is the bare id.
  Future<void> bareRows(List<String> ids) async {
    await EncryptedBoxOpener.open<Map>(_box);
    for (final id in ids) {
      await box().put(id, row(id));
    }
  }

  /// Closes every box and starts again; the session is [user].
  Future<void> restart(String? user) async {
    await boot();
    await use(user);
  }

  group('rows with a bare key', () {
    test('without a known owner stay with the guest, then move once', () async {
      await bareRows(['old-1', 'old-2']);
      await use(null);
      expect(await screen(), ['old-1', 'old-2']);
      await restart(null);
      expect(await screen(), ['old-1', 'old-2']);
      await save('guest-own');

      // The first account has records of its own: guest records stay behind,
      // rows with a bare key do not.
      ScopeService.setCurrentUserId('acct-a');
      await HiveService.writeHealthEntry('2026-11-08', {
        'dateKey': '2026-11-08',
      });
      await use('acct-a');
      const keys = ['acct-a::old-1', 'acct-a::old-2', 'guest::guest-own'];
      expect(await screen(), ['old-1', 'old-2']);
      expect(box().keys, keys);

      await restart('acct-a');
      expect(await screen(), ['old-1', 'old-2']);
      expect(box().keys, keys);
      await use('acct-b');
      expect(await screen(), isEmpty);
      await use(null);
      expect(await screen(), ['guest-own']);
    });

    test('go to the known owner, whoever is signed in', () async {
      await use('acct-a');
      await bareRows(['old-1']);
      ScopeService.setCurrentUserId('acct-b');
      c.invalidate(bloodworkEntriesProvider);
      expect(await screen(), isEmpty, reason: 'before the move');
      await restart('acct-b');
      expect(await screen(), isEmpty);
      await use(null);
      expect(await screen(), isEmpty);
      await use('acct-a');
      expect(await screen(), ['old-1']);
    });

    test('a move that was cut goes on, without loss or doubles', () async {
      await use('acct-a');
      await bareRows(['old-1', 'old-2', 'old-3']);
      await box().put('acct-a::old-1', box().get('old-1')!);
      await box().delete('old-1'); // moved
      await box().put('acct-a::old-2', box().get('old-2')!); // copied only
      c.invalidate(bloodworkEntriesProvider);
      expect(await screen(), unorderedEquals(['old-1', 'old-2', 'old-3']));
      await restart('acct-b');
      expect(await screen(), isEmpty);
      await use('acct-a');
      expect(await screen(), unorderedEquals(['old-1', 'old-2', 'old-3']));
      expect(box().keys, everyElement(startsWith('acct-a::')));
    });

    test('a different row under the same id is kept, not shown', () async {
      await use('acct-a');
      await save('same');
      await bareRows(['same']);
      await restart('acct-b');
      expect(box().length, 2);
      expect(await screen(), isEmpty);
      await use('acct-a');
      expect(await screen(), ['same']);
    });

    test('of a restored store go to the account that restores', () async {
      await use('acct-x');
      await save('lab-x');
      await Hive.close();
      final other = await Directory('${dir.path}/other').create();
      await HiveService.initForTesting(other.path, cipher: HiveAesCipher(key));
      await bareRows(['old-1']);
      await HiveService.initForTesting(other.path, cipher: HiveAesCipher(key));
      await use('acct-b');
      expect(await screen(), ['old-1']);
      await use('acct-a');
      expect(await screen(), isEmpty);
      await use(null);
      expect(await screen(), isEmpty);
    });
  });

  test('guest rows follow the first account once', () async {
    await use(null);
    await save('early');
    await use('acct-a');
    expect(await screen(), ['early']);
    await use(null);
    await save('later');
    await restart('acct-a');
    expect(await screen(), ['early']);
    await use('acct-b');
    expect(await screen(), isEmpty);
    await use(null);
    expect(await screen(), ['later']);
  });

  test('guest rows made after the first account came stay', () async {
    await use(null);
    await use('acct-a'); // nothing stored yet
    await use(null);
    await save('later');
    await restart('acct-a');
    expect(await screen(), isEmpty);
    await use(null);
    expect(await screen(), ['later']);
  });

  test('a guest move that was cut goes on at the next start', () async {
    await use(null);
    await save('early-1');
    await save('early-2');
    await box().put('acct-a::early-1', box().get('guest::early-1')!); // copied
    await HiveService.writeAppMeta({
      ...?HiveService.readAppMeta(),
      ..._ownershipRecord,
      'guestDataClaim': {
        ..._ownershipRecord['guestDataClaim'] as Map<String, dynamic>,
        'bloodwork': 'moving',
      },
    });
    await restart('acct-b');
    expect(await screen(), isEmpty);
    await use(null);
    expect(await screen(), isEmpty);
    await use('acct-a');
    expect(await screen(), unorderedEquals(['early-1', 'early-2']));
    expect(box().length, 2);
  });

  group('account deletion', () {
    test('finds rows that are only in the staging file', () async {
      await use('acct-a');
      await save('lab-a');
      await Hive.close();
      await File(
        '${dir.path}/$_box.hive',
      ).rename('${dir.path}/${_box}__enc.hive');
      await boot();
      expect(await HiveService.clearScopeData('acct-a'), greaterThan(0));
      expect(box().keys, isEmpty);
    });

    test('leaves no bytes of rows deleted before', () async {
      await use('acct-a');
      await save('lab-a');
      await box().delete('acct-a::lab-a');
      await box().flush();
      final file = File('${dir.path}/$_box.hive');
      expect(file.lengthSync(), greaterThan(0));
      await HiveService.clearScopeData('acct-a');
      expect(file.lengthSync(), 0);
    });

    test('takes only the rows of that account', () async {
      await use('acct-a');
      await save('lab-a');
      await use('acct-b');
      await save('lab-b');
      await use(null);
      await save('lab-guest');
      expect(await HiveService.clearScopeData('acct-b'), greaterThan(0));
      expect(box().keys, ['acct-a::lab-a', 'guest::lab-guest']);
      expect(await HiveService.clearScopeData('acct-b'), 0);
      await HiveService.clearScopeData('acct-a');
      expect(box().keys, ['guest::lab-guest']);
    });

    test('rows with a bare key go only with their owner', () async {
      await use('acct-a');
      await bareRows(['old-1']);
      await HiveService.clearScopeData('acct-b');
      expect(box().keys, ['old-1']);
      await HiveService.clearScopeData('acct-a');
      expect(box().keys, isEmpty);
    });

    test('rows without a known owner stay', () async {
      await bareRows(['old-1']);
      await HiveService.clearScopeData('acct-b');
      expect(box().keys, ['old-1'], reason: 'no ownership record yet');
      await HiveService.writeAppMeta({'schemaVersion': 1});
      await HiveService.clearScopeData('acct-b');
      expect(box().keys, ['old-1']);
      await HiveService.clearScopeData('guest');
      expect(box().keys, isEmpty);
    });

    test('is not complete when the ownership record cannot be read', () async {
      await bareRows(['old-1']);
      await Hive.box<Map>('app_meta').close();
      await expectLater(
        BloodworkEntryStore.deleteScope('acct-b'),
        throwsA(anything),
      );
      expect(box().keys, ['old-1']);
    });
  });

  Future<String> exported() async {
    final zip = await FullExportService(
      databases: const {},
      appVersion: '9.9.9',
    ).buildZip();
    final file = ZipDecoder()
        .decodeBytes(zip)
        .files
        .firstWhere((f) => f.name == 'boxes/$_box.json');
    return utf8.decode(file.content as List<int>);
  }

  test('export holds the rows of the present account or guest', () async {
    await use('acct-a');
    await save('lab-a');
    await use('acct-b');
    await save('lab-b');
    await use(null);
    await save('lab-guest');
    for (final (user, own) in [
      ('acct-a', 'lab-a'),
      ('acct-b', 'lab-b'),
      (null, 'lab-guest'),
    ]) {
      await use(user);
      final json = await exported();
      for (final id in ['lab-a', 'lab-b', 'lab-guest']) {
        expect(json, id == own ? contains(id) : isNot(contains(id)));
      }
    }
  });

  test('export holds bare-key rows only for the guest or the owner', () async {
    await bareRows(['old-1']);
    await use(null);
    expect(await exported(), contains('old-1'));
    ScopeService.setCurrentUserId('acct-b');
    expect(await exported(), isNot(contains('old-1')));
    await use('acct-a');
    expect(await exported(), contains('old-1'));
    await use(null);
    expect(await exported(), isNot(contains('old-1')));
  });

  test('quick capture finds and deletes only own rows', () async {
    final stores = c.read(captureEraseStoresProvider);
    await use('acct-a');
    await save('lab-a');
    await use('acct-b');
    expect(await stores.bloodworkExists('lab-a'), isFalse);
    await stores.deleteBloodworkEntry('lab-a');
    await use('acct-a');
    expect(await stores.bloodworkExists('lab-a'), isTrue);
    await stores.deleteBloodworkEntry('lab-a');
    expect(await stores.bloodworkExists('lab-a'), isFalse);
    expect(box().keys, isEmpty);
  });

  test('the guest can delete a bare-key row, an account cannot', () async {
    final stores = c.read(captureEraseStoresProvider);
    await use(null);
    await bareRows(['old-1']);
    ScopeService.setCurrentUserId('acct-b');
    await stores.deleteBloodworkEntry('old-1');
    expect(box().keys, ['old-1']);
    ScopeService.setCurrentUserId(null);
    await stores.deleteBloodworkEntry('old-1');
    expect(box().keys, isEmpty);
  });

  test('a pending guest deletion is completed before the move', () async {
    await bareRows(['old-1', 'old-2']);
    await use(null);
    await save('new-1');
    for (final id in ['old-1', 'new-1']) {
      await const CaptureEraseIntents().begin(
        'guest',
        CaptureEraseIntent(kind: 'lab', day: '2026-11-08', entryId: id),
      );
    }
    await use('acct-a');
    expect(await screen(), ['old-2']);
    expect(box().keys, ['acct-a::old-2']);
  });

  test('scoped keys with a complete ownership record read the same', () async {
    await EncryptedBoxOpener.open<Map>(_box);
    for (final k in ['acct-a::lab-a', 'acct-b::lab-b', 'guest::lab-guest']) {
      await box().put(k, row(k.split('::').last));
    }
    await HiveService.writeAppMeta({
      ...?HiveService.readAppMeta(),
      ..._ownershipRecord,
    });
    for (var start = 0; start < 2; start++) {
      await restart('acct-a');
      expect(await screen(), ['lab-a']);
      await use('acct-b');
      expect(await screen(), ['lab-b']);
      await use(null);
      expect(await screen(), ['lab-guest']);
    }
    expect(box().length, 3);
  });
}

/// Ownership record after the first account.
const _ownershipRecord = <String, dynamic>{
  'profileStreakScopeAdopted': true,
  'profileStreakAdoptedBy': 'guest',
  'healthEntriesScopeAdopted': true,
  'healthEntriesAdoptedBy': 'guest',
  'guestDataClaim': {
    'owner': 'acct-a',
    'decision': 'move',
    'profile': true,
    'streak': true,
    'health': true,
    'bloodwork': true,
  },
};
