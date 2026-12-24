// L2-078 — the story's vitals port over the real vitals family: a chosen
// pressure lands as its two numbers where the health screens read them,
// through the gate, and undo takes both away; the same reading already there
// (typed or brought in from a health app, also as two ids) is a question,
// never a second record; replace changes both numbers and undo brings both
// back; a pair the wrong way round is never written; another owner reads
// nothing. All numbers are invented.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/vitals_story_port_binding.dart';
import 'package:lifeos/application/story/kinds/vitals_kind.dart';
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
import 'package:lifeos/data/repositories/write/vitals_record_writes.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/data/write_families/families_077.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/data/repositories/health_repository_v2.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

/// Counts the writes a kind asks for.
class _Spy implements VitalsStoryPort {
  final asked = <VitalsEntry>[];
  WriteResult answer = const WriteResult(
    status: WriteStatus.applied,
    journalId: 'j',
  );
  @override
  Future<WriteResult> writeVitalsEntry(
    KindWriteContext c,
    VitalsEntry e,
  ) async {
    asked.add(e);
    return answer;
  }

  @override
  Future<List<VitalsEntry>> vitalsEntries(String ownerRef, String day) async =>
      const [];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournaledWriter gate;
  late GateVitalsStoryPort port;
  late VitalsKind kind;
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

