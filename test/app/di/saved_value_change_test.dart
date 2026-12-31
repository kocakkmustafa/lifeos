// L2-080 — lab value, medicine, stress result, habit, today's mark, goal, gratitude line and
// a film are corrected, deleted and brought back by their own id, over the
// REAL start of the write gate, the stores and the record lock. Invented
// values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/domain/lifestyle_activity.dart';
import 'package:lifeos/core/services/lifestyle_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/bloodwork_entry_store.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/core/storage/saved_value_change.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';
import '../../helpers/health_value_gate_fake.dart';

typedef _Answer = Future<RecordChangeAnswer>;

/// One kind: two records are written, the first is changed; [all] shows both
/// as they are stored.
class _Kind {
  const _Kind(
    this.name, {
    required this.seed,
    required this.slot,
    required this.all,
    this.correct,
  });
  final String name;
  final Future<void> Function() seed;
  final SavedValueSlot Function() slot;
  final Future<List<Object?>> Function() all;
  final _Answer Function(SavedValueSlot slot, void Function() changed)? correct;
}

String get _scope => ScopeService.currentScope();

final _kinds = <_Kind>[
  _Kind(
    'lab value',
    seed: () async {
      for (final (id, value) in [('l1', 90), ('l2', 95)]) {
        await BloodworkEntryStore.save(_scope, id, {
          'id': id,
          'markerId': 'glucose',
          'value': value,
          'date': '2026-12-24T00:00:00.000',
          'savedAt': '2026-12-24T09:00:00.000Z',
        });
      }
    },
    slot: () => SavedValueSlot.lab('l1'),
    all: () async {
      final rows = await BloodworkEntryStore.read(_scope);
      return [
        for (final id in ['l1', 'l2'])
          rows.where((r) => r['id'] == id).firstOrNull,
      ];
    },
    correct: (s, changed) => s.correct({'value': 92.0}, changed: changed),
  ),
  _Kind(
    'medicine',
    seed: () async {
      await HealthRecordsStore.store.open();
      await HealthRecordsStore.store.put(_scope, 'health_meds_management', {
        'list': [
          {'id': 'm1', 'name': 'A', 'dose': '500 mg', 'later': 'kept'},
          {'id': 'm2', 'name': 'B', 'dose': '1 g'},
        ],
      });
    },
    slot: () => SavedValueSlot.medicine('m1'),
    all: () async => [
      ...?(HealthRecordsStore.store.get(
            _scope,
            'health_meds_management',
          )?['list']
          as List?),
    ],
    correct: (s, changed) => s.correct({'dose': '250 mg'}, changed: changed),
  ),
  _Kind(
    'stress result',
    seed: () async {
      await HealthRecordsStore.store.open();
      await HealthRecordsStore.store.put(_scope, 'pss10_list', {
        'list': [
          for (final id in ['p1', 'p2'])
            {
              'id': id,
              'date': '2026-12-24T09:00:00.000',
              'responses': List.filled(10, 2),
              'totalScore': 20,
            },
        ],
      });
    },
    slot: () => SavedValueSlot.pss10('p1'),
    all: () async => [
      ...?(HealthRecordsStore.store.get(_scope, 'pss10_list')?['list']
          as List?),
    ],
  ),
  _Kind(
    'goal',
    seed: () async {
      final plans = OwnedRecordStores.quarterlyPlans.view(_scope);
      await plans.open();
      await plans.put('p1', {
        'id': 'p1',
        'title': 'Q4',
        'goals': [
          {'id': 'g1', 'title': 'Read', 'targetValue': 12.0, 'currentValue': 3},
          {'id': 'g2', 'title': 'Run', 'targetValue': 40.0},
        ],
      });
    },
    slot: () => SavedValueSlot.quarterGoal('p1', 'g1'),
    all: () async => [
      OwnedRecordStores.quarterlyPlans.view(_scope).get('p1')?['title'],
      ...?(OwnedRecordStores.quarterlyPlans.view(_scope).get('p1')?['goals']
          as List?),
    ],
    correct: (s, changed) => s.correct({'targetValue': 10.0}, changed: changed),
  ),
  _Kind(
    'habit',
    seed: _seedHabits,
    slot: () => SavedValueSlot.habit('h1'),
    all: _habits,
    correct: (s, changed) => s.renameHabit('Walk', changed: changed),
  ),
  _Kind(
    'mark of a day',
    seed: _seedHabits,
    slot: () => SavedValueSlot.habitDay('h1_2026-12-24'),
    all: _habits,
  ),
  _Kind(
    'gratitude line',
    seed: () => const GratitudeJournalStore().writeDay('2026-12-24', [
      'sun',
      'tea',
      '',
    ]),
    slot: () => SavedValueSlot.gratitude('2026-12-24', 0),
    all: () => const GratitudeJournalStore().readDay('2026-12-24'),
    correct: (s, changed) => s.correctText(' rain ', changed: changed),
  ),
  _Kind(
    'film',
    seed: () async {
      for (final id in ['f1', 'f2']) {
        await LifestyleWriter.addActivity(
          LifestyleActivity(
            id: id,
            category: ActivityCategory.watch,
            title: 'Film $id',
            status: ActivityStatus.completed,
            createdAt: DateTime(2026, 12, 24, 9),
          ),
        );
      }
    },
    slot: () => SavedValueSlot.lifestyle('f1'),
    all: () async => [
      for (final id in ['f1', 'f2'])
        HiveService.readTrackerRecordInScope('lifestyle', _scope, id),
    ],
    correct: (s, changed) => s.correct({'title': 'Other'}, changed: changed),
  ),
];

