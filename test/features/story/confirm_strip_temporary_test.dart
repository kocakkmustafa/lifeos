// L2-057 — the strip and a temporary chat: nothing of a temporary input
// enters the kept log, nothing of it is saved without a tap, it is never
// merged with another input, and a record saved out of it keeps an origin
// with no words.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/no_confirm.dart' show StoryReading;
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';

import '../../application/story/no_confirm_test.dart' show readyList;
import 'confirm_strip_test.dart' show Gate, Port, now;

class _Origins implements StoryOriginStore {
  final put_ = <String, StoryOriginRef>{};
  @override
  Future<void> put(
    String ownerRef,
    String journalId,
    StoryOriginRef ref,
  ) async => put_[journalId] = ref;
  @override
  Future<StoryOriginRef?> of(String ownerRef, String journalId) async =>
      put_[journalId];
  @override
  Future<void> forget(String ownerRef, String journalId) async =>
      put_.remove(journalId);
  @override
  Future<void> forgetRecord(String ownerRef, String recordId) async {}
}

StoryInput _input(String text, {required String id, bool temporary = false}) =>
    StoryInput(
      inputId: id,
      text: text,
      ownerRef: 'acct:a',
      writtenAt: now,
      appLanguage: 'tr',
      profileCurrency: 'TRY',
      temporary: temporary,
    );

void main() {
  late Gate gate;
  late StoryKinds kinds;
  late _Origins origins;

  ConfirmStrip newStrip({bool autoSave = false}) => ConfirmStrip(
    commit: StoryCommit(
      kinds: kinds,
      activeOwner: () => 'acct:a',
      isUndone: (j) async => gate.undone.contains(j),
      gate: () => gate,
      origins: () => origins,
    ),
    kinds: kinds,
    clock: () => now,
    askFirst: autoSave ? (_) async => false : null,
    autoSaveKinds: autoSave ? readyList : null,
  );

  setUp(() {
    gate = Gate();
    origins = _Origins();
    kinds = StoryKinds.forTest([ExpenseKind(), MeasureKind(port: Port(gate))]);
  });

  const water = 'dün 2 litre su içtim';
  const coffee = 'kahveye 85 lira verdim';

  List<StripItem> items(
    String id, {
    bool temporary = false,
    String text = water,
  }) => proposeStory(
    _input(text, id: id, temporary: temporary),
    kinds.all,
    now: now,
  );

  test('a temporary input and every answer to it stay out of the log; a '
      'saved record stays and its origin holds no words', () async {
    final strip = newStrip();
    addTearDown(strip.dispose);
    var kept = 0;
    strip.onKept = (_) => kept++;
    await strip.add(items('t1', temporary: true), ownerRef: 'acct:a');
    final id = strip.items.single.itemId;
    await strip.choose(id, ownerRefNow: 'acct:a');
    expect(gate.applies, 1, reason: 'the person chose it: it is saved');
    expect(strip.logOf('acct:a'), isEmpty);
    expect(kept, 0);
    final ref = origins.put_.values.single;
    expect(ref.story, '');
    expect(ref.words, '');
    expect(ref.kindId, strip.items.single.proposal.kindId);

    // The same words sent normally are logged and their origin keeps them.
    await strip.add(items('n1'), ownerRef: 'acct:a');
    expect(strip.logOf('acct:a'), isNotEmpty);
    expect(
      strip.logOf('acct:a').every((e) => !'$e'.contains('t1')),
      isTrue,
      reason: 'nothing of the temporary input is in the log',
    );
  });

  test('a temporary input is never saved without a tap', () async {
    final strip = newStrip(autoSave: true);
    addTearDown(strip.dispose);
    await strip.add(
      items('t1', temporary: true),
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    expect(gate.applies, 0);
    expect(strip.items.single.state, StripItemState.open);
    // The same words outside a temporary chat are saved by the rule.
    await strip.add(
      items('n1'),
      ownerRef: 'acct:a',
      reading: StoryReading.words,
    );
    expect(gate.applies, 1);
  });

  test('a temporary input is never merged with another input, and leaving '
      'takes only its items off the strip', () async {
    final strip = newStrip();
    addTearDown(strip.dispose);
    await strip.add(items('n1', text: coffee), ownerRef: 'acct:a');
    await strip.add(items('n2', text: coffee), ownerRef: 'acct:a');
    final merged = strip.items.length;
    expect(merged, 1, reason: 'the same words of two inputs merge');
    await strip.add(
      items('t1', temporary: true, text: coffee),
      ownerRef: 'acct:a',
    );
    expect(strip.items.length, merged + 1, reason: 'kept apart');
    expect(
      strip.items.where((i) => i.input.temporary).single.alternatives,
      everyElement(predicate<StripAlternative>((a) => a.input.temporary)),
    );
    strip.dropTemporary();
    expect(strip.items.length, merged);
    expect(strip.items.any((i) => i.input.temporary), isFalse);
  });

  test('origin of a temporary item has no words, a normal one keeps them', () {
    final t = items('t1', temporary: true).single;
    final n = items('n1').single;
    expect(originRefOf(t).story, '');
    expect(originRefOf(n).story, water);
  });
}