  Future<List<BiometricReading>> readings(String key) =>
      HealthRepositoryV2Impl().getBiometrics(
        key,
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 24),
      );

  Future<List<(String, double)>> pressure() async => [
    for (final k in ['systolic_bp', 'diastolic_bp'])
      for (final r in await readings(k)) (r.id, r.value),
  ];

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_vitals_port_');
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
    port = GateVitalsStoryPort(
      writes: VitalsRecordWrites(executor: () => exec),
    );
    kind = VitalsKind(port: port);
    kinds = StoryKinds.forTest([kind]);
  });

  tearDown(() async {
    JournaledWriters.current = null;
    VitalsStoryPorts.current = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  test('a chosen pressure and pulse land where the health screens read them; '
      'undo takes both numbers away', () async {
    final it = items('tansiyonum 124/79 nabzım 68');
    expect(it, hasLength(2));
    final c = commit();
    final p = await c.choose(it[0], ownerRefNow: a, now: now);
    final h = await c.choose(it[1], ownerRefNow: a, now: now);
    expect((p.state, h.state), (StripItemState.saved, StripItemState.saved));
    final ps = await pressure();
    expect(ps.map((x) => x.$2), [124, 79]);
    expect(ps[0].$1, ps[1].$1, reason: 'one reading, one id');
    expect((await readings('heart_rate')).single.value, 68);
    expect(
      (await port.vitalsEntries(a, day)).map((e) => '${e.metric} ${e.values}'),
      unorderedEquals(['pressure [124.0, 79.0]', 'pulse [68.0]']),
    );
    expect((await db.select(db.writeJournals).get()).map((r) => r.kind), [
      kVitalsRecordKind,
      kVitalsRecordKind,
    ]);
    await c.undo(p, ownerRefNow: a);
    expect(await pressure(), isEmpty);
    await c.undo(h, ownerRefNow: a);
    expect(await port.vitalsEntries(a, day), isEmpty);
  });

  test(
    'the same reading from a health app (two ids, one time) is a question, '
    'not a second record; replace changes both, undo brings both back',
    () async {
      for (final (id, key, v) in [
        ('hk-s', 'systolic_bp', 131.0),
        ('hk-d', 'diastolic_bp', 84.0),
      ]) {
        await HealthRepositoryV2Impl().saveBiometric(
          BiometricReading(
            id: id,
            timestamp: DateTime(2026, 12, 24, 7),
            metricKey: key,
            value: v,
            unit: 'mmHg',
            source: MetricDataSource.healthApi,
          ),
        );
      }
      final merged = (await mergeIncoming(
        const [],
        items('tansiyonum 130/85'),
        kinds: kinds,
        ownerRef: a,
        now: now,
      )).single;
      expect(merged.existing?.recordId, 'hk-s');
      expect(merged.existing?.summary, '131/84 mmHg');
      expect(merged.canChoose, isFalse);
      final replaced = await commit().choose(
        merged.copyWith(conflict: ConflictChoice.replace),
        ownerRefNow: a,
        now: now,
      );
      expect(replaced.state, StripItemState.saved);
      expect(await pressure(), [('hk-s', 130.0), ('hk-d', 85.0)]);
      await commit().undo(replaced, ownerRefNow: a);
      expect(await pressure(), [('hk-s', 131.0), ('hk-d', 84.0)]);
      expect(
        (await readings('systolic_bp')).single.source,
        MetricDataSource.healthApi,
      );
    },
  );

  test('a pair the wrong way round or out of range is never written, also '
      'when chosen', () async {
    for (final t in ['tansiyonum 80/120', "tansiyonum 12'ye 8"]) {
      final s = await commit().choose(
        items(t).single,
        ownerRefNow: a,
        now: now,
      );
      expect(s.state, isNot(StripItemState.saved), reason: t);
    }
    expect(await pressure(), isEmpty);
    expect(await db.select(db.writeJournals).get(), isEmpty);
  });

  test('the latest complete reading is the day\'s; another owner reads '
      'nothing; a switch while the lists load gives nothing', () async {
    await commit().choose(
      items('tansiyonum 124/79').single,
      ownerRefNow: a,
      now: now,
    );
    expect(
      await VitalsTotal(
        VitalsMetric.pressure,
        port,
      ).read(const TotalQuery(ownerRef: a, day: day)),
      {'upper': 124, 'lower': 79},
    );
    expect(await port.vitalsEntries('acct:user-b', day), isEmpty);
    expect(await port.vitalsEntries(a, '2026-12-23'), isEmpty);
    final switching = GateVitalsStoryPort(
      read: (scope, list) async {
        final v = await BodyRecordHiveExecutor.readList(scope, list);
        ScopeService.setCurrentUserId('user-b');
        return v;
      },
    );
    expect(await switching.vitalsEntries(a, day), isEmpty);
  });

  test('without a gate nothing is written: noGate', () async {
    JournaledWriters.current = null;
    final s = await commit().choose(
      items('nabzım 70').single,
      ownerRefNow: a,
      now: now,
    );
    expect(s.state, isNot(StripItemState.saved));
    expect(await readings('heart_rate'), isEmpty);
  });

  test('the writer asks the port only for a complete, possible reading, in '
      'the order said', () async {
    final spy = _Spy();
    final w = VitalsWriter(spy);
    KindWriteContext ctx() => KindWriteContext(
      ownerRef: a,
      key: 'k',
      recordId: 'r',
      source: WriteSource.ui,
      occurredAt: now,
      gate: gate,
    );
    final ok = items('tansiyonum 128/84').single.proposal;
    expect((await w.write(ok, ctx())).status, StoryWriteStatus.applied);
    expect(spy.asked.single.values, [128.0, 84.0]);
    expect(spy.asked.single.metric, 'pressure');
    for (final t in ['tansiyonum 84/128', 'tansiyonum 140', 'nabzım 400']) {
      final r = await w.write(items(t).single.proposal, ctx());
      expect(r.status, StoryWriteStatus.rejected, reason: t);
    }
    expect(spy.asked, hasLength(1));
    expect(
      (await VitalsWriter().write(ok, ctx())).status,
      StoryWriteStatus.noGate,
    );
    spy.answer = const WriteResult(
      status: WriteStatus.rejected,
      error: 'no_gate',
    );
    expect((await w.write(ok, ctx())).status, StoryWriteStatus.noGate);
  });

  test('bind sets the story port', () {
    bindVitalsStoryPort();
    expect(VitalsStoryPorts.current, isA<GateVitalsStoryPort>());
  });
}
