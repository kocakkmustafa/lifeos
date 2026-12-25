// Package 20: the strip prepares an item again after every fix, switch and
// split, so the card always reads what the kind reads for the words shown
// now; a change while a prepare runs wins, a closed strip takes nothing and
// another owner's data is never read. Invented values only.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/finance_rule_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';

import 'confirm_strip_test.dart' show Gate, now, story;

class _Rows implements FinanceRulePreviewRows {
  Completer<void>? hold;
  int reads = 0;
  @override
  Future<List<RulePreviewRow>> of(String ownerRef) async {
    reads++;
    final h = hold;
    if (h != null) await h.future;
    return const [
      RulePreviewRow('m1', 'Tesco Metro', 'groceries'),
      RulePreviewRow('m2', 'Migros', ''),
      RulePreviewRow('m3', 'Migros Jet', 'groceries'),
    ];
  }
}

class _RuleStore implements FinanceRuleStore {
  @override
  Future<Map<String, Object?>?> get(String id) async => null;
  @override
  Future<void> put(String id, Map<String, Object?> row) async {}
  @override
  Future<void> remove(String id) async {}
  @override
  Future<List<Map<String, Object?>>> all() async => const [];
}

class _People implements EntityDirectory {
  int reads = 0;
  final owners = <String>[];
  @override
  Future<List<EntityRef>> entitiesOf(String ownerRef) async {
    reads++;
    owners.add(ownerRef);
    return const [EntityRef(kind: EntityKind.person, id: 'p2', label: 'Ali')];
  }
}

void main() {
  late _Rows rows;
  late _People people;
  late ConfirmStrip strip;
  var active = 'acct:a';

  setUp(() {
    rows = _Rows();
    people = _People();
    active = 'acct:a';
    final kinds = StoryKinds.forTest([
      FinanceRuleKind(store: _RuleStore(), boundRows: rows),
      ExpenseKind(entities: people),
    ]);
    strip = ConfirmStrip(
      commit: StoryCommit(
        kinds: kinds,
        activeOwner: () => active,
        isUndone: (_) async => false,
        gate: () => Gate(),
      ),
      kinds: kinds,
      clock: () => now,
    );
  });

  Future<void> add(String text, {String id = 'in1'}) => strip.add(
    proposeStory(story(text, id: id), strip.kinds.all, now: now),
    ownerRef: 'acct:a',
  );

  FinanceRuleProposal rule() =>
      strip.items.single.proposal as FinanceRuleProposal;

  Future<void> settle() async {
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  test('a fixed rule is prepared again for its new words', () async {
    await add('always put Tesco under groceries');
    expect(rule().previewCurrent, isTrue);
    expect(rule().preview!.matching, 1);
    strip.fix(strip.items.single.itemId, 'pattern', 'Migros');
    expect(rule().previewCurrent, isFalse, reason: 'not yet read');
    await settle();
    expect(rule().previewCurrent, isTrue);
    expect(rule().preview!.pattern, 'Migros');
    expect(rule().preview!.matching, 2);
    expect(rule().preview!.alreadyThere, 1);
  });

  test('a fix while a prepare runs wins: the older copy is dropped', () async {
    await add('always put Tesco under groceries');
    final id = strip.items.single.itemId;
    rows.hold = Completer<void>();
    strip.fix(id, 'pattern', 'Migros');
    await settle();
    strip.fix(id, 'pattern', 'Tesco');
    rows.hold!.complete();
    rows.hold = null;
    await settle();
    expect(rule().pattern, 'Tesco');
    expect(rule().previewCurrent, isTrue);
    expect(rule().preview!.pattern, 'Tesco');
  });

  test('a strip closed while a prepare runs takes nothing', () async {
    await add('always put Tesco under groceries');
    rows.hold = Completer<void>();
    strip.fix(strip.items.single.itemId, 'pattern', 'Migros');
    await settle();
    var told = 0;
    strip.addListener(() => told++);
    strip.dispose();
    rows.hold!.complete();
    await settle();
    expect(told, 0);
  });

  test('another owner signed in: nothing of theirs is read', () async {
    await add('always put Tesco under groceries');
    final reads = rows.reads;
    active = 'acct:b';
    strip.fix(strip.items.single.itemId, 'pattern', 'Migros');
    await settle();
    expect(rows.reads, reads);
    expect(rule().previewCurrent, isFalse);
  });

  test('a switch and a split prepare the shown words again', () async {
    await add('dün Ali ile 120 TL harcadım');
    await add('dün Ali ile 120 TL harcadım', id: 'in2');
    final item = strip.items.single;
    expect(item.alternatives, hasLength(2));
    final before = people.reads;
    strip.switchAlternative(item.itemId, 1);
    await settle();
    expect(people.reads, before + 1);
    strip.split(item.itemId, 1);
    await settle();
    expect(strip.items, hasLength(2));
    expect(people.reads, before + 3);
    expect(people.owners.toSet(), {'acct:a'});
  });

  test('a busy item is not prepared under the write', () async {
    await add('always put Tesco under groceries');
    final id = strip.items.single.itemId;
    final reads = rows.reads;
    strip.fix(id, 'pattern', 'Migros');
    // The fix's prepare is queued; a choose makes the item busy first.
    final choosing = strip.choose(id, ownerRefNow: 'acct:a');
    await settle();
    await choosing;
    // The write prepared once itself; the strip's own prepare saw it busy
    // or changed and dropped its copy.
    expect(rows.reads - reads, lessThanOrEqualTo(2));
    expect(strip.items.single.proposal.field('pattern')?.value, 'Migros');
  });
}
