// LIFE-099c2b1 — kalıcı izci silmesi ters bilgi kancasını çağırır; silme
// gerçekleşmezse çağırmaz.
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/tracker_erasure_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  final erased = <String>[];

  Future<void> seed(String id, {required bool archived}) async {
    final t = Tracker(
      id: id,
      title: 'T $id',
      icon: 'category',
      colorHex: '#5B8DEF',
      sortOrder: 0,
      isArchived: archived,
      valueType: TrackerValueType.numeric,
      unit: 'count',
      createdAtEpochMs: 100,
      updatedAtEpochMs: 200,
    );
    await HiveService.writeTracker(id, t.toMap());
  }

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_erase_hook_');
    ScopeService.setCurrentUserId('hook-owner');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 19 + 3) % 256)),
    );
    erased.clear();
    RecordErasureHook.handler = (id) async => erased.add(id);
  });
  tearDown(() async {
    RecordErasureHook.handler = null;
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  test('arşivli izci silinince kanca silinen kimlikle çağrılır', () async {
    await seed('tracker-a', archived: true);
    await TrackerErasureService.deleteArchived(['tracker-a']);
    expect(erased, contains('tracker-a'));
  });

  test(
    'LIFE-099c2b2: erased kancası kayıt kilidi altında ve silmeden SONRA çalışır (silme kendi kilidini alır)',
    () async {
      await seed('tracker-g', archived: true);
      final guarded = <String>[];
      var inside = false;
      var hookInside = false;
      var storedGoneInside = false;
      RecordErasureHook.locker =
          <T>(Iterable<String> ids, Future<T> Function() body) async {
            guarded.addAll(ids);
            inside = true;
            try {
              return await body();
            } finally {
              inside = false;
            }
          };
      RecordErasureHook.handler = (id) async {
        hookInside = inside;
        storedGoneInside = !HiveService.readTrackers().any(
          (m) => m['id'] == id,
        );
      };
      addTearDown(() => RecordErasureHook.locker = null);
      await TrackerErasureService.deleteArchived(['tracker-g']);
      expect(guarded, ['tracker-g']);
      expect(hookInside, isTrue);
      expect(storedGoneInside, isTrue);
    },
  );

  test(
    'LIFE-099c2b2: kilit beklerken hesap değişirse yeni hesabın kaydı silinmez',
    () async {
      await seed('tracker-x', archived: true);
      // LIFE-099c2c1: the content delete now takes the record lock itself
      // (RecordWriteLock, no gate bound here); the wait is modelled there.
      RecordWriteLock.locker =
          <T>(Iterable<String> ids, Future<T> Function() body) async {
            // Recovery kilidi bırakana dek beklerken hesap değişir; yeni
            // hesapta aynı kimlikli bir kayıt vardır.
            ScopeService.setCurrentUserId('other-owner');
            await seed('tracker-x', archived: true);
            return body();
          };
      addTearDown(() => RecordWriteLock.locker = null);
      await expectLater(
        TrackerErasureService.deleteArchived(['tracker-x']),
        throwsA(isA<BackupOperationCancelled>()),
      );
      expect(HiveService.readTracker('tracker-x'), isNotNull);
      expect(erased, isEmpty);
    },
  );

  test(
    'LIFE-099c2b2: silmeden sonra kira iptal olsa da erased çağrılır',
    () async {
      await seed('tracker-l', archived: true);
      // Silme olayı gelir gelmez hesap değişir: silmeden SONRAki kira
      // denetimi fırlatır; ters bilgi yine de boşaltılmalıdır.
      final sub = Hive.box<Map>('lifeos_categories').watch().listen((e) {
        if (e.deleted) ScopeService.setCurrentUserId('other-owner');
      });
      addTearDown(sub.cancel);
      await expectLater(
        TrackerErasureService.deleteArchived(['tracker-l']),
        throwsA(isA<BackupOperationCancelled>()),
      );
      expect(erased, contains('tracker-l'));
    },
  );

  test('arşivde olmayan izci silinmez: kanca çağrılmaz', () async {
    await seed('tracker-live', archived: false);
    final r = await TrackerErasureService.deleteArchived(['tracker-live']);
    expect(r.deletedCount, 0);
    expect(erased, isEmpty);
  });
}
