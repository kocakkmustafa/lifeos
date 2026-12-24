// L2-067 — the asset kind is bound by the real start of the write gate: a
// thing told in chat is one row of the asset family, a retry no second, undo
// takes it away, another owner is refused; and a fuel or repair cost told
// later is ONE expense that carries the thing as its entity. Invented values
// only; the test profile's currency is USD (the expense port writes only it).
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/asset_story_port.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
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
    kinds = StoryKinds.forTest([ExpenseKind(), AssetKind()]);
  });
  tearDown(h.tearDown);

  Future<List<String>> things() async => [
    for (final t in await h.db.select(h.db.physicalAssets).get())
      if (t.deletedAt == null) t.id,
  ];
  Future<int> movements() async =>
      (await h.db.select(h.db.financeTransactions).get())
          .where((t) => t.deletedAt == null)
          .length;

  StripItem only(String text, String kindId, {String id = 'in-1'}) => h
      .items(kinds, text, id: id, profileCurrency: 'USD')
      .singleWhere((i) => i.proposal.kindId == kindId);

  Future<(StripItem, String)> newCar() async {
    final c = h.commit(kinds);
    final item = await c.prepare(
      only('yeni bir araba aldım', assetKindId),
      h.now,
    );
    final saved = await c.choose(item, ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    return (saved, (await things()).single);
  }

  test('start binds the asset port and the things directory; reset '
      'clears the port', () {
    expect(AssetStoryPorts.current, isA<GateAssetStoryPort>());
    expect(EntityDirectories.current, isA<AssetEntityDirectory>());
    WriteGateRuntime.resetForTest();
    expect(AssetStoryPorts.current, isNull);
  });

  test('a thing: one row, a retry no second, undo removes it', () async {
    final (saved, _) = await newCar();
    final c = h.commit(kinds);
    final again = await c.choose(saved, ownerRefNow: a, now: h.now);
    expect(again.state, isNot(StripItemState.open));
    expect(await things(), hasLength(1));
    await c.undo(saved, ownerRefNow: a);
    expect(await things(), isEmpty);
  });

  test('another owner than the signed-in one is refused', () async {
    final item = only('yeni bir araba aldım', assetKindId);
    final r = await h
        .commit(kinds)
        .choose(item, ownerRefNow: 'acct:user-b', now: h.now);
    expect(r.state, isNot(StripItemState.saved));
    expect(r.note, StripNote.foreignOwner);
    expect(await things(), isEmpty);
    // The same item for the signed-in owner is saved: the refusal was the
    // owner's, not a missing port.
    final ok = await h.commit(kinds).choose(item, ownerRefNow: a, now: h.now);
    expect(ok.state, StripItemState.saved, reason: '${ok.note}');
  });

  test('a second start on a new database binds the port anew and wraps '
      'the people once', () async {
    await newCar();
    final first = AssetStoryPorts.current;
    final db2 = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db2.close);
    await startWriteGateRuntime(db2, diag: (_) {});
    expect(AssetStoryPorts.current, isA<GateAssetStoryPort>());
    expect(identical(AssetStoryPorts.current, first), isFalse);
    // The car of the first database is no thing of the second.
    expect(await AssetStoryPorts.current!.things(a), isEmpty);
    final dir = EntityDirectories.current! as AssetEntityDirectory;
    expect(dir.wrapsAsset, isFalse);
  });

  test('a fuel cost told in chat stands at the car, once', () async {
    final (_, car) = await newCar();
    final c = h.commit(kinds);
    final told = h.items(
      kinds,
      'arabaya 40 dolar benzin aldım',
      id: 'in-2',
      profileCurrency: 'USD',
    );
    // One cost: the expense only, no second thing and no second money.
    expect(told.map((i) => i.proposal.kindId), [ExpenseKind.kindId]);
    final item = await c.prepare(told.single, h.now);
    final p = item.proposal as ExpenseProposal;
    expect(p.entityRef?.kind, EntityKind.thing);
    expect(p.entityRef?.id, car);
    final saved = await c.choose(item, ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    expect(await movements(), 1);
    final origin = await StoryOriginStores.current!.of(a, saved.journalId!);
    expect(origin?.entity?.kind, EntityKind.thing);
    expect(origin?.entity?.id, car);

    final again = await c.choose(item, ownerRefNow: a, now: h.now);
    expect(again.state, isNot(StripItemState.open));
    expect(await movements(), 1);
    expect(await things(), [car]);

    await c.undo(saved, ownerRefNow: a);
    expect(await movements(), 0);
    expect(await StoryOriginStores.current!.of(a, saved.journalId!), isNull);
  });

  test('a repair cost names the thing by its own name', () async {
    await newCar();
    final car = (await things()).single;
    final c = h.commit(kinds);
    final item = await c.prepare(
      only(
        'arabanın tamiri için 300 dolar ödedim',
        ExpenseKind.kindId,
        id: 'in-3',
      ),
      h.now,
    );
    expect((item.proposal as ExpenseProposal).entityRef?.id, car);
  });

  test("another owner's things are never offered", () async {
    await newCar();
    expect(
      (await EntityDirectories.current!.entitiesOf(
        a,
      )).where((e) => e.kind == EntityKind.thing),
      hasLength(1),
    );
    // Signed in as B: B's directory holds none of A's things, and A's
    // things are not read for B.
    ScopeService.setCurrentUserId('user-b');
    expect(
      (await EntityDirectories.current!.entitiesOf(
        'acct:user-b',
      )).where((e) => e.kind == EntityKind.thing),
      isEmpty,
    );
    final item = await h
        .commit(kinds)
        .prepare(
          only('arabaya 40 dolar benzin aldım', ExpenseKind.kindId, id: 'in-4'),
          h.now,
        );
    expect((item.proposal as ExpenseProposal).entityRef, isNull);
  });
}
