// L2-075 to L2-078 — the real start of the write gate binds the stores of the
// workout, meal, body and vitals kinds: each writes, counts in its totals and
// undoes with no port handed in by the test; a retry is no second record, a
// replace undoes to the value before; another owner reads and writes nothing;
// a reset and a failed start leave no port. The kinds stay off, and their
// journaled plans are never a family of the main database. All numbers are
// invented.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/body_story_port_binding.dart';
import 'package:lifeos/app/di/health_story_port_binding.dart';
import 'package:lifeos/app/di/vitals_story_port_binding.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/application/story/kinds/kinds_075.dart';
import 'package:lifeos/application/story/kinds/kinds_076.dart';
import 'package:lifeos/application/story/kinds/kinds_077.dart';
import 'package:lifeos/application/story/kinds/kinds_078.dart';
import 'package:lifeos/application/story/kinds/vitals_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_merge.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';

import 'story_binding_harness.dart';

const _a = storyBindingOwnerA;
const _day = '2026-12-24';

typedef _Case = ({
  List<StoryKind> Function() kinds,
  String said,
  Map<String, Map<String, num>> totals,
  // What a replace meets: said first, and its totals.
  String first,
  Map<String, Map<String, num>> firstTotals,
  String later,
  Map<String, Map<String, num>> replaced,
});

final Map<String, _Case> _cases = {
  'workout': (
    kinds: kinds075,
    said: '30 dk koştum',
    totals: {
      'cardio.day': {'min': 30},
    },
    first: '30 dk koştum',
    firstTotals: {
      'cardio.day': {'min': 30},
    },
    later: '32 dk koştum',
    replaced: {
      'cardio.day': {'min': 32},
    },
  ),
  'meal': (
    kinds: kinds076,
    said: 'akşam yemeğinde 600 kcal makarna yedim',
    totals: {
      'kcal.day': {'kcal': 600},
    },
    // Two different calories are two meals: a replace gives the missing one.
    first: 'akşam yemeğinde makarna yedim',
    firstTotals: {},
    later: 'akşam yemeğinde 650 kcal makarna yedim',
    replaced: {
      'kcal.day': {'kcal': 650},
    },
  ),
  'body': (
    kinds: kinds077,
    said: 'kilom 72,4',
    totals: {
      BodyMetric.weight.totalKey: {'kg': 72.4},
    },
    first: 'kilom 72,4',
    firstTotals: {
      BodyMetric.weight.totalKey: {'kg': 72.4},
    },
    later: 'kilom 72,6',
    replaced: {
      BodyMetric.weight.totalKey: {'kg': 72.6},
    },
  ),
  'vitals': (
    kinds: kinds078,
    said: 'tansiyonum 124/79',
    totals: {
      VitalsMetric.pressure.totalKey: {'upper': 124, 'lower': 79},
    },
    first: 'tansiyonum 124/79',
    firstTotals: {
      VitalsMetric.pressure.totalKey: {'upper': 124, 'lower': 79},
    },
    later: 'tansiyonum 126/80',
    replaced: {
      VitalsMetric.pressure.totalKey: {'upper': 126, 'lower': 80},
    },
  ),
};

/// A family of the main database under a name that is not its own to take.
class _Family implements TxFamily {
  _Family(this.kind);
  @override
  final String kind;
  @override
  Future<Map<String, Object?>?> read(String recordId) async => null;
  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {}
}

