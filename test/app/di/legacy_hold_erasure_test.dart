// A record erased for good leaves the protected copy of the old store too
// (L2-031, L2-045). The real start of the gate, real boxes, the real copy;
// invented data only.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/tracker_erasure_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/data/repositories/lifestyle_gate_writer.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late AppDatabase db;

  Future<void> tracker(String id, {bool archived = true}) =>
      HiveService.writeTracker(
        id,
        Tracker(
          id: id,
          title: 'Title of $id',
          icon: 'category',
          colorHex: '#5B8DEF',
          sortOrder: 0,
          isArchived: archived,
          valueType: TrackerValueType.numeric,
          unit: 'count',
          createdAtEpochMs: 100,
          updatedAtEpochMs: 200,
        ).toMap(),
      );

  Future<void> entry(String id, String trackerId) =>
      HiveService.writeTrackerEntry(
        id,
        TrackerEntry(
          id: id,
          trackerId: trackerId,
          occurredAt: DateTime(2026, 9, 13),
          entryDate: DateTime(2026, 9, 13),
          valueNum: 7,
          note: 'Note of $id',
          createdAtEpochMs: 100,
          updatedAtEpochMs: 200,
          isDeleted: false,
        ).toMap(),
      );

  Future<void> copy() async {
    final r = await LegacyCopier(
      db,
      moneyOf: legacyCopyMoney,
    ).run(await legacyCopySources(db));
    expect(r.sources, isNotEmpty);
  }

  Future<Map<String, String>> held() async => {
    for (final r
        in await db
            .customSelect(
              'SELECT owner_ref, source_ref, payload '
              'FROM legacy_holds',
            )
            .get())
      '${r.read<String>('owner_ref')} ${r.read<String>('source_ref')}': r
          .read<String>('payload'),
  };

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('legacy_hold_erasure_');
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    ScopeService.setCurrentUserId('acct-b');
    await HiveService.initForTesting(
      dir.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 19 + 3) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await startWriteGateRuntime(db, diag: (_) {});
    // The other account uses the same ids.
    await tracker('t1');
    await entry('e1', 't1');
    ScopeService.setCurrentUserId('acct-a');
  });

  tearDown(() async {
    WriteGateRuntime.resetForTest();
    HiveService.debugClearOnDataChangedForTesting();
    await db.close();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await dir.delete(recursive: true);
  });

  test('an erased tracker takes its own copy and those of its entries and '
      'plans; everything else stays held as it was', () async {
    await tracker('t1');
    await entry('e1', 't1');
    await HiveService.writeTrackerPlan('p1', {
      'id': 'p1',
      'trackerId': 't1',
      'title': 'Plan of t1',
    });
    await tracker('t2');
    await entry('e2', 't2');
    // Deleted the ordinary way before the copy is asked again: its tracker
    // is what is erased for good later.
    await entry('e-old', 't1');
    await copy();
    await HiveService.deleteTrackerEntry('e-old');
    final before = await held();
    expect(before.keys.where((k) => k.startsWith('acct:acct-a')), hasLength(6));

    await TrackerErasureService.deleteArchived(['t1']);

    final gone = before.keys.toSet().difference((await held()).keys.toSet());
    expect(gone, {
      'acct:acct-a hive/lifeos_categories/s:acct-a::t1',
      'acct:acct-a hive/lifeos_category_entries/s:acct-a::e1',
      'acct:acct-a hive/lifeos_category_entries/s:acct-a::e-old',
      'acct:acct-a hive/lifeos_category_plans/s:acct-a::p1',
    });
    final after = await held();
    for (final k in after.keys) {
      expect(after[k], before[k], reason: k);
    }
  });

  test('a lifestyle record erased for good leaves the copy', () async {
    await LifestyleGateWriter.write('walk-1', {'id': 'walk-1', 'n': 'Walk'});
    await LifestyleGateWriter.write('walk-2', {'id': 'walk-2', 'n': 'Run'});
    await copy();
    await LifestyleGateWriter.erase('walk-1');
    final keys = (await held()).keys;
    expect(keys.where((k) => k.contains('walk-1')), isEmpty);
    expect(keys.where((k) => k.contains('walk-2')), hasLength(1));
  });

  test('an ordinary deletion keeps the copy: it is the way back', () async {
    await tracker('t2');
    await entry('e2', 't2');
    await copy();
    final before = await held();
    await HiveService.deleteTrackerEntry('e2');
    expect(await held(), before);
  });
}