Future<void> _seedHabits() async {
  final habits = OwnedRecordStores.habits.view(_scope);
  final days = OwnedRecordStores.habitLogs.view(_scope);
  await habits.open();
  await days.open();
  for (final id in ['h1', 'h2']) {
    await habits.put(id, {'id': id, 'name': 'Habit $id'});
    await days.put('${id}_2026-12-24', {'habitId': id, 'count': 1});
  }
  await days.put('h1_2026-12-23', {'habitId': 'h1', 'count': 1});
}

Future<List<Object?>> _habits() async => [
  OwnedRecordStores.habits.view(_scope).records,
  OwnedRecordStores.habitLogs.view(_scope).records,
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  var told = 0;
  void changed() => told++;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    told = 0;
    await h.setUp();
    RecordErasureHook.locker = recordEraseLocker;
  });
  tearDown(() async {
    RecordErasureHook.locker = null;
    await h.tearDown();
  });

  for (final k in _kinds) {
    for (final user in [null, 'user-a']) {
      final who = user == null ? 'guest' : 'account';
      if (k.correct != null)
        test('$who, ${k.name}: corrected and taken back', () async {
          final correct = k.correct!;
          ScopeService.setCurrentUserId(user);
          await k.seed();
          final before = await k.all();
          final r = await correct(k.slot(), changed);
          expect(r.change, RecordChange.done);
          final after = await k.all();
          expect(after, isNot(before));
          // The neighbour is untouched.
          if (k.name != 'habit') expect(after.last, before.last);
          expect(await r.undo!(), RecordChange.done);
          expect(await k.all(), before);
          expect(told, 2);
        });

      test('$who, ${k.name}: deleted and brought back', () async {
        ScopeService.setCurrentUserId(user);
        await k.seed();
        final before = await k.all();
        final r = await k.slot().delete(changed: changed);
        expect(r.change, RecordChange.done);
        expect(await k.all(), isNot(before));
        final again = await k.slot().delete(changed: changed);
        expect(again.change, RecordChange.notDone);
        expect(again.undo, isNull);
        expect(await r.undo!(), RecordChange.done);
        expect(await k.all(), before);
      });
    }

    test(
      '${k.name}: an undo after a later change takes nothing back',
      () async {
        await k.seed();
        final r = await k.slot().delete(changed: changed);
        await k.seed();
        final now = await k.all();
        // The record stands again by another way.
        expect(await r.undo!(), RecordChange.changedSince);
        expect(await k.all(), now);
      },
    );

    test('${k.name}: nothing comes back after all data was wiped', () async {
      await k.seed();
      final r = await k.slot().delete(changed: changed);
      final gone = await k.all();
      await BackupLifecycle.wipe(() async {});
      expect(await r.undo!(), RecordChange.notDone);
      expect(await k.all(), gone);
    });

    // Lines of gratitude belong to the phone, not to an account.
    if (k.name == 'gratitude line') continue;
    test('${k.name}: of another account neither the record nor the undo is '
        'touched', () async {
      await k.seed();
      final mine = k.slot();
      final before = await k.all();
      ScopeService.setCurrentUserId('user-b');
      await k.seed();
      expect(
        (await mine.delete(changed: changed)).change,
        RecordChange.notDone,
      );
      final theirs = await k.all();
      ScopeService.setCurrentUserId('user-a');
      expect(await k.all(), before);
      final r = await k.slot().delete(changed: changed);
      ScopeService.setCurrentUserId('user-b');
      expect(await r.undo!(), RecordChange.notDone);
      expect(await k.all(), theirs);
    });
  }

  // L2-173: which of the kinds are health values.
  const health = {'lab value', 'medicine', 'stress result'};
  for (final k in _kinds) {
    final asks = health.contains(k.name);
    if (k.correct case final correct?) {
      test(
        '${k.name}: ${asks ? 'without the consent not corrected, and the '
                  'person was told' : 'no health value, corrected without a question'}',
        () async {
          await k.seed();
          final before = await k.all();
          final gate = bindFakeHealthGate();
          final r = await correct(k.slot(), changed);
          expect(gate.asked, asks ? [_scope] : isEmpty);
          expect(r.change, asks ? RecordChange.notDone : RecordChange.done);
          expect(r.told, asks);
          expect(await k.all(), asks ? before : isNot(before));
          if (!asks) return;
          gate.yes = true;
          final yes = await correct(k.slot(), changed);
          expect(yes.change, RecordChange.done);
          // Taken back also after the consent was withdrawn.
          gate.open = false;
          expect(await yes.undo!(), RecordChange.done);
          expect(await k.all(), before);
          expect(gate.asked, hasLength(2));
        },
      );
    }

    test('${k.name}: deleted and brought back without the consent', () async {
      await k.seed();
      final before = await k.all();
      final gate = bindFakeHealthGate();
      final r = await k.slot().delete(changed: changed);
      expect(r.change, RecordChange.done);
      expect(await k.all(), isNot(before));
      expect(await r.undo!(), RecordChange.done);
      expect(await k.all(), before);
      expect(gate.asked, isEmpty);
    });
  }

  test('a stress result is not corrected either', () async {
    final k = _kinds.singleWhere((k) => k.name == 'stress result');
    await k.seed();
    final before = await k.all();
    bindFakeHealthGate();
    final r = await k.slot().correct({'totalScore': 1}, changed: changed);
    expect(r.told, isTrue);
    expect(await k.all(), before);
  });

  test('a deleted habit takes its days, not those of the other', () async {
    await _seedHabits();
    await SavedValueSlot.habit('h1').delete(changed: changed);
    expect(OwnedRecordStores.habits.view(_scope).keys, ['h2']);
    expect(OwnedRecordStores.habitLogs.view(_scope).keys, ['h2_2026-12-24']);
  });
}