void _expectNoPorts() {
  expect(HealthStoryPorts.current, isNull);
  expect(BodyStoryPorts.current, isNull);
  expect(VitalsStoryPorts.current, isNull);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  setUp(h.setUp);
  tearDown(h.tearDown);

  /// The totals that hold something, read as a screen's reader would.
  Future<Map<String, Map<String, num>>> totals(
    StoryKinds kinds, [
    String owner = _a,
  ]) async {
    final all = await readTotals([
      for (final k in kinds.all) ...k.totals,
    ], TotalQuery(ownerRef: owner, day: _day));
    return {
      for (final e in all.entries)
        if (e.value.isNotEmpty) e.key: e.value,
    };
  }

  Future<int> journalRows() async =>
      (await h.db.select(h.db.writeJournals).get()).length;

  test('the start binds the three ports; a reset clears them', () {
    expect(HealthStoryPorts.current, isA<GateHealthStoryPort>());
    expect(BodyStoryPorts.current, isA<GateBodyStoryPort>());
    expect(VitalsStoryPorts.current, isA<GateVitalsStoryPort>());
    WriteGateRuntime.resetForTest();
    _expectNoPorts();
  });

  test('a start that fails leaves none of the old start behind', () async {
    final other = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(other.close);
    await startWriteGateRuntime(
      other,
      build: (_) => throw StateError('no gate'),
      diag: (_) {},
    );
    _expectNoPorts();
  });

  test('the four kinds stay off', () {
    expect(
      {
        for (final c in _cases.values)
          for (final k in c.kinds()) k.id: k.release,
      },
      {for (final id in _cases.keys) id: KindRelease.off},
    );
    expect(StoryKinds.live().all, isEmpty);
  });

  for (final MapEntry(key: id, value: c) in _cases.entries) {
    group(id, () {
      late StoryKinds kinds;
      setUp(() => kinds = StoryKinds.forTest(c.kinds()));

      for (final (who, user, owner) in [
        ('an account', 'user-a', _a),
        ('a guest', null, 'guest'),
      ]) {
        test('$who: writes, counts, a retry is no second record, undo takes '
            'it away', () async {
          ScopeService.setCurrentUserId(user);
          final item = h.items(kinds, c.said, ownerRef: owner).single;
          final commit = h.commit(kinds);
          final saved = await commit.choose(
            item,
            ownerRefNow: owner,
            now: h.now,
          );
          expect(saved.state, StripItemState.saved, reason: '${saved.note}');
          expect(await totals(kinds, owner), c.totals);
          expect(await totals(kinds, 'acct:user-b'), isEmpty);
          expect(await journalRows(), 1);

          final again = await commit.choose(
            item,
            ownerRefNow: owner,
            now: h.now,
          );
          expect(again.note, StripNote.duplicate);
          expect(await totals(kinds, owner), c.totals);
          expect(await journalRows(), 1);

          await commit.undo(saved, ownerRefNow: owner);
          expect(await totals(kinds, owner), isEmpty);
        });
      }

      test('a replace changes the record; its undo brings the value before '
          'back', () async {
        final commit = h.commit(kinds);
        await commit.choose(
          h.items(kinds, c.first).single,
          ownerRefNow: _a,
          now: h.now,
        );
        final met = (await mergeIncoming(
          const [],
          h.items(kinds, c.later, id: 'in-2'),
          kinds: kinds,
          ownerRef: _a,
          now: h.now,
        )).single;
        expect(met.existing, isNotNull);
        final replaced = await commit.choose(
          met.copyWith(conflict: ConflictChoice.replace),
          ownerRefNow: _a,
          now: h.now,
        );
        expect(replaced.state, StripItemState.saved);
        expect(await totals(kinds), c.replaced);
        await commit.undo(replaced, ownerRefNow: _a);
        expect(await totals(kinds), c.firstTotals);
      });

      test('a write for another owner than the signed-in one is '
          'refused', () async {
        final r = await h
            .commit(kinds)
            .choose(
              h.items(kinds, c.said).single,
              ownerRefNow: 'acct:user-b',
              now: h.now,
            );
        expect(r.state, isNot(StripItemState.saved));
        expect(await totals(kinds), isEmpty);
        expect(await journalRows(), 0);
      });

      test('its journal kind is a planned kind, never a family', () async {
        await h
            .commit(kinds)
            .choose(h.items(kinds, c.said).single, ownerRefNow: _a, now: h.now);
        final kind = (await h.db.select(h.db.writeJournals).get()).single.kind;
        expect(plannedKinds, contains(kind));
        expect(writeFamilies(h.db).keys, isNot(contains(kind)));
        expect(
          () => writeFamilies(h.db, extra: [_Family(kind)]),
          throwsStateError,
        );
      });
    });
  }
}
