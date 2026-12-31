// L2-068, L2-069 — the real start of the write gate binds the stores of the
// tracker, category and plan kinds: each writes, counts in its total and
// undoes with no port handed in by the test; a retry is no second record;
// another owner writes nothing; the limit is the one of the trackers screen;
// a row carries the id of this device as a row of the screen does; a reset
// and a failed start leave no port. The kinds stay off, and their journaled
// plans are never a family of the main database. All values are invented.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/category_kind.dart';
import 'package:lifeos/application/story/kinds/kinds_068.dart';
import 'package:lifeos/application/story/kinds/kinds_069.dart';
import 'package:lifeos/application/story/kinds/plan_kind.dart';
import 'package:lifeos/application/story/kinds/plan_story_port.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/application/story/kinds/tracker_story_port.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/category_providers.dart' as screen;
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'story_binding_harness.dart';

const _a = storyBindingOwnerA;
const _day = '2026-12-24';
const _device = 'fixture-device';

typedef _Case = ({
  String said,
  String total,
  String journalKind,
  // What must be there before: the category a plan is for.
  bool needsCategory,
  List<Map<String, dynamic>> Function() rows,
});

final Map<String, _Case> _cases = {
  'tracker': (
    said: 'kilo takibi başlat, kg cinsinden, hedef 70',
    total: 'trackers.active',
    journalKind: 'tracker',
    needsCategory: false,
    rows: HiveService.readTrackers,
  ),
  'category': (
    said: 'yeni kategori: meditasyon',
    total: 'categories.active',
    journalKind: 'tracker',
    needsCategory: false,
    rows: HiveService.readTrackers,
  ),
  'tracker_plan': (
    said: 'okuma için haftalık plan: bir kitap bitir',
    total: 'plans.all',
    journalKind: 'tracker_plan',
    needsCategory: true,
    rows: HiveService.readTrackerPlans,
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
  expect(TrackerStoryPorts.current, isNull);
  expect(CategoryStoryPorts.current, isNull);
  expect(PlanStoryPorts.current, isNull);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  setUp(h.setUp);
  tearDown(h.tearDown);

  StoryKinds all() => StoryKinds.forTest([...kinds068(), ...kinds069()]);
  StoryKinds only(String id) =>
      StoryKinds.forTest([...all().all.where((k) => k.id == id)]);

  /// The count a kind's total gives; null when it can not be read.
  Future<num?> count(StoryKinds kinds, String key, String owner) async =>
      (await readTotals([
        for (final k in kinds.all) ...k.totals,
      ], TotalQuery(ownerRef: owner, day: _day)))[key]?['count'];

  Future<int> journalRows() async =>
      (await h.db.select(h.db.writeJournals).get()).length;

  Future<StripItem> say(StoryKinds kinds, String text, {String id = 'in-1'}) =>
      h
          .commit(kinds)
          .choose(
            h.items(kinds, text, id: id).single,
            ownerRefNow: _a,
            now: h.now,
          );

  /// Categories as the screen makes them.
  Future<void> screenTrackers(int n) async {
    for (var i = 0; i < n; i++) {
      await screen.TrackerWriter.createTracker(title: 'kayıt ${'abcdef'[i]}');
    }
  }

  test('the start binds the three ports; a reset clears them', () {
    expect(TrackerStoryPorts.current, isA<GateTrackerStoryPort>());
    expect(CategoryStoryPorts.current, isA<GateTrackerStoryPort>());
    expect(PlanStoryPorts.current, isA<GatePlanStoryPort>());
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

  test('the three kinds stay off', () {
    expect(
      {for (final k in all().all) k.id: k.release},
      {for (final id in _cases.keys) id: KindRelease.off},
    );
    expect(StoryKinds.live().all, isEmpty);
  });

  for (final MapEntry(key: id, value: c) in _cases.entries) {
    group(id, () {
      late StoryKinds kinds;
      setUp(() => kinds = only(id));

      for (final (who, user, owner) in [
        ('an account', 'user-a', _a),
        ('a guest', null, 'guest'),
      ]) {
        test('$who: writes, counts, a retry is no second record, undo takes '
            'it away', () async {
          ScopeService.setCurrentUserId(user);
          if (c.needsCategory) {
            await screen.TrackerWriter.createTracker(title: 'okuma');
          }
          final rowsBefore = await journalRows();
          final item = h.items(kinds, c.said, ownerRef: owner).single;
          final commit = h.commit(kinds);
          final saved = await commit.choose(
            item,
            ownerRefNow: owner,
            now: h.now,
          );
          expect(saved.state, StripItemState.saved, reason: '${saved.note}');
          expect(await count(kinds, c.total, owner), 1);
          expect(await count(kinds, c.total, 'acct:user-b'), isNull);
          expect(c.rows(), hasLength(1));
          expect(await journalRows(), rowsBefore + 1);

          final again = await commit.choose(
            item,
            ownerRefNow: owner,
            now: h.now,
          );
          expect(again.note, StripNote.duplicate);
          expect(c.rows(), hasLength(1));
          expect(await journalRows(), rowsBefore + 1);

          await commit.undo(saved, ownerRefNow: owner);
          expect(await count(kinds, c.total, owner), 0);
          expect(c.rows(), isEmpty);
        });
      }

      test('a write for another owner than the signed-in one is '
          'refused', () async {
        if (c.needsCategory) {
          await screen.TrackerWriter.createTracker(title: 'okuma');
        }
        final rowsBefore = await journalRows();
        final r = await h
            .commit(kinds)
            .choose(
              h.items(kinds, c.said).single,
              ownerRefNow: 'acct:user-b',
              now: h.now,
            );
        expect(r.state, isNot(StripItemState.saved));
        expect(c.rows(), isEmpty);
        expect(await journalRows(), rowsBefore);
      });

      test('the row carries the id of this device, also after a '
          'correction', () async {
        if (c.needsCategory) {
          await screen.TrackerWriter.createTracker(title: 'okuma');
        }
        final saved = await say(kinds, c.said);
        expect(saved.state, StripItemState.saved, reason: '${saved.note}');
        expect(c.rows().single['deviceId'], _device);
        final history = StoryHistory(
          kinds: kinds,
          index: StoryHistoryIndexes.current!,
          journal: StoryJournalLookups.current!,
          activeOwner: () => ownerRefForScope(ScopeService.currentScope()),
        );
        final record = (await history.list(_a)).single;
        final res = await history.correct(
          record,
          const {'title': 'yeni ad'},
          ownerRefNow: _a,
          actionId: 'fix',
          now: h.now,
        );
        expect(res.status, HistoryStatus.applied, reason: '${res.problems}');
        expect(c.rows().single['title'], 'yeni ad');
        expect(c.rows().single['deviceId'], _device);
      });

      test('its journal kind is a planned kind, never a family', () async {
        if (c.needsCategory) {
          await screen.TrackerWriter.createTracker(title: 'okuma');
        }
        await say(kinds, c.said);
        final kind = (await h.db.select(h.db.writeJournals).get()).last.kind;
        expect(kind, c.journalKind);
        expect(plannedKinds, contains(kind));
        expect(
          () => writeFamilies(h.db, extra: [_Family(kind)]),
          throwsStateError,
        );
      });
    });
  }

  group('the limit of the trackers screen', () {
    for (final id in ['tracker', 'category']) {
      test('$id: the fifth active one is saved, the sixth refused', () async {
        final kinds = only(id);
        await screenTrackers(screen.TrackerWriter.freeActiveLimit - 1);
        final fifth = await say(kinds, _cases[id]!.said);
        expect(fifth.state, StripItemState.saved, reason: '${fifth.note}');
        final rowsBefore = await journalRows();

        final text = id == 'tracker'
            ? 'su takibi başlat, ml cinsinden'
            : 'yeni kategori: yoga';
        final item = h.items(kinds, text, id: 'in-2').single;
        expect(item.problems.map((p) => p.code), contains('limit'));
        final sixth = await h
            .commit(kinds)
            .choose(item, ownerRefNow: _a, now: h.now);
        expect(sixth.state, isNot(StripItemState.saved));
        expect(
          HiveService.readTrackers(),
          hasLength(screen.TrackerWriter.freeActiveLimit),
        );
        expect(await journalRows(), rowsBefore);
        // The screen itself says the same.
        await expectLater(
          screen.TrackerWriter.createTracker(title: 'yoga'),
          throwsA(isA<screen.TrackerLimitReached>()),
        );
      });

      test('$id: a place taken after the proposal was shown counts', () async {
        final kinds = only(id);
        await screenTrackers(screen.TrackerWriter.freeActiveLimit - 1);
        final item = h.items(kinds, _cases[id]!.said).single;
        expect(item.canChoose, isTrue);
        await screen.TrackerWriter.createTracker(title: 'son yer');
        final r = await h
            .commit(kinds)
            .choose(item, ownerRefNow: _a, now: h.now);
        expect(r.state, isNot(StripItemState.saved));
        expect(
          HiveService.readTrackers(),
          hasLength(screen.TrackerWriter.freeActiveLimit),
        );
      });

      test('$id: unlimited access lifts it', () async {
        final kinds = only(id);
        await screenTrackers(screen.TrackerWriter.freeActiveLimit);
        await HiveService.writeEntitlement({
          'isPremium': true,
          'subscriptionTier': 'plus',
          'premiumVerified': true,
          'premiumExpiresAt': DateTime.now()
              .add(const Duration(days: 20))
              .toIso8601String(),
        });
        final r = await say(kinds, _cases[id]!.said);
        expect(r.state, StripItemState.saved, reason: '${r.note}');
        expect(
          HiveService.readTrackers(),
          hasLength(screen.TrackerWriter.freeActiveLimit + 1),
        );
      });
    }

    test('a plan takes no place of a tracker', () async {
      await screen.TrackerWriter.createTracker(title: 'okuma');
      await screenTrackers(screen.TrackerWriter.freeActiveLimit - 1);
      final r = await say(only('tracker_plan'), _cases['tracker_plan']!.said);
      expect(r.state, StripItemState.saved, reason: '${r.note}');
    });
  });

  test('a plan for a name the owner lacks is not offered and makes no '
      'category', () async {
    final kinds = only('tracker_plan');
    final item = h.items(kinds, _cases['tracker_plan']!.said).single;
    expect(item.canChoose, isFalse);
    expect(HiveService.readTrackers(), isEmpty);
    expect(HiveService.readTrackerPlans(), isEmpty);
  });
}
