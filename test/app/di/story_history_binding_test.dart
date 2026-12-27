// L2-080 — the history of the story slice over the REAL start of the write
// gate and its REAL bindings: a saved expense is listed again (also after a
// restart), corrected and deleted as one journaled write each, a retry
// writes nothing twice, an undo takes back only its own change, another
// owner is refused. Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/story/expense_record_reader.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;
  const text = 'dün markette 250 dolar harcadım';
  const day = '2026-12-23';

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([ExpenseKind()]);
  });
  tearDown(h.tearDown);

  String owner() => ownerRefForScope(ScopeService.currentScope());

  var recordKey = '';
  String storyKeyOf() => recordKey;

  // Only what the start bound: index, journal lookup and readers.
  StoryHistory history() => StoryHistory(
    kinds: kinds,
    index: StoryHistoryIndexes.current!,
    journal: StoryJournalLookups.current!,
    activeOwner: owner,
  );

  Future<List<({double amount, String note, bool deleted})>> rows() async => [
    for (final t in await h.db.select(h.db.financeTransactions).get())
      (amount: t.amount, note: t.note, deleted: t.deletedAt != null),
  ];

  // The derived row the Today strip and the finance day list show.
  Future<List<double>> shown() async {
    final repo = FinanceRepository();
    await repo.ensureBoxOpen();
    return [
      for (final e in repo.listEntriesByDate(DateTime(2026, 12, 23))) e.amount,
    ];
  }

  Future<int> journalRows() async =>
      (await h.db.select(h.db.writeJournals).get()).length;

  Future<Map<String, num>> spend() =>
      ExpenseMovementPorts.current!.spend(a, day, TotalPeriod.day);

  Future<HistoryRecord> saveOne() async {
    final item = h.items(kinds, text, profileCurrency: 'USD').single;
    final saved = await h
        .commit(kinds)
        .choose(item, ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    return (await history().list(a)).single;
  }

  test(
    'start binds the journal lookup and the expense reader; reset clears',
    () {
      expect(StoryJournalLookups.current, isNotNull);
      expect(
        StoryRecordReaders.current[ExpenseKind.kindId],
        isA<ExpenseRecordReader>(),
      );
      WriteGateRuntime.resetForTest();
      expect(StoryJournalLookups.current, isNull);
      expect(StoryRecordReaders.current, isEmpty);
    },
  );

  test(
    'a saved expense is listed with its values and offers both changes',
    () async {
      final r = await saveOne();
      expect(r.state, HistoryState.saved);
      expect(r.origin.story, text);
      expect((r.proposal! as ExpenseProposal).money, const Money(25000, 'USD'));
      expect(r.proposal!.field('day')!.value, day);
      expect(r.canCorrect, isTrue);
      expect(r.canDelete, isTrue);
    },
  );

  test('after a restart of the start the same record is shown', () async {
    final before = await saveOne();
    WriteGateRuntime.resetForTest();
    await startWriteGateRuntime(h.db, diag: (_) {});
    final after = (await history().list(a)).single;
    expect(after.recordId, before.recordId);
    expect(after.journalId, before.journalId);
    expect(
      (after.proposal! as ExpenseProposal).money,
      const Money(25000, 'USD'),
    );
  });

  test(
    'a correction is one write, a retry none, undo brings the old value',
    () async {
      final r = await saveOne();
      final c = await history().correct(
        r,
        {'amount': const Money(30000, 'USD'), 'note': 'pazar'},
        ownerRefNow: a,
        actionId: 'act-1',
        now: h.now,
      );
      expect(c.status, HistoryStatus.applied, reason: '$c');
      expect(await rows(), [(amount: 300.0, note: 'pazar', deleted: false)]);
      expect(await spend(), {'USD': 30000});
      expect(await shown(), [300.0]);
      final journals = await journalRows();

      final again = await history().correct(
        (await history().list(a)).single,
        {'amount': const Money(30000, 'USD'), 'note': 'pazar'},
        ownerRefNow: a,
        actionId: 'act-1',
        now: h.now,
      );
      expect(again.status, HistoryStatus.duplicate);
      expect(await journalRows(), journals);

      final changed = (await history().list(a)).single;
      expect(changed.state, HistoryState.changed);
      expect(changed.journalId, c.journalId);
      final u = await history().undo(changed, c.journalId!, ownerRefNow: a);
      expect(u.status, HistoryStatus.applied, reason: '$u');
      expect(await rows(), [(amount: 250.0, note: text, deleted: false)]);
      expect(await spend(), {'USD': 25000});
      expect(await shown(), [250.0]);
      expect((await history().list(a)).single.state, HistoryState.saved);
    },
  );

  test('the words of the chat give the same record as the form', () async {
    final r = await saveOne();
    final c = await history().correctFromWords(
      r,
      'tutar 300 dolar',
      ownerRefNow: a,
      actionId: 'act-w',
      now: h.now,
      appLanguage: 'tr',
      profileCurrency: 'USD',
    );
    expect(c.status, HistoryStatus.applied, reason: '$c');
    expect(await rows(), [(amount: 300.0, note: text, deleted: false)]);
  });

  test(
    'a deletion needs the yes, is one write and comes back by undo',
    () async {
      final r = await saveOne();
      final no = await history().delete(
        r,
        confirmed: false,
        ownerRefNow: a,
        actionId: 'del-1',
        now: h.now,
      );
      expect(no.status, HistoryStatus.needsConfirm);
      expect(await rows(), [(amount: 250.0, note: text, deleted: false)]);

      final d = await history().delete(
        r,
        confirmed: true,
        ownerRefNow: a,
        actionId: 'del-1',
        now: h.now,
      );
      expect(d.status, HistoryStatus.applied, reason: '$d');
      // Marked, never erased: the undo brings it back, its words with it.
      expect(await rows(), [(amount: 250.0, note: '', deleted: true)]);
      expect(await spend(), <String, num>{});
      expect(await shown(), isEmpty);
      final journals = await journalRows();
      final retry = await history().delete(
        r,
        confirmed: true,
        ownerRefNow: a,
        actionId: 'del-1',
        now: h.now,
      );
      expect(retry.written, isFalse, reason: 'a deleted record offers nothing');
      expect(await journalRows(), journals);

      final gone = (await history().list(a)).single;
      expect(gone.state, HistoryState.deleted);
      expect(gone.canChange, isFalse);
      final u = await history().undo(gone, d.journalId!, ownerRefNow: a);
      expect(u.status, HistoryStatus.applied, reason: '$u');
      expect(await rows(), [(amount: 250.0, note: text, deleted: false)]);
      expect(await spend(), {'USD': 25000});
      expect(await shown(), [250.0]);
    },
  );

  test('an undo after a later change writes nothing', () async {
    final r = await saveOne();
    final first = await history().correct(
      r,
      {'amount': const Money(30000, 'USD')},
      ownerRefNow: a,
      actionId: 'act-1',
      now: h.now,
    );
    await history().correct(
      (await history().list(a)).single,
      {'amount': const Money(40000, 'USD')},
      ownerRefNow: a,
      actionId: 'act-2',
      now: h.now,
    );
    final u = await history().undo(
      (await history().list(a)).single,
      first.journalId!,
      ownerRefNow: a,
    );
    expect(u.status, HistoryStatus.interfered);
    expect(await rows(), [(amount: 400.0, note: text, deleted: false)]);
  });

  test('a day change moves no movement: refused, nothing written', () async {
    final r = await saveOne();
    final journals = await journalRows();
    final c = await history().correct(
      r,
      {'day': '2026-12-22'},
      ownerRefNow: a,
      actionId: 'act-d',
      now: h.now,
    );
    expect(c.written, isFalse);
    expect(await journalRows(), journals);
    expect(await rows(), [(amount: 250.0, note: text, deleted: false)]);
    expect(await history().list(a), hasLength(1));
  });

  test('another owner sees nothing and changes nothing', () async {
    final r = await saveOne();
    final journals = await journalRows();
    ScopeService.setCurrentUserId('user-b');
    expect(await history().list(a), isEmpty);
    expect(await history().list(owner()), isEmpty);
    final c = await history().correct(
      r,
      {'amount': const Money(30000, 'USD')},
      ownerRefNow: owner(),
      actionId: 'act-b',
      now: h.now,
    );
    expect(c.status, HistoryStatus.foreignOwner);
    final d = await history().delete(
      r,
      confirmed: true,
      ownerRefNow: a,
      actionId: 'del-b',
      now: h.now,
    );
    expect(d.written, isFalse);
    expect(
      await StoryRecordReaders.current[ExpenseKind.kindId]!.current(
        owner(),
        r.recordId,
      ),
      isNull,
    );
    expect(await journalRows(), journals);
    expect(await rows(), [(amount: 250.0, note: text, deleted: false)]);
  });

  // Below the history: the bound port itself, as the gate sees it.
  KindWriteContext ctx(String key, WriteOp op, {String owner = a}) =>
      KindWriteContext(
        ownerRef: owner,
        key: key,
        recordId: 'expense:${storyKeyOf()}',
        replaces: 'expense:${storyKeyOf()}',
        source: WriteSource.ui,
        occurredAt: DateTime(2026, 12, 23, 12),
        gate: JournaledWriters.current!,
        op: op,
      );

  test('the port refuses another signed-in owner below the history', () async {
    final r = await saveOne();
    recordKey = r.recordId.substring('expense:'.length);
    final journals = await journalRows();
    ScopeService.setCurrentUserId('user-b');
    for (final op in [WriteOp.update, WriteOp.delete]) {
      Object? out;
      try {
        out = (await ExpenseMovementPorts.current!.writeMovement(
          ctx('edit:x:${op.name}', op),
          amount: const Money(30000, 'USD'),
          day: day,
          income: false,
          note: '',
        )).status;
      } on StateError catch (e) {
        out = e;
      }
      expect(out, isNot(WriteStatus.applied), reason: op.name);
    }
    ScopeService.setCurrentUserId('user-a');
    expect(await journalRows(), journals);
    expect(await rows(), [(amount: 250.0, note: text, deleted: false)]);
  });

  test('the same key at the port is one write, also for a deletion', () async {
    final r = await saveOne();
    recordKey = r.recordId.substring('expense:'.length);
    final port = ExpenseMovementPorts.current!;
    Future<WriteResult> run(String key, WriteOp op) => port.writeMovement(
      ctx(key, op),
      amount: const Money(30000, 'USD'),
      day: day,
      income: false,
      note: 'pazar',
    );
    final first = await run('edit:k:1', WriteOp.update);
    expect((first.status, first.duplicate), (WriteStatus.applied, false));
    final again = await run('edit:k:1', WriteOp.update);
    expect((again.status, again.duplicate), (WriteStatus.applied, true));
    final del = await run('delete:k:1', WriteOp.delete);
    expect((del.status, del.duplicate), (WriteStatus.applied, false));
    final delAgain = await run('delete:k:1', WriteOp.delete);
    expect((delAgain.status, delAgain.duplicate), (WriteStatus.applied, true));
    expect(await journalRows(), 3);
    expect(await rows(), [(amount: 300.0, note: '', deleted: true)]);
  });
}
