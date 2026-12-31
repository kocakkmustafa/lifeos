// L2-080 — workout, meal, body measure, pulse and blood pressure in the
// history: the shared walk (read, correct, delete, undo, guest, another
// owner), read where the Today and health screens read, and what is special
// to them: the day's sum after each change, a reading that moves to another
// day at its own time, values a screen set that stay, a record or a half the
// story did not write that is never touched. Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/body_story_port_binding.dart';
import 'package:lifeos/app/di/health_story_port_binding.dart';
import 'package:lifeos/app/di/vitals_story_port_binding.dart';
import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/application/story/kinds/meal_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/kinds/vitals_kind.dart';
import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/data/repositories/write/body_record_writes.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/data/repositories/health_repository_v2.dart';
import 'package:lifeos/features/story/health_measure_port.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/models/plan_models.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/services/today_compute_service.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';

import 'story_binding_harness.dart';
import 'story_history_kind_cases.dart';

const _today = '2026-12-24', _before = '2026-12-23';

// The start leaves the health ports to the release of the kinds; the kinds
// here get the app's own ports.
List<StoryKind> _workout() => [WorkoutKind(port: GateHealthStoryPort())];
List<StoryKind> _meal() => [MealKind(port: GateHealthStoryPort())];
List<StoryKind> _body() => [BodyKind(port: GateBodyStoryPort())];
List<StoryKind> _vitals() => [VitalsKind(port: GateVitalsStoryPort())];

String? _text(Iterable<String> rows) => rows.isEmpty ? null : rows.join(';');

Future<List<DailyEntry>> _entries(String day) async {
  final repo = DailyEntryRepository();
  await repo.ensureBoxOpen();
  return repo.listEntriesByDate(DateTime.parse(day));
}

/// Cardio minutes, stretch minutes and calories the Today screen shows.
Future<(double, double, int)> _sums(String day) async {
  final e = await _entries(day);
  return (
    TodayComputeService.computeCardio(
      plan: const CardioPlanToday(programName: '', sessions: []),
      entries: e,
    ).totalLogged,
    TodayComputeService.computeStretch(
      plan: const StretchPlanToday(programName: '', moves: []),
      entries: e,
    ).totalLogged,
    TodayComputeService.computeDiet(
      plan: const DietPlanToday(targetKcal: 2000, items: []),
      entries: e,
    ).consumed,
  );
}

Future<String?> _dayRows(StoryBindingHarness h, String owner) async => _text([
  for (final d in const [_before, _today])
    for (final e in await _entries(d))
      '$d ${e.trackerType} ${e.value} ${e.unit} ${e.meta} ${e.source} '
          '${await _sums(d)}',
]);

Future<List<BiometricReading>> _readings(String key) async {
  await HealthRecordsStore.store.open();
  return HealthRepositoryV2Impl().getBiometrics(
    key,
    DateTime(2026, 12),
    DateTime(2026, 12, 31),
  );
}

Future<List<BodyMeasurementRecord>> _measures() async {
  await HealthRecordsStore.store.open();
  return HealthRepositoryV2Impl().getBodyMeasurements(
    DateTime(2026, 12),
    DateTime(2026, 12, 31),
  );
}

Future<String?> Function(StoryBindingHarness, String) _lists(
  List<String> keys,
) =>
    (h, owner) async => _text([
      for (final k in keys)
        for (final r in await _readings(k)) '${r.toJson()}',
    ]);

