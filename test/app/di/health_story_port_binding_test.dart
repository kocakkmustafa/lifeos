// L2-077 — the story's health port over the real health family (Box<Map>
// behind the write gate): an entry written without a value reads back as
// none, a value given later clears that mark, a value taken away sets it
// again; another owner reads nothing; without a gate nothing is written.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/health_story_port_binding.dart';
import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournaledWriter gate;
  late GateHealthStoryPort port;
  late DriftJournalExecutor exec;
  const owner = 'acct:user-a';
  const day = '2026-12-24';

  KindWriteContext ctx(String key, {WriteOp op = WriteOp.create}) =>
      KindWriteContext(
        ownerRef: owner,
        key: key,
        recordId: 'meal:1',
        source: WriteSource.ui,
        occurredAt: DateTime(2026, 12, 24, 13),
        gate: gate,
        op: op,
        replaces: op == WriteOp.update ? 'meal:1' : null,
      );

  HealthDayEntry meal(double? kcal) => HealthDayEntry(
    type: 'diet_kcal',
    value: kcal,
    unit: 'kcal',
    day: day,
    meta: const {'foods': 'tost'},
  );

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_health_port_');
    ScopeService.setCurrentUserId('user-a');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    exec = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: wrapExecutor044(TrackerHiveExecutor(others: FakeExecutor())),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
    gate = DriftJournaledWriter(db, families: const {}, planned: exec);
    JournaledWriters.current = gate;
    port = GateHealthStoryPort(HealthEntryWrites(executor: () => exec));
  });

  tearDown(() async {
    JournaledWriters.current = null;
    HealthStoryPorts.current = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  Future<double?> read() async =>
      (await port.dayEntries(owner, day)).single.value;

  test('no value, then a value, then none again: read as written', () async {
    expect(
      (await port.writeDayEntry(ctx('k1'), meal(null))).status,
      WriteStatus.applied,
    );
    expect(await read(), isNull);
    expect(
      (await port.writeDayEntry(
        ctx('k2', op: WriteOp.update),
        meal(500),
      )).status,
      WriteStatus.applied,
    );
    expect(await read(), 500, reason: 'a value given later clears the mark');
    expect(
      (await port.writeDayEntry(
        ctx('k3', op: WriteOp.update),
        meal(null),
      )).status,
      WriteStatus.applied,
    );
    expect(await read(), isNull, reason: 'a value taken away sets it');
    final e = (await port.dayEntries(owner, day)).single;
    expect(e.meta.containsKey(kHealthEntryValueAbsent), isFalse);
    expect(e.meta['foods'], 'tost');
  });

  test(
    'another owner reads nothing; without a gate nothing is written',
    () async {
      await port.writeDayEntry(ctx('k1'), meal(300));
      expect(await port.dayEntries('acct:user-b', day), isEmpty);
      JournaledWriters.current = null;
      final r = await port.writeDayEntry(ctx('k2'), meal(200));
      expect(healthResultOf(r, 'meal:1').status, StoryWriteStatus.noGate);
      expect((await port.dayEntries(owner, day)).single.value, 300);
    },
  );

  test('an account switch while the box opens gives nothing of the other '
      'account', () async {
    ScopeService.setCurrentUserId('user-b');
    final asB = GateHealthStoryPort(HealthEntryWrites(executor: () => exec));
    await asB.writeDayEntry(
      KindWriteContext(
        ownerRef: 'acct:user-b',
        key: 'kb',
        recordId: 'meal:b',
        source: WriteSource.ui,
        occurredAt: DateTime(2026, 12, 24, 13),
        gate: gate,
      ),
      meal(900),
    );
    ScopeService.setCurrentUserId('user-a');
    final switching = GateHealthStoryPort(
      HealthEntryWrites(executor: () => exec),
      () => _SwitchOnOpen('user-b'),
    );
    expect(await switching.dayEntries(owner, day), isEmpty);
  });

  test('an erasure in between: the port still reads (no repository kept '
      'past it)', () async {
    await port.writeDayEntry(ctx('k1'), meal(300));
    expect((await port.dayEntries(owner, day)).single.value, 300);
    await BackupLifecycle.wipe(() async {});
    expect((await port.dayEntries(owner, day)).single.value, 300);
  });

  test('bind sets the story port', () {
    bindHealthStoryPort();
    expect(HealthStoryPorts.current, isA<GateHealthStoryPort>());
  });
}

/// Switches the account while its box opens.
class _SwitchOnOpen extends DailyEntryRepository {
  _SwitchOnOpen(this.to);
  final String to;
  @override
  Future<Box<Map>> ensureBoxOpen() async {
    final b = await super.ensureBoxOpen();
    ScopeService.setCurrentUserId(to);
    return b;
  }
}
