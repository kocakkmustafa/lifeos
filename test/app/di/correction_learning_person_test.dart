// L2-085 with L2-083 — a rule learned for the people area over the REAL
// start (person binding, rule store in the personal meta, permission
// reader): at the next line it links the person item to the card the
// person chose, and only when that card is one of THIS owner's cards for the
// name; another account's card is never linked; a rule never joins two
// cards of one name by itself; with relationships off nothing is used. The
// item still waits for the person's choose (nothing is saved by the rule).
// Invented names and words only.
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/story/correction_learning.dart';
import 'package:lifeos/application/story/kinds/person_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/story/correction_rule.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_hook.dart';
import 'package:lifeos/shared/widgets/correction_learning_ui.dart'
    show debugCorrectionLearningOn;
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;

  Future<void> start(Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues({'memory.learning': true, ...prefs});
    await h.setUp();
    await SharedPreferences.getInstance();
    await Future<void>.delayed(Duration.zero);
    kinds = StoryKinds.forTest([PersonKind()]);
    debugCorrectionLearningOn = true;
  }

  tearDown(() async {
    debugCorrectionLearningOn = false;
    await h.tearDown();
  });

  String owner() => ownerRefForScope(ScopeService.currentScope());

  Future<void> putCard(String scope, String id, String name) async {
    final box = Hive.box<dynamic>('lifeos');
    await box.put(PeopleStore.keyOf(scope), [
      ...?(box.get(PeopleStore.keyOf(scope)) as List?),
      {
        'id': id,
        'name': name,
        'isRole': false,
        'createdAt': '2026-10-01T00:00:00.000Z',
        'mentions': [
          {'date': '2026-10-01', 'snippet': 'okuldan $name ($id)'},
        ],
      },
    ]);
  }

  // The words of a person item are the name as told: a rule of the people
  // area reads "when I say Ayşe, it is this card".
  Future<void> rule(
    String cardId, {
    String ownerRef = a,
    Set<String> words = const {'ayşe'},
    int? withdrawnAt,
  }) => CorrectionLearningPorts.store!.put(
    CorrectionRule(
      id: 'r-$cardId',
      ownerRef: ownerRef,
      kindId: PersonKind.kindId,
      field: 'card',
      value: cardId,
      words: words,
      createdAt: 1,
      withdrawnAt: withdrawnAt,
    ),
  );

  /// The item of [text] in the app's order: the chat hook (rules), then
  /// the strip's add (its prepare reads the cards). The test calls no
  /// prepare itself.
  late ConfirmStrip last;
  Future<StripItem> next(
    String text, {
    String id = 'in-9',
    void Function(ConfirmStrip s)? onChange,
  }) async {
    final s = last = ConfirmStrip(
      commit: h.commit(kinds),
      kinds: kinds,
      clock: () => h.now,
    );
    if (onChange != null) s.addListener(() => onChange(s));
    await confirmStripHook(
      strip: s,
      ownerRefNow: owner,
      inputOf: (x, o) => typedStoryInput(
        x,
        o,
        appLanguage: 'tr',
        profileCurrency: 'TRY',
        now: h.now,
        inputId: id,
      ),
      clock: () => h.now,
    )(routeMessage(text, appLanguage: 'tr'), text);
    return s.itemsOf(a).first;
  }

  Object? cardOf(StripItem it) => (it.proposal as PersonProposal).cardValue;

  group('relationships on', () {
    setUp(() => start({'memory.sensitive.relationships': true}));

    test('the card a rule names is linked at the next line, among two cards '
        'of one name; the item still waits for the choose', () async {
      await putCard('user-a', 'c1', 'Ayşe');
      await putCard('user-a', 'c2', 'Ayşe');
      await rule('c2');
      final it = await next("Ayşe'yle kahve içtim");
      expect(cardOf(it), isA<EntityRef>());
      expect((cardOf(it)! as EntityRef).id, 'c2');
      expect(it.state, StripItemState.open);
      final saved = await h
          .commit(kinds)
          .choose(it, ownerRefNow: a, now: h.now);
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');
      final c2 = const PeopleStore()
          .list(scope: 'user-a')
          .firstWhere((c) => c.id == 'c2');
      expect(c2.mentions.last.snippet, "Ayşe'yle kahve içtim");
    });

    test(
      'a name the rule does not meet: asked as before, no card guessed',
      () async {
        await putCard('user-a', 'c1', 'Ayşe');
        await putCard('user-a', 'c2', 'Ayşe');
        await rule('c2', words: const {'zeynep'});
        final it = await next("Ayşe'yle yürüdük");
        expect(cardOf(it), isNull);
        expect(it.canChoose, isFalse);
      },
    );

    test("a rule naming another account's card links nothing: asked among "
        "this owner's cards", () async {
      await putCard('user-a', 'c1', 'Ayşe');
      await putCard('user-b', 'b1', 'Ayşe');
      await rule('b1');
      final it = await next("Ayşe'yle kahve içtim");
      expect(cardOf(it), isNull);
      expect(it.canChoose, isFalse);
      final spec = (it.proposal as PersonProposal).card!.spec as EntitySpec;
      expect(spec.candidates.map((e) => e.id), ['c1']);
    });

    test('a card the person changes after the rule stays theirs: the '
        'prepare at the choose applies no rule over it', () async {
      await putCard('user-a', 'c1', 'Ayşe');
      await putCard('user-a', 'c2', 'Ayşe');
      await rule('c2');
      final it = await next("Ayşe'yle kahve içtim");
      expect((cardOf(it)! as EntityRef).id, 'c2');
      final spec = (it.proposal as PersonProposal).card!.spec as EntitySpec;
      last.fix(
        it.itemId,
        'card',
        entityOptionOf(spec.candidates.firstWhere((c) => c.id == 'c1')),
      );
      final mine = last.item(it.itemId)!;
      expect((cardOf(mine)! as EntityRef).id, 'c1');
      final saved = await h
          .commit(kinds)
          .choose(mine, ownerRefNow: a, now: h.now);
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');
      final cards = const PeopleStore().list(scope: 'user-a');
      expect(
        cards.firstWhere((c) => c.id == 'c1').mentions.last.snippet,
        "Ayşe'yle kahve içtim",
      );
      expect(cards.firstWhere((c) => c.id == 'c2').mentions, hasLength(1));
    });

    test('a card the person picks while another item is still being read '
        'stays theirs: the rule comes too late', () async {
      await putCard('user-a', 'c1', 'Ayşe');
      await putCard('user-a', 'c2', 'Ayşe');
      await putCard('user-a', 'z1', 'Zeynep');
      await putCard('user-a', 'l1', 'Ali');
      await rule('c2');
      var picked = false;
      final it = await next(
        "Ayşe'yle kahve içtim. Zeynep'le yürüdük. Ali'yle konuştum.",
        onChange: (s) {
          final first = s.itemsOf(a).first;
          final card = (first.proposal as PersonProposal).card;
          if (picked || card == null) return;
          picked = true;
          expect(card.value, isNull, reason: 'no rule was applied yet');
          s.fix(
            first.itemId,
            'card',
            entityOptionOf(
              (card.spec as EntitySpec).candidates.firstWhere(
                (c) => c.id == 'c1',
              ),
            ),
          );
        },
      );
      expect(last.itemsOf(a), hasLength(3));
      expect(picked, isTrue);
      expect((cardOf(it)! as EntityRef).id, 'c1');
    });

    test('a withdrawn rule is not used', () async {
      await putCard('user-a', 'c1', 'Ayşe');
      await putCard('user-a', 'c2', 'Ayşe');
      await rule('c2', withdrawnAt: 5);
      expect(cardOf(await next("Ayşe'yle kahve içtim")), isNull);
    });

    test("another owner's rule is never used", () async {
      await putCard('user-a', 'c1', 'Ayşe');
      await putCard('user-a', 'c2', 'Ayşe');
      await rule('c2', ownerRef: 'acct:user-b');
      final it = await next("Ayşe'yle kahve içtim");
      expect(cardOf(it), isNull);
    });
  });

  test('relationships not answered: the rule is not used', () async {
    await start(const {});
    // Nobody is offered at all; a rule cannot bring a person in.
    await putCard('user-a', 'c2', 'Ayşe');
    await rule('c2');
    expect(h.items(kinds, "Ayşe'yle kahve içtim"), isEmpty);
  });
}
