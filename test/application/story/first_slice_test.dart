// L2-062 — the first whole slice (requests/L2-062.md section 4): one story,
// confirmed item by item, written through the journaled gate, undone; the
// totals the screens read are right after the undo and after a cut.
// Expense part. The measure part runs when the Hive gate gives journal ids
// (W1); its commit flow is proven in story_commit_test.dart.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart'
    show DuplicateVerdict;
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';

import '../../support/story/fake_finance_family.dart';

final now = DateTime(2026, 3, 10, 21);
const yesterday = '2026-03-09';

num spendDay(Map<String, Map<String, num>> t) => t['spend.day']?['TRY'] ?? 0;

void main() {
  late AppDatabase db;
  late FakeExpensePort port;
  late ExpenseKind expense;
  late StoryKinds kinds;
  late String ownerA;
  late String ownerB;
  void Function(TxStep)? cut;

  StoryCommit commit() => StoryCommit(
    kinds: kinds,
    activeOwner: () => ownerA,
    isUndone: (j) async =>
        (await db.select(db.writeJournals).get()).any((r) => r.undoOf == j),
    gate: () => DriftJournaledWriter(
      db,
      families: {'finance_tx': FakeFinanceFamily(db)},
      cutAt: (s) => cut?.call(s),
    ),
  );

  StoryInput story(String text, {StoryOrigin origin = StoryOrigin.typed}) =>
      StoryInput(
        inputId: 'story-1',
        text: text,
        ownerRef: ownerA,
        writtenAt: now,
        appLanguage: 'tr',
        profileCurrency: 'TRY',
        origin: origin,
      );

  Future<Map<String, Map<String, num>>> totals(String owner) =>
      readTotals(expense.totals, TotalQuery(ownerRef: owner, day: yesterday));

  Future<List<WriteJournalRow>> journal() => db.select(db.writeJournals).get();

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customSelect('SELECT 1').get();
    port = FakeExpensePort(db);
    expense = ExpenseKind(port: port);
    kinds = StoryKinds.forTest([expense, MeasureKind()]);
    ScopeService.setCurrentUserId('synthetic-b');
    ownerB = activeOwnerRef();
    ScopeService.setCurrentUserId('synthetic-a');
    ownerA = activeOwnerRef();
    cut = null;
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  test('propose, choose, undo: totals T0, T0 + 250 TRY, T0 again', () async {
    final t0 = await totals(ownerA);
    final i = story('dün markette 250 TL harcadım, dün 2 litre su içtim');
    final items = proposeStory(i, kinds.all, now: now);
    expect(items, hasLength(2));
    final item = items.first;
    expect(await journal(), isEmpty, reason: 'nothing before choose');

    final saved = await commit().choose(item, ownerRefNow: ownerA, now: now);
    expect(saved.state, StripItemState.saved);
    final rows = await journal();
    expect(rows, hasLength(1));
    expect(rows.single.status, 'applied');
    expect(rows.single.ownerRef, ownerA);
    expect(rows.single.kind, 'finance_tx');
    expect(rows.single.op, 'create');
    expect(rows.single.journalId, saved.journalId);
    expect((await totals(ownerA))['spend.day'], {'TRY': 25000});
    expect((await totals(ownerA))['spend.month'], {'TRY': 25000});
    expect(port.settled, contains('$ownerA $yesterday'));

    // Double tap: the same key, one journal row.
    final again = await commit().choose(item, ownerRefNow: ownerA, now: now);
    expect(again.note, StripNote.duplicate);
    expect(await journal(), hasLength(1));
    expect((await totals(ownerA))['spend.day'], {'TRY': 25000});

    final undone = await commit().undo(saved, ownerRefNow: ownerA);
    expect(undone.state, StripItemState.undone);
    expect(await totals(ownerA), t0);
    expect(
      (await journal()).where((r) => r.undoOf == saved.journalId),
      hasLength(1),
    );

    final twice = await commit().undo(undone, ownerRefNow: ownerA);
    expect(twice.note, StripNote.duplicate);
    expect(await totals(ownerA), t0);

    // Chosen again after the undo: attempt 2, a new key, one more write.
    final reopened = commit().reopen(undone);
    expect(reopened.attempt, 2);
    final second = await commit().choose(
      reopened,
      ownerRefNow: ownerA,
      now: now,
    );
    expect(second.state, StripItemState.saved);
    expect(second.journalId, isNot(saved.journalId));
    expect((await totals(ownerA))['spend.day'], {'TRY': 25000});
  });

  for (final step in TxStep.values) {
    test(
      'a cut at ${step.name} leaves all or nothing; a retry writes once',
      () async {
        expect(spendDay(await totals(ownerA)), 0);
        final item = proposeStory(
          story('dün 250 TL harcadım'),
          kinds.all,
          now: now,
        ).single;
        cut = (s) {
          if (s == step) throw StateError('cut');
        };
        StripItem? first;
        try {
          first = await commit().choose(item, ownerRefNow: ownerA, now: now);
        } on StateError {
          first = null;
        }
        final mid = await totals(ownerA);
        expect(
          [0, 25000].contains(spendDay(mid)),
          isTrue,
          reason: 'never half: $mid',
        );
        // A cut that never fires (no outbox for this kind) saves at once.
        expect(spendDay(mid), first?.state == StripItemState.saved ? 25000 : 0);
        cut = null;
        final retry = await commit().choose(
          item,
          ownerRefNow: ownerA,
          now: now,
        );
        expect(retry.state, StripItemState.saved);
        expect((await totals(ownerA))['spend.day'], {'TRY': 25000});
        expect(
          (await journal()).where((r) => r.status == 'applied'),
          hasLength(1),
        );
        // Undo cut once: the gate tries an undo once; totals are T0 + item or T0.
        cut = (s) {
          if (s == step) throw StateError('cut');
        };
        try {
          await commit().undo(retry, ownerRefNow: ownerA);
        } on StateError {
          // cut
        }
        cut = null;
        final after = await totals(ownerA);
        final undone = (await journal()).any(
          (r) => r.undoOf == retry.journalId && r.status == 'applied',
        );
        // Exact: the journal says whether the undo landed; the total follows.
        expect(spendDay(after), undone ? 0 : 25000, reason: '$after');
      },
    );
  }

  group('a likely duplicate of a saved record', () {
    Future<(StripItem, StripItem)> savedAndNext(ConflictChoice c) async {
      final first = proposeStory(
        story('dün 250 TL harcadım'),
        kinds.all,
        now: now,
      ).single;
      final saved = await commit().choose(first, ownerRefNow: ownerA, now: now);
      expect(saved.state, StripItemState.saved);
      final next = StoryInput(
        inputId: 'story-2',
        text: 'dün 300 TL harcadım',
        ownerRef: ownerA,
        writtenAt: now,
        appLanguage: 'tr',
        profileCurrency: 'TRY',
      );
      final item = proposeStory(next, kinds.all, now: now).single.copyWith(
        duplicate: DuplicateVerdict.likely,
        existing: ExistingRecord(
          recordId: 'expense:${storyWriteKey(saved)}',
          kindId: 'expense',
          summary: '250 TRY',
        ),
        conflict: c,
      );
      return (saved, item);
    }

    test(
      'replace: one journaled update, undo brings the prior record back',
      () async {
        final (_, item) = await savedAndNext(ConflictChoice.replace);
        final r = await commit().choose(item, ownerRefNow: ownerA, now: now);
        expect(r.state, StripItemState.saved);
        final rows = await journal();
        expect(rows.last.op, 'update');
        expect(r.journalId, endsWith(':replace'));
        expect(
          spendDay(await totals(ownerA)),
          30000,
          reason: 'replaced, not added',
        );
        final u = await commit().undo(r, ownerRefNow: ownerA);
        expect(u.state, StripItemState.undone);
        expect(spendDay(await totals(ownerA)), 25000, reason: 'prior back');
        // Restore finds the ':replace' key.
        final back = await commit().restore(
          [item],
          isApplied: (j) async =>
              (await journal()).any((x) => x.journalId == j),
          isUndone: (j) async => (await journal()).any((x) => x.undoOf == j),
        );
        expect(back.single.state, StripItemState.undone);
        expect(back.single.journalId, r.journalId);
      },
    );

    test('keep both: a second record beside the first', () async {
      final (_, item) = await savedAndNext(ConflictChoice.keepBoth);
      final r = await commit().choose(item, ownerRefNow: ownerA, now: now);
      expect(r.state, StripItemState.saved);
      expect((await journal()).last.op, 'create');
      expect(spendDay(await totals(ownerA)), 55000);
    });

    test('keep existing: cannot be chosen, nothing written', () async {
      final (_, item) = await savedAndNext(ConflictChoice.keepExisting);
      final before = await journal();
      final r = await commit().choose(item, ownerRefNow: ownerA, now: now);
      expect(r.state, StripItemState.open);
      expect(await journal(), hasLength(before.length));
    });
  });

  test('a cut between applied and settle: the write and the undo stand, '
      'the stale derived row is repaired by the next settle', () async {
    final item = proposeStory(
      story('dün 250 TL harcadım'),
      kinds.all,
      now: now,
    ).single;
    port.cutNextSettle = true;
    final saved = await commit().choose(item, ownerRefNow: ownerA, now: now);
    expect(saved.state, StripItemState.saved);
    expect(port.derivedDay(ownerA, yesterday), 0, reason: 'stale until settle');
    // The screen's read settles first (contract 14.1): it never shows the
    // stale row.
    expect(spendDay(await totals(ownerA)), 25000);
    expect(port.derivedDay(ownerA, yesterday), 25000);
    port.cutNextSettle = true;
    final u = await commit().undo(saved, ownerRefNow: ownerA);
    expect(u.state, StripItemState.undone);
    expect(port.derivedDay(ownerA, yesterday), 25000, reason: 'stale');
    expect(spendDay(await totals(ownerA)), 0);
    expect(port.derivedDay(ownerA, yesterday), 0);
  });

  test(
    'another owner taps undo or choose: nothing changes for either',
    () async {
      final item = proposeStory(
        story('dün 250 TL harcadım'),
        kinds.all,
        now: now,
      ).single;
      final foreignChoose = await commit().choose(
        item,
        ownerRefNow: ownerB,
        now: now,
      );
      expect(foreignChoose.note, StripNote.foreignOwner);
      expect(await journal(), isEmpty);

      final saved = await commit().choose(item, ownerRefNow: ownerA, now: now);
      ScopeService.setCurrentUserId('synthetic-b');
      final tB = await totals(ownerB);
      final foreign = await commit().undo(saved, ownerRefNow: ownerB);
      expect(foreign.note, StripNote.foreignOwner);
      expect(foreign.state, StripItemState.saved);
      expect(await totals(ownerB), tB);
      expect(spendDay(tB), 0);
      ScopeService.setCurrentUserId('synthetic-a');
      expect((await totals(ownerA))['spend.day'], {'TRY': 25000});
    },
  );

  test('a write confirmed before an account switch never lands under the new '
      'account', () async {
    final item = proposeStory(
      story('dün 250 TL harcadım'),
      kinds.all,
      now: now,
    ).single;
    ScopeService.setCurrentUserId('synthetic-b');
    final r = await commit().choose(item, ownerRefNow: ownerA, now: now);
    expect(r.state, isNot(StripItemState.saved));
    expect(spendDay(await totals(ownerB)), 0);
    expect(await journal(), isEmpty);
  });

  test('an example story writes no journal row', () async {
    final item = proposeStory(
      story('dün 250 TL harcadım', origin: StoryOrigin.example),
      kinds.all,
      now: now,
    ).single;
    final r = await commit().choose(item, ownerRefNow: ownerA, now: now);
    expect(r.state, StripItemState.open);
    expect(await journal(), isEmpty);
  });

  test('no gate: nothing is written and the item says so', () async {
    final item = proposeStory(
      story('dün 250 TL harcadım'),
      kinds.all,
      now: now,
    ).single;
    final r = await StoryCommit(
      kinds: kinds,
      activeOwner: () => ownerA,
      isUndone: (_) async => false,
      gate: () => null,
    ).choose(item, ownerRefNow: ownerA, now: now);
    expect(r.note, StripNote.noGate);
    expect(await journal(), isEmpty);
  });

  test('a dropped item writes nothing', () async {
    final item = proposeStory(
      story('dün 250 TL harcadım'),
      kinds.all,
      now: now,
    ).single;
    final d = commit().drop(item);
    expect(d.state, StripItemState.dropped);
    final r = await commit().choose(d, ownerRefNow: ownerA, now: now);
    expect(r.state, StripItemState.dropped);
    expect(await journal(), isEmpty);
  });
}
