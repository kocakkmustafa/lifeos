// L2-085 — the money area over the REAL start of the write gate (history
// index, journal lookup, expense reader, finance port, rule store): an
// expense corrected in the history is offered "always" once, kept after
// yes, gives its amount to the next line of the same words, and gives none
// after it is taken back; with the finance permission not answered nothing
// is offered. Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/correction_learning.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/story/correction_rule.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;
  const fixed = Money(30000, 'USD');

  Future<void> start(Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues(prefs);
    await h.setUp();
    kinds = StoryKinds.forTest([ExpenseKind()]);
  }

  tearDown(h.tearDown);

  String owner() => ownerRefForScope(ScopeService.currentScope());

  StoryHistory history() => StoryHistory(
    kinds: kinds,
    index: StoryHistoryIndexes.current!,
    journal: StoryJournalLookups.current!,
    activeOwner: owner,
  );

  CorrectionLearning learning() => CorrectionLearning(
    history: history(),
    activeOwner: owner,
    newId: () => 'rule-money',
    clock: () => 1000,
  );

  Future<HistoryRecord> save(String text, String id) async {
    final item = h.items(kinds, text, id: id, profileCurrency: 'USD').single;
    final saved = await h
        .commit(kinds)
        .choose(item, ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    return (await history().list(a)).firstWhere((r) => r.origin.inputId == id);
  }

  Future<HistoryRecord> corrected(HistoryRecord r) async {
    final c = await history().correct(
      r,
      {'amount': fixed},
      ownerRefNow: a,
      actionId: 'act-1',
      now: h.now,
    );
    expect(c.status, HistoryStatus.applied, reason: '$c');
    return (await history().list(
      a,
    )).firstWhere((x) => x.recordId == r.recordId);
  }

  Money? amountOf(Proposal p) => (p as ExpenseProposal).amount.value as Money?;

  test(
    'an expense corrected in the history: "always" offered once, kept '
    'after yes, used at the next line, gone after it is taken back',
    () async {
      await start({
        'memory.learning': true,
        MemoryCategoryPreferences.key('finance'): true,
      });
      final first = await corrected(
        await save('dün markette 250 dolar harcadım', 'in-1'),
      );
      final l = learning();
      expect(await l.offer(first, 'amount'), CorrectionLearnStatus.learned);
      final p = (await l.preview(first, 'amount', fixed, words: {'markette'}))!;
      expect(await l.rules(a), isEmpty, reason: 'nothing kept before the yes');
      final made = await l.always(
        p,
        ownerRefNow: a,
        keep: const {},
        now: h.now,
      );
      expect(made.status, CorrectionLearnStatus.learned);
      final kept = (await l.rules(a)).single;
      expect(
        (kept.kindId, kept.field, kept.value),
        ('expense', 'amount', fixed),
      );
      expect(kept.words, {'markette'});

      const text = 'bugün markette 250 dolar harcadım';
      final fresh = h
          .items(kinds, text, id: 'in-9', profileCurrency: 'USD')
          .single
          .proposal;
      expect(amountOf(await l.adjust(a, fresh, text)), fixed);
      // Words the rule does not meet: as told.
      const other = 'bugün kafede 250 dolar harcadım';
      final cafe = h
          .items(kinds, other, id: 'in-8', profileCurrency: 'USD')
          .single
          .proposal;
      expect(
        amountOf(await l.adjust(a, cafe, other)),
        const Money(25000, 'USD'),
      );

      final w = await l.withdraw(made.rule!.id, ownerRefNow: a, now: h.now);
      expect(w.status, CorrectionLearnStatus.withdrawn);
      expect(
        amountOf(await l.adjust(a, fresh, text)),
        const Money(25000, 'USD'),
      );
    },
  );

  test('finance permission not answered: "always" is not offered', () async {
    await start({'memory.learning': true});
    final first = await corrected(
      await save('dün markette 250 dolar harcadım', 'in-1'),
    );
    expect(
      await learning().offer(first, 'amount'),
      isNot(CorrectionLearnStatus.learned),
    );
    expect(await learning().rules(a), isEmpty);
  });
}