void main() {
  historyKindTests([
    HistoryKindCase(
      name: 'workout',
      said: const {
        'change my workout to 45 minutes': {'minutes': Quantity(45, 'min')},
        'koşuyu 45 dakika yap': {'minutes': Quantity(45, 'min')},
      },
      kinds: _workout,
      save: (h, k, o) => saveText(h, k, o, '30 dk koştum'),
      fields: const {
        'category': 'storyWorkoutCardio',
        'activity': 'koştum',
        'minutes': Quantity(30, 'min'),
        'day': _today,
      },
      fix: const {
        'category': 'storyWorkoutStretch',
        'activity': 'yoga',
        'minutes': Quantity(45, 'min'),
        'day': _before,
      },
      store: _dayRows,
    ),
    HistoryKindCase(
      name: 'meal',
      said: const {
        'öğle yemeğini 620 kcal yap': {'kcal': Quantity(620, 'kcal')},
        'change lunch to 350 g': {'grams': Quantity(350, 'g')},
      },
      kinds: _meal,
      save: (h, k, o) =>
          saveText(h, k, o, 'öğle yemeğinde 500 kcal 300 gram tavuk yedim'),
      fields: const {
        'meal': 'storyMealLunch',
        'kcal': Quantity(500, 'kcal'),
        'grams': Quantity(300, 'g'),
        'day': _today,
      },
      fix: const {
        'meal': 'storyMealDinner',
        'foods': 'tavuk ve pilav',
        'kcal': Quantity(620, 'kcal'),
        'grams': Quantity(350, 'g'),
        'day': _before,
      },
      store: _dayRows,
    ),
    HistoryKindCase(
      name: 'weight',
      said: const {
        'kilomu 71,9 yap': {'value': Quantity(71.9, 'kg')},
        'change my weight to 71.9 kg': {'value': Quantity(71.9, 'kg')},
      },
      kinds: _body,
      save: (h, k, o) => saveText(h, k, o, 'kilom 72,4'),
      fields: const {
        'metric': 'storyBodyWeight',
        'value': Quantity(72.4, 'kg'),
        'day': _today,
      },
      fix: const {'value': Quantity(71.9, 'kg'), 'day': _before},
      store: _lists(const ['weight']),
    ),
    HistoryKindCase(
      name: 'body fat',
      said: const {
        'yağ oranımı 17,9 yap': {'value': Quantity(17.9, '%')},
      },
      kinds: _body,
      save: (h, k, o) => saveText(h, k, o, 'yağ oranım %18,4'),
      fields: const {
        'metric': 'storyBodyFat',
        'value': Quantity(18.4, '%'),
        'day': _today,
      },
      fix: const {'value': Quantity(17.9, '%'), 'day': _before},
      store: _lists(const ['body_fat']),
    ),
    HistoryKindCase(
      name: 'waist',
      said: const {
        'belimi 84,5 cm yap': {'value': Quantity(84.5, 'cm')},
      },
      kinds: _body,
      save: (h, k, o) => saveText(h, k, o, 'belim 85 cm'),
      fields: const {
        'metric': 'storyBodyWaist',
        'value': Quantity(85, 'cm'),
        'day': _today,
      },
      fix: const {'value': Quantity(84.5, 'cm'), 'day': _before},
      store: (h, o) async =>
          _text([for (final m in await _measures()) '${m.toJson()}']),
    ),
    HistoryKindCase(
      name: 'pulse',
      said: const {
        'nabzımı 66 yap': {'value': Quantity(66, 'bpm')},
      },
      kinds: _vitals,
      save: (h, k, o) => saveText(h, k, o, 'nabzım 70'),
      fields: const {
        'metric': 'storyVitalsPulse',
        'value': Quantity(70, 'bpm'),
        'day': _today,
      },
      fix: const {'value': Quantity(66, 'bpm'), 'day': _before},
      store: _lists(const ['heart_rate', 'resting_hr']),
    ),
    HistoryKindCase(
      name: 'resting pulse',
      said: const {
        'dinlenik nabzımı 56 yap': {'value': Quantity(56, 'bpm')},
      },
      kinds: _vitals,
      save: (h, k, o) => saveText(h, k, o, 'dinlenik nabzım 58'),
      fields: const {
        'metric': 'storyVitalsRestingPulse',
        'value': Quantity(58, 'bpm'),
        'day': _today,
      },
      fix: const {'value': Quantity(56, 'bpm'), 'day': _before},
      store: _lists(const ['heart_rate', 'resting_hr']),
    ),
    HistoryKindCase(
      name: 'blood pressure',
      said: const {
        'tansiyonumu 124/79 olarak düzelt': {
          'upper': Quantity(124, 'mmHg'),
          'lower': Quantity(79, 'mmHg'),
        },
      },
      kinds: _vitals,
      save: (h, k, o) => saveText(h, k, o, 'tansiyonum 130/85'),
      fields: const {
        'upper': Quantity(130, 'mmHg'),
        'lower': Quantity(85, 'mmHg'),
        'day': _today,
      },
      fix: const {
        'upper': Quantity(124, 'mmHg'),
        'lower': Quantity(79, 'mmHg'),
        'day': _before,
      },
      store: _lists(const ['systolic_bp', 'diastolic_bp']),
    ),
  ]);

  group('special to the body:', () {
    final h = StoryBindingHarness();
    setUp(h.setUp);
    tearDown(h.tearDown);
    const a = storyBindingOwnerA;

    StoryHistory history(StoryKinds kinds) => StoryHistory(
      kinds: kinds,
      index: StoryHistoryIndexes.current!,
      journal: StoryJournalLookups.current!,
      activeOwner: () => ownerRefForScope(ScopeService.currentScope()),
    );

    Future<(StoryHistory, HistoryRecord)> saved(
      List<StoryKind> list,
      String text,
    ) async {
      final kinds = StoryKinds.forTest(list);
      await saveText(h, kinds, a, text);
      return (history(kinds), (await history(kinds).list(a)).single);
    }

    Future<HistoryResult> correct(
      StoryHistory s,
      HistoryRecord r,
      Map<String, Object?> fields,
    ) => s.correct(r, fields, ownerRefNow: a, actionId: 'x', now: h.now);

    Future<HistoryResult> delete(StoryHistory s, HistoryRecord r) =>
        s.delete(r, confirmed: true, ownerRefNow: a, actionId: 'y', now: h.now);

    Future<void> screenEntry(String type, double value) =>
        DailyEntryRepository().addEntry(
          DailyEntry(
            id: 'screen-$type',
            date: DateTime(2026, 12, 24),
            trackerType: type,
            value: value,
          ),
        );

    test('the sums of both days follow a correction, a deletion and their '
        'undo; the entry of a screen beside it stays', () async {
      await screenEntry(TrackerTypes.cardioMinutes, 20);
      final (s, r) = await saved(_workout(), '30 dk koştum');
      expect(await _sums(_today), (50.0, 0.0, 0));

      final fix = await correct(s, r, const {
        'category': 'storyWorkoutStretch',
        'minutes': Quantity(40, 'min'),
        'day': _before,
      });
      expect(fix.status, HistoryStatus.applied);
      expect(await _sums(_today), (20.0, 0.0, 0));
      expect(await _sums(_before), (0.0, 40.0, 0));

      final now = (await s.list(a)).single;
      final gone = await delete(s, now);
      expect(gone.status, HistoryStatus.applied);
      expect(await _sums(_before), (0.0, 0.0, 0));
      expect(await _sums(_today), (20.0, 0.0, 0));

      final deleted = (await s.list(a)).single;
      await s.undo(deleted, gone.journalId!, ownerRefNow: a);
      expect(await _sums(_before), (0.0, 40.0, 0));
      final back = (await s.list(a)).single;
      await s.undo(back, fix.journalId!, ownerRefNow: a);
      expect(await _sums(_today), (50.0, 0.0, 0));
      expect(await _sums(_before), (0.0, 0.0, 0));
    });

    test('the calories of a day follow the same way', () async {
      await screenEntry(TrackerTypes.dietKcal, 200);
      final (s, r) = await saved(
        _meal(),
        'öğle yemeğinde 500 kcal tavuk yedim',
      );
      expect((await _sums(_today)).$3, 700);
      final fix = await correct(s, r, const {'kcal': Quantity(450, 'kcal')});
      expect(fix.status, HistoryStatus.applied);
      expect((await _sums(_today)).$3, 650);
      final gone = await delete(s, (await s.list(a)).single);
      expect((await _sums(_today)).$3, 200);
      await s.undo((await s.list(a)).single, gone.journalId!, ownerRefNow: a);
      expect((await _sums(_today)).$3, 650);
    });

    test('a meal without calories stays without them; what a screen added '
        'to it survives a correction', () async {
      final (s, r) = await saved(_meal(), 'öğle yemeğinde tavuk yedim');
      expect(r.proposal!.field('kcal')!.value, isNull);
      final e = (await _entries(_today)).single;
      await DailyEntryRepository().updateEntry(
        e.id,
        meta: {...?e.meta, 'itemId': 'plan-1', 'protein': 31.5},
      );
      final fix = await correct(s, r, const {'meal': 'storyMealDinner'});
      expect(fix.status, HistoryStatus.applied);
      final now = (await s.list(a)).single;
      expect(now.proposal!.field('meal')!.value, 'storyMealDinner');
      expect(now.proposal!.field('kcal')!.value, isNull);
      final meta = (await _entries(_today)).single.meta!;
      expect((meta['itemId'], meta['protein']), ('plan-1', 31.5));
    });

    test('a workout whose kind the entry does not say is asked', () async {
      final (s, r) = await saved(_workout(), '30 dk koştum');
      final fix = await correct(s, r, const {
        'category': 'storyWorkoutStrength',
      });
      expect(fix.status, HistoryStatus.applied);
      final e = (await _entries(_today)).single;
      expect(e.trackerType, 'workout_minutes');
      await DailyEntryRepository().updateEntry(
        e.id,
        meta: const {'category': null},
      );
      final now = (await s.list(a)).single;
      expect(now.proposal!.field('category')!.value, isNull);
    });

    test(
      'a day change keeps the time and the exact value of a weight',
      () async {
        final (s, r) = await saved(_body(), 'kilom 72,4');
        final was = (await _readings('weight')).single;
        final fix = await correct(s, r, const {'day': _before});
        expect(fix.status, HistoryStatus.applied);
        final now = (await _readings('weight')).single;
        expect(now.id, was.id);
        expect(now.value, was.value);
        expect(
          now.timestamp,
          DateTime(
            2026,
            12,
            23,
            was.timestamp.hour,
            was.timestamp.minute,
            was.timestamp.second,
          ),
        );
      },
    );

    test('a measurement record that holds another measure is shown by its '
        'words only and never changed for one of them', () async {
      final (s, r) = await saved(_body(), 'belim 85 cm');
      final m = (await _measures()).single;
      await HealthRepositoryV2Impl().saveBodyMeasurement(
        BodyMeasurementRecord(
          id: m.id,
          date: m.date,
          waistCm: m.waistCm,
          hipsCm: 95,
        ),
      );
      expect((await s.list(a)).single.canChange, isFalse);
      expect((await correct(s, r, const {'day': _before})).written, isFalse);
      expect((await delete(s, r)).written, isFalse);
      final writer = _body().single.writer;
      for (final op in [WriteOp.update, WriteOp.delete]) {
        final w = await writer.write(
          r.proposal!,
          KindWriteContext(
            ownerRef: a,
            key: 'direct-${op.name}',
            recordId: r.recordId,
            source: WriteSource.ui,
            occurredAt: h.now,
            gate: JournaledWriters.current!,
            op: op,
            replaces: r.recordId,
            correction: true,
          ),
        );
        expect(w.status, StoryWriteStatus.rejected);
      }
      final now = (await _measures()).single;
      expect((now.waistCm, now.hipsCm, now.date), (85, 95, m.date));
    });

    test(
      'a pressure the wrong way round is a problem, nothing written',
      () async {
        final (s, r) = await saved(_vitals(), 'tansiyonum 130/85');
        final fix = await correct(s, r, const {'upper': Quantity(80, 'mmHg')});
        expect(fix.status, HistoryStatus.invalid);
        expect((await _readings('systolic_bp')).single.value, 130);
      },
    );

    test('a deletion never takes a half that came from elsewhere', () async {
      final (s, r) = await saved(_vitals(), 'tansiyonum 130/85');
      final low = (await _readings('diastolic_bp')).single;
      // The own lower half is gone; one of the same time came in instead.
      await HealthRecordsStore.store.put(
        ScopeService.currentScope(),
        kVitalsDiastolicList,
        {
          'list': [
            {...low.toJson(), 'id': 'device-1', 'value': 81.0},
          ],
        },
      );
      expect((await delete(s, r)).status, HistoryStatus.applied);
      expect(await _readings('systolic_bp'), isEmpty);
      expect((await _readings('diastolic_bp')).single.id, 'device-1');
    });

    test('every measure but the mood (it has its own store) is a day entry of '
        'its own type', () async {
      final said = {
        MeasureType.caffeine: ('bugün 2 kahve içtim', 'caffeine_count', 2),
        MeasureType.steps: ('bugün 8000 adım attım', 'steps', 8000),
        MeasureType.workout: ('30 dk koştum', 'workout_minutes', 30),
      };
      expect({
        for (final t in MeasureType.values)
          if (HealthMeasurePort.rowOf(t) != null) t,
      }, MeasureType.values.toSet()..remove(MeasureType.mood));
      final kinds = StoryKinds.forTest([MeasureKind()]);
      for (final MapEntry(key: type, value: (text, _, _)) in said.entries) {
        final item = h.items(kinds, text, id: type.name).single;
        expect((item.proposal as MeasureProposal).type, type);
        final r = await h
            .commit(kinds)
            .choose(item, ownerRefNow: a, now: h.now);
        expect(r.journalId, isNotNull, reason: type.name);
      }
      expect(await history(kinds).list(a), hasLength(3));
      expect(
        {for (final e in await _entries(_today)) e.trackerType: e.value},
        {for (final (_, type, value) in said.values) type: value},
      );
    });

    test('the start binds the health port the workouts and meals use', () {
      expect(HealthStoryPorts.current, isNotNull);
    });
  });
}
