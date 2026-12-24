// L2-056 — the strip keeps each answer: a strip built again from its log
// after a cut shows every item as it was, never offers a saved item for a
// second write and never brings back a value the person changed.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_merge.dart' as merge_lib;
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_hook.dart';
import 'package:lifeos/features/story/confirm_strip_log.dart';

import 'confirm_strip_test.dart' show Gate, Port, now, story;

void main() {
  late Gate gate;
  late StoryKinds kinds;

  ConfirmStrip newStrip() => ConfirmStrip(
    commit: StoryCommit(
      kinds: kinds,
      activeOwner: () => 'acct:a',
      isUndone: (j) async => gate.undone.contains(j),
      gate: () => gate,
    ),
    kinds: kinds,
    clock: () => now,
  );

  setUp(() {
    gate = Gate();
    kinds = StoryKinds.forTest([ExpenseKind(), MeasureKind(port: Port(gate))]);
  });

  List<StripItem> water({String id = 'in1', String owner = 'acct:a'}) =>
      proposeStory(
        story('dün 2 litre su içtim', id: id, owner: owner),
        kinds.all,
        now: now,
      );

  /// The app is cut: a new strip from what was kept.
  Future<ConfirmStrip> cut(ConfirmStrip old, {String owner = 'acct:a'}) async {
    final log = old.logOf(owner);
    final again = newStrip();
    addTearDown(again.dispose);
    await again.revive(log);
    return again;
  }

  test('a saved item comes back saved with its undo; a tap writes nothing '
      'new', () async {
    final strip = newStrip();
    addTearDown(strip.dispose);
    var kept = 0;
    strip.onKept = (_) => kept++;
    await strip.add(water(), ownerRef: 'acct:a');
    final id = strip.items.single.itemId;
    await strip.choose(id, ownerRefNow: 'acct:a');
    expect(gate.applies, 1);
    expect(kept, 2, reason: 'the input and the answer, each kept at once');

    final again = await cut(strip);
    final it = again.item(id)!;
    expect(it.state, StripItemState.saved);
    expect(canUndo(it), isTrue);
    await again.choose(id, ownerRefNow: 'acct:a');
    expect(gate.applies, 1);
    await again.undo(id, ownerRefNow: 'acct:a');
    expect(again.item(id)!.state, StripItemState.undone);
  });

  test(
    'an open item comes back open with the value the person fixed',
    () async {
      final strip = newStrip();
      addTearDown(strip.dispose);
      await strip.add(water(), ownerRef: 'acct:a');
      final id = strip.items.single.itemId;
      strip.fix(id, 'value', const Quantity(3, 'l'));

      final again = await cut(strip);
      final f = again
          .item(id)!
          .proposal
          .fields
          .firstWhere((f) => f.key == 'value');
      expect(again.item(id)!.state, StripItemState.open);
      expect((f.value! as Quantity).value, 3);
      expect(gate.applies, 0, reason: 'nothing is saved without asking');
    },
  );

  test('a fixed value that cannot be kept is asked after the cut, never the '
      'old one', () async {
    final strip = newStrip();
    addTearDown(strip.dispose);
    await strip.add(water(), ownerRef: 'acct:a');
    final id = strip.items.single.itemId;
    strip.fix(id, 'value', const Quantity(double.nan, 'l'));

    final again = await cut(strip);
    final f = again
        .item(id)!
        .proposal
        .fields
        .firstWhere((f) => f.key == 'value');
    expect(f.value, isNull);
    expect(again.item(id)!.canChoose, isFalse);
  });

  test('dropped and undone items keep their state; another account reads '
      'nothing', () async {
    final strip = newStrip();
    addTearDown(strip.dispose);
    await strip.add(water(), ownerRef: 'acct:a');
    await strip.add(
      proposeStory(
        story('dün kahveye 250 lira verdim', id: 'in2'),
        kinds.all,
        now: now,
      ),
      ownerRef: 'acct:a',
    );
    final w = strip.items.first.itemId;
    final c = strip.items.last.itemId;
    await strip.choose(w, ownerRefNow: 'acct:a');
    await strip.undo(w, ownerRefNow: 'acct:a');
    strip.drop(c);
    expect(strip.logOf('acct:b'), isEmpty);

    final again = await cut(strip);
    expect(again.item(w)!.state, StripItemState.undone);
    expect(again.item(c)!.state, StripItemState.dropped);
    expect(gate.applies, 1);
  });

  test(
    'clearSettled lets go of the log of items no longer on the strip',
    () async {
      final strip = newStrip();
      addTearDown(strip.dispose);
      await strip.add(water(), ownerRef: 'acct:a');
      final id = strip.items.single.itemId;
      await strip.choose(id, ownerRefNow: 'acct:a');
      strip.clearSettled();
      expect(strip.logOf('acct:a'), isEmpty);
    },
  );

  test('the log words of an input and a value read back the same', () {
    final i = story('dün 2 litre su içtim', id: 'x');
    final back = decodeStoryInput(encodeStoryInput(i))!;
    expect(back.inputId, 'x');
    expect(back.text, i.text);
    expect(back.ownerRef, i.ownerRef);
    expect(back.writtenAt, i.writtenAt);
    expect(back.profileCurrency, 'TRY');
    final m = decodeFieldValue(
      encodeFieldValue(const Money(25000, 'TRY')).value,
    );
    expect((m.value! as Money).minor, 25000);
    expect(encodeFieldValue(2.5).ok, isFalse);
    expect(decodeFieldValue({r'$': 'z'}).ok, isFalse);
  });

  test('a draft worked off again keeps its input id, so its items keep '
      'their ids', () {
    final i = typedStoryInput('x', 'acct:a', appLanguage: 'tr', inputId: 'd1');
    expect(i.inputId, 'd1');
  });
  List<StripItem> coffee(String id, {String owner = 'acct:a'}) => proposeStory(
    story('dün kahveye 250 lira verdim', id: id, owner: owner),
    kinds.all,
    now: now,
  );

  test('the log says to which owner a change belongs: a late answer of one '
      'account is kept for that account, not for the one of now', () async {
    final strip = newStrip();
    addTearDown(strip.dispose);
    final owners = <String>[];
    strip.onKept = owners.add;
    await strip.add(water(), ownerRef: 'acct:a');
    await strip.add(coffee('in2', owner: 'acct:b'), ownerRef: 'acct:b');
    strip.drop(strip.itemsOf('acct:a').single.itemId);
    expect(owners, ['acct:a', 'acct:b', 'acct:a']);
  });

  test('revive into a strip that already holds items replays only what it '
      'lacks and keeps what this session logged', () async {
    final old = newStrip();
    addTearDown(old.dispose);
    await old.add(water(), ownerRef: 'acct:a');
    final stored = old.logOf('acct:a');

    final strip = newStrip();
    addTearDown(strip.dispose);
    // This session: another input of the same account, and the same input
    // again (worked off again after the cut).
    await strip.add(coffee('in2'), ownerRef: 'acct:a');
    await strip.add(water(), ownerRef: 'acct:a');
    final c = strip
        .itemsOf('acct:a')
        .firstWhere((i) => i.input.inputId == 'in2');
    strip.drop(c.itemId);
    await strip.revive(stored);
    expect(strip.itemsOf('acct:a'), hasLength(2), reason: 'nothing twice');
    final log = strip.logOf('acct:a');
    expect(log.where((e) => e['e'] == 'in'), hasLength(2));
    expect(log.where((e) => e['e'] == 'drop'), hasLength(1));
  });

  test('an input added while an item was being saved stays apart after the '
      'cut too (the merge result is kept, not merged again)', () async {
    final strip = newStrip();
    addTearDown(strip.dispose);
    await strip.add(coffee('in1'), ownerRef: 'acct:a');
    final id = strip.items.single.itemId;
    gate.hold = Completer<void>();
    final saving = strip.choose(id, ownerRefNow: 'acct:a');
    await strip.add(coffee('in2'), ownerRef: 'acct:a');
    gate.hold!.complete();
    await saving;
    final before = [
      for (final i in strip.items) (i.itemId, i.state, i.alternatives.length),
    ];
    expect(before, hasLength(2), reason: 'kept apart from the busy item');

    final again = await cut(strip);
    expect([
      for (final i in again.items) (i.itemId, i.state, i.alternatives.length),
    ], before);
  });

  test('a merged and split input comes back the same way', () async {
    final strip = newStrip();
    addTearDown(strip.dispose);
    await strip.add(coffee('in1'), ownerRef: 'acct:a');
    await strip.add(coffee('in2'), ownerRef: 'acct:a');
    final id = strip.items.single.itemId;
    strip.split(id, 1);
    final ids = [for (final i in strip.items) i.itemId];
    strip.clearSettled();

    final again = await cut(strip);
    expect([for (final i in again.items) i.itemId], ids);
  });

  test('clearSettled keeps every entry of an input an item of which is still '
      'open: a saved sibling comes back saved, never open', () async {
    final strip = newStrip();
    addTearDown(strip.dispose);
    await strip.add(
      proposeStory(
        story('dün 2 litre su içtim ve kahveye 250 lira verdim'),
        kinds.all,
        now: now,
      ),
      ownerRef: 'acct:a',
    );
    expect(strip.items, hasLength(2));
    final saved = strip.items.first.itemId;
    final open = strip.items.last.itemId;
    await strip.choose(saved, ownerRefNow: 'acct:a');
    strip.clearSettled();
    expect(strip.items.map((i) => i.itemId), [open]);

    final again = await cut(strip);
    expect(again.item(saved)!.state, StripItemState.saved);
    expect(again.item(open)!.state, StripItemState.open);
    await again.choose(saved, ownerRefNow: 'acct:a');
    expect(gate.applies, 1);
  });

  test('a long log lets go of settled inputs only, never the oldest open '
      'one', () async {
    final strip = newStrip();
    addTearDown(strip.dispose);
    await strip.add(water(), ownerRef: 'acct:a');
    final open = strip.items.single.itemId;
    for (var n = 0; n < ConfirmStrip.maxLog ~/ 2 + 5; n++) {
      await strip.add(coffee('c$n'), ownerRef: 'acct:a');
      strip.drop(strip.items.last.itemId);
    }
    final log = strip.logOf('acct:a');
    expect(log.length, lessThanOrEqualTo(ConfirmStrip.maxLog));
    final again = await cut(strip);
    expect(again.item(open)!.state, StripItemState.open);
  });

  test('a tap while the strip is being revived is logged', () async {
    final strip = newStrip();
    addTearDown(strip.dispose);
    await strip.add(coffee('in2'), ownerRef: 'acct:a');
    final c = strip.items.single.itemId;
    final old = newStrip();
    addTearDown(old.dispose);
    await old.add(water(), ownerRef: 'acct:a');

    final reviving = strip.revive(old.logOf('acct:a'));
    strip.fix(c, 'note', 'live');
    await reviving;
    final log = strip.logOf('acct:a');
    expect(log.where((e) => e['e'] == 'fix'), hasLength(1));
    expect(log.where((e) => e['e'] == 'in'), hasLength(2));
  });
  test('a keep before the revive adds to the kept log of the owner, never '
      'replaces it', () async {
    final old = newStrip();
    addTearDown(old.dispose);
    await old.add(water(), ownerRef: 'acct:a');
    final stored = old.logOf('acct:a');

    final strip = newStrip();
    addTearDown(strip.dispose);
    await strip.add(coffee('in2'), ownerRef: 'acct:a');
    final log = strip.logWith('acct:a', [...stored, ...old.logOf('acct:b')]);
    final inputs = [
      for (final e in log)
        if (e['e'] == 'in') (e['i']! as Map)['id'],
    ];
    expect(inputs, ['in1', 'in2']);
    // An input this session holds is taken from this session only.
    await strip.add(water(), ownerRef: 'acct:a');
    expect(
      strip.logWith('acct:a', stored).where((e) => e['e'] == 'in'),
      hasLength(2),
    );
  });

  test('a long log takes settled items off the strip with their entries: '
      'every item left has its input in the log', () async {
    final strip = newStrip();
    addTearDown(strip.dispose);
    for (var n = 0; n < ConfirmStrip.maxLog ~/ 2 + 5; n++) {
      await strip.add(coffee('c$n'), ownerRef: 'acct:a');
      strip.drop(strip.items.last.itemId);
    }
    final inputs = {
      for (final e in strip.logOf('acct:a'))
        if (e['e'] == 'in') (e['i']! as Map)['id'],
    };
    for (final i in strip.items) {
      expect(inputs, contains(i.input.inputId), reason: i.itemId);
    }
  });

  test('a save that ends after the page closed is still kept', () async {
    final strip = newStrip();
    await strip.add(water(), ownerRef: 'acct:a');
    final id = strip.items.single.itemId;
    gate.hold = Completer<void>();
    final saving = strip.choose(id, ownerRefNow: 'acct:a');
    strip.dispose();
    gate.hold!.complete();
    await saving;
    expect(strip.logOf('acct:a').where((e) => e['e'] == 'saved'), hasLength(1));
  });

  group('while a revive runs', () {
    late Completer<void> release;
    late bool fail;
    var calls = 0;
    ConfirmStrip slowStrip() => ConfirmStrip(
      commit: StoryCommit(
        kinds: kinds,
        activeOwner: () => 'acct:a',
        isUndone: (j) async => gate.undone.contains(j),
        gate: () => gate,
      ),
      kinds: kinds,
      clock: () => now,
      merge:
          (
            open,
            incoming, {
            required kinds,
            required ownerRef,
            required now,
          }) async {
            // The second merge waits (or fails): the person acts meanwhile.
            if (++calls == 2) {
              await release.future;
              if (fail) throw StateError('read failed');
            }
            return merge_lib.mergeIncoming(
              open,
              incoming,
              kinds: kinds,
              ownerRef: ownerRef,
              now: now,
            );
          },
    );
    setUp(() {
      calls = 0;
      fail = false;
      release = Completer<void>();
    });

    Future<List<Map<String, Object?>>> keptLog() async {
      final old = newStrip();
      addTearDown(old.dispose);
      await old.add(coffee('in1'), ownerRef: 'acct:a');
      await old.add(water(id: 'in2'), ownerRef: 'acct:a');
      old.fix(old.items.first.itemId, 'note', 'kept');
      return old.logOf('acct:a');
    }

    test('an item built again is busy until the replay ends: a tap cannot '
        'act on a state the replay has not finished', () async {
      final log = await keptLog();
      final strip = slowStrip();
      addTearDown(strip.dispose);
      final reviving = strip.revive(log);
      await pumpEventQueue();
      final id = strip.items.first.itemId;
      expect(strip.isBusy(id), isTrue);
      strip.fix(id, 'note', 'live');
      strip.drop(id);
      release.complete();
      await reviving;
      expect(strip.isBusy(id), isFalse);
      expect(strip.item(id)!.state, StripItemState.open);
      final note = strip
          .item(id)!
          .proposal
          .fields
          .where((f) => f.key == 'note');
      expect(note.map((f) => f.value), isNot(contains('live')));
      expect(strip.logOf('acct:a').where((e) => e['e'] == 'drop'), isEmpty);
    });

    test(
      'a replay step that fails keeps what was replayed in the log',
      () async {
        final log = await keptLog();
        final strip = slowStrip();
        addTearDown(strip.dispose);
        final reviving = strip.revive(log);
        await pumpEventQueue();
        fail = true;
        release.complete();
        await expectLater(reviving, throwsStateError);
        expect(strip.logOf('acct:a'), hasLength(log.length));
      },
    );
  });
  test('a close the person took away stays taken away after the cut', () async {
    kinds = StoryKinds.forTest([TaskKind()]);
    final strip = newStrip();
    addTearDown(strip.dispose);
    await strip.add(
      proposeStory(story('raporu bitirdim'), kinds.all, now: now),
      ownerRef: 'acct:a',
    );
    final id = strip.items.single.itemId;
    strip.fix(id, 'closes', null);
    expect((strip.item(id)!.proposal as TaskProposal).closeTakenAway, isTrue);

    final again = await cut(strip);
    final p = again.item(id)!.proposal as TaskProposal;
    expect(p.closeTakenAway, isTrue);
    expect(p.closes, isNull);
  });
}
