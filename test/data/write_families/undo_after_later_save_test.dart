// Guard: an undo takes back only what its own change wrote, and only while
// that change still stands. A value saved by hand after a change from chat
// survives the undo of the chat change, and the undo answers with a refusal
// (`interfered`). The source of a write (chat, hand) does not enter the
// undo; each change below is one journaled write of its kind. In-memory SQLite; synthetic values only.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/day_writes.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_043.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

const _a = 'synthetic-a';
const _day = '2026-12-24';
final _now = DateTime.utc(2026, 12, 24, 9);

late AppDatabase db;

Future<List<Map<String, Object?>>> _rows(String table) async => [
  for (final r
      in await db.customSelect('SELECT * FROM $table ORDER BY rowid').get())
    r.data,
];

Future<String> _lastJournalId() async =>
    (await db
                .customSelect(
                  'SELECT journal_id FROM write_journals '
                  'ORDER BY ts DESC, rowid DESC LIMIT 1',
                )
                .getSingle())
            .data['journal_id']!
        as String;

String _owner() => FinanceOwnerRefs.forScope(ScopeService.currentScope());

/// One planning kind: create, a change from chat, a later change by hand.
typedef _Plan = ({
  String table,
  Future<String> Function(FinancePlanningRepository r) create,
  Future<void> Function(FinancePlanningRepository r, String id) chat,
  Future<void> Function(FinancePlanningRepository r, String id) hand,
});

final _plans = <String, _Plan>{
  FinanceKinds.goal: (
    table: 'finance_goals',
    create: (r) => r.upsertGoal(name: 'g', targetAmount: 100),
    chat: (r, id) => r.upsertGoal(id: id, name: 'g', targetAmount: 300),
    hand: (r, id) =>
        r.upsertGoal(id: id, name: 'g', targetAmount: 300, currentAmount: 120),
  ),
  FinanceKinds.budget: (
    table: 'finance_budgets',
    create: (r) => r.upsertBudget(category: 'food', monthlyLimit: 100),
    chat: (r, id) =>
        r.upsertBudget(id: id, category: 'food', monthlyLimit: 200),
    hand: (r, id) =>
        r.upsertBudget(id: id, category: 'food', monthlyLimit: 250),
  ),
  FinanceKinds.subscription: (
    table: 'subscriptions',
    create: (r) => r.upsertSubscription(title: 's', amount: 9),
    chat: (r, id) => r.upsertSubscription(id: id, title: 's', amount: 12),
    hand: (r, id) => r.upsertSubscription(id: id, title: 's2', amount: 12),
  ),
  FinanceKinds.asset: (
    table: 'assets',
    create: (r) => r.upsertAsset(assetName: 'a', assetType: 'cash'),
    chat: (r, id) => r.upsertAsset(id: id, assetName: 'b', assetType: 'cash'),
    hand: (r, id) => r.upsertAsset(id: id, assetName: 'c', assetType: 'cash'),
  ),
};

FinanceTransaction _tx(double amount) => FinanceTransaction(
  id: 't1',
  date: '2026-12-01',
  type: 'expense',
  amount: amount,
  category: 'food',
  note: 'n',
  createdAt: DateTime.utc(2026, 12, 1),
  updatedAt: DateTime.utc(2026, 12, 1),
);

HealthDailyLogsCompanion _health(HealthDailyLogData? s, int water) =>
    HealthDailyLogsCompanion.insert(
      id: s?.id ?? 'h-1',
      date: _day,
      caloriesConsumed: 0,
      protein: 0,
      carbs: 0,
      fats: 0,
      waterMl: water,
      sleepHours: 0,
      workoutCompleted: false,
      cardioMinutes: 0,
      stretchCompleted: false,
      createdAt: s?.createdAt ?? _now,
      updatedAt: _now,
    );

/// A owns the rows without an owner column (the day status) on this device.
DayWrites _w() => DayWrites(db, ownsBare: (scope) => scope == _a);

