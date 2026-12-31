// L2-077 — the story's body port over the real body family: a chosen weight
// or waist lands in the health records the screens read, through the gate;
// the same weight already there (typed on the health screen or brought in
// from a health app) is a question, never a second record; replace and undo
// are exact; another owner reads nothing; an account switch while the lists
// load gives nothing. All numbers are invented.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/body_story_port_binding.dart';
import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_merge.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/data/repositories/write/body_record_writes.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/data/write_families/families_077.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/data/repositories/health_repository_v2.dart';

import '../../domain/write_gate/write_gate_test_support.dart';
import '../../helpers/health_value_gate_fake.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournaledWriter gate;
  late GateBodyStoryPort port;
  late BodyKind kind;
  late StoryKinds kinds;
  const a = 'acct:user-a';
  const day = '2026-12-24';
  final now = DateTime(2026, 12, 24, 21);

  List<StripItem> items(String text, [String id = 'in-1']) => proposeStory(
    StoryInput(
      inputId: id,
      text: text,
      ownerRef: a,
      writtenAt: now,
      appLanguage: 'tr',
    ),
    kinds.all,
    now: now,
  );

  StoryCommit commit() => StoryCommit(
    kinds: kinds,
    activeOwner: () => ownerRefForScope(ScopeService.currentScope()),
    isUndone: (j) async =>
        (await db.select(db.writeJournals).get()).any((r) => r.undoOf == j),
    gate: () => gate,
  );

  Future<List<BiometricReading>> weights() => HealthRepositoryV2Impl()
      .getBiometrics('weight', DateTime(2026, 12, 1), DateTime(2026, 12, 24));

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_body_port_');
    ScopeService.setCurrentUserId('user-a');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    await HealthRecordsStore.store.open();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final exec = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: wrapExecutor077(
        wrapExecutor044(TrackerHiveExecutor(others: FakeExecutor())),
      ),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
    gate = DriftJournaledWriter(db, families: const {}, planned: exec);
    JournaledWriters.current = gate;
    port = GateBodyStoryPort(writes: BodyRecordWrites(executor: () => exec));
    kind = BodyKind(port: port);
    kinds = StoryKinds.forTest([kind]);
  });

  tearDown(() async {
    JournaledWriters.current = null;
    BodyStoryPorts.current = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  test('a chosen weight and waist land where the health screens read them; '
      'undo takes them away', () async {
    final it = items('kilom 72,4, belim 85 cm');
    expect(it, hasLength(2));
    final c = commit();
    final w = await c.choose(it[0], ownerRefNow: a, now: now);
    final m = await c.choose(it[1], ownerRefNow: a, now: now);
    expect((w.state, m.state), (StripItemState.saved, StripItemState.saved));
    expect((await weights()).map((b) => (b.value, b.unit)), [(72.4, 'kg')]);
    final measures = await HealthRepositoryV2Impl().getBodyMeasurements(
      DateTime(2026, 12, 1),
      DateTime(2026, 12, 24),
    );
    expect(measures.single.waistCm, 85);
    expect((await port.bodyEntries(a, day)).map((e) => (e.metric, e.value)), [
      ('weight', 72.4),
      ('waist', 85.0),
    ]);
    expect((await db.select(db.writeJournals).get()).map((r) => r.kind), [
      kBodyRecordKind,
      kBodyRecordKind,
    ]);
    // L2-173: an undo needs no consent.
    final health = bindFakeHealthGate();
    await c.undo(w, ownerRefNow: a);
    await c.undo(m, ownerRefNow: a);
    expect(await weights(), isEmpty);
    expect(await port.bodyEntries(a, day), isEmpty);
    expect(health.asked, isEmpty);
  });

  test('the same weight from a health app is a question, not a second '
      'record; replace changes it in place and undo brings it back', () async {
    await HealthRepositoryV2Impl().saveBiometric(
      BiometricReading(
        id: 'hk-1',
        timestamp: DateTime(2026, 12, 24, 7),
        metricKey: 'weight',
        value: 72.1,
        unit: 'kg',
        source: MetricDataSource.healthApi,
      ),
    );
    final merged = (await mergeIncoming(
      const [],
      items('tartıldım 72 kg'),
      kinds: kinds,
      ownerRef: a,
      now: now,
    )).single;
    expect(merged.existing?.recordId, 'hk-1');
    expect(merged.canChoose, isFalse);
    expect(await weights(), hasLength(1));
    final replaced = await commit().choose(
      merged.copyWith(conflict: ConflictChoice.replace),
      ownerRefNow: a,
      now: now,
    );
    expect(replaced.state, StripItemState.saved);
    expect((await weights()).map((b) => (b.id, b.value, b.source)), [
      ('hk-1', 72.0, MetricDataSource.manual),
    ]);
    bindFakeHealthGate();
    await commit().undo(replaced, ownerRefNow: a);
    expect((await weights()).map((b) => (b.id, b.value, b.source)), [
      ('hk-1', 72.1, MetricDataSource.healthApi),
    ]);
  });

  test('two weights of a day: the newest is met first and read as the day\'s '
      'value', () async {
    for (final (id, h, v) in [('w1', 7, 73.0), ('w2', 9, 72.0)]) {
      await HealthRepositoryV2Impl().saveBiometric(
        BiometricReading(
          id: id,
          timestamp: DateTime(2026, 12, 24, h),
          metricKey: 'weight',
          value: v,
          unit: 'kg',
        ),
      );
    }
    final existing = await kind.existingOn(a, day);
    expect(existing.first.recordId, 'w2');
    final merged = (await mergeIncoming(
      const [],
      items('tartıldım 71 kg'),
      kinds: kinds,
      ownerRef: a,
      now: now,
    )).single;
    expect(merged.existing?.recordId, 'w2');
    expect(
      await BodyTotal(
        BodyMetric.weight,
        port,
      ).read(const TotalQuery(ownerRef: a, day: day)),
      {'kg': 72.0},
    );
  });

  test('another owner reads nothing; a switch while the lists load gives '
      'nothing', () async {
    await commit().choose(items('kilom 72').single, ownerRefNow: a, now: now);
    expect(await port.bodyEntries('acct:user-b', day), isEmpty);
    final switching = GateBodyStoryPort(
      read: (scope, list) async {
        final v = await BodyRecordHiveExecutor.readList(scope, list);
        ScopeService.setCurrentUserId('user-b');
        return v;
      },
    );
    expect(await switching.bodyEntries(a, day), isEmpty);
  });

  test('without a gate nothing is written: noGate', () async {
    JournaledWriters.current = null;
    final s = await commit().choose(
      items('kilom 72').single,
      ownerRefNow: a,
      now: now,
    );
    expect(s.state, isNot(StripItemState.saved));
    expect(await weights(), isEmpty);
  });

  test('bind sets the story port', () {
    bindBodyStoryPort();
    expect(BodyStoryPorts.current, isA<GateBodyStoryPort>());
  });
}
