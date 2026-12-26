// L2-085 with L2-080 — in each of the five areas a record corrected in the
// history leads to a rule: offered after the correction, kept after "always",
// read back in words, used at the next line of the same words, and gone after
// it is forgotten. Over the REAL start of the write gate and its readers.
// Invented values only.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/story/correction_learning.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/person_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/story/correction_rule.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/correction_value_words.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

typedef _Case = ({
  CorrectionArea area,
  String kindId,
  String first,
  String next,
  String field,
  Object told,
  Object fixed,
  String words,
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  const a = storyBindingOwnerA;

  const cases = <_Case>[
    (
      area: CorrectionArea.money,
      kindId: budgetKind,
      first: 'set a monthly grocery budget of 400 USD',
      next: 'set a monthly grocery budget of 410 USD',
      field: 'amount',
      told: Money(41000, 'USD'),
      fixed: Money(45000, 'USD'),
      words: '450',
    ),
    (
      area: CorrectionArea.health,
      kindId: 'measure',
      first: '7 saat uyudum',
      next: '8 saat uyudum',
      field: 'value',
      told: Quantity(8, 'h'),
      fixed: Quantity(6, 'h'),
      words: '6',
    ),
    (
      area: CorrectionArea.day,
      kindId: 'routine',
      first: 'I will meditate every morning for 10 minutes',
      next: 'I will meditate every morning for 15 minutes',
      field: 'minutes',
      told: Quantity(15, 'min'),
      fixed: Quantity(20, 'min'),
      words: '20',
    ),
    (
      area: CorrectionArea.growth,
      kindId: 'study',
      first: 'Nutuk kitabını 25 dakika okudum',
      next: 'Nutuk kitabını 30 dakika okudum',
      field: 'minutes',
      told: Quantity(30, 'min'),
      fixed: Quantity(50, 'min'),
      words: '50',
    ),
    (
      area: CorrectionArea.people,
      kindId: PersonKind.kindId,
      first: "Ayşe'yle kahve içtim",
      next: "Ayşe'yle yürüdüm",
      field: 'card',
      told: '',
      fixed: 'c2',
      words: 'Ayşe',
    ),
  ];

  test('the cases name every area', () {
    expect({for (final c in cases) c.area}, CorrectionArea.values.toSet());
    for (final c in cases) {
      expect(correctionAreaOf(c.kindId), c.area);
    }
  });

  for (final c in cases) {
    test('${c.area.name}: offered after the correction, kept, in words, '
        'used at the next line, forgotten', () async {
      SharedPreferences.setMockInitialValues({
        'memory.learning': true,
        for (final k in const ['finance', 'health', 'relationships'])
          MemoryCategoryPreferences.key(k): true,
      });
      await h.setUp();
      addTearDown(h.tearDown);
      await SharedPreferences.getInstance();
      await Future<void>.delayed(Duration.zero);
      if (c.area == CorrectionArea.people) {
        await Hive.box<dynamic>('lifeos').put(PeopleStore.keyOf('user-a'), [
          for (final id in const ['c1', 'c2'])
            {
              'id': id,
              'name': 'Ayşe',
              'isRole': false,
              'createdAt': '2026-10-01T00:00:00.000Z',
              'mentions': [
                {'date': '2026-10-01', 'snippet': 'Ayşe $id'},
              ],
            },
        ]);
      }
      final kinds = StoryKinds.forTest([
        for (final k in allListedKinds())
          if (k.id == c.kindId) k,
      ]);
      String owner() => ownerRefForScope(ScopeService.currentScope());
      final history = StoryHistory(
        kinds: kinds,
        index: StoryHistoryIndexes.current!,
        journal: StoryJournalLookups.current!,
        activeOwner: owner,
      );
      final l = CorrectionLearning(
        history: history,
        activeOwner: owner,
        newId: () => 'rule-1',
        clock: () => 1000,
      );
      final commit = h.commit(kinds);
      var item = await commit.prepare(
        h.items(kinds, c.first, profileCurrency: 'USD').single,
        h.now,
      );
      if (c.area == CorrectionArea.people) {
        item = commit.fix(item, 'card', 'c1', h.now);
      }
      final saved = await commit.choose(item, ownerRefNow: a, now: h.now);
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');

      final before = (await history.list(a)).single;
      expect(before.canCorrect, isTrue);
      final fix = await history.correct(
        before,
        {c.field: c.fixed},
        ownerRefNow: a,
        actionId: 'act',
        now: h.now,
      );
      expect(fix.status, HistoryStatus.applied, reason: '${fix.problems}');
      final after = (await history.list(a)).single;
      expect(after.proposal!.field(c.field)!.value, c.fixed);
      expect(await l.offer(after, c.field), CorrectionLearnStatus.learned);
      final p = (await l.preview(after, c.field, c.fixed))!;
      final made = await l.always(
        p,
        ownerRefNow: a,
        keep: const {},
        now: h.now,
      );
      expect(made.status, CorrectionLearnStatus.learned);

      final rule = (await l.rules(a)).single;
      final said = await ruleValueWords(
        s: lookupAppLocalizations(const Locale('en')),
        locale: 'en',
        ownerRef: a,
        kindId: rule.kindId,
        field: rule.field,
        value: rule.value,
      );
      expect(said, contains(c.words));

      final fresh = h
          .items(kinds, c.next, id: 'in-2', profileCurrency: 'USD')
          .single
          .proposal;
      if (c.area != CorrectionArea.people) {
        expect(fresh.field(c.field)!.value, c.told);
        final words = c.next;
        expect(
          (await l.adjust(a, fresh, words)).field(c.field)!.value,
          c.fixed,
        );
        await l.erase(rule.id, ownerRefNow: a);
        expect(await l.rules(a), isEmpty);
        expect((await l.adjust(a, fresh, words)).field(c.field)!.value, c.told);
      } else {
        // The card is linked where the item meets the owner's cards.
        final ready = (await commit.prepare(
          h.items(kinds, c.next, id: 'in-2').single,
          h.now,
        )).proposal;
        expect(ready.field(c.field)!.value, isNull, reason: 'asked');
        // A line of the strip holds the card itself, not its bare id.
        final linked = (await l.adjust(a, ready, 'Ayşe')).field(c.field)!.value;
        expect(linked, isA<EntityRef>());
        expect((linked! as EntityRef).id, c.fixed);
        await l.erase(rule.id, ownerRefNow: a);
        expect(await l.rules(a), isEmpty);
        expect(
          (await l.adjust(a, ready, 'Ayşe')).field(c.field)!.value,
          isNull,
        );
      }
    });
  }
}
