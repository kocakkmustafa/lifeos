// L2-080 — the total of a day after one of its expenses was deleted, brought
// back and its file read again: for every mix and order of the ways an
// expense comes in, equal amounts and different ones, and several
// currencies. Over the REAL start of the write gate, the production import,
// chat, money form, story, stores and record lock. Invented values only.
//
// Two totals are looked at after every step:
//  - the day's list holds exactly the standing movements, whatever their way;
//  - the day's spending is the sum of the standing movements of the ways that
//    count there ([_Way.counts]). A row of a statement and an entry of the
//    money form are listed and were never part of it.
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/money_entry_rows.dart';
import 'package:lifeos/data/repositories/write/finance_import_run_store.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/finance_import_mirror.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/saved_money_change.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/money_entries_handover.dart';
import 'story_binding_harness.dart';

enum _Way {
  file(counts: true),
  statement(counts: false),
  chat(counts: true),
  form(counts: false),
  story(counts: true);

  const _Way({required this.counts});
  final bool counts;
}

typedef _Entry = ({_Way way, String id, double amount});

String _dayKey(DateTime d) => d.toIso8601String().substring(0, 10);

String _said(double a) => a == a.truncateToDouble()
    ? '${a.toInt()}'
    : a.toStringAsFixed(2).replaceAll('.', ',');

/// Every order of one to [longest] ways.
List<List<_Way>> _mixes(int longest) {
  final out = <List<_Way>>[];
  var last = <List<_Way>>[[]];
  for (var n = 0; n < longest; n++) {
    last = [
      for (final m in last)
        for (final w in _Way.values) [...m, w],
    ];
    out.addAll(last);
  }
  return out;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The same demands of both stores (L2-229).
  group('old stores', () => _demands(records: false));
  group('records', () => _demands(records: true));
}

