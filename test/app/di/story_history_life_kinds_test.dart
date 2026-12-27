// L2-080 — tracker, category, plan of a category, life plan, progress step,
// thing, warranty date and reminder in the history: the shared walk (read,
// correct, delete, undo, guest, another owner) and what is special to them:
// entries, plans and steps that hang on a record stay, a value set on a
// screen stays, a name another record has is refused. Invented values only.
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/category_kind.dart';
import 'package:lifeos/application/story/kinds/life_plan_kind.dart';
import 'package:lifeos/application/story/kinds/plan_kind.dart';
import 'package:lifeos/application/story/kinds/plan_story_port.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/application/story/kinds/tracker_story_port.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/read/life_read_repository_impl.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';

import 'story_binding_harness.dart';
import 'story_history_kind_cases.dart';

String? _text(Iterable<String> rows) => rows.isEmpty ? null : rows.join(';');

/// The kinds of the trackers get their ports with their release step; the
/// tests bind the product's ports themselves.
void _bindTrackers(StoryBindingHarness h) {
  final trackers = GateTrackerStoryPort(
    allowsOneMore: productTrackerLimit,
    clock: () => h.now,
    deviceId: 'fixture-device',
  );
  TrackerStoryPorts.current = trackers;
  CategoryStoryPorts.current = trackers;
  PlanStoryPorts.current = GatePlanStoryPort(
    clock: () => h.now,
    deviceId: () async => 'fixture-device',
  );
  addTearDown(() {
    TrackerStoryPorts.current = null;
    CategoryStoryPorts.current = null;
    PlanStoryPorts.current = null;
  });
}

/// The trackers the screens list.
Future<String?> _trackers(StoryBindingHarness h, String o) async => _text([
  for (final t in HiveService.readTrackers())
    if (t['isArchived'] != true) '${_content(t)}',
]);

/// Without what says which version it is: an undo is a new version (L2-132).
Map<String, dynamic> _content(Map<String, dynamic> row) =>
    {...row}..removeWhere((k, _) => k == 'updatedAtEpochMs' || k == 'deviceId');

/// The plans the screens list, and any deletion mark left on one.
Future<String?> _plans(StoryBindingHarness h, String o) async => _text([
  for (final p in HiveService.readTrackerPlans())
    '${_content(p)} ${HiveService.readTombstoneInScope(HiveService.currentScope(), '${p['id']}')}',
]);

Future<String?> _goals(StoryBindingHarness h, String o) async => _text([
  for (final g in await LifeReadRepositoryImpl(h.db).getLongTermGoals())
    '${g.id} ${g.title} ${g.horizon} ${g.targetDate} ${g.description}',
]);

Future<String?> _steps(StoryBindingHarness h, String o) async => _text([
  for (final p in await LifeReadRepositoryImpl(h.db).getGoalProgress())
    '${p.goalId} ${p.percent} ${p.day}',
]);

Future<String?> _things(StoryBindingHarness h, String o) async => _text([
  for (final t in await AssetsRepository(h.db).getAssets())
    '${t.id} ${t.name} ${t.kind} ${t.purchaseDate} ${t.warrantyUntil}',
]);

Future<String?> _reminders(StoryBindingHarness h, String o) async {
  final repo = AssetsRepository(h.db);
  return _text([
    for (final t in await repo.getAssets())
      for (final r in await repo.getReminders(t.id))
        '${t.id} ${r.id} ${r.kind} ${r.dueDate} ${r.dueMileageKm}',
  ]);
}

Future<void> _category(StoryBindingHarness h, String o) async {
  _bindTrackers(h);
  await HiveService.writeTracker('cat-1', {
    'id': 'cat-1',
    'title': 'reading',
    'icon': 'book',
    'colorHex': '#112233',
    'sortOrder': 3,
    'isArchived': false,
    'valueType': 'boolean',
    'unit': '',
    'createdAtEpochMs': 1000,
    'updatedAtEpochMs': 1000,
  });
}

/// A plan the story under test did not make.
Future<void> _goal(StoryBindingHarness h, String o) => h.db
    .into(h.db.longTermGoals)
    .insert(
      LongTermGoalsCompanion.insert(
        id: 'goal-1',
        horizon: '',
        title: const Value('kitchen renovation'),
        description: 'kitchen renovation',
        targetDate: '',
        linkedModule: const Value('project'),
        ownerRef: Value(OwnerAtWrite.now().rowOwner),
        createdAt: h.now,
        updatedAt: h.now,
      ),
    );

