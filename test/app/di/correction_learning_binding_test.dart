// L2-085 — learning from a correction over the REAL start of the write gate
// and its REAL bindings (history index, journal lookup, measure reader, the
// rule store in the personal meta): "only once" learns nothing; "always"
// shows a preview of the other records first and changes only those the
// person kept, each as one journaled correction; a rule gives the value to a
// new story; it can be taken back with its changes; nothing is learned while
// the learning switch or the area's memory permission is off or unanswered;
// another owner never sees or changes a rule. Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/correction_learning.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/data/story/correction_rule_memory.dart';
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
  const b = 'acct:user-b';
  const liters = Quantity(1500, 'ml');

  setUp(() async {
    // Learning on, health answered yes (measure is of the health area).
    SharedPreferences.setMockInitialValues({
      'memory.learning': true,
      MemoryCategoryPreferences.key('health'): true,
    });
    await h.setUp();
    kinds = StoryKinds.forTest([MeasureKind()]);
  });
  tearDown(h.tearDown);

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

  Future<HistoryRecord> current(String recordId) async =>
      (await history().list(a)).firstWhere((r) => r.recordId == recordId);

  /// The first record corrected by the person, as the history does it.
  Future<HistoryRecord> corrected(HistoryRecord r) async {
    final c = await history().correct(
      r,
      {'value': liters},
      ownerRefNow: a,
      actionId: 'act-1',
      now: h.now,
    );
    expect(c.status, HistoryStatus.applied, reason: '$c');
    return current(r.recordId);
  }

  test('start binds the store and the permission reader; reset clears', () {
    expect(
      CorrectionLearningPorts.store,
      isA<PersonalMetaCorrectionRuleStore>(),
    );
    expect(CorrectionLearningPorts.allowed, isNotNull);
    WriteGateRuntime.resetForTest();
    expect(CorrectionLearningPorts.store, isNull);
    expect(CorrectionLearningPorts.allowed, isNull);
  });

  test('"only once" learns nothing: no rule, the other records stay', () async {
    final first = await save('dün 2 litre su içtim', 'in-1');
    final other = await save('bugün 2 litre su içtim', 'in-2');
    await corrected(first);
    // "Only once" is the correction alone: no rule is kept.
    expect(await learning().rules(a), isEmpty);
    expect(PersonalMetaBox.read(scope: 'user-a')[correctionRulesKey], isNull);
    expect(valueOf(await current(other.recordId)), const Quantity(2000, 'ml'));
  });

  test('"always": the preview lists the other records first and nothing is '
      'changed before the person keeps them; then only the kept ones change, '
      'each one journaled write that undoes alone', () async {
    final first = await corrected(await save('dün 2 litre su içtim', 'in-1'));
    final keep = await save('bugün 2 litre su içtim', 'in-2');
    final skip = await save('sabah 2 litre su içtim', 'in-3');
    final sleep = await save('dün gece 7 saat uyudum', 'in-4');
    final l = learning();

    expect(await l.offer(first, 'value'), CorrectionLearnStatus.learned);
    final p = (await l.preview(first, 'value', liters, words: {'su'}))!;
    expect(p.conflict, isNull);
    expect(p.rows.map((r) => r.record.recordId).toSet(), {
      keep.recordId,
      skip.recordId,
    });
    expect(p.rows.first.from, const Quantity(2000, 'ml'));
    expect(p.rows.first.to, liters);
    // The preview kept and changed nothing.
    expect(await l.rules(a), isEmpty);
    expect(valueOf(await current(keep.recordId)), const Quantity(2000, 'ml'));

    final journals = (await h.db.select(h.db.writeJournals).get()).length;
    final r = await l.always(
      p,
      ownerRefNow: a,
      keep: {keep.recordId},
      now: h.now,
    );
    expect(r.status, CorrectionLearnStatus.learned);
    expect(r.changed, [keep.recordId]);
    expect(valueOf(await current(keep.recordId)), liters);
    expect(valueOf(await current(skip.recordId)), const Quantity(2000, 'ml'));
    expect(valueOf(await current(sleep.recordId)), const Quantity(7, 'h'));
    expect((await h.db.select(h.db.writeJournals).get()).length, journals + 1);
    // Kept in the owner's personal meta, read back after a restart.
    WriteGateRuntime.resetForTest();
    await startWriteGateRuntime(h.db, diag: (_) {});
    final kept = (await learning().rules(a)).single;
    expect(kept.value, liters);
    expect(kept.words, {'su'});
    expect(kept.changed, hasLength(1));

    // The same tap again changes nothing twice.
    final again = await l.always(
      p,
      ownerRefNow: a,
      keep: {keep.recordId},
      now: h.now,
    );
    expect(again.changed, isEmpty);
    expect((await h.db.select(h.db.writeJournals).get()).length, journals + 1);
    // ...and keeps what the first tap changed (a withdrawal still finds it).
    expect((await learning().rules(a)).single.changed, hasLength(1));
    // A run cut before its list was kept: the next tap finds the change again
    // under the rule's key and writes nothing new.
    await CorrectionLearningPorts.store!.put(kept.copyWith(changed: const []));
    final resumed = await l.always(
      p,
      ownerRefNow: a,
      keep: {keep.recordId},
      now: h.now,
    );
    expect(resumed.changed, [keep.recordId]);
    expect((await learning().rules(a)).single.changed, kept.changed);
    expect((await h.db.select(h.db.writeJournals).get()).length, journals + 1);

    // A preview not made here cannot reach another kind's record or one the
    // words do not meet.
    final forged = CorrectionPreview(
      rule: kept,
      rows: [
        CorrectionPreviewRow(
          record: await current(sleep.recordId),
          from: const Quantity(7, 'h'),
          to: liters,
        ),
      ],
    );
    final f = await l.always(
      forged,
      ownerRefNow: a,
      keep: {sleep.recordId},
      now: h.now,
    );
    expect(f.left, [sleep.recordId]);
    expect(valueOf(await current(sleep.recordId)), const Quantity(7, 'h'));
  });

  test('another value for the same words is a conflict, also when it was '
      'kept after the preview; a rule can be erased whole', () async {
    final first = await corrected(await save('dün 2 litre su içtim', 'in-1'));
    final l = learning();
    final p1 = (await l.preview(first, 'value', liters, words: {'su'}))!;
    final p2 = (await l.preview(
      first,
      'value',
      const Quantity(1000, 'ml'),
      words: {'su'},
    ))!;
    expect(p2.conflict, isNull);
    final made = await l.always(p1, ownerRefNow: a, keep: const {}, now: h.now);
    final c = await l.always(p2, ownerRefNow: a, keep: const {}, now: h.now);
    expect(c.status, CorrectionLearnStatus.conflict);
    expect(c.rule!.id, made.rule!.id);
    expect(
      (await l.preview(
        first,
        'value',
        const Quantity(1000, 'ml'),
        words: {'su'},
      ))!.conflict?.id,
      made.rule!.id,
    );
    // A value in another unit does not fit the field: no rule offered.
    expect(
      await l.preview(first, 'value', const Quantity(6, 'h'), words: {'su'}),
      isNull,
    );
    expect(
      await l.erase(made.rule!.id, ownerRefNow: b),
      CorrectionLearnStatus.foreignOwner,
    );
    expect(
      await l.erase(made.rule!.id, ownerRefNow: a),
      CorrectionLearnStatus.withdrawn,
    );
    expect(await l.rules(a), isEmpty);
    expect(
      await l.erase(made.rule!.id, ownerRefNow: a),
      CorrectionLearnStatus.unknownRule,
    );
  });

  test('offer() and every save use the one check: a value a rule can never '
      'keep is not asked about, not previewed and not kept', () async {
    final first = await corrected(await save('dün 2 litre su içtim', 'in-1'));
    final l = learning();
    expect(await l.offer(first, 'value'), CorrectionLearnStatus.learned);
    // The same record holding a value no rule can keep in that field: a plain
    // number in a quantity field (storable, but without its unit no words).
    final bare = HistoryRecord(
      ownerRef: a,
      recordId: first.recordId,
      origin: first.origin,
      journalId: first.journalId,
      state: first.state,
      at: first.at,
      ops: first.ops,
      proposal: _OneField(
        'measure',
        const SourcedField(key: 'value', spec: QuantitySpec(['ml']), value: 5),
      ),
    );
    expect(await l.offer(bare, 'value'), CorrectionLearnStatus.notOffered);
    expect(await l.preview(first, 'value', 1500), isNull);
    // A day is never learned, even as text.
    expect(await l.offer(first, 'day'), CorrectionLearnStatus.notOffered);
    // A preview not made here, holding such a value: refused, nothing kept.
    final good = (await l.preview(first, 'value', liters))!;
    final forged = CorrectionPreview(
      rule: CorrectionRule(
        id: 'rule-forged',
        ownerRef: a,
        kindId: 'measure',
        field: 'value',
        value: 1500,
        words: good.rule.words,
        createdAt: 1,
      ),
      rows: good.rows,
    );
    final r = await l.always(
      forged,
      ownerRefNow: a,
      keep: const {},
      now: h.now,
    );
    expect(r.status, CorrectionLearnStatus.notOffered);
    expect(await l.rules(a), isEmpty);
    // A field the table never learns (the day) is refused at save too.
    final day = CorrectionPreview(
      rule: CorrectionRule(
        id: 'rule-day',
        ownerRef: a,
        kindId: 'measure',
        field: 'day',
        value: '2026-12-01',
        words: good.rule.words,
        createdAt: 1,
      ),
      rows: const [],
    );
    expect(
      (await l.always(day, ownerRefNow: a, keep: const {}, now: h.now)).status,
      CorrectionLearnStatus.notOffered,
    );
    expect(await l.rules(a), isEmpty);
  });

  test('a record changed after the preview is left as it is', () async {
    final first = await corrected(await save('dün 2 litre su içtim', 'in-1'));
    final other = await save('bugün 2 litre su içtim', 'in-2');
    final p = (await learning().preview(first, 'value', liters))!;
    expect(p.rows, isEmpty, reason: 'the words differ: dün and bugün');
    final q = (await learning().preview(
      first,
      'value',
      liters,
      words: {'litre', 'su'},
    ))!;
    expect(q.rows.single.record.recordId, other.recordId);
    // The person changes it in between.
    await history().correct(
      await current(other.recordId),
      {'value': const Quantity(1000, 'ml')},
      ownerRefNow: a,
      actionId: 'act-2',
      now: h.now,
    );
    final r = await learning().always(
      q,
      ownerRefNow: a,
      keep: {other.recordId},
      now: h.now,
    );
    expect(r.left, [other.recordId]);
    expect(valueOf(await current(other.recordId)), const Quantity(1000, 'ml'));
  });

  test('a rule gives its value to a new story of the same words; taken '
      'back, it gives none and its change is undone', () async {
    final first = await corrected(await save('dün 2 litre su içtim', 'in-1'));
    final other = await save('bugün 2 litre su içtim', 'in-2');
    final l = learning();
    final p = (await l.preview(first, 'value', liters, words: {'su'}))!;
    final made = await l.always(
      p,
      ownerRefNow: a,
      keep: {other.recordId},
      now: h.now,
    );
    const text = 'akşam 2 litre su içtim';
    final fresh = h.items(kinds, text, id: 'in-9').single.proposal;
    final adjusted = await l.adjust(a, fresh, text);
    expect((adjusted as MeasureProposal).quantity, liters);
    // Another kind's words are not met.
    final sleep = h.items(kinds, 'dün gece 7 saat uyudum', id: 'in-8').single;
    expect(
      (await l.adjust(a, sleep.proposal, 'dün gece 7 saat uyudum')
              as MeasureProposal)
          .quantity,
      const Quantity(7, 'h'),
    );

    final w = await l.withdraw(
      made.rule!.id,
      ownerRefNow: a,
      undoChanges: true,
      now: h.now,
    );
    expect(w.status, CorrectionLearnStatus.withdrawn);
    expect(w.changed, [other.recordId]);
    expect(valueOf(await current(other.recordId)), const Quantity(2000, 'ml'));
    // The person's own correction of the first record stays.
    expect(valueOf(await current(first.recordId)), liters);
    final after = await l.adjust(a, fresh, text);
    expect((after as MeasureProposal).quantity, const Quantity(2000, 'ml'));
    expect((await l.rules(a)).single.active, isFalse);
  });

  for (final (name, prefs) in [
    (
      'the learning switch is off',
      {'memory.learning': false, MemoryCategoryPreferences.key('health'): true},
    ),
    (
      'the health permission is off',
      {'memory.learning': true, MemoryCategoryPreferences.key('health'): false},
    ),
    ('the health permission is not answered', {'memory.learning': true}),
  ]) {
    test('nothing is learned or applied while $name', () async {
      final first = await corrected(await save('dün 2 litre su içtim', 'in-1'));
      final other = await save('bugün 2 litre su içtim', 'in-2');
      final l = learning();
      final p = (await l.preview(first, 'value', liters, words: {'su'}))!;
      await l.always(p, ownerRefNow: a, keep: const {}, now: h.now);
      // A second preview made while allowed, chosen after the switch.
      final p2 = (await l.preview(
        first,
        'value',
        liters,
        words: {'litre', 'su'},
      ))!;
      expect(p2.rows.single.record.recordId, other.recordId);
      SharedPreferences.setMockInitialValues(prefs);
      expect(await l.offer(first, 'value'), CorrectionLearnStatus.notAllowed);
      expect(await l.preview(first, 'value', liters), isNull);
      final r = await l.always(
        p2,
        ownerRefNow: a,
        keep: {other.recordId},
        now: h.now,
      );
      // The permission is read again when the person says always.
      expect(r.status, CorrectionLearnStatus.notAllowed);
      expect(r.changed, isEmpty);
      expect(await l.rules(a), hasLength(1));
      expect(
        valueOf(await current(other.recordId)),
        const Quantity(2000, 'ml'),
      );
      const text = 'akşam 2 litre su içtim';
      final fresh = h.items(kinds, text, id: 'in-9').single.proposal;
      expect(
        ((await l.adjust(a, fresh, text)) as MeasureProposal).quantity,
        const Quantity(2000, 'ml'),
      );
    });
  }

  test(
    'nothing is learned in an area outside the five or of a text field',
    () async {
      final first = await save('dün 2 litre su içtim', 'in-1');
      expect(correctionAreaOf('measure'), CorrectionArea.health);
      expect(correctionAreaOf('finance_rule'), CorrectionArea.money);
      expect(correctionAreaOf('asset'), CorrectionArea.money);
      expect(correctionAreaOf('unknown_kind'), isNull);
      expect(sensitiveCategoryOf(CorrectionArea.day), isNull);
      expect(sensitiveCategoryOf(CorrectionArea.people), 'relationships');
      expect(
        await learning().offer(first, 'missing'),
        CorrectionLearnStatus.notOffered,
      );
      // A day is never learned "always".
      expect(
        await learning().offer(first, 'day'),
        CorrectionLearnStatus.notOffered,
      );
      // Words that are not in the record are refused.
      expect(
        await learning().preview(first, 'value', liters, words: {'çay'}),
        isNull,
      );
    },
  );

  test('another owner neither sees, changes nor takes back a rule', () async {
    final first = await corrected(await save('dün 2 litre su içtim', 'in-1'));
    final p = (await learning().preview(first, 'value', liters))!;
    expect(
      (await learning().always(
        p,
        ownerRefNow: b,
        keep: const {},
        now: h.now,
      )).status,
      CorrectionLearnStatus.foreignOwner,
    );
    final made = await learning().always(
      p,
      ownerRefNow: a,
      keep: const {},
      now: h.now,
    );
    ScopeService.setCurrentUserId('user-b');
    expect(await learning().rules(b), isEmpty);
    expect(await learning().rules(a), isEmpty);
    expect(
      (await learning().withdraw(made.rule!.id, ownerRefNow: b)).status,
      CorrectionLearnStatus.unknownRule,
    );
    expect(
      (await learning().withdraw(made.rule!.id, ownerRefNow: a)).status,
      CorrectionLearnStatus.foreignOwner,
    );
    ScopeService.setCurrentUserId('user-a');
    expect((await learning().rules(a)).single.active, isTrue);
  });

  test('a stored rule reads back whole; a broken row is never guessed', () {
    const r = CorrectionRule(
      id: 'r',
      ownerRef: a,
      kindId: 'expense',
      field: 'amount',
      value: Money(450, 'USD'),
      words: {'kahve'},
      createdAt: 1,
    );
    final back = CorrectionRule.fromJson(r.toJson())!;
    expect(back.value, const Money(450, 'USD'));
    expect(back.words, {'kahve'});
    expect(
      CorrectionRule.fromJson({
        ...r.toJson(),
        'value': {'x': 1},
      }),
      isNull,
    );
    expect(CorrectionRule.fromJson('x'), isNull);
    expect(correctionWordsOf('İstanbul 45 TL kahve!'), {
      'istanbul',
      'tl',
      'kahve',
    });
  });

  test('an erase while "always" runs is not written back; a withdrawal '
      'meanwhile stays', () async {
    final first = await corrected(await save('dün 2 litre su içtim', 'in-1'));
    final records = {
      true: await save('bugün 2 litre su içtim', 'in-2'),
      // The erased rule's change stays: the second round needs its own.
      false: await save('sabah 2 litre su içtim', 'in-3'),
    };
    for (final erase in [true, false]) {
      final keep = records[erase]!;
      n = erase ? 10 : 20;
      late CorrectionLearning l;
      final h2 = _MidRun(
        kinds: kinds,
        owner: owner,
        during: (ruleId) async => erase
            ? await l.erase(ruleId, ownerRefNow: a)
            : (await l.withdraw(ruleId, ownerRefNow: a)).status,
      );
      l = CorrectionLearning(
        history: h2,
        activeOwner: owner,
        newId: () => 'rule-${n++}',
        clock: () => 1000 + n,
      );
      final p = (await l.preview(first, 'value', liters, words: {'su'}))!;
      final r = await l.always(
        p,
        ownerRefNow: a,
        keep: {keep.recordId},
        now: h.now,
      );
      final kept = (await learning().rules(a)).where((x) => x.id == p.rule.id);
      if (erase) {
        expect(r.status, CorrectionLearnStatus.withdrawn);
        expect(kept, isEmpty, reason: 'an erased rule came back');
      } else {
        expect(r.status, CorrectionLearnStatus.withdrawn);
        expect(kept.single.active, isFalse);
        expect(kept.single.changed, hasLength(1));
      }
      expect(r.changed, [keep.recordId]);
      if (!erase) {
        // Withdrawn, but its own change is still found and taken back.
        final back = await l.withdraw(
          p.rule.id,
          ownerRefNow: a,
          undoChanges: true,
        );
        expect(back.changed, [keep.recordId]);
      }
    }
  });
}