void _demands({required bool records}) {
  final h = StoryBindingHarness();
  late BrainDatabase brain;
  late BrainStore store;
  late ProviderContainer c;
  var told = 0;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await h.setUp();
    if (records) await moneyEntriesMoved(h.db, ['acct:user-a', 'guest']);
    RecordErasureHook.locker = recordEraseLocker;
    brain = BrainDatabase(NativeDatabase.memory());
    store = BrainStore(
      repository: DriftBrainRepository(brain),
      index: DriftSemanticIndex(brain),
      erase: brain.eraseAll,
      legacyClaimant: (o) => o,
    );
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(h.db),
        brainStoreProvider.overrideWithValue(store),
      ],
    );
  });
  tearDown(() async {
    c.dispose();
    if (records) await oldMoneyStoresEmpty(h.db);
    RecordErasureHook.locker = null;
    await store.close();
    await brain.close();
    await h.tearDown();
  });

  /// The profile of the active owner keeps [code] as its currency.
  Future<void> useCurrency(String code) async {
    // The row of the user profile does not matter here.
    await h.db.customStatement('PRAGMA foreign_keys = OFF');
    await h.db
        .into(h.db.financeProfiles)
        .insert(
          FinanceProfilesCompanion.insert(
            userId: ScopeService.currentScope(),
            monthlyIncome: 0,
            monthlyFixedExpense: 0,
            riskProfile: 'medium',
            ownerRef: Value(currentCaptureOwnerRef()),
            currency: Value(code),
            createdAt: h.now,
            updatedAt: h.now,
          ),
        );
  }

  SavedMoneyChange money() => c.read(savedMoneyChangeProvider);

  Future<Map<String, double>> movements(DateTime day) async => {
    for (final t in await MoneyEntryRows(
      h.db,
    ).movements(currentCaptureOwnerRef(), from: _dayKey(day), to: _dayKey(day)))
      t.id: t.amount,
  };

  Future<int> readFile(
    DateTime day,
    List<double> amounts, {
    bool anyway = false,
  }) async {
    final service = c.read(importApplyServiceProvider);
    final plan = await service.planImport([
      for (final a in amounts)
        ImportRow(
          kind: ImportRowKind.financeExpense,
          date: day,
          sourceLine: 2,
          amount: a,
          note: 'row $a',
        ),
    ]);
    return (await service.apply(plan, includeDuplicates: anyway)).written;
  }

  Future<void> readStatement(DateTime day, String row, double amount) async {
    await FinanceImportRunStore(h.db, () {
      final o = FinanceOwner.capture();
      return (ref: o.ref, check: o.check);
    }).recordImportRun(
      currentCaptureOwnerRef(),
      batchId: 'b$row',
      rows: [
        ImportRunRow(
          row,
          FinanceTransaction(
            id: 'ignored',
            date: _dayKey(day),
            type: 'expense',
            amount: amount,
            category: 'other',
            note: 'statement $amount',
            createdAt: day.toUtc(),
            updatedAt: day.toUtc(),
          ),
        ),
      ],
    );
    // What the list does when a day is read.
    await FinanceImportMirror(
      c.read(financeRepoProvider),
      FinanceWriteRepositoryImpl(h.db),
    ).mirrorDay(day);
  }

  Future<void> tellChat(
    DateTime day,
    double amount,
    (String, String) money,
  ) async {
    final now = day.add(Duration(hours: 9, seconds: told++));
    final (code, word) = money;
    final cands = [
      for (final x in parseCaptureCandidates(
        'markete ${_said(amount)} $word verdim',
        now: now,
      ))
        x.canPersist ? x : x.confirm(now),
    ];
    final r = await c
        .read(captureCommitProvider)
        .commit(
          cands,
          day: day,
          ownerRef: currentCaptureOwnerRef(),
          currencyCode: code,
        );
    expect(r.outcomes, [CandidateWriteOutcome.written]);
  }

  Future<void> tellStory(
    DateTime day,
    double amount,
    (String, String) money,
  ) async {
    final kinds = StoryKinds.forTest([ExpenseKind()]);
    final owner = currentCaptureOwnerRef();
    final now = day.add(const Duration(hours: 21));
    final (code, word) = money;
    final item = proposeStory(
      StoryInput(
        inputId: 'in-${told++}',
        text: 'markete ${_said(amount)} $word verdim',
        ownerRef: owner,
        writtenAt: now,
        appLanguage: 'tr',
        profileCurrency: code,
      ),
      kinds.all,
      now: now,
    ).single;
    final saved = await h
        .commit(kinds)
        .choose(item, ownerRefNow: owner, now: now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    await c.read(financeStoryExpenseProvider).settlePending(owner);
  }

  Future<_Entry> add(
    _Way way,
    DateTime day,
    double amount,
    (String, String) money,
  ) async {
    final before = (await movements(day)).keys.toSet();
    switch (way) {
      case _Way.file:
        expect(await readFile(day, [amount], anyway: true), 1);
      case _Way.statement:
        await readStatement(day, 'r${told++}', amount);
      case _Way.chat:
        await tellChat(day, amount, money);
      case _Way.form:
        await c
            .read(financeEntryServiceProvider)
            .record(type: FinanceEntryType.expense, amount: amount, date: day);
      case _Way.story:
        await tellStory(day, amount, money);
    }
    final now = await movements(day);
    final id = now.keys.toSet().difference(before).single;
    expect(now[id], amount);
    return (way: way, id: id, amount: amount);
  }

  /// One day with [mix]: after every step both totals are the standing ones.
  Future<List<String>> walk(
    DateTime day,
    List<_Way> mix,
    List<double> amounts,
    (String, String) currency,
  ) async {
    final wrong = <String>[];
    final standing = <String, _Entry>{};
    Future<void> look(String step) async {
      final list = c.read(financeRepoProvider);
      await list.ensureBoxOpen();
      // The first reading of a day by its list runs beside.
      if (c.read(financeEntriesProvider(day).exist)) {
        await c.read(financeEntriesProvider(day).notifier).ready;
      }
      final listed = {
        for (final e in await list.entriesOn(day)) e.id: e.amount,
      };
      final cell = await store.session.repository.cellById(
        'spending:${currentCaptureOwnerRef()}:${_dayKey(day)}',
      );
      final spent = (cell?.data['value'] as num?)?.toDouble() ?? 0;
      final all = {for (final e in standing.values) e.id: e.amount};
      final due = standing.values
          .where((e) => e.way.counts)
          .fold<double>(0, (s, e) => s + e.amount);
      final owed = await FinanceBridgeJournal().follows(FinanceOwner.capture());
      final where = '${[for (final w in mix) w.name]} $amounts, $step';
      final moves = await movements(day);
      if (!mapEquals(moves, all)) {
        wrong.add('$where: movements ${moves.values}, due ${all.values}');
      }
      if (!mapEquals(listed, all)) {
        wrong.add('$where: list ${listed.values}, due ${all.values}');
      }
      if ((spent - due).abs() > 1e-6) {
        wrong.add('$where: spending $spent, due $due');
      }
      if (owed.isNotEmpty) wrong.add('$where: not followed');
    }

    final entries = <_Entry>[];
    for (final (i, way) in mix.indexed) {
      final e = await add(way, day, amounts[i], currency);
      entries.add(e);
      standing[e.id] = e;
      await look('added ${i + 1}');
    }
    Future<void> again() async {
      for (final (i, e) in entries.indexed) {
        if (e.way == _Way.file) {
          expect(await readFile(day, [e.amount]), 0);
        } else if (e.way == _Way.statement) {
          final row = FinanceImportRuns.parseTxId(e.id)!.$2;
          await readStatement(day, row, e.amount);
        }
        await look('file ${i + 1} read again');
      }
    }

    Future<Future<RecordChange> Function()> delete(_Entry e) async {
      final r = await money().delete(e.id, shown: e.amount);
      expect(r.change, RecordChange.done);
      standing.remove(e.id);
      return r.undo!;
    }

    // Each one alone: deleted, its file read again, brought back.
    for (final (i, e) in entries.indexed) {
      final undo = await delete(e);
      await look('deleted ${i + 1}');
      await again();
      expect(await undo(), RecordChange.done);
      standing[e.id] = e;
      await look('brought back ${i + 1}');
    }
    // All of them, one more file in between, and back in the same order.
    final undos = [for (final e in entries) await delete(e)];
    await look('all deleted');
    await again();
    final more = await add(_Way.file, day, 7, currency);
    standing[more.id] = more;
    await look('another file');
    for (final (i, e) in entries.indexed) {
      expect(await undos[i](), RecordChange.done);
      standing[e.id] = e;
      await look('back after another file ${i + 1}');
    }
    await delete(more);
    await look('the other file deleted');
    return wrong;
  }

  const lira = ('TRY', 'lira');
  final start = DateTime(2025, 1, 1);
  DateTime dayOf(int n) => DateTime(start.year, start.month, start.day + n);

  for (final (user, kind, amounts) in [
    (null, 'guest, equal amounts', [85.0, 85.0, 85.0]),
    ('user-a', 'account, different amounts', [85.1, 100.0, 40.25]),
  ]) {
    for (final first in _Way.values) {
      test('$kind: every mix of up to three, first a ${first.name}', () async {
        ScopeService.setCurrentUserId(user);
        await useCurrency(lira.$1);
        final wrong = <String>[];
        final mixes = _mixes(3).where((m) => m.first == first);
        for (final (n, mix) in mixes.indexed) {
          wrong.addAll(await walk(dayOf(n), mix, amounts, lira));
        }
        expect(wrong, isEmpty, reason: '${wrong.length} totals are wrong');
      }, timeout: const Timeout(Duration(minutes: 3)));
    }
  }

  for (final currency in [('USD', 'dolar'), ('EUR', 'euro'), ('JPY', 'yen')]) {
    test('profile in ${currency.$1}: every mix of two', () async {
      await useCurrency(currency.$1);
      final wrong = <String>[];
      for (final (n, mix) in _mixes(2).indexed) {
        wrong.addAll(await walk(dayOf(n), mix, [85, 100], currency));
      }
      expect(wrong, isEmpty, reason: '${wrong.length} totals are wrong');
    });
  }
}
