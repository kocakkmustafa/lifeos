// L2-084 — project, vision and education plan from a sentence, and progress
// under the owner's plan, through the real gate of the main database
// (in-memory SQLite, the two families of the row): one journaled write per
// choose, the same key twice is one record, undo restores exactly, a cut
// leaves nothing, another owner reads and writes nothing, a missing field is
// asked, and a plan never makes a finance goal. Invented values only.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/application/story/kinds/life_plan_kind.dart';
import 'package:lifeos/application/story/kinds/life_plan_story_port.dart';
import 'package:lifeos/application/story/kinds/plan_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

final now = DateTime(2026, 3, 10, 21);
const today = '2026-03-10';

void main() {
  late AppDatabase db;
  late DriftJournaledWriter gate;
  late GateLifePlanStoryPort port;
  late LifePlanKind planKind;
  late LifePlanProgressKind progressKind;
  TxStep? cut;

  String owner() => OwnerAtWrite.now().ownerRef;

  StoryInput story(String text, {String id = 'in-1', String lang = 'en'}) =>
      StoryInput(
        inputId: id,
        text: text,
        ownerRef: owner(),
        writtenAt: now,
        appLanguage: lang,
      );

  StoryCommit commit() => StoryCommit(
    kinds: StoryKinds.forTest([planKind, progressKind]),
    activeOwner: owner,
    isUndone: (j) async =>
        (await db.select(db.writeJournals).get()).any((r) => r.undoOf == j),
    gate: () => gate,
  );

  List<StripItem> items(
    String text, {
    String id = 'in-1',
    String lang = 'en',
  }) => proposeStory(story(text, id: id, lang: lang), [
    planKind,
    progressKind,
  ], now: now);

  StripItem item(String text, {String id = 'in-1', String lang = 'en'}) =>
      items(text, id: id, lang: lang).single;

  Future<List<LongTermGoalData>> goals() => db.select(db.longTermGoals).get();
  Future<List<GoalProgressLogData>> logs() =>
      db.select(db.goalProgressLogs).get();
  Future<List<WriteJournalRow>> journal() => db.select(db.writeJournals).get();

  Future<StripItem> save(
    String text, {
    String id = 'in-1',
    String lang = 'en',
  }) async {
    final c = commit();
    final it = await c.prepare(item(text, id: id, lang: lang), now);
    return c.choose(it, ownerRefNow: owner(), now: now);
  }

  setUp(() async {
    AccountSwitchBarrier.debugReset();
    ScopeService.setCurrentUserId('synthetic-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    cut = null;
    gate = DriftJournaledWriter(
      db,
      families: writeFamilies(
        db,
        extra: [LifePlanFamily(db), LifePlanProgressFamily(db)],
      ),
      cutAt: (s) {
        if (s == cut) throw StateError('cut at ${s.name}');
      },
    );
    port = GateLifePlanStoryPort(db, clock: () => now);
    planKind = LifePlanKind(port: port);
    progressKind = LifePlanProgressKind(port: port);
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  group('words', () {
    test('three plan types in English and Turkish, title and horizon from '
        'the words', () {
      final cases = {
        ('new project: kitchen renovation', 'en'): (
          'project',
          'kitchen renovation',
          null,
        ),
        ('Project: garden shed.', 'en'): ('project', 'garden shed', null),
        ('my vision: live by the sea in 10 years', 'en'): (
          'vision',
          'live by the sea',
          '10Y',
        ),
        ('education plan: learn Spanish', 'en'): (
          'education',
          'learn Spanish',
          null,
        ),
        ('yeni proje: mutfak tadilatı', 'tr'): (
          'project',
          'mutfak tadilatı',
          null,
        ),
        ('vizyonum: deniz kenarında yaşamak 5 yıl içinde', 'tr'): (
          'vision',
          'deniz kenarında yaşamak',
          '5Y',
        ),
        ('eğitim planı: İspanyolca öğren 1 yıllık', 'tr'): (
          'education',
          'İspanyolca öğren',
          '1Y',
        ),
      };
      for (final MapEntry(key: (text, lang), value: want) in cases.entries) {
        final p = item(text, lang: lang).proposal as LifePlanProposal;
        expect((p.typeValue, p.titleValue, p.horizonValue), want, reason: text);
        // Every shown value has its words in the story.
        for (final f in p.fields) {
          expect(f.hasSource, isTrue, reason: '$text ${f.key}');
          if (f.span != null && f.conversion == SourceConversion.asWritten) {
            expect(
              text.substring(f.span!.start, f.span!.end).isNotEmpty,
              isTrue,
            );
          }
        }
      }
    });

    test('not a plan: a meeting, a plan to run, a question of words', () {
      for (final text in [
        'project meeting at 10',
        'I plan to run tomorrow',
        'my vision is blurry today',
        'the project was fun',
      ]) {
        expect(items(text), isEmpty, reason: text);
      }
    });

    test('a missing field is asked: no title, a vision without horizon', () {
      final bare = item('new project').proposal as LifePlanProposal;
      expect(bare.titleValue, isNull);
      expect(
        planKind.validate(bare, storyContextOf(story('new project'), now)),
        contains(const FieldProblem('title', 'asked')),
      );
      final v = item('vision: a calm life').proposal as LifePlanProposal;
      expect(
        planKind.validate(v, storyContextOf(story('vision: a calm life'), now)),
        [const FieldProblem('horizon', 'asked')],
      );
      final fixed = v.withField('horizon', '3Y') as LifePlanProposal;
      expect(
        planKind.validate(fixed, storyContextOf(story('x'), now)),
        isEmpty,
      );
      expect(() => v.withField('amount', 1), throwsArgumentError);
    });

    test('a plan never makes a finance goal: a saving sentence stays with '
        'the finance goal', () {
      final finance = FinanceGoalKind();
      final all = <StoryKind>[planKind, progressKind, finance];
      for (final (text, lang) in [
        ('I want to save \$5000 for a trip', 'en'),
        ('araba için 200.000 TL biriktirmek istiyorum', 'tr'),
        ('project: save 5000 TL for a car', 'en'),
        ('new project: savings for a house', 'en'),
        ('vizyonum: 1 milyon TL birikim 10 yıl içinde', 'tr'),
        ('car fund 40% done, saved 2000 TL', 'en'),
      ]) {
        final got = proposeStory(story(text, lang: lang), all, now: now);
        for (final it in got) {
          expect(
            it.proposal.kindId,
            isNot(anyOf(LifePlanKind.kindId, LifePlanProgressKind.kindId)),
            reason: text,
          );
        }
      }
      // The finance goal still reads its own sentence.
      final got = proposeStory(
        story('I want to save \$5000 for a trip'),
        all,
        now: now,
      );
      expect(got.map((i) => i.proposal.kindId), contains(financeGoalKind));
    });

    test('an education plan is not a plan of a tracker category', () {
      final kinds = <StoryKind>[planKind, PlanKind()];
      final got = proposeStory(
        story('education plan: learn Spanish'),
        kinds,
        now: now,
      );
      expect(got.map((i) => i.proposal.kindId), [LifePlanKind.kindId]);
    });

    test('progress words: one percent and a progress word; two numbers or '
        'none give nothing', () {
      final p =
          item('kitchen renovation 40% done').proposal
              as LifePlanProgressProposal;
      expect((p.percentValue, p.planValue, p.dayValue), (40.0, null, today));
      final tr =
          item('mutfak tadilatı %25,5 tamamlandı', lang: 'tr').proposal
              as LifePlanProgressProposal;
      expect(tr.percentValue, 25.5);
      for (final text in [
        'kitchen renovation 40%',
        'kitchen renovation 40% to 50% done',
        'renovation done',
        'thesis %25,55 done',
      ]) {
        expect(items(text), isEmpty, reason: text);
      }
      expect(
        progressKind.validate(
          p.withField('percent', const Quantity(140, 'percent')),
          storyContextOf(story('x'), now),
        ),
        containsAll([
          const FieldProblem('plan', 'asked'),
          const FieldProblem('percent', 'range'),
        ]),
      );
    });
  });

  group('through the gate', () {
    test(
      'a plan: one record, the same key twice is one, undo removes it',
      () async {
        final saved = await save('new project: kitchen renovation');
        expect(saved.state, StripItemState.saved);
        final g = (await goals()).single;
        expect(
          (g.title, g.linkedModule, g.horizon, g.targetDate, g.ownerRef),
          ('kitchen renovation', 'project', '', '', owner()),
        );
        final j = (await journal()).single;
        expect(
          (j.kind, j.op, j.status, j.ownerRef, j.recordId),
          (kLifePlanKind, 'create', 'applied', owner(), g.id),
        );
        expect(saved.journalId, j.journalId);
        for (final v in [j.kind, j.op, j.recordId, j.source, j.journalId]) {
          expect(v.contains('kitchen'), isFalse);
        }
        // No finance goal and no finance row of any kind.
        expect(await db.select(db.financeGoals).get(), isEmpty);
        expect(g.linkedModule, isNot('finance'));
        expect(
          await readTotals(
            planKind.totals,
            TotalQuery(ownerRef: owner(), day: today),
          ),
          {
            'life_plans.all': {'count': 1},
          },
        );

        // Double tap: the same key again is the same record, nothing new.
        final again = await planKind.writer.write(
          saved.proposal,
          KindWriteContext(
            ownerRef: owner(),
            key: j.journalId.substring(2),
            recordId: 'life_plan:${j.journalId.substring(2)}',
            source: WriteSource.ui,
            occurredAt: now,
            gate: gate,
          ),
        );
        expect(again.status, StoryWriteStatus.duplicate);
        expect(again.journalId, j.journalId);
        expect(await goals(), hasLength(1));

        final undone = await commit().undo(saved, ownerRefNow: owner());
        expect(undone.state, StripItemState.undone);
        expect(await goals(), isEmpty);
        final second = await commit().undo(undone, ownerRefNow: owner());
        expect(second.note, StripNote.duplicate);
      },
    );

    test(
      'a vision keeps its horizon and target day; the same plan twice is '
      'refused, also as another type (progress names its plan by name)',
      () async {
        final v = await save('my vision: live by the sea in 10 years');
        expect(v.state, StripItemState.saved);
        final g = (await goals()).single;
        expect(
          (g.horizon, g.targetDate, g.linkedModule),
          ('10Y', '2036-03-10', 'vision'),
        );
        final twice = await save(
          'Vision: LIVE BY THE SEA in 3 years',
          id: 'in-2',
        );
        expect(twice.state, StripItemState.open);
        expect(twice.note, StripNote.rejected);
        expect(await journal(), hasLength(1));
        expect(await goals(), hasLength(1));
        final project = await save('project: live by the sea', id: 'in-3');
        expect(project.note, StripNote.rejected);
        expect(await goals(), hasLength(1));
        // Another name is another plan.
        expect(
          (await save('project: sea kayak', id: 'in-4')).state,
          StripItemState.saved,
        );
        expect(await goals(), hasLength(2));
      },
    );

    test('progress goes under the plan the owner named, undone exactly; the '
        'plan cannot be undone over it', () async {
      final plan = await save('education plan: learn Spanish');
      await save('new project: kitchen renovation', id: 'in-2');
      final spanish = (await goals()).firstWhere(
        (g) => g.title == 'learn Spanish',
      );
      final open = await commit().prepare(
        item('learn spanish 40% done', id: 'in-3'),
        now,
      );
      final p = open.proposal as LifePlanProgressProposal;
      expect(p.planValue, 'learn Spanish');
      expect(p.plan.span, isNotNull);
      expect(open.problems, isEmpty);
      final step = await commit().choose(open, ownerRefNow: owner(), now: now);
      expect(step.state, StripItemState.saved);
      final l = (await logs()).single;
      expect((l.goalId, l.progressPercent, l.date), (spanish.id, 40.0, today));
      final j = (await journal()).last;
      expect(
        (j.kind, j.recordId, j.ownerRef),
        (kLifePlanProgressKind, l.id, owner()),
      );
      expect(
        (await readTotals(
          progressKind.totals,
          TotalQuery(ownerRef: owner(), day: today),
        ))['life_plans.progress'],
        {'count': 1},
      );

      // The plan's undo would take the later step away: refused, both stay.
      final refused = await commit().undo(plan, ownerRefNow: owner());
      expect(refused.state, StripItemState.saved);
      expect(refused.note, isNot(StripNote.none));
      expect(await goals(), hasLength(2));
      expect(await logs(), hasLength(1));

      // The step's undo removes only the step; then the plan's undo works.
      expect(
        (await commit().undo(step, ownerRefNow: owner())).state,
        StripItemState.undone,
      );
      expect(await logs(), isEmpty);
      expect(await goals(), hasLength(2));
      expect(
        (await commit().undo(plan, ownerRefNow: owner())).state,
        StripItemState.undone,
      );
      expect((await goals()).single.title, 'kitchen renovation');
    });

    test('progress with no plan or two plans named is asked, never guessed; '
        'a plan gone at write writes nothing', () async {
      final none = await commit().prepare(item('thesis 40% done'), now);
      expect(none.problems, contains(const FieldProblem('plan', 'asked')));
      expect(
        (await commit().choose(none, ownerRefNow: owner(), now: now)).state,
        isNot(StripItemState.saved),
      );
      await save('project: garden', id: 'in-2');
      await save('project: garden shed', id: 'in-3');
      await save('project: kitchen', id: 'in-4');
      // A name is a whole word: plan "garden" is not found in "gardening";
      // a Turkish ending is read only in Turkish words.
      final word = await commit().prepare(
        item('gardening course 30% done', id: 'in-7'),
        now,
      );
      expect((word.proposal as LifePlanProgressProposal).planValue, isNull);
      // A name inside a longer found one counts as the longer one.
      final longer = await commit().prepare(
        item('garden shed 50% done', id: 'in-5'),
        now,
      );
      expect(
        (longer.proposal as LifePlanProgressProposal).planValue,
        'garden shed',
      );
      final two = await commit().prepare(
        item('garden and kitchen 50% done', id: 'in-6'),
        now,
      );
      expect((two.proposal as LifePlanProgressProposal).planValue, isNull);
      // A plan named by hand that the owner does not have: nothing written.
      final fixed = commit().fix(two, 'plan', 'boat', now);
      final r = await commit().choose(fixed, ownerRefNow: owner(), now: now);
      expect(r.state, isNot(StripItemState.saved));
      expect(await logs(), isEmpty);
    });

    for (final step in [
      TxStep.afterRead,
      TxStep.afterApply,
      TxStep.afterJournal,
    ]) {
      test(
        'a cut at ${step.name} leaves nothing; the next try writes once',
        () async {
          cut = step;
          final first = await save('new project: kitchen renovation');
          expect(first.state, isNot(StripItemState.saved));
          expect(await goals(), isEmpty);
          expect(await journal(), isEmpty);
          cut = null;
          final second = await commit().choose(
            first,
            ownerRefNow: owner(),
            now: now,
          );
          expect(second.state, StripItemState.saved);
          expect(await goals(), hasLength(1));
        },
      );
    }

    test(
      "two accounts: B never sees, writes under or undoes A's plan",
      () async {
        final a = owner();
        final saved = await save('new project: kitchen renovation');
        expect(saved.state, StripItemState.saved);
        ScopeService.setCurrentUserId('synthetic-b');
        final b = owner();
        expect(b, isNot(a));
        expect(await port.plans(a), isEmpty);
        expect(await port.plans(b), isEmpty);
        expect(await port.progressCount(a), isEmpty);
        // B's progress sentence finds no plan of A's.
        final bStep = await commit().prepare(
          item('kitchen renovation 40% done', id: 'in-2'),
          now,
        );
        expect((bStep.proposal as LifePlanProgressProposal).planValue, isNull);
        final forced = await progressKind.writer.write(
          bStep.proposal.withField('plan', 'kitchen renovation'),
          KindWriteContext(
            ownerRef: b,
            key: 'story:in-2:x:1',
            recordId: 'life_plan_progress:story:in-2:x:1',
            source: WriteSource.ui,
            occurredAt: now,
            gate: gate,
          ),
        );
        expect(forced.status, isNot(StoryWriteStatus.applied));
        expect(await logs(), isEmpty);
        // B taps A's undo: refused, A's plan stays.
        final refused = await commit().undo(saved, ownerRefNow: b);
        expect(refused.note, StripNote.foreignOwner);
        expect(await goals(), hasLength(1));
        // A write under A's key while B is active: nothing written.
        final r = await planKind.writer.write(
          item('project: boat', id: 'in-3').proposal,
          KindWriteContext(
            ownerRef: a,
            key: 'story:in-3:x:1',
            recordId: 'life_plan:story:in-3:x:1',
            source: WriteSource.ui,
            occurredAt: now,
            gate: gate,
          ),
        );
        expect(r.status, StoryWriteStatus.foreignOwner);
        expect(await goals(), hasLength(1));
      },
    );

    test('without a port nothing is written', () async {
      final k = LifePlanKind();
      final r = await k.writer.write(
        item('project: boat').proposal,
        KindWriteContext(
          ownerRef: owner(),
          key: 'k',
          recordId: 'life_plan:k',
          source: WriteSource.ui,
          occurredAt: now,
          gate: gate,
        ),
      );
      expect(r.status, StoryWriteStatus.noGate);
      expect(await goals(), isEmpty);
    });
  });

  test('both kinds are listed and off in release', () {
    final ids = allListedKinds().map((k) => k.id).toList();
    expect(
      ids,
      containsAll([LifePlanKind.kindId, LifePlanProgressKind.kindId]),
    );
    for (final k in allListedKinds()) {
      if (k.id == LifePlanKind.kindId || k.id == LifePlanProgressKind.kindId) {
        expect(k.release, KindRelease.off);
      }
    }
  });
}
