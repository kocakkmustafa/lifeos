// L2-070 — the rule kind is bound by the real start of the write gate: a
// rule told in chat is one row of the finance rules box (the rules screen
// lists it), a retry no second, undo takes it away, another owner is
// refused, and the preview reads only the owner's own movements. Invented
// values only.
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/finance_rule_kind.dart';
import 'package:lifeos/application/story/kinds/kinds_070.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/finance_rules_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/story/finance_rule_store.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;
  const text = "Migros'u hep market kategorisine koy";

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest(kinds070());
  });
  tearDown(h.tearDown);

  int rows() => HiveService.financeRulesBox()!.length;

  Future<void> movement(String id, String owner, String note, String cat) => h
      .db
      .into(h.db.financeTransactions)
      .insert(
        FinanceTransactionsCompanion.insert(
          id: id,
          ownerRef: Value(owner),
          date: '2026-12-20',
          type: 'expense',
          amount: 12,
          category: cat,
          note: Value(note),
          createdAt: h.now,
          updatedAt: h.now,
        ),
      );

  Future<StripItem> told() async {
    final item = h.items(kinds, text).single;
    return h.commit(kinds).prepare(item, h.now);
  }

  test('the kind is listed, switched off; start binds its store, its family '
      'and the preview rows; a reset clears them', () {
    final k = kinds070().single;
    expect(k, isA<FinanceRuleKind>());
    expect(k.release, KindRelease.off);
    expect(FinanceRuleStores.current, isA<HiveFinanceRuleStore>());
    expect(FinanceRulePreviewSources.current, isA<DriftRulePreviewRows>());
    WriteGateRuntime.resetForTest();
    expect(FinanceRuleStores.current, isNull);
    expect(FinanceRulePreviewSources.current, isNull);
  });

  test('create writes one rule the rules screen lists, a retry no second, '
      'undo removes it', () async {
    final item = await told();
    expect(item.canChoose, isTrue, reason: '${item.problems}');
    final c = h.commit(kinds);
    final saved = await c.choose(item, ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    expect(rows(), 1);
    final listed = FinanceRulesService().all();
    expect(listed.single.value, 'Migros');
    expect(listed.single.targetCategory, 'market');

    final again = await c.choose(saved, ownerRefNow: a, now: h.now);
    expect(again.note, StripNote.duplicate);
    expect(rows(), 1);
    expect(await h.db.select(h.db.writeJournals).get(), hasLength(1));

    await c.undo(saved, ownerRefNow: a);
    expect(rows(), 0);
    expect(FinanceRulesService().all(), isEmpty);
  });

  test('another owner than the signed-in one is refused', () async {
    final item = await told();
    final r = await h
        .commit(kinds)
        .choose(item, ownerRefNow: 'acct:user-b', now: h.now);
    expect(r.note, StripNote.foreignOwner);
    expect(rows(), 0);
  });

  test("the store lists the signed-in owner's rules only", () async {
    const store = HiveFinanceRuleStore();
    for (final o in [a, 'acct:user-b']) {
      await store.put('rule-$o', {'id': 'rule-$o', financeRuleOwnerKey: o});
    }
    expect((await store.all()).map((r) => r['id']), ['rule-$a']);
  });

  test("the preview reads the owner's own movements only", () async {
    await movement('m1', a, 'Migros Kadıköy', 'gıda');
    await movement('m2', a, 'Migros', 'market');
    await movement('m3', 'acct:user-b', 'Migros', 'ev');
    final p = (await told()).proposal as FinanceRuleProposal;
    expect(p.preview?.matching, 2);
    expect(p.preview?.alreadyThere, 1);
    expect(p.preview?.reviewIds, ['m1']);
    // The rule changes no saved movement.
    final saved = await h
        .commit(kinds)
        .choose(await told(), ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    final m1 = await (h.db.select(
      h.db.financeTransactions,
    )..where((t) => t.id.equals('m1'))).getSingle();
    expect(m1.category, 'gıda');
  });
}
