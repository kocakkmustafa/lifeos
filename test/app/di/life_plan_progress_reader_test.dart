// L2-084 — progress said in the chat is read by the goals screen's own
// repository, through the real start of the write gate: the newest step
// first, nothing of an undone or deleted step, nothing of another account.
// Invented values only.
import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/life_plan_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/read/life_read_repository_impl.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([
      LifePlanKind(release: KindRelease.on),
      LifePlanProgressKind(release: KindRelease.on),
    ]);
  });
  tearDown(h.tearDown);

  Future<StripItem> say(String text, String id) async {
    final c = h.commit(kinds);
    final saved = await c.choose(
      await c.prepare(h.items(kinds, text, id: id).single, h.now),
      ownerRefNow: a,
      now: h.now,
    );
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    return saved;
  }

  Future<List<double>> read() async => [
    for (final p in await LifeReadRepositoryImpl(h.db).getGoalProgress())
      p.percent,
  ];

  test('the newest step is first; undone, deleted and foreign ones are not '
      'read', () async {
    await say('new project: kitchen renovation', 'in-1');
    expect(await read(), isEmpty);
    await say('kitchen renovation 40% done', 'in-2');
    final repo = LifeReadRepositoryImpl(h.db);
    final only = (await repo.getGoalProgress()).single;
    expect(only.percent, 40);
    expect(only.day, DateTime(2026, 12, 24));
    expect(only.goalId, (await repo.getLongTermGoals()).single.id);

    // An older day said later does not become the newest.
    await h.db
        .into(h.db.goalProgressLogs)
        .insert(
          GoalProgressLogsCompanion.insert(
            id: 'older',
            goalId: only.goalId,
            date: '2026-12-20',
            progressPercent: 10,
            createdAt: h.now.add(const Duration(hours: 1)),
            updatedAt: h.now,
          ),
        );
    expect(await read(), [40, 10]);

    ScopeService.setCurrentUserId('user-b');
    expect(await read(), isEmpty);
    ScopeService.setCurrentUserId('user-a');

    await (h.db.update(h.db.goalProgressLogs)
          ..where((t) => t.id.equals('older')))
        .write(GoalProgressLogsCompanion(deletedAt: Value(h.now)));
    expect(await read(), [40]);
  });

  test('an undone step is gone', () async {
    await say('new project: kitchen renovation', 'in-1');
    final step = await say('kitchen renovation 40% done', 'in-2');
    await h.commit(kinds).undo(step, ownerRefNow: a);
    expect(await read(), isEmpty);
  });
}