/// A history whose correction first lets the person act on the rule (an
/// erase or a withdrawal from the rules list while "always" runs).
class _MidRun extends StoryHistory {
  _MidRun({
    required super.kinds,
    required String Function() owner,
    required this.during,
  }) : super(
         index: StoryHistoryIndexes.current!,
         journal: StoryJournalLookups.current!,
         activeOwner: owner,
       );

  final Future<Object?> Function(String ruleId) during;

  @override
  Future<HistoryResult> correct(
    HistoryRecord record,
    Map<String, Object?> fields, {
    required String ownerRefNow,
    required String actionId,
    required DateTime now,
  }) async {
    await during(actionId.substring('rule:'.length));
    return super.correct(
      record,
      fields,
      ownerRefNow: ownerRefNow,
      actionId: actionId,
      now: now,
    );
  }
}

/// A record's values with one field only (a shape the kinds never give).
class _OneField extends Proposal {
  const _OneField(this.kindId, this.only);
  @override
  final String kindId;
  final SourcedField only;
  @override
  int get partIndex => 0;
  @override
  SourceSpan get span => const SourceSpan(0, 0);
  @override
  List<SourcedField> get fields => [only];
  @override
  Proposal withField(String key, Object? value) => this;
  @override
  Map<String, Object?> toJson() => const {};
}
