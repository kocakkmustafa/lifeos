// L2-055 — the confirm switch over the real start: stored per owner, and an
// expense told with asking off goes through the real gate as "saved without
// asking", meets its saved twin, and can be undone. Invented data.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/no_confirm.dart' show StoryReading;
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_switch.dart';
import 'package:lifeos/features/story/story_strip_assembly.dart';
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart'
    show StoryHistoryIndexes;

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  const a = storyBindingOwnerA;
  const said = 'kahveye 250 dolar harcadım';
  late StoryKinds kinds;

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([ExpenseKind()]);
  });
  tearDown(h.tearDown);

  ConfirmStrip strip() =>
      buildStoryStrip(activeOwner: () => a, kinds: kinds, clock: () => h.now);

  Future<void> tell(ConfirmStrip s, String text, String id) => s.add(
    h.items(kinds, text, id: id, profileCurrency: 'USD'),
    ownerRef: a,
    reading: StoryReading.words,
  );

  test('asking is on until this owner turns it off, and only theirs', () async {
    expect(await ConfirmSwitch.askFirst(a), isTrue);
    expect(await ConfirmSwitch.set(a, false), isTrue);
    expect(await ConfirmSwitch.askFirst(a), isFalse);
    expect(await ConfirmSwitch.askFirst('acct:user-b'), isTrue);
    expect(await ConfirmSwitch.set(a, true), isTrue);
    expect(await ConfirmSwitch.askFirst(a), isTrue);
  });

  test('nothing is kept for an owner who is not the active one', () async {
    ScopeService.setCurrentUserId('user-b');
    expect(await ConfirmSwitch.set(a, false), isFalse);
    expect(await ConfirmSwitch.askFirst(a), isTrue);
    expect(await ConfirmSwitch.askFirst('acct:user-b'), isTrue);
  });

  test('asking on: the expense waits', () async {
    final s = strip();
    await tell(s, said, 'in-1');
    expect(s.items.single.state, StripItemState.open);
    expect(await h.db.select(h.db.writeJournals).get(), isEmpty);
  });

  test('asking off: saved once, marked in the journal and at its words, '
      'and undone', () async {
    await ConfirmSwitch.set(a, false);
    final s = strip();
    await tell(s, said, 'in-1');
    final it = s.items.single;
    expect(it.state, StripItemState.saved, reason: '${it.note}');
    expect(s.savedWithoutAsking(it.itemId), isTrue);
    final row = (await h.db.select(h.db.writeJournals).get()).single;
    expect(row.origin, 'unconfirmed');
    final kept = await StoryHistoryIndexes.current!.entriesOf(a);
    expect(kept.values.single.origin, RecordOrigin.unconfirmed);

    await s.undo(it.itemId, ownerRefNow: a);
    expect(s.items.single.state, StripItemState.undone);
    expect(await h.db.select(h.db.financeTransactions).get(), isEmpty);
  });

  test('asking off: the same expense told again asks', () async {
    await ConfirmSwitch.set(a, false);
    await tell(strip(), said, 'in-1');
    final s = strip();
    await tell(s, said, 'in-2');
    expect(s.items.single.state, StripItemState.open);
    expect(hasConflict(s.items.single), isTrue);
    expect(await h.db.select(h.db.financeTransactions).get(), hasLength(1));
  });

  test('a tapped expense keeps its own mark', () async {
    final s = strip();
    await tell(s, said, 'in-1');
    await s.choose(s.items.single.itemId, ownerRefNow: a);
    final row = (await h.db.select(h.db.writeJournals).get()).single;
    expect(row.origin, 'confirmed');
    final kept = await StoryHistoryIndexes.current!.entriesOf(a);
    expect(kept.values.single.origin, isNot(RecordOrigin.unconfirmed));
  });

  test('the sentence of the chat is bound beside the memory commands', () {
    expect(StorySurface.onSwitchCommand, isNotNull);
    Future<SurfaceCommandRun?> own(Object _, String _) async => null;
    StorySurface.onCommand = own;
    addTearDown(() => StorySurface.onCommand = null);
    StoryStripSources.clear();
    expect(StorySurface.onSwitchCommand, isNull);
    expect(StorySurface.onCommand, same(own));
  });
}
