// L2-173 — the consent before a health value a person gives is kept: the gate
// itself, the writers without a harness of their own, and the list of every
// place that asks. The other writers are tested next to their own tests.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/health_write_repository_impl.dart';
import 'package:lifeos/domain/models/health/health_daily_log.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';

import '../../helpers/health_value_gate_fake.dart';
import 'package:drift/drift.dart' show Value;
import 'package:lifeos/core/storage/bloodwork_entry_store.dart';
import 'package:lifeos/data/repositories/write/day_writes.dart';
import 'package:lifeos/data/repositories/write/health_day_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

/// Counts the writes that reach it.
class _NoWriter extends Fake implements JournaledWriter {
  int runs = 0;
  @override
  Future<WriteResult> run(TxWrite w, Future<void> Function() body) {
    runs++;
    throw UnimplementedError();
  }
}

void main() {
  final refused = throwsA(isA<HealthValueNotAllowed>());

  group('the gate', () {
    test('unbound: nothing is asked and nothing is refused', () async {
      expect(HealthValueConsent.gate, isNull);
      expect(await HealthValueConsent.given('a'), isTrue);
      await HealthValueConsent.require('a');
    });

    test('a standing consent is not asked again; no: refused; the scope is '
        'the one of the record', () async {
      final g = bindFakeHealthGate(open: true);
      expect(await HealthValueConsent.given('a'), isTrue);
      expect(g.asked, isEmpty);
      g.open = false;
      expect(await HealthValueConsent.given('a'), isFalse);
      await expectLater(HealthValueConsent.require(), refused);
      expect(g.asked, ['a', ScopeService.currentScope()]);
      expect(
        await HealthValueConsent.orElse(0, () async {
          await HealthValueConsent.require('a');
          return 1;
        }),
        0,
      );
      expect(await HealthValueConsent.orElse(0, () async => 1), 1);
    });

    test('a guarded save starts at once while the consent stands, never '
        'without it, after a yes otherwise', () async {
      final g = bindFakeHealthGate(open: true);
      var saves = 0;
      Future<int> save() async => ++saves;
      final now = HealthValueConsent.guard(save, 'a');
      expect(saves, 1, reason: 'the order of two writers stays');
      expect(await now, 1);
      g.open = false;
      await expectLater(HealthValueConsent.guard(save, 'a'), refused);
      expect(saves, 1);
      g.yes = true;
      expect(await HealthValueConsent.guard(save, 'a'), 2);
    });

    test('the line of the stores refuses without asking; what brings no new '
        'value passes, also after a wait, and only that', () async {
      final g = bindFakeHealthGate(yes: true);
      expect(() => HealthValueConsent.check('a'), refused);
      await HealthValueConsent.kept(() async {
        await Future<void>.delayed(Duration.zero);
        HealthValueConsent.check('a');
      });
      expect(() => HealthValueConsent.check('a'), refused);
      expect(g.asked, isEmpty);
      g.open = true;
      HealthValueConsent.check('a');
    });

    test('only a new or changed element of a list is a new value', () {
      const a = {'id': 'a', 'v': 1};
      const b = {'id': 'b', 'v': 2};
      expect(HealthValueConsent.addsTo([a, b], [b]), isFalse);
      expect(HealthValueConsent.addsTo([a, b], [b, a]), isFalse);
      expect(HealthValueConsent.addsTo([a], [a, b]), isTrue);
      expect(
        HealthValueConsent.addsTo(
          [a],
          [
            {'id': 'a', 'v': 9},
          ],
        ),
        isTrue,
      );
      expect(HealthValueConsent.addsTo(null, [a]), isTrue);
      expect(HealthValueConsent.addsTo(null, <Object>[]), isFalse);
      expect(HealthValueConsent.addsTo([a], null), isTrue);
    });
  });

  group('writers', () {
    late Directory dir;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('lifeos_health_consent_');
      Hive.init(dir.path);
      final cipher = HiveAesCipher(List.generate(32, (i) => i));
      for (final name in [
        DailyEntryRepository.boxName,
        HealthRecordsStore.boxName,
        BloodworkEntryStore.boxName,
      ]) {
        await Hive.openBox<Map>(name, encryptionCipher: cipher);
      }
    });
    tearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });

    test('a day entry: not added, not changed, still deleted', () async {
      final repo = DailyEntryRepository();
      final day = DateTime(2026, 12, 1);
      DailyEntry entry(String id) => DailyEntry(
        id: id,
        date: day,
        trackerType: 'hydration_ml',
        value: 300,
        source: 'manual',
      );
      await repo.addEntry(entry('a'));
      final g = bindFakeHealthGate();
      await expectLater(repo.addEntry(entry('b')), refused);
      await expectLater(repo.updateEntry('a', value: 500), refused);
      expect(repo.listEntriesByDate(day).map((e) => (e.id, e.value)), [
        ('a', 300),
      ]);
      await repo.deleteEntry('a');
      expect(repo.listEntriesByDate(day), isEmpty);
      expect(g.asked, hasLength(2));
    });

    test('the health records and the lab values refuse a writer that did not '
        'ask; a shorter list and what is put back pass', () async {
      final store = HealthRecordsStore.store;
      Map<String, Object> list(List<String> ids) => {
        'list': [
          for (final id in ids) {'id': id},
        ],
      };
      await store.put('a', 'k', list(['1', '2']));
      final g = bindFakeHealthGate();
      final view = store.view('a');
      await expectLater(store.put('a', 'k', list(['1', '3'])), refused);
      await expectLater(view.put('k', list(['1', '2', '3'])), refused);
      await expectLater(store.put('a', 'new', list(['1'])), refused);
      expect(store.get('a', 'k'), list(['1', '2']));
      await store.put('a', 'k', list(['1']));
      expect(store.get('a', 'k'), list(['1']));
      await HealthValueConsent.kept(
        () => store.put('a', 'k', list(['1', '2'])),
      );
      expect(store.get('a', 'k'), list(['1', '2']));

      final labs = BloodworkEntryStore.store.view('a');
      await expectLater(
        BloodworkEntryStore.save('a', 'l', {'id': 'l'}),
        refused,
      );
      await expectLater(labs.put('l', {'id': 'l'}), refused);
      expect(await BloodworkEntryStore.read('a'), isEmpty);
      await HealthValueConsent.kept(() => labs.put('l', {'id': 'l'}));
      expect(await BloodworkEntryStore.read('a'), hasLength(1));
      expect(g.asked, isEmpty);
    });

    test('a health cell is refused by the memory itself; a goal, another '
        'domain and what is put back pass', () async {
      final repo = InMemoryBrainRepository();
      final session = BrainStore(
        repository: repo,
        index: InMemorySemanticIndex(),
        erase: () async {},
      ).session;
      Cell cell(String id, {bool health = true, bool goal = false}) => Cell(
        id: id,
        family: goal ? CellFamily.goal : CellFamily.measurement,
        domain: health ? LifeDomain.health : LifeDomain.life,
        kind: 'k',
        label: id,
        occurredAt: DateTime(2026, 12),
        recordedAt: DateTime(2026, 12),
        provenance: Provenance.userStated,
      );
      bindFakeHealthGate();
      final memory = session.repository;
      await expectLater(memory.upsertCell(cell('h')), refused);
      await expectLater(
        session.upsertCellKeyed('h', (_) => cell('h'), idempotencyKey: 'i'),
        refused,
      );
      expect(await repo.queryCells(), isEmpty);
      await memory.upsertCell(cell('life', health: false));
      await memory.upsertCell(cell('goal', goal: true));
      await HealthValueConsent.kept(() => memory.upsertCell(cell('back')));
      expect(await repo.queryCells(), hasLength(3));
    });

    test('the health tables of the database refuse too; a number set to none '
        'passes', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final owner = OwnerAtWrite.now();
      final now = DateTime(2026, 12, 1);
      Future<void> water() =>
          HealthDayWrites(db).addWater(owner, '2026-12-01', 250, now);
      await water();
      bindFakeHealthGate();
      await expectLater(water(), refused);
      await expectLater(
        DayWrites(db).upsertHealthDay(
          owner,
          '2026-12-01',
          (saved) =>
              saved!.toCompanion(true).copyWith(waterMl: const Value(900)),
        ),
        refused,
      );
      final gate = _NoWriter();
      Future<Object?> change(int v) => HealthDayWrites(db).changeFigure(
        gate,
        owner,
        '2026-12-01',
        HealthDayFigure.water,
        asSeen: (_) => true,
        value: v,
      );
      await expectLater(change(300), refused);
      expect(gate.runs, 0);
      await expectLater(change(0), throwsA(isA<UnimplementedError>()));
      expect(gate.runs, 1, reason: 'a deletion reaches the write');
      expect((await db.select(db.healthDailyLogs).get()).single.waterMl, 250);
    });

    test('the health row of a day is not kept', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      bindFakeHealthGate();
      final now = DateTime(2026, 12, 1);
      await expectLater(
        HealthWriteRepositoryImpl(db).insertHealthDailyLog(
          HealthDailyLog(
            id: 'h',
            date: '2026-12-01',
            caloriesConsumed: 100,
            protein: 1,
            carbs: 1,
            fats: 1,
            waterMl: 1,
            sleepHours: 7,
            workoutCompleted: false,
            cardioMinutes: 0,
            stretchCompleted: false,
            createdAt: now,
            updatedAt: now,
          ),
        ),
        refused,
      );
      expect(await db.select(db.healthDailyLogs).get(), isEmpty);
    });
  });

  test('every place that keeps a health value a person gives asks: this list '
      'only grows (every writer: health_writer_inventory_test)', () {
    final asks = RegExp(
      r'HealthValueConsent\.(given|require|guard)\(|HealthRecordsStore\.consentTo\(',
    );
    final found = <String, int>{
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            !f.path.endsWith('/health_value_consent.dart'))
          if (asks.allMatches(f.readAsStringSync()).length case final n
              when n > 0)
            f.path: n,
    };
    expect(found, {
      'lib/app/di/mood_entry_port_binding.dart': 1,
      'lib/application/services/onboarding_service.dart': 2,
      'lib/core/providers/identity_provider.dart': 1,
      'lib/core/storage/health_records_store.dart': 1,
      'lib/core/storage/saved_value_change.dart': 1,
      'lib/core/storage/user_profile_store.dart': 1,
      'lib/data/repositories/streak_gate_writer.dart': 1,
      'lib/data/repositories/write/body_record_writes.dart': 1,
      'lib/data/repositories/write/health_entry_writes.dart': 1,
      'lib/data/repositories/write/health_write_repository_impl.dart': 2,
      'lib/data/repositories/write/vitals_record_writes.dart': 1,
      'lib/features/brain/brain_service.dart': 1,
      'lib/features/brain/capture_brain_bridge.dart': 1,
      'lib/features/brain/cycle_brain_controller.dart': 1,
      'lib/features/brain/mood_brain_controller.dart': 3,
      'lib/features/brain/presentation/brain_setup_screen.dart': 1,
      'lib/features/health/data/repositories/health_repository_v2.dart': 1,
      'lib/features/health/data/repositories/meds_management_repository.dart':
          1,
      'lib/features/health/data/repositories/nutrition_management_repository.dart':
          1,
      'lib/features/health/data/repositories/pss10_repository.dart': 1,
      'lib/features/health/data/repositories/routine_management_repository.dart':
          1,
      'lib/features/health/data/repositories/training_management_repository.dart':
          1,
      'lib/features/import/domain/import_apply_service.dart': 1,
      'lib/features/onboarding/domain/onboarding_v2_seeder.dart': 1,
      'lib/features/today/data/repositories/daily_entry_repository.dart': 2,
      'lib/features/today/data/repositories/lifestyle_repository.dart': 1,
      'lib/features/today/domain/ai_entry_apply_service.dart': 1,
      'lib/features/today/domain/capture_commit_service.dart': 1,
      'lib/features/today/domain/quick_capture_apply_service.dart': 2,
      'lib/features/today/domain/saved_day_entry_change.dart': 1,
      'lib/features/today/domain/saved_day_figure_change.dart': 1,
      'lib/features/today/domain/saved_mood_change.dart': 1,
    });
  });
}