Future<void> _car(StoryBindingHarness h, String o) async {
  await AssetsRepository(
    h.db,
  ).upsertAsset(name: 'Corolla', kind: 'vehicle', serialNo: 'S-1');
}

void main() {
  historyKindTests([
    HistoryKindCase(
      name: 'tracker',
      said: const {
        'change the weight target to 68.5 kg': {'target': Quantity(68.5, 'kg')},
      },
      kinds: () => [TrackerKind()],
      prepare: (h, o) async => _bindTrackers(h),
      save: (h, k, o) => saveText(h, k, o, 'track my weight in kg, target 70'),
      fields: const {
        'title': 'weight',
        'unit': 'kg',
        'target': Quantity(70, 'kg'),
      },
      fix: const {'title': 'body weight', 'target': Quantity(68.5, 'kg')},
      store: _trackers,
    ),
    HistoryKindCase(
      name: 'category',
      said: const {
        'change the title of reading to books': {'title': 'books'},
      },
      kinds: () => [CategoryKind()],
      prepare: (h, o) async => _bindTrackers(h),
      save: (h, k, o) => saveText(h, k, o, 'new category: reading'),
      fields: const {'title': 'reading'},
      fix: const {'title': 'books'},
      store: _trackers,
    ),
    HistoryKindCase(
      name: 'plan of a category',
      said: const {
        'change the title of finish one book to finish two books': {
          'title': 'finish two books',
        },
      },
      kinds: () => [PlanKind()],
      prepare: _category,
      save: (h, k, o) =>
          saveText(h, k, o, 'weekly plan for reading: finish one book'),
      fields: const {
        'category': 'reading',
        'cadence': 'weekly',
        'title': 'finish one book',
      },
      fix: const {'cadence': 'monthly', 'title': 'finish two books'},
      store: _plans,
    ),
    HistoryKindCase(
      name: 'life plan',
      said: const {
        'change the title of live by the sea to live in the hills': {
          'title': 'live in the hills',
        },
      },
      kinds: () => [LifePlanKind()],
      save: (h, k, o) =>
          saveText(h, k, o, 'my vision: live by the sea in 10 years'),
      fields: const {
        'type': 'vision',
        'title': 'live by the sea',
        'horizon': '10Y',
      },
      fix: const {'title': 'live in the hills', 'horizon': '5Y'},
      store: _goals,
    ),
    HistoryKindCase(
      name: 'progress of a life plan',
      said: const {
        'change kitchen renovation to 55%': {
          'percent': Quantity(55, 'percent'),
        },
      },
      kinds: () => [LifePlanProgressKind()],
      prepare: _goal,
      save: (h, k, o) => saveText(h, k, o, 'kitchen renovation 40% done'),
      fields: const {
        'plan': 'kitchen renovation',
        'percent': Quantity(40, 'percent'),
        'day': '2026-12-24',
      },
      fix: const {'percent': Quantity(55, 'percent'), 'day': '2026-12-22'},
      store: _steps,
    ),
    HistoryKindCase(
      name: 'thing',
      said: const {
        'change the name of laptop to work laptop': {'name': 'work laptop'},
      },
      kinds: () => [AssetKind()],
      save: (h, k, o) => saveText(h, k, o, 'I bought a new laptop'),
      fields: const {
        'name': 'laptop',
        'kind': 'electronics',
        'day': '2026-12-24',
        'warranty': null,
      },
      fix: const {
        'name': 'work laptop',
        'day': '2026-12-20',
        'warranty': '2028-12-20',
      },
      store: _things,
    ),
    HistoryKindCase(
      name: 'warranty date of a thing saved elsewhere',
      said: const {
        'change the warranty of Corolla to 01.03.2029': {
          'warranty': '2029-03-01',
        },
      },
      kinds: () => [AssetKind()],
      prepare: _car,
      save: (h, k, o) =>
          saveText(h, k, o, "arabanın garantisi 01.03.2028'e kadar"),
      fields: const {'name': 'Corolla', 'day': null, 'warranty': '2028-03-01'},
      fix: const {'warranty': '2029-03-01'},
      store: _things,
      // The story did not make the thing.
      deletes: false,
    ),
    HistoryKindCase(
      name: 'reminder of a thing',
      said: const {},
      kinds: () => [AssetKind()],
      prepare: _car,
      save: (h, k, o) =>
          saveText(h, k, o, "Corolla'nın yağ değişimi 15.01.2027"),
      fields: const {'reminder': 'oil_change', 'due': '2027-01-15', 'km': null},
      fix: const {'reminder': 'service', 'due': '2027-02-01'},
      store: _reminders,
    ),
  ]);

  group('special to the life records:', () {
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

    Future<HistoryRecord> only(StoryKinds kinds) async =>
        (await history(kinds).list(a)).single;

    Future<HistoryResult> fix(
      StoryKinds kinds,
      HistoryRecord r,
      Map<String, Object?> to,
    ) => history(
      kinds,
    ).correct(r, to, ownerRefNow: a, actionId: 'fix', now: h.now);

    Future<HistoryResult> del(StoryKinds kinds, HistoryRecord r) => history(
      kinds,
    ).delete(r, confirmed: true, ownerRefNow: a, actionId: 'del', now: h.now);

    test('a deleted tracker keeps its entries and its plans', () async {
      _bindTrackers(h);
      final kinds = StoryKinds.forTest([TrackerKind()]);
      await saveText(h, kinds, a, 'track my weight in kg, target 70');
      final r = await only(kinds);
      await HiveService.writeTrackerEntry('e-1', {
        'id': 'e-1',
        'trackerId': r.recordId,
        'date': '2026-12-23',
        'value': 71.25,
        'updatedAtEpochMs': 1000,
      });
      await HiveService.writeTrackerPlan('p-1', {
        'id': 'p-1',
        'trackerId': r.recordId,
        'cadence': 'weekly',
        'title': 'weigh in',
        'updatedAtEpochMs': 1000,
      });
      final entries = '${HiveService.readTrackerEntries()}';
      final plans = '${HiveService.readTrackerPlans()}';
      expect((await del(kinds, r)).status, HistoryStatus.applied);
      expect(HiveService.readTracker(r.recordId)!['isArchived'], isTrue);
      expect('${HiveService.readTrackerEntries()}', entries);
      expect('${HiveService.readTrackerPlans()}', plans);
    });

    test('what a screen set on a tracker stays; the unit is not offered; the '
        'target can be taken away', () async {
      _bindTrackers(h);
      final kinds = StoryKinds.forTest([TrackerKind()]);
      await saveText(h, kinds, a, 'track my weight in kg, target 70');
      final id = (await only(kinds)).recordId;
      await HiveService.writeTracker(id, {
        ...HiveService.readTracker(id)!,
        'colorHex': '#010203',
        'sortOrder': 7,
        'pinnedRank': 2,
        'targetValue': 70.123456,
      });
      final before = HiveService.readTracker(id)!;
      final r = await only(kinds);
      expect(r.editable, isNot(contains('unit')));
      expect(
        (await fix(kinds, r, const {'title': 'mass'})).status,
        HistoryStatus.applied,
      );
      final after = HiveService.readTracker(id)!;
      final stamp = after['updatedAtEpochMs'] as int;
      expect(stamp, greaterThan(before['updatedAtEpochMs'] as int));
      expect(after, {...before, 'title': 'mass', 'updatedAtEpochMs': stamp});

      final none = await history(kinds).correct(
        await only(kinds),
        const {'target': null},
        ownerRefNow: a,
        actionId: 'fix-2',
        now: h.now,
      );
      expect(none.status, HistoryStatus.applied, reason: '${none.problems}');
      expect(HiveService.readTracker(id)!['targetValue'], isNull);
    });

    test('a name another category has is refused, both stay', () async {
      await _category(h, a);
      final kinds = StoryKinds.forTest([CategoryKind()]);
      await saveText(h, kinds, a, 'new category: running');
      final before = await _trackers(h, a);
      final r = await only(kinds);
      final res = await fix(kinds, r, const {'title': 'Reading'});
      expect(res.status, HistoryStatus.rejected);
      expect(await _trackers(h, a), before);
    });

    test('a deleted plan leaves its mark for the other devices; undo takes '
        'the mark away', () async {
      await _category(h, a);
      final kinds = StoryKinds.forTest([PlanKind()]);
      await saveText(h, kinds, a, 'weekly plan for reading: finish one book');
      final r = await only(kinds);
      final scope = HiveService.currentScope();
      final stored = HiveService.readTrackerPlan(r.recordId)!;
      final gone = await del(kinds, r);
      expect(gone.status, HistoryStatus.applied);
      final mark = HiveService.readTombstoneInScope(scope, r.recordId)!;
      expect(mark['entityType'], 'tracker_plan');
      expect(mark['deviceId'], 'fixture-device');
      expect(
        mark['deletedAtEpochMs'] as int,
        greaterThan(stored['updatedAtEpochMs'] as int),
      );
      expect(HiveService.readTracker('cat-1'), isNotNull);
      final undo = await history(
        kinds,
      ).undo(await only(kinds), gone.journalId!, ownerRefNow: a);
      expect(undo.status, HistoryStatus.applied);
      expect(HiveService.readTombstoneInScope(scope, r.recordId), isNull);
      // The same plan, as a new version: later than the mark another device
      // may have got meanwhile.
      final back = HiveService.readTrackerPlan(r.recordId)!;
      expect(
        back['updatedAtEpochMs'] as int,
        greaterThan(mark['deletedAtEpochMs'] as int),
      );
      expect(back['deviceId'], 'fixture-device');
      expect(_content(back), _content(stored));
    });

    test('a plan like another one is refused', () async {
      await _category(h, a);
      await HiveService.writeTrackerPlan('p-2', {
        'id': 'p-2',
        'trackerId': 'cat-1',
        'cadence': 'monthly',
        'title': 'finish one book',
        'updatedAtEpochMs': 1000,
      });
      final kinds = StoryKinds.forTest([PlanKind()]);
      await saveText(h, kinds, a, 'weekly plan for reading: finish one book');
      final r = await only(kinds);
      final res = await fix(kinds, r, const {'cadence': 'monthly'});
      expect(res.status, HistoryStatus.rejected);
      expect(HiveService.readTrackerPlan(r.recordId)!['cadence'], 'weekly');
    });

    test('a deleted life plan keeps its steps; a description and a target '
        'day of its own stay through a rename', () async {
      final kinds = StoryKinds.forTest([LifePlanKind()]);
      await saveText(h, kinds, a, 'my vision: live by the sea in 10 years');
      final id = (await only(kinds)).recordId;
      await (h.db.update(
        h.db.longTermGoals,
      )..where((t) => t.id.equals(id))).write(
        const LongTermGoalsCompanion(
          description: Value('a white house'),
          targetDate: Value('2035-05-05'),
        ),
      );
      await h.db
          .into(h.db.goalProgressLogs)
          .insert(
            GoalProgressLogsCompanion.insert(
              id: 'step-1',
              goalId: id,
              date: '2026-12-20',
              progressPercent: 12.345,
              createdAt: h.now,
              updatedAt: h.now,
            ),
          );
      final r = await only(kinds);
      expect(
        (await fix(kinds, r, const {'title': 'live by a lake'})).status,
        HistoryStatus.applied,
      );
      final row = await h.db.select(h.db.longTermGoals).getSingle();
      expect(
        (row.title, row.description, row.targetDate, row.horizon),
        ('live by a lake', 'a white house', '2035-05-05', '10Y'),
      );
      expect(
        (await del(kinds, await only(kinds))).status,
        HistoryStatus.applied,
      );
      final step = await h.db.select(h.db.goalProgressLogs).getSingle();
      expect((step.deletedAt, step.progressPercent), (null, 12.345));
    });

    test('a name another life plan has is refused', () async {
      await _goal(h, a);
      final kinds = StoryKinds.forTest([LifePlanKind()]);
      final commit = h.commit(kinds);
      final item = h
          .items(kinds, 'new project: garden shed', id: 'in-9')
          .single;
      await commit.choose(
        await commit.prepare(item, h.now),
        ownerRefNow: a,
        now: h.now,
      );
      final r = await only(kinds);
      final res = await fix(kinds, r, const {'title': 'Kitchen renovation'});
      expect(res.status, HistoryStatus.rejected);
      expect(
        (await only(kinds)).proposal!.field('title')!.value,
        'garden shed',
      );
    });

    test('a progress moved to another day is not rounded', () async {
      await _goal(h, a);
      final kinds = StoryKinds.forTest([LifePlanProgressKind()]);
      await saveText(h, kinds, a, 'kitchen renovation 40% done');
      await h.db
          .update(h.db.goalProgressLogs)
          .write(
            const GoalProgressLogsCompanion(progressPercent: Value(100 / 3)),
          );
      final res = await fix(kinds, await only(kinds), const {
        'day': '2026-12-21',
      });
      expect(res.status, HistoryStatus.applied);
      final row = await h.db.select(h.db.goalProgressLogs).getSingle();
      expect((row.progressPercent, row.date), (100 / 3, '2026-12-21'));
    });

    test('a thing with a standing reminder is not deleted; without it, it '
        'is', () async {
      final kinds = StoryKinds.forTest([AssetKind()]);
      await saveText(h, kinds, a, 'I bought a new laptop');
      final r = await only(kinds);
      final repo = AssetsRepository(h.db);
      final reminder = await repo.upsertReminder(
        assetId: r.recordId,
        kind: 'service',
        dueDate: '2027-03-01',
      );
      final refused = await del(kinds, r);
      expect(refused.status, HistoryStatus.rejected);
      expect(await repo.getAsset(r.recordId), isNotNull);
      expect(await repo.getReminders(r.recordId), hasLength(1));
      await repo.softDeleteReminder(reminder);
      expect((await del(kinds, r)).status, HistoryStatus.applied);
      expect(await repo.getAsset(r.recordId), isNull);
    });

    test('cost, serial number and distance of a thing stay; a name another '
        'thing has is refused', () async {
      final kinds = StoryKinds.forTest([AssetKind()]);
      await saveText(h, kinds, a, 'I bought a new laptop');
      await _car(h, a);
      final id = (await only(kinds)).recordId;
      await (h.db.update(
        h.db.physicalAssets,
      )..where((t) => t.id.equals(id))).write(
        const PhysicalAssetsCompanion(
          purchaseCost: Value(1234.567),
          serialNo: Value('S-9'),
          mileageKm: Value(10.5),
        ),
      );
      final r = await only(kinds);
      expect(
        (await fix(kinds, r, const {'name': 'corolla'})).status,
        HistoryStatus.rejected,
      );
      final ok = await history(kinds).correct(
        r,
        const {'name': 'tablet'},
        ownerRefNow: a,
        actionId: 'fix-2',
        now: h.now,
      );
      expect(ok.status, HistoryStatus.applied);
      final row = (await AssetsRepository(h.db).getAsset(id))!;
      expect(
        (row.name, row.purchaseCost, row.serialNo, row.mileageKm),
        ('tablet', 1234.567, 'S-9', 10.5),
      );
    });

    test('a port that only makes new records takes no change', () async {
      final p = CategoryProposal(
        partIndex: 0,
        span: const SourceSpan(0, 0),
        savedId: 'cat-1',
        title: savedField('title', const TextSpec(maxLength: 60), 'books'),
      );
      final port = _CreateOnly();
      for (final op in [WriteOp.update, WriteOp.delete]) {
        final res = await CategoryKind(port: port).writer.write(
          p,
          KindWriteContext(
            ownerRef: a,
            key: 'k-$op',
            recordId: 'cat-1',
            source: WriteSource.chat,
            occurredAt: h.now,
            gate: JournaledWriters.current!,
            op: op,
            replaces: 'cat-1',
            correction: op == WriteOp.update,
          ),
        );
        expect(res.status, StoryWriteStatus.rejected);
      }
      expect(port.writes, 0);
    });
  });
}

class _CreateOnly implements CategoryStoryPort {
  int writes = 0;
  @override
  List<KnownTracker>? existing(String ownerRef) => const [];
  @override
  bool allowsAnother(int active) => true;
  @override
  Future<WriteResult> writeCategory(
    KindWriteContext c, {
    required String title,
  }) async {
    writes++;
    return const WriteResult(status: WriteStatus.applied, journalId: 'j');
  }
}
