// LIFE-099c2b3 — izci Hive yürütücüsü: kapsam hedeften gelir, ham harita
// birebir, izin kümesi, bozuk hedef, kalıcı silinmiş kimlik reddi.
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

const _scopeA = 'scope-a';

Map<String, Object?> _entry({int v = 1}) => {
  'trackerId': 'tr-1',
  'value': v,
  'localSyncPending': true,
  'localSyncCreated': true,
  'localSyncCreateAttempted': true,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late FakeExecutor others;
  late TrackerHiveExecutor ex;

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_trk_exec_');
    ScopeService.setCurrentUserId('user-b');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 19 + 3) % 256)),
    );
    others = FakeExecutor();
    ex = TrackerHiveExecutor(others: others);
  });
  tearDown(() async {
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  test(
    '(1) kapsam hedeften gelir: yalnız hedef kapsamın kaydı değişir',
    () async {
      final scopeB = HiveService.currentScope();
      expect(scopeB, isNot(_scopeA));
      // 'b' (oturum) kapsamında aynı kimlikli kayıt.
      await HiveService.putTrackerRecordInScope(
        'tracker_entries',
        scopeB,
        'e-1',
        {'trackerId': 'tr-1', 'value': 99},
      );
      final t = TrackerHiveExecutor.target('tracker_entries', _scopeA, 'e-1');

      expect(await ex.read(StoreKind.hive, t), isNull);
      await ex.write(StoreKind.hive, t, _entry(v: 5));
      expect((await ex.read(StoreKind.hive, t))!['value'], 5);
      expect(
        HiveService.readEntry('e-1')!['value'],
        99,
      ); // oturum (b) dokunulmaz
      expect(
        HiveService.readTrackerRecordInScope(
          'tracker_entries',
          scopeB,
          'e-1',
        )!['value'],
        99,
      );

      await ex.delete(StoreKind.hive, t);
      expect(await ex.read(StoreKind.hive, t), isNull);
      expect(HiveService.readEntry('e-1')!['value'], 99);
    },
  );

  test('(2) harita localSync* dahil birebir geri okunur (izci, yaşam tarzı ve '
      'seri gün kutuları); günlük listesi {entries: [...]} olarak', () async {
    for (final box in TrackerHiveExecutor.trackerBoxes) {
      if (box == TrackerHiveExecutor.journalBox) continue;
      final t = TrackerHiveExecutor.target(box, _scopeA, 'x-1');
      final m = _entry(v: 7);
      await ex.write(StoreKind.hive, t, m);
      expect(await ex.read(StoreKind.hive, t), m, reason: box);
    }
    // L2-041: günlük listesi kutuda liste olarak durur, kapsam hedeften.
    final j = TrackerHiveExecutor.target(
      TrackerHiveExecutor.journalBox,
      _scopeA,
      TrackerHiveExecutor.journalListId,
    );
    expect(await ex.read(StoreKind.hive, j), isNull);
    final list = {
      'entries': [
        {
          'id': 'e1',
          'content': 'a',
          'tags': ['x'],
        },
      ],
    };
    await ex.write(StoreKind.hive, j, list);
    expect(await ex.read(StoreKind.hive, j), list);
    expect(readJournalListInScope(_scopeA), list['entries']);
    expect(readJournalListInScope('$_scopeA-other'), isNull);
    await expectLater(
      ex.write(StoreKind.hive, j, {'entries': 'bozuk'}),
      throwsFormatException,
    );
    await ex.delete(StoreKind.hive, j);
    expect(readJournalListInScope(_scopeA), isNull);
  });

  test('(3) izci dışı kutu, başka depo ve günlük others\'a gider', () async {
    await ex.write(StoreKind.hive, 'baska_kutu/anahtar', {'a': 1});
    expect(others.data['hive/baska_kutu/anahtar'], {'a': 1});
    expect(await ex.read(StoreKind.hive, 'baska_kutu/anahtar'), {'a': 1});
    await ex.delete(StoreKind.hive, 'baska_kutu/anahtar');
    expect(others.data, isEmpty);

    await ex.write(StoreKind.drift, 'trackers/$_scopeA/id', {'a': 1});
    expect(others.data.keys, ['drift/trackers/$_scopeA/id']);
    expect(
      HiveService.readTrackerRecordInScope('trackers', _scopeA, 'id'),
      isNull,
    );

    await ex.markStepDone('k', 0);
    expect(await ex.isStepDone('k', 0), isTrue);
    expect(others.done, {'k/0'});
  });

  test('(4) bozuk hedef FormatException', () async {
    for (final bad in [
      'trackers',
      'trackers/',
      'trackers/$_scopeA',
      'trackers/$_scopeA/',
      'trackers//id',
      'Trackers/$_scopeA/id',
    ]) {
      expect(
        () => ex.read(StoreKind.hive, bad),
        throwsFormatException,
        reason: bad,
      );
    }
    expect(
      () => ex.write(StoreKind.hive, 'trackers/$_scopeA', {'a': 1}),
      throwsFormatException,
    );
    expect(
      () => ex.delete(StoreKind.hive, 'trackers//id'),
      throwsFormatException,
    );
  });

  test('gerçek anahtar (kapsam::kimlik) 255 sınırı: FormatException', () async {
    // 'kapsam/kimlik' = 255 (parseTarget geçer) ama 'kapsam::kimlik' = 256.
    final id = 'i' * 253;
    expect('a/$id'.length, 255);
    expect('a::$id'.length, 256);
    final bad = 'trackers/a/$id';
    expect(() => ex.read(StoreKind.hive, bad), throwsFormatException);
    expect(
      () => ex.write(StoreKind.hive, bad, {'a': 1}),
      throwsFormatException,
    );
    expect(() => ex.delete(StoreKind.hive, bad), throwsFormatException);
    // 254 + '::' = 255: geçerli.
    final ok = 'trackers/a/${'i' * (254 - 'a/'.length)}';
    await ex.write(StoreKind.hive, ok, {'a': 1});
    expect(await ex.read(StoreKind.hive, ok), {'a': 1});
  });

  test(
    'F5: kapsam ya da kimlikte "::" FormatException (anahtar çakışması)',
    () async {
      for (final bad in [
        'trackers/a::b/id',
        'trackers/a/b::id',
        'trackers/a::/id',
        'trackers/a/::id',
      ]) {
        expect(
          () => ex.read(StoreKind.hive, bad),
          throwsFormatException,
          reason: bad,
        );
        expect(
          () => ex.write(StoreKind.hive, bad, {'a': 1}),
          throwsFormatException,
          reason: bad,
        );
        expect(
          () => ex.delete(StoreKind.hive, bad),
          throwsFormatException,
          reason: bad,
        );
      }
      expect(
        HiveService.readTrackerRecordInScope('trackers', 'a', 'b::id'),
        isNull,
      );
    },
  );

  test('(5) kalıcı silinmiş kimliğe yazma reddedilir (hedef kapsamda; '
      'oturum başka hesaba geçse de)', () async {
    await HiveService.writePermanentErasures({'tr-gone': 'tracker'});
    expect(HiveService.isPermanentlyErased('tr-gone'), isTrue);
    final erasedScope = HiveService.currentScope();
    // Oturum başka hesaba geçer: mezar taşı yine HEDEF kapsamda okunmalı.
    ScopeService.setCurrentUserId('user-c');
    final t = TrackerHiveExecutor.target('trackers', erasedScope, 'tr-gone');
    await expectLater(
      ex.write(StoreKind.hive, t, {'id': 'tr-gone'}),
      throwsA(isA<PermanentlyErasedRecord>()),
    );
    expect(await ex.read(StoreKind.hive, t), isNull);
    // Bağlı izci silinmişse kayıt kutusu da reddeder.
    final e = TrackerHiveExecutor.target('tracker_entries', erasedScope, 'e-9');
    await expectLater(
      ex.write(StoreKind.hive, e, {'trackerId': 'tr-gone'}),
      throwsA(isA<PermanentlyErasedRecord>()),
    );
    // Başka hesabın mezar taşı bu hesabın aynı kimlikli kaydını durdurmaz.
    final other = TrackerHiveExecutor.target('trackers', _scopeA, 'tr-gone');
    await ex.write(StoreKind.hive, other, {'id': 'tr-gone'});
    expect(await ex.read(StoreKind.hive, other), isNotNull);
  });

  test('bilinmeyen kutu adı ArgumentError', () {
    expect(
      () => HiveService.readTrackerRecordInScope('lifeos_daily', 's', 'i'),
      throwsArgumentError,
    );
  });
}