void main() {
  late DriftJournaledWriter gate;

  setUp(() {
    AccountSwitchBarrier.debugReset();
    ScopeService.setCurrentUserId(_a);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    gate = DriftJournaledWriter(db, families: writeFamilies(db));
    JournaledWriters.current = gate;
  });
  tearDown(() async {
    JournaledWriters.current = null;
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  /// [chat] then [hand], each journaled; the undo of [chat] is refused and
  /// leaves [table] as [hand] left it; undo of [hand] then of [chat] (newest
  /// first) both go through and restore the state before [chat].
  Future<void> expectGuard(
    String table,
    Future<void> Function() chat,
    Future<void> Function() hand,
  ) async {
    final beforeChat = await _rows(table);
    await chat();
    final chatId = await _lastJournalId();
    await hand();
    final handId = await _lastJournalId();
    expect(handId, isNot(chatId));
    final afterHand = await _rows(table);
    expect(afterHand, isNot(beforeChat));

    final refused = await gate.undo(chatId, ownerRef: _owner());
    expect(refused.status, UndoStatus.interfered);
    expect(await _rows(table), afterHand, reason: 'the later value stays');

    expect(
      (await gate.undo(handId, ownerRef: _owner())).status,
      UndoStatus.undone,
    );
    expect(
      (await gate.undo(chatId, ownerRef: _owner())).status,
      UndoStatus.undone,
    );
    expect(await _rows(table), beforeChat);
  }

  group('finance planning: a later hand save survives the undo of a chat '
      'change', () {
    for (final MapEntry(key: kind, value: p) in _plans.entries) {
      test(kind, () async {
        final r = FinancePlanningRepository(db);
        final id = await p.create(r);
        await expectGuard(p.table, () => p.chat(r, id), () => p.hand(r, id));
      });
    }

    test('the saved current amount of a goal is the value after the refused '
        'undo', () async {
      final r = FinancePlanningRepository(db);
      final id = await r.upsertGoal(name: 'g', targetAmount: 100);
      await r.upsertGoal(id: id, name: 'g', targetAmount: 300);
      final chatId = await _lastJournalId();
      await r.upsertGoal(
        id: id,
        name: 'g',
        targetAmount: 300,
        currentAmount: 120,
      );
      expect(
        (await gate.undo(chatId, ownerRef: _owner())).status,
        UndoStatus.interfered,
      );
      final goal = (await r.getGoals()).single;
      expect(goal.currentAmount, 120);
      expect(goal.targetAmount, 300);
    });

    test(
      'undo of a create after a hand change does not remove the row',
      () async {
        final r = FinancePlanningRepository(db);
        final id = await r.upsertGoal(name: 'g', targetAmount: 100);
        final createId = await _lastJournalId();
        await r.upsertGoal(
          id: id,
          name: 'g',
          targetAmount: 100,
          currentAmount: 5,
        );
        expect(
          (await gate.undo(createId, ownerRef: _owner())).status,
          UndoStatus.interfered,
        );
        expect((await r.getGoals()).single.currentAmount, 5);
      },
    );
  });

  test('a money movement changed by hand after a chat change', () async {
    final w = FinanceWriteRepositoryImpl(db);
    await w.insertTransaction(_tx(5));
    await expectGuard(
      'finance_transactions',
      () => w.insertTransaction(_tx(7)),
      () => w.insertTransaction(_tx(9)),
    );
  });

  group('the day kinds of L2-044', () {
    final o = OwnerAtWrite(_a);

    test('alignment', () async {
      final w = _w();
      await w.upsertAlignment(o, _day, 10, _now);
      await expectGuard(
        'daily_alignment_logs',
        () =>
            w.upsertAlignment(o, _day, 60, _now.add(const Duration(hours: 1))),
        () =>
            w.upsertAlignment(o, _day, 80, _now.add(const Duration(hours: 2))),
      );
    });

    test('closure', () async {
      final w = _w();
      await w.closeDay(o, _day, false, _now);
      await expectGuard(
        'daily_status',
        () => w.closeDay(o, _day, true, _now.add(const Duration(hours: 1))),
        () => w.closeDay(o, _day, false, _now.add(const Duration(hours: 2))),
      );
    });

    test('health row of the day', () async {
      final w = _w();
      await w.upsertHealthDay(o, _day, (s) => _health(s, 100));
      await expectGuard(
        'health_daily_logs',
        () => w.upsertHealthDay(o, _day, (s) => _health(s, 200)),
        () => w.upsertHealthDay(o, _day, (s) => _health(s, 300)),
      );
    });

    test(
      'day summary: a later row written after the undo target is kept',
      () async {
        final w = _w();
        await w.ensureDailyEntry(o, _day, _now, health: true);
        final createId = await _lastJournalId();
        await db.customStatement(
          "UPDATE daily_entries SET has_life_entry = 1 WHERE date = '$_day'",
        );
        final after = await _rows('daily_entries');
        expect(
          (await gate.undo(createId, ownerRef: _owner())).status,
          UndoStatus.interfered,
        );
        expect(await _rows('daily_entries'), after);
      },
    );
  });
}
