// L2-062 — the first slice again over the real finance family of L2-043
// (requests/L2-062.md section 14 point 10): one story, the expense chosen,
// written through the journaled gate, settled, undone; the totals the
// finance screens read are right after each step, also after an account
// switch. In-memory SQLite, temporary Hive folder, in-memory brain;
// invented values only.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/finance_story_expense_store.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/finance_story_expense.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/story/finance_expense_port.dart';

final now = DateTime(2026, 3, 10, 21);
const yesterday = '2026-03-09';

void main() {
  late AppDatabase db;
  late Directory hiveDir;
  late DriftJournaledWriter gate;
  late FinanceRepository repo;
  late ExpenseKind expense;
  late StoryKinds kinds;

  String owner() => FinanceOwner.capture().ref;

  StoryInput story(String text) => StoryInput(
    inputId: 'story-1',
    text: text,
    ownerRef: owner(),
    writtenAt: now,
    appLanguage: 'tr',
    profileCurrency: 'TRY',
  );

  StoryCommit commit() => StoryCommit(
    kinds: kinds,
    activeOwner: owner,
    isUndone: (j) async =>
        (await db.select(db.writeJournals).get()).any((r) => r.undoOf == j),
    gate: () => gate,
  );

  Future<int> spendDay() async =>
      ((await readTotals(
                expense.totals,
                TotalQuery(ownerRef: owner(), day: yesterday),
              ))['spend.day']?['TRY'] ??
              0)
          .toInt();

  double strip() => repo
      .listEntriesByDate(DateTime(2026, 3, 9))
      .where((e) => e.type == 'expense')
      .fold(0, (s, e) => s + e.amount);

  setUp(() async {
    AccountSwitchBarrier.debugReset();
    ScopeService.setCurrentUserId('synthetic-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    gate = DriftJournaledWriter(db, families: writeFamilies(db));
    hiveDir = await Directory.systemTemp.createTemp('l2062-slice-');
    Hive.init(hiveDir.path);
    for (final name in [
      FinanceRepository.entriesBoxName,
      FinanceRepository.assetsBoxName,
      FinanceRepository.snapshotsBoxName,
      FinanceBridgeJournal.boxName,
    ]) {
      await Hive.openBox<Map>(name);
    }
    repo = FinanceRepository();
    await repo.ensureBoxOpen();
    final bridge = CaptureBrainBridge(InMemoryBrainRepository(), (_) async {});
    final family = FinanceStoryExpense(
      FinanceStoryExpenseStore(db),
      repo,
      BridgeSpendingBrainCell(bridge.ingest, bridge.withdraw),
      FinanceBridgeJournal(),
    );
    expense = ExpenseKind(
      port: FinanceExpensePort(
        family,
        FinancePlanningRepository(db),
        currency: () => 'TRY',
      ),
    );
    kinds = StoryKinds.forTest([expense, MeasureKind()]);
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    await hiveDir.delete(recursive: true);
    await db.close();
  });

  test('choose, settle, undo over the real family: totals 0, 250, 0', () async {
    expect(await spendDay(), 0);
    final items = proposeStory(
      story('dün markette 250 TL harcadım, dün 2 litre su içtim'),
      kinds.all,
      now: now,
    );
    expect(items, hasLength(2));
    final saved = await commit().choose(
      items.first,
      ownerRefNow: owner(),
      now: now,
    );
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    final journal = await db.select(db.writeJournals).get();
    expect(journal.single.kind, 'finance_tx');
    expect(journal.single.journalId, saved.journalId);
    expect(await spendDay(), 25000);
    expect(strip(), 250, reason: 'the Today strip row is settled');

    final again = await commit().choose(
      items.first,
      ownerRefNow: owner(),
      now: now,
    );
    expect(again.note, StripNote.duplicate);
    expect(await db.select(db.writeJournals).get(), hasLength(1));

    final undone = await commit().undo(saved, ownerRefNow: owner());
    expect(undone.state, StripItemState.undone);
    expect(await spendDay(), 0);
    expect(strip(), 0, reason: 'the derived row is taken back');

    // The open item of before the save chosen again (same key): answered
    // undone, nothing written, never shown as stored.
    final stale = await commit().choose(
      items.first,
      ownerRefNow: owner(),
      now: now,
    );
    expect(stale.state, StripItemState.undone);
    expect(await spendDay(), 0);
    // A new choice takes a new key and writes once.
    final reopened = await commit().choose(
      commit().reopen(undone),
      ownerRefNow: owner(),
      now: now,
    );
    expect(reopened.state, StripItemState.saved);
    expect(await spendDay(), 25000);
  });

  test('another account signed in before the write: nothing written', () async {
    final item = proposeStory(
      story('dün 250 TL harcadım'),
      kinds.all,
      now: now,
    ).single;
    final a = owner();
    ScopeService.setCurrentUserId('synthetic-b');
    final r = await commit().choose(item, ownerRefNow: a, now: now);
    expect(r.note, StripNote.foreignOwner);
    expect(await db.select(db.writeJournals).get(), isEmpty);
    ScopeService.setCurrentUserId('synthetic-a');
    expect(await spendDay(), 0);
  });

  test('income and a replacing update are refused by this family', () async {
    final item = proposeStory(
      story('dün 5000 TL maaş aldım'),
      kinds.all,
      now: now,
    );
    expect(items(item), isNotEmpty);
    for (final it in items(item)) {
      final r = await commit().choose(it, ownerRefNow: owner(), now: now);
      expect(r.state, isNot(StripItemState.saved));
    }
    expect(await db.select(db.writeJournals).get(), isEmpty);
  });
}

Iterable<StripItem> items(List<StripItem> l) =>
    l.where((i) => i.proposal is ExpenseProposal && i.canChoose);
