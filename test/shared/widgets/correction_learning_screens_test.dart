// L2-085 — the screens of learning from a correction over the REAL start of
// the write gate (history index, journal lookup, measure reader, the rule
// store in the personal meta, the permission reader) and the REAL history
// screen: after a correction the question 'only once' or 'always' is asked
// only where learning is allowed; 'always' shows the preview first (words to
// leave out, each record kept or dropped, a conflict settled first); the
// rules list withdraws with or without undoing and erases; the strip gives a
// new story's item the learned value by its own words. Invented values only.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/correction_learning.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/data/story/correction_rule_memory.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/correction_rule.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_hook.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/correction_learning_ui.dart';
import 'package:lifeos/shared/widgets/story_history_screen.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/di/story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;
  const ml1500 = Quantity(1500, 'ml');
  const ml2000 = Quantity(2000, 'ml');

  Future<void> start(Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues(prefs);
    await h.setUp();
    kinds = StoryKinds.forTest([MeasureKind()]);
  }

  // Learning on, health answered yes (water is of the health area).
  final allowed = <String, Object>{
    'memory.learning': true,
    MemoryCategoryPreferences.key('health'): true,
  };

  setUp(() async {
    debugCorrectionLearningOn = true;
    await start(allowed);
  });
  tearDown(() async {
    debugCorrectionLearningOn = false;
    await h.tearDown();
  });

  String owner() => ownerRefForScope(ScopeService.currentScope());

  StoryHistory history() => StoryHistory(
    kinds: kinds,
    index: StoryHistoryIndexes.current!,
    journal: StoryJournalLookups.current!,
    activeOwner: owner,
  );

  var n = 0;
  CorrectionLearning learning() => CorrectionLearning(
    history: history(),
    activeOwner: owner,
    newId: () => 'rule-${n++}',
    clock: () => 1000 + n,
  );

  Future<HistoryRecord> save(String text, String id) async {
    final item = h.items(kinds, text, id: id).single;
    final saved = await h
        .commit(kinds)
        .choose(item, ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    return (await history().list(a)).firstWhere((r) => r.origin.inputId == id);
  }

  Quantity? valueOf(HistoryRecord r) =>
      (r.proposal! as MeasureProposal).quantity;

  Future<Quantity?> now(String recordId) async => valueOf(
    (await history().list(a)).firstWhere((r) => r.recordId == recordId),
  );

  /// Pumps a few frames between short real waits (routes animate, real
  /// reads end); never waits for a spinner to stop by itself.
  Future<void> settle(WidgetTester t, {int rounds = 12}) async {
    for (var i = 0; i < rounds; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  /// Settles until [f] shows (the preview reads its values' words after
  /// every tap; a loaded machine needs more frames). Never longer than a
  /// bounded number of rounds; the expectation after it still decides.
  Future<void> until(WidgetTester t, Finder f) async {
    for (var i = 0; i < 400 && f.evaluate().isEmpty; i++) {
      await settle(t, rounds: 2);
    }
  }

  /// Settles until [f] is gone (the preview closes, or reads again, only
  /// after its real writes), bounded like [until].
  Future<void> gone(WidgetTester t, Finder f) async {
    for (var i = 0; i < 400 && f.evaluate().isNotEmpty; i++) {
      await settle(t, rounds: 2);
    }
  }

  /// Settles while a screen still reads (its spinner shows), bounded.
  Future<void> loaded(WidgetTester t) async {
    final spinner = find.byType(CircularProgressIndicator);
    for (var i = 0; i < 400 && spinner.evaluate().isNotEmpty; i++) {
      await settle(t, rounds: 2);
    }
  }

  /// A tap whose handler runs in real time: the real reads and writes it
  /// starts finish without waiting for a pump.
  Future<void> tap(WidgetTester t, Finder f) async {
    await until(t, f);
    // A sheet still sliding in is found but not under the finger yet.
    for (var i = 0; i < 20 && f.hitTestable().evaluate().isEmpty; i++) {
      await settle(t, rounds: 2);
    }
    await t.runAsync(() async {
      await t.tap(f);
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await settle(t);
    await loaded(t);
  }

  Widget app(Widget home) => MaterialApp(
    locale: const Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );

  Future<void> openHistory(WidgetTester t) async {
    await t.pumpWidget(
      app(
        StoryHistoryScreen(
          history: history(),
          activeOwner: owner,
          clock: () => h.now,
        ),
      ),
    );
    await settle(t);
    await loaded(t);
  }

  /// The person corrects [r] on its history card in words.
  Future<void> correctInWords(
    WidgetTester t,
    HistoryRecord r,
    String words,
  ) async {
    await tap(t, find.byKey(Key('story_history_correct_${r.recordId}')));
    await t.enterText(find.byKey(const Key('story_history_words')), words);
    await tap(t, find.byKey(const Key('story_history_save')));
    // Shown in the form first; what is saved is what was seen.
    await t.pump(const Duration(seconds: 1));
    await tap(t, find.byKey(const Key('story_history_save')));
  }

  Future<List<CorrectionRule>> stored() async =>
      const PersonalMetaCorrectionRuleStore().rules(a);

  /// Four records: three of water, one of sleep.
  Future<List<HistoryRecord>> four() async => [
    await save('dün 2 litre su içtim', 'in-1'),
    await save('bugün 2 litre su içtim', 'in-2'),
    await save('sabah 2 litre su içtim', 'in-3'),
    await save('dün gece 7 saat uyudum', 'in-4'),
  ];

  testWidgets('"only once" after a correction learns nothing', (t) async {
    final r = (await t.runAsync(four))!;
    await openHistory(t);
    await correctInWords(t, r[0], 'dün 1.5 litre su içtim');
    // The question comes only after the written correction.
    expect(find.byKey(const Key('correction_learn_ask')), findsOneWidget);
    // Both values in words: what the record held and what it holds now.
    expect(find.text('Şimdi: 2.000 ml su · yeni: 1.500 ml su'), findsOneWidget);
    expect(find.textContaining('Bir ayrıntı daha'), findsNothing);
    await tap(t, find.byKey(const Key('correction_learn_once')));
    await t.runAsync(() async {
      expect(await now(r[0].recordId), ml1500);
      expect(await now(r[1].recordId), ml2000);
      expect(await stored(), isEmpty);
      expect(PersonalMetaBox.read(scope: 'user-a')[correctionRulesKey], isNull);
    });
  });

  testWidgets('"always": the preview first; words left out widen it; only '
      'the kept records change, each undoes alone', (t) async {
    final r = (await t.runAsync(four))!;
    await openHistory(t);
    await correctInWords(t, r[0], 'dün 1.5 litre su içtim');
    await tap(t, find.byKey(const Key('correction_learn_always')));

    // With every word of the record ('dün' too) no other water record meets
    // the rule; nothing has changed yet.
    expect(
      find.byKey(Key('correction_preview_${r[1].recordId}')),
      findsNothing,
    );
    for (final w in ['dün', 'litre', 'içtim']) {
      await tap(t, find.byKey(Key('correction_preview_word_$w')));
    }
    // 'su' alone: the two other water records, never the sleep.
    await until(t, find.byKey(Key('correction_preview_${r[2].recordId}')));
    expect(find.byKey(Key('correction_preview_${r[1].recordId}')), findsOne);
    expect(find.byKey(Key('correction_preview_${r[2].recordId}')), findsOne);
    expect(
      find.byKey(Key('correction_preview_${r[3].recordId}')),
      findsNothing,
    );
    expect(
      find.text('Şimdi: 2.000 ml su · yeni: 1.500 ml su'),
      findsNWidgets(2),
    );
    // The last word cannot be left out.
    await tap(t, find.byKey(const Key('correction_preview_word_su')));
    expect(find.byKey(Key('correction_preview_${r[1].recordId}')), findsOne);
    await t.runAsync(() async {
      expect(await stored(), isEmpty);
      expect(await now(r[1].recordId), ml2000);
    });

    // The person drops the morning record and keeps the rule.
    await tap(t, find.byKey(Key('correction_preview_${r[2].recordId}')));
    await tap(t, find.byKey(const Key('correction_preview_apply')));
    await gone(t, find.byKey(const Key('correction_preview_apply')));
    await t.runAsync(() async {
      expect(await now(r[1].recordId), ml1500);
      expect(await now(r[2].recordId), ml2000);
      expect(await now(r[3].recordId), const Quantity(7, 'h'));
      final rule = (await stored()).single;
      expect(rule.words, {'su'});
      expect(rule.value, ml1500);
      expect(rule.changed, hasLength(1));
      // Its one change undoes alone; the person's own correction stays.
      final rec = (await history().list(
        a,
      )).firstWhere((x) => x.recordId == r[1].recordId);
      final jid = rule.changed.single.split('|').last;
      final u = await history().undo(rec, jid, ownerRefNow: a);
      expect(u.status, HistoryStatus.applied, reason: '$u');
      expect(await now(r[1].recordId), ml2000);
      expect(await now(r[0].recordId), ml1500);
    });
  });

  for (final c in [
    (
      why: 'health answered no',
      prefs: <String, Object>{
        'memory.learning': true,
        MemoryCategoryPreferences.key('health'): false,
      },
    ),
    (
      why: 'health not answered',
      prefs: <String, Object>{'memory.learning': true},
    ),
    (
      why: 'learning switch off',
      prefs: <String, Object>{
        'memory.learning': false,
        MemoryCategoryPreferences.key('health'): true,
      },
    ),
  ]) {
    testWidgets('${c.why}: no question after the correction', (t) async {
      SharedPreferences.setMockInitialValues(c.prefs);
      final r = (await t.runAsync(four))!;
      await openHistory(t);
      await correctInWords(t, r[0], 'dün 1.5 litre su içtim');
      expect(find.byKey(const Key('correction_learn_ask')), findsNothing);
      await t.runAsync(() async {
        expect(await now(r[0].recordId), ml1500);
        expect(await stored(), isEmpty);
      });
    });
  }

  testWidgets('release switch off: no question', (t) async {
    debugCorrectionLearningOn = false;
    final r = (await t.runAsync(four))!;
    await openHistory(t);
    await correctInWords(t, r[0], 'dün 1.5 litre su içtim');
    expect(find.byKey(const Key('correction_learn_ask')), findsNothing);
  });

  testWidgets('a conflicting rule is settled first, then the rule is kept', (
    t,
  ) async {
    final r = (await t.runAsync(four))!;
    // An older rule of the same words gives 1000 ml.
    await t.runAsync(() async {
      final first = (await history().list(
        a,
      )).firstWhere((x) => x.recordId == r[2].recordId);
      final p = (await learning().preview(
        first,
        'value',
        const Quantity(1000, 'ml'),
        words: {'su'},
      ))!;
      final k = await learning().always(
        p,
        ownerRefNow: a,
        keep: const {},
        now: h.now,
      );
      expect(k.status, CorrectionLearnStatus.learned);
    });
    final old = (await t.runAsync(stored))!.single;
    await openHistory(t);
    await correctInWords(t, r[0], 'dün 1.5 litre su içtim');
    await tap(t, find.byKey(const Key('correction_learn_always')));
    for (final w in ['dün', 'litre', 'içtim']) {
      await tap(t, find.byKey(Key('correction_preview_word_$w')));
    }
    await until(t, find.byKey(const Key('correction_preview_conflict')));
    expect(find.byKey(const Key('correction_preview_conflict')), findsOne);
    final apply = t.widget<FilledButton>(
      find.byKey(const Key('correction_preview_apply')),
    );
    expect(apply.onPressed, isNull);
    await tap(t, find.byKey(const Key('correction_preview_settle')));
    await gone(t, find.byKey(const Key('correction_preview_conflict')));
    await loaded(t);
    expect(find.byKey(const Key('correction_preview_conflict')), findsNothing);
    await tap(t, find.byKey(const Key('correction_preview_apply')));
    await gone(t, find.byKey(const Key('correction_preview_apply')));
    await t.runAsync(() async {
      final rules = await stored();
      expect(rules.firstWhere((x) => x.id == old.id).active, isFalse);
      expect(rules.where((x) => x.active).single.value, ml1500);
    });
  });

  /// A rule 'su' -> 1500 ml that changed the record of 'bugün'.
  Future<(List<HistoryRecord>, CorrectionRule)> withRule(WidgetTester t) async {
    final r = (await t.runAsync(four))!;
    final rule = (await t.runAsync(() async {
      final first = (await history().list(
        a,
      )).firstWhere((x) => x.recordId == r[0].recordId);
      final p = (await learning().preview(
        first,
        'value',
        ml1500,
        words: {'su'},
      ))!;
      final k = await learning().always(
        p,
        ownerRefNow: a,
        keep: {r[1].recordId},
        now: h.now,
      );
      expect(k.changed, [r[1].recordId]);
      return k.rule!;
    }))!;
    return (r, rule);
  }

  Future<void> openRules(WidgetTester t) async {
    await t.pumpWidget(
      app(
        CorrectionRulesScreen(
          learning: learning(),
          activeOwner: owner,
          clock: () => h.now,
        ),
      ),
    );
    await settle(t);
    await loaded(t);
  }

  testWidgets('rules list: withdraw and undo its changes, then erase', (
    t,
  ) async {
    final (r, rule) = await withRule(t);
    // Another rule's record changed since is left, and named by its words.
    final third = (await t.runAsync(() async {
      final p = (await learning().preview(
        (await history().list(
          a,
        )).firstWhere((x) => x.recordId == r[0].recordId),
        'value',
        ml1500,
        words: {'litre', 'su'},
      ))!;
      final k = await learning().always(
        p,
        ownerRefNow: a,
        keep: {r[2].recordId},
        now: h.now,
      );
      final rec = (await history().list(
        a,
      )).firstWhere((x) => x.recordId == r[2].recordId);
      final c = await history().correct(
        rec,
        {'value': const Quantity(3000, 'ml')},
        ownerRefNow: a,
        actionId: 'act-3',
        now: h.now,
      );
      expect(c.status, HistoryStatus.applied, reason: '$c');
      return k.rule!;
    }))!;
    await openRules(t);
    await tap(t, find.byKey(Key('correction_rule_withdraw_${third.id}')));
    await tap(t, find.byKey(const Key('correction_rules_withdraw_undo')));
    expect(find.textContaining('"sabah 2 litre su içtim"'), findsOneWidget);
    await t.runAsync(() async {
      expect(await now(r[2].recordId), const Quantity(3000, 'ml'));
    });
    expect(find.text('“su”: 1.500 ml su'), findsOneWidget);
    await tap(t, find.byKey(Key('correction_rule_withdraw_${rule.id}')));
    await tap(t, find.byKey(const Key('correction_rules_withdraw_undo')));
    expect(find.text('Geri çekildi'), findsNWidgets(2));
    await t.runAsync(() async {
      expect(await now(r[1].recordId), ml2000);
      final rules = await stored();
      expect(rules.firstWhere((x) => x.id == rule.id).active, isFalse);
    });
    await tap(t, find.byKey(Key('correction_rule_erase_${rule.id}')));
    await tap(t, find.byKey(const Key('correction_rules_erase_yes')));
    expect(find.byKey(Key('correction_rule_${rule.id}')), findsNothing);
    await t.runAsync(
      () async => expect((await stored()).map((x) => x.id), [third.id]),
    );
  });

  testWidgets('rules list: a choice reads by its label, a link by the name '
      'of the linked record of the same owner, a gone one as a sentence; '
      'never an id', (t) async {
    final tr = lookupAppLocalizations(const Locale('tr'));
    // The owner's things as the directory of the start names them; owner B
    // has a thing with the same id that A's list must never read.
    const id = 'asset:story:in-9:item-1:0';
    final before = EntityDirectories.current;
    EntityDirectories.current = const _Things({
      a: [EntityRef(kind: EntityKind.thing, id: id, label: 'Mavi bisiklet')],
      'acct:user-b': [
        EntityRef(kind: EntityKind.thing, id: id, label: 'Gri araba'),
        EntityRef(kind: EntityKind.thing, id: 'gone-thing-0', label: 'Gri'),
      ],
    });
    addTearDown(() => EntityDirectories.current = before);
    await t.runAsync(() async {
      final store = CorrectionLearningPorts.store!;
      for (final (rid, kind, field, value) in [
        ('rule-meal', 'meal', 'meal', 'storyMealLunch'),
        ('rule-bike', 'asset', 'thing', id),
        ('rule-gone', 'asset', 'thing', 'gone-thing-0'),
      ]) {
        await store.put(
          CorrectionRule(
            id: rid,
            ownerRef: a,
            kindId: kind,
            field: field,
            value: value,
            words: {rid.substring(5)},
            createdAt: 1,
          ),
        );
      }
    });
    await openRules(t);
    expect(find.text('“meal”: ${tr.storyMealLunch}'), findsOneWidget);
    expect(find.text('“bike”: Mavi bisiklet'), findsOneWidget);
    expect(find.text('“gone”: ${tr.correctionValueGone}'), findsOneWidget);
    for (final raw in ['storyMeal', 'asset:', 'gone-thing', 'Gri', 'Bir ayr']) {
      expect(find.textContaining(raw), findsNothing, reason: raw);
    }
  });

  testWidgets('rules list: withdraw keeping its changes', (t) async {
    final (r, rule) = await withRule(t);
    await openRules(t);
    await tap(t, find.byKey(Key('correction_rule_withdraw_${rule.id}')));
    await tap(t, find.byKey(const Key('correction_rules_withdraw_keep')));
    await t.runAsync(() async {
      expect(await now(r[1].recordId), ml1500);
      expect((await stored()).single.active, isFalse);
    });
  });

  testWidgets('another owner sees no rule of A', (t) async {
    await withRule(t);
    ScopeService.setCurrentUserId('user-b');
    await openRules(t);
    expect(find.byKey(const Key('correction_rules_empty')), findsOneWidget);
    ScopeService.setCurrentUserId('user-a');
  });

  testWidgets('the way in from Settings shows only while the switch is on', (
    t,
  ) async {
    Widget entry() => app(
      Scaffold(
        body: CorrectionRulesEntry(activeOwner: owner, learning: learning),
      ),
    );
    await t.pumpWidget(entry());
    expect(find.byKey(const Key('correction_rules_open')), findsOneWidget);
    await tap(t, find.byKey(const Key('correction_rules_open')));
    expect(find.byType(CorrectionRulesScreen), findsOneWidget);
    debugCorrectionLearningOn = false;
    await t.pumpWidget(entry());
    expect(find.byKey(const Key('correction_rules_open')), findsNothing);
  });

  group('the strip', () {
    ConfirmStrip strip() =>
        ConfirmStrip(commit: h.commit(kinds), kinds: kinds, clock: () => h.now);

    Future<List<StripItem>> send(ConfirmStrip s, String text) async {
      await confirmStripHook(
        strip: s,
        ownerRefNow: owner,
        inputOf: (x, o) => typedStoryInput(
          x,
          o,
          appLanguage: 'tr',
          profileCurrency: 'TRY',
          now: h.now,
        ),
        clock: () => h.now,
      )(routeMessage(text, appLanguage: 'tr'), text);
      return s.itemsOf(a);
    }

    Quantity? q(StripItem i) => (i.proposal as MeasureProposal).quantity;

    test('a new story gets the learned value by its own part only', () async {
      final first = await save('sabah 2 litre su içtim', 'in-1');
      final p = (await learning().preview(
        first,
        'value',
        ml1500,
        words: {'sabah', 'su'},
      ))!;
      await learning().always(p, ownerRefNow: a, keep: const {}, now: h.now);
      final s = strip();
      // Two water parts: only the one whose own words hold 'sabah' changes
      // (the whole story holds 'sabah' for both).
      final items = await send(
        s,
        'sabah 2 litre su içtim, akşam 3 litre su içtim',
      );
      expect(items, hasLength(2), reason: '$items');
      final water = items.firstWhere((i) => q(i) == ml1500);
      final other = items.firstWhere((i) => q(i) != ml1500);
      expect(q(other), const Quantity(3000, 'ml'));
      // Nothing was written by the strip.
      expect(water.state, StripItemState.open);
      expect(other.state, StripItemState.open);
      s.dispose();
    });

    test('switch off, or health not answered: the told value', () async {
      SharedPreferences.setMockInitialValues({'memory.learning': true});
      final first = await save('dün 2 litre su içtim', 'in-1');
      // A rule kept while health was yes; health is not answered now.
      await const PersonalMetaCorrectionRuleStore().put(
        CorrectionRule(
          id: 'rule-x',
          ownerRef: a,
          kindId: first.kindId,
          field: 'value',
          value: ml1500,
          words: const {'su'},
          createdAt: 1,
        ),
      );
      final s = strip();
      expect(q((await send(s, '2 litre su içtim')).single), ml2000);
      s.dispose();
      SharedPreferences.setMockInitialValues(allowed);
      debugCorrectionLearningOn = false;
      final s2 = strip();
      expect(q((await send(s2, 'bugün 2 litre su içtim')).single), ml2000);
      s2.dispose();
      debugCorrectionLearningOn = true;
      final s3 = strip();
      expect(q((await send(s3, 'sabah 2 litre su içtim')).single), ml1500);
      s3.dispose();
    });
  });
}

/// The things of each owner, as a directory of the start gives them.
class _Things implements EntityDirectory {
  const _Things(this.byOwner);
  final Map<String, List<EntityRef>> byOwner;
  @override
  Future<List<EntityRef>> entitiesOf(String ownerRef) async =>
      byOwner[ownerRef] ?? const [];
}
