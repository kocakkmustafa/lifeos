// L2-160 — the same expense told twice (by chat, then by a receipt or a
// money file read into the same strip) is ONE record or a question, never
// two silently: the bound expense port reads the owner's saved movements of
// the day, so the second item comes as a conflict that keeps the saved one
// unless the person chooses otherwise. Through the real start. Invented
// values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_merge.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([ExpenseKind()]);
  });
  tearDown(h.tearDown);

  Future<int> movements() async =>
      (await h.db.select(h.db.financeTransactions).get())
          .where((t) => t.deletedAt == null)
          .length;

  Future<StripItem> again(String text, String id) async => (await mergeIncoming(
    const [],
    h.items(kinds, text, id: id, profileCurrency: 'USD'),
    kinds: kinds,
    ownerRef: a,
    now: h.now,
  )).single;

  test('the same expense a second time is a question, never a second '
      'movement', () async {
    final c = h.commit(kinds);
    final first = h
        .items(kinds, 'dün markette 250 dolar harcadım', profileCurrency: 'USD')
        .single;
    final saved = await c.choose(first, ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    expect(await movements(), 1);

    // The receipt of the same purchase, read later into the strip.
    final twin = await again('dün markete 250 dolar ödedim', 'in-2');
    expect(twin.duplicate, DuplicateVerdict.likely);
    expect(twin.existing, isNotNull);
    expect(twin.canChoose, isFalse);
    final r = await c.choose(twin, ownerRefNow: a, now: h.now);
    expect(r.state, isNot(StripItemState.saved));
    expect(await movements(), 1);

    // Another amount or another day is not the same movement.
    expect(
      (await again('dün 90 dolar harcadım', 'in-3')).duplicate,
      isNot(DuplicateVerdict.likely),
    );
  });

  test("another owner's movement is no twin", () async {
    final c = h.commit(kinds);
    final first = h
        .items(kinds, 'dün markette 250 dolar harcadım', profileCurrency: 'USD')
        .single;
    expect(
      (await c.choose(first, ownerRefNow: a, now: h.now)).state,
      StripItemState.saved,
    );
    ScopeService.setCurrentUserId('user-b');
    final port = ExpenseMovementPorts.current!;
    expect(await port.movementsOn('acct:user-b', '2026-12-23'), isEmpty);
    // Read for A while B is signed in: nothing (never another's rows).
    expect(await port.movementsOn(a, '2026-12-23'), isEmpty);
    ScopeService.setCurrentUserId('user-a');
    expect(await port.movementsOn(a, '2026-12-23'), hasLength(1));
  });

  test(
    "a guest's entry made on the screens (no named owner) is met too",
    () async {
      ScopeService.setCurrentUserId(null);
      await HiveService.writeAppMeta({'schemaVersion': 1});
      await h.db.customStatement(
        'INSERT INTO finance_transactions (owner_ref, id, date, type, amount, '
        "category, note, created_at, updated_at) VALUES ('', 'bare1', "
        "'2026-12-23', 'expense', 250.0, 'market', '', 0, 0)",
      );
      final port = ExpenseMovementPorts.current!;
      expect(await port.movementsOn('guest', '2026-12-23'), hasLength(1));
    },
  );
}
