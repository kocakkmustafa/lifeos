import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/storage/owned_records_provider.dart';
import 'package:lifeos/data/repositories/record_choice_service.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/finance_planning_writes.dart';
import 'package:lifeos/data/write_families/families_043.dart' show FinanceKinds;
import 'package:lifeos/domain/finance/finance_category.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';
import 'package:lifeos/domain/compute/finance_reflection.dart';
import 'package:lifeos/features/finance/data/finance_prefs_store.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/providers/finance_owner_providers.dart';

/// Real on-device persistence + reads for finance **budgets** and **savings
/// goals** (Drift, schema v15). Budget LIMITS and goals are stored; budget
/// ACTUALS are computed from real [FinanceTransactions]. Deletes are soft
/// (`deletedAt`) — raw user data is never hard-deleted (architecture
/// invariant #2).
///
/// A/1 owner isolation: every read filters on the captured finance owner
/// before ordering or folding; a create stamps that owner; an edit, advance or
/// delete of an existing ID only touches a row of the same owner. Unclaimed
/// legacy rows and other owners' rows are invisible and immutable here. A
/// denied edit throws [FinanceOwnerMutationDenied]; a delete of a missing,
/// foreign or unclaimed ID is the same silent no-op.
class FinancePlanningRepository {
  FinancePlanningRepository(this._db) : _writes = FinancePlanningWrites(_db);

  final AppDatabase _db;
  final FinancePlanningWrites _writes;
  final _uuid = const Uuid();

  Future<List<T>> _ownedRead<T>(
    Future<List<T>> Function(String ownerRef) query,
  ) async {
    final owner = FinanceOwner.tryCapture();
    if (owner == null) return const [];
    final rows = await query(owner.ref);
    owner.check();
    return rows;
  }

  /// Creates with a fresh ID, or edits [id] only if this owner holds it.
  /// Returns the row ID. A caller-chosen ID never creates a row.
  ///
  /// L2-043: the Drift write and its journal row run in one transaction
  /// behind the write gate ([FinancePlanningWrites]).
  Future<String> _createOrEditOwned<T extends Table, D>(
    String kind,
    TableInfo<T, D> table,
    String? id,
    Insertable<D> Function(String id, String ownerRef) build,
  ) async {
    final owner = FinanceOwner.capture();
    final ownerRef = owner.ref;
    if (id == null) {
      final newId = _uuid.v4();
      await _writes.create(
        kind,
        table,
        newId,
        ownerRef,
        build(newId, ownerRef),
        check: owner.check,
      );
      owner.check();
      return newId;
    }
    // Only this owner's ACTIVE row; deleted/foreign/unclaimed/missing => no.
    final updated = await _writes.editActive(
      kind,
      table,
      id,
      ownerRef,
      build(id, ownerRef),
      check: owner.check,
    );
    owner.check();
    if (!updated) throw const FinanceOwnerMutationDenied();
    return id;
  }

  Future<void> _softDeleteOwned<T extends Table, D>(
    String kind,
    TableInfo<T, D> table,
    String id,
    Insertable<D> tombstone,
  ) async {
    final owner = FinanceOwner.capture();
    await _writes.softDelete(
      kind,
      table,
      id,
      owner.ref,
      tombstone,
      check: owner.check,
    );
    owner.check();
  }

  static void _requireFinite(double value, String name) {
    if (!value.isFinite) {
      throw ArgumentError.value(value, name, 'Value must be finite.');
    }
  }

  // ── Budgets ──────────────────────────────────────────────
  Future<List<FinanceBudgetData>> getBudgets() => _ownedRead((owner) async {
    // L2-229: an owner whose rows are records is read from there.
    final records = SingleStoreRows(_db, _db.financeBudgets);
    if (await records.holds(owner)) {
      return records.active(owner, by: 'category');
    }
    return (_db.select(_db.financeBudgets)
          ..where((t) => t.ownerRef.equals(owner))
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.category)]))
        .get();
  });

  Future<String> upsertBudget({
    String? id,
    required String category,
    required double monthlyLimit,
    String currency = 'USD',
  }) async {
    _requireFinite(monthlyLimit, 'monthlyLimit');
    final now = DateTime.now().toUtc();
    return _createOrEditOwned(
      FinanceKinds.budget,
      _db.financeBudgets,
      id,
      (rowId, owner) => FinanceBudgetsCompanion(
        id: Value(rowId),
        ownerRef: Value(owner),
        category: Value(category),
        monthlyLimit: Value(monthlyLimit),
        currency: Value(currency),
        // An edit keeps the row's original createdAt.
        createdAt: id == null ? Value(now) : const Value.absent(),
        updatedAt: Value(now),
      ),
    );
  }

  /// v2 L4.4 — verilen (kategori, limit) hedeflerini kurar; aynı adlı satır
  /// varsa limitini GÜNCELLER (çoğaltmaz). 50/30/20 uygula-akışı kullanır.
  Future<void> applyBudgetTargets(List<(String, double)> targets) async {
    // Snapshot and validate every limit before the first DB read or write.
    // Later caller mutation must not bypass preflight after getBudgets awaits.
    final validatedTargets = List<(String, double)>.unmodifiable(targets);
    for (var i = 0; i < validatedTargets.length; i++) {
      _requireFinite(validatedTargets[i].$2, 'targets[$i].monthlyLimit');
    }
    final existing = await getBudgets();
    for (final (cat, limit) in validatedTargets) {
      FinanceBudgetData? match;
      for (final b in existing) {
        if (b.category == cat) {
          match = b;
          break;
        }
      }
      await upsertBudget(
        id: match?.id,
        category: cat,
        monthlyLimit: limit,
        currency: match?.currency ?? 'USD',
      );
    }
  }

  Future<void> deleteBudget(String id) => _softDeleteOwned(
    FinanceKinds.budget,
    _db.financeBudgets,
    id,
    FinanceBudgetsCompanion(deletedAt: Value(DateTime.now().toUtc())),
  );

  // ── Goals ────────────────────────────────────────────────
  Future<List<FinanceGoalData>> getGoals() => _ownedRead((owner) async {
    final records = SingleStoreRows(_db, _db.financeGoals);
    if (await records.holds(owner)) return records.active(owner);
    return (_db.select(_db.financeGoals)
          ..where((t) => t.ownerRef.equals(owner))
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
        .get();
  });

  Future<String> upsertGoal({
    String? id,
    required String name,
    required double targetAmount,
    double currentAmount = 0,
    double monthlyContribution = 0,
    String? targetDate,
    String currency = 'USD',
  }) async {
    _requireFinite(targetAmount, 'targetAmount');
    _requireFinite(currentAmount, 'currentAmount');
    _requireFinite(monthlyContribution, 'monthlyContribution');
    final now = DateTime.now().toUtc();
    return _createOrEditOwned(
      FinanceKinds.goal,
      _db.financeGoals,
      id,
      (rowId, owner) => FinanceGoalsCompanion(
        id: Value(rowId),
        ownerRef: Value(owner),
        name: Value(name),
        targetAmount: Value(targetAmount),
        currentAmount: Value(currentAmount),
        monthlyContribution: Value(monthlyContribution),
        targetDate: Value(targetDate),
        currency: Value(currency),
        createdAt: id == null ? Value(now) : const Value.absent(),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> deleteGoal(String id) => _softDeleteOwned(
    FinanceKinds.goal,
    _db.financeGoals,
    id,
    FinanceGoalsCompanion(deletedAt: Value(DateTime.now().toUtc())),
  );

  // ── Assets (portfolio holdings) ──────────────────────────
  Future<List<AssetData>> getAssets() => _ownedRead((owner) async {
    final records = SingleStoreRows(_db, _db.assets);
    if (await records.holds(owner)) {
      return records.active(owner, by: 'asset_name');
    }
    return (_db.select(_db.assets)
          ..where((t) => t.ownerRef.equals(owner))
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.assetName)]))
        .get();
  });

  Future<String> upsertAsset({
    String? id,
    required String assetName,
    required String assetType,
    double quantity = 0,
    double avgPrice = 0,
    double? currentValueOverride,
  }) async {
    _requireFinite(quantity, 'quantity');
    _requireFinite(avgPrice, 'avgPrice');
    if (currentValueOverride != null) {
      _requireFinite(currentValueOverride, 'currentValueOverride');
    }
    final now = DateTime.now().toUtc();
    return _createOrEditOwned(
      FinanceKinds.asset,
      _db.assets,
      id,
      (rowId, owner) => AssetsCompanion(
        id: Value(rowId),
        ownerRef: Value(owner),
        assetName: Value(assetName),
        assetType: Value(assetType),
        quantity: Value(quantity),
        avgPrice: Value(avgPrice),
        currentValueOverride: Value(currentValueOverride),
        createdAt: id == null ? Value(now) : const Value.absent(),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> deleteAsset(String id) => _softDeleteOwned(
    FinanceKinds.asset,
    _db.assets,
    id,
    AssetsCompanion(deletedAt: Value(DateTime.now().toUtc())),
  );

  // ── Subscriptions (recurring fixed expenses) ─────────────
  Future<List<SubscriptionData>> getSubscriptions() => _ownedRead((
    owner,
  ) async {
    final records = SingleStoreRows(_db, _db.subscriptions);
    if (await records.holds(owner)) return records.active(owner, by: 'title');
    return (_db.select(_db.subscriptions)
          ..where((t) => t.ownerRef.equals(owner))
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.title)]))
        .get();
  });

  Future<String> upsertSubscription({
    String? id,
    required String title,
    required double amount,
    String period = 'monthly',
    String category = 'diğer',
    String? nextChargeDate,
    String currency = 'USD',
    String kind = 'subscription',
    String txType = 'expense',
  }) async {
    _requireFinite(amount, 'amount');
    final now = DateTime.now().toUtc();
    return _createOrEditOwned(
      FinanceKinds.subscription,
      _db.subscriptions,
      id,
      (rowId, owner) => SubscriptionsCompanion(
        id: Value(rowId),
        ownerRef: Value(owner),
        title: Value(title),
        amount: Value(amount),
        period: Value(period),
        category: Value(category),
        nextChargeDate: Value(nextChargeDate),
        currency: Value(currency),
        kind: Value(kind),
        txType: Value(txType),
        createdAt: id == null ? Value(now) : const Value.absent(),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> deleteSubscription(String id) => _softDeleteOwned(
    FinanceKinds.subscription,
    _db.subscriptions,
    id,
    SubscriptionsCompanion(deletedAt: Value(DateTime.now().toUtc())),
  );

  /// v2 L4.1 — vadesi gelmiş tekrarlayanlar (nextChargeDate <= bugün).
  /// Tarihi olmayan satırlar envanter kaydıdır, vade akışına girmez.
  Future<List<SubscriptionData>> getDueSubscriptions(String todayIso) =>
      _ownedRead((owner) async {
        final records = SingleStoreRows(_db, _db.subscriptions);
        if (await records.holds(owner)) {
          return [
            for (final s in await records.active(owner, by: 'next_charge_date'))
              if (s.nextChargeDate case final due?
                  when due.compareTo(todayIso) <= 0)
                s,
          ];
        }
        return (_db.select(_db.subscriptions)
              ..where(
                (t) =>
                    t.ownerRef.equals(owner) &
                    t.deletedAt.isNull() &
                    t.nextChargeDate.isNotNull() &
                    t.nextChargeDate.isSmallerOrEqualValue(todayIso),
              )
              ..orderBy([(t) => OrderingTerm(expression: t.nextChargeDate)]))
            .get();
      });

  /// This owner's active finance profile currency, or null.
  Future<String?> profileCurrency() async {
    final rows = await _ownedRead(
      (owner) =>
          (_db.select(_db.financeProfiles)
                ..where((t) => t.ownerRef.equals(owner))
                ..where((t) => t.deletedAt.isNull())
                ..limit(1))
              .get(),
    );
    return rows.isEmpty ? null : rows.single.currency;
  }

  /// Earliest future-or-past due date of this owner's recurring items, for
  /// the scheduled reminder. Null without a ready owner or without dates.
  Future<String?> earliestDueDate() async {
    final rows = [
      for (final s in await getSubscriptions())
        if (s.nextChargeDate != null) s,
    ];
    DateTime? earliest;
    String? earliestIso;
    for (final s in rows) {
      final d = DateTime.tryParse(s.nextChargeDate!);
      if (d == null) continue;
      if (earliest == null || d.isBefore(earliest)) {
        earliest = d;
        earliestIso = s.nextChargeDate;
      }
    }
    return earliestIso;
  }

  /// v2 L4.1 — vadeyi ileri sarar (onay/atlama sonrası). createdAt'e
  /// dokunmaz (upsert'in insertOrReplace'i meta'yı ezerdi).
  Future<void> advanceSubscription(String id, String nextChargeDate) async {
    final owner = FinanceOwner.capture();
    final updated = await _writes.editActive(
      FinanceKinds.subscription,
      _db.subscriptions,
      id,
      owner.ref,
      SubscriptionsCompanion(
        nextChargeDate: Value(nextChargeDate),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
      check: owner.check,
    );
    owner.check();
    if (!updated) throw const FinanceOwnerMutationDenied();
  }

  // ── Transactions (real, for the hub timeline) ────────────
  Future<List<FinanceTransactionData>> getTransactionsForDate(String date) =>
      _ownedRead(
        (owner) =>
            (_db.select(_db.financeTransactions)
                  ..where((t) => t.ownerRef.equals(owner))
                  ..where((t) => t.deletedAt.isNull())
                  ..where((t) => t.date.equals(date))
                  ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
                .get(),
      );

  // ── Actuals (computed from real transactions) ────────────
  /// Sum of `expense` transactions grouped by category for [yearMonth]
  /// ('yyyy-MM'). Reads the Drift transaction store (written by the AI journal
  /// + finance entry). Note: legacy Hive-only entries are not yet unified here.
  Future<Map<String, double>> monthlyCategoryActuals(String yearMonth) async {
    final rows = await _ownedRead(
      (owner) =>
          (_db.select(_db.financeTransactions)
                ..where((t) => t.ownerRef.equals(owner))
                ..where((t) => t.deletedAt.isNull())
                ..where((t) => t.date.like('$yearMonth-%'))
                ..where((t) => t.type.equals('expense')))
              .get(),
    );
    final out = <String, double>{};
    for (final r in rows) {
      out[r.category] = (out[r.category] ?? 0) + r.amount;
    }
    return out;
  }

  /// v2 L4.4 — ayın toplam GELİRİ ('income' işlemleri). Zero-based/50-30-20
  /// hesapları bunun üstüne kurulur; 0 ise UI dürüstçe "gelir kaydı yok" der,
  /// varsayım uydurulmaz.
  Future<double> monthlyIncomeTotal(String yearMonth) async {
    final rows = await _ownedRead(
      (owner) =>
          (_db.select(_db.financeTransactions)
                ..where((t) => t.ownerRef.equals(owner))
                ..where((t) => t.deletedAt.isNull())
                ..where((t) => t.date.like('$yearMonth-%'))
                ..where((t) => t.type.equals('income')))
              .get(),
    );
    return rows.fold<double>(0, (s, r) => s + r.amount);
  }

  /// v2 L4.5 — tarih aralığında ('yyyy-MM-dd', her iki uç dahil) kategori
  /// bazlı harcama toplamları (haftalık yansıma kartının veri-kanıtı).
  Future<Map<String, double>> expenseTotalsBetween(
    String fromIso,
    String toIso,
  ) async {
    final rows = await _ownedRead(
      (owner) =>
          (_db.select(_db.financeTransactions)
                ..where((t) => t.ownerRef.equals(owner))
                ..where((t) => t.deletedAt.isNull())
                ..where((t) => t.date.isBetweenValues(fromIso, toIso))
                ..where((t) => t.type.equals('expense')))
              .get(),
    );
    final out = <String, double>{};
    for (final r in rows) {
      out[r.category] = (out[r.category] ?? 0) + r.amount;
    }
    return out;
  }
}

final financePlanningRepoProvider = Provider<FinancePlanningRepository>((ref) {
  // New finance owner (account/guest switch, A -> B -> A, wipe) => every
  // dependent view recomputes; an old owner's values are never reused.
  ref.watch(financeOwnerEpochProvider);
  // Another phone's rows came, or a choice was settled.
  ref.watch(ownedRecordsProvider);
  return FinancePlanningRepository(ref.watch(appDatabaseProvider));
});

/// A budget row with the stored monthly limit and the computed month-to-date
/// actual spend for its category.
class BudgetRow {
  const BudgetRow({
    required this.id,
    required this.category,
    required this.limit,
    required this.actual,
    required this.currency,
    this.counted = true,
  });

  final String id;

  /// False: its values wait for a choice and there was no common one, so no
  /// total holds it (L2-230). The same in the views below.
  final bool counted;
  final String category;
  final double limit;
  final double actual;
  final String currency;

  double get ratio => limit <= 0 ? 0 : (actual / limit);
  double get remaining => limit - actual;
}

final budgetsProvider = FutureProvider.autoDispose<List<BudgetRow>>((
  ref,
) async {
  ref.watch(appDayProvider);
  final repo = ref.watch(financePlanningRepoProvider);
  final budgets = await repo.getBudgets();
  final now = DateTime.now();
  final ym =
      '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';
  final actuals = foldUntoldCategories(await repo.monthlyCategoryActuals(ym));
  final open = await leftOutOf(ref, 'finance_budget');
  return budgets
      .map(
        (b) => BudgetRow(
          id: b.id,
          category: b.category,
          limit: b.monthlyLimit,
          actual: actuals[financeCategoryKey(b.category)] ?? 0,
          currency: b.currency,
          counted: !open.contains(b.id),
        ),
      )
      .toList();
});

// ── View-models ──────────────────────────────────────────
// Presentation-facing types so screens never import the Drift data layer
// (architecture invariant: presentation must not depend on lib/data/).

/// Value of a single asset: explicit override, else quantity × avg price.
double assetValueOf(AssetData a) =>
    a.currentValueOverride ?? (a.quantity * a.avgPrice);

class AssetView {
  const AssetView({
    required this.id,
    required this.assetName,
    required this.assetType,
    required this.value,
    this.counted = true,
  });
  final String id;
  final bool counted;
  final String assetName;
  final String assetType;
  final double value;
}

class GoalView {
  const GoalView({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    required this.monthlyContribution,
    required this.currency,
    this.targetDate,
    this.counted = true,
  });
  final String id;
  final bool counted;

  /// Told in a story, with its currency; the form of older versions stored
  /// dollars for every goal without asking.
  bool get currencyTold => id.startsWith('finance_goal:');
  final String name;
  final double targetAmount;
  final double currentAmount;
  final double monthlyContribution;
  final String currency;
  final String? targetDate;
}

class SubscriptionView {
  const SubscriptionView({
    required this.id,
    required this.title,
    required this.amount,
    required this.period,
    required this.category,
    required this.currency,
    this.nextChargeDate,
    this.kind = 'subscription',
    this.txType = 'expense',
    this.counted = true,
  });
  final String id;
  final bool counted;
  final String title;
  final double amount;
  final String period;
  final String category;
  final String currency;
  final String? nextChargeDate;

  /// v2 L4.1: subscription | bill | rent | salary.
  final String kind;

  /// v2 L4.1: expense | income.
  final String txType;

  /// Yaklaşık aylık eşdeğer (etikette "≈" ile gösterilmeli).
  double get monthly => switch (period) {
    'daily' => amount * 30,
    'weekly' => amount * 4.33,
    'biweekly' => amount * 2.17,
    'quarterly' => amount / 3,
    'yearly' => amount / 12,
    _ => amount,
  };
}

final goalsProvider = FutureProvider.autoDispose<List<GoalView>>((ref) async {
  final goals = await ref.watch(financePlanningRepoProvider).getGoals();
  final open = await leftOutOf(ref, 'finance_goal');
  return goals
      .map(
        (g) => GoalView(
          id: g.id,
          name: g.name,
          targetAmount: g.targetAmount,
          currentAmount: g.currentAmount,
          monthlyContribution: g.monthlyContribution,
          currency: g.currency,
          targetDate: g.targetDate,
          counted: !open.contains(g.id),
        ),
      )
      .toList();
});

final assetsProvider = FutureProvider.autoDispose<List<AssetView>>((ref) async {
  final assets = await ref.watch(financePlanningRepoProvider).getAssets();
  final open = await leftOutOf(ref, 'finance_holding');
  return assets
      .map(
        (a) => AssetView(
          id: a.id,
          assetName: a.assetName,
          assetType: a.assetType,
          value: assetValueOf(a),
          counted: !open.contains(a.id),
        ),
      )
      .toList();
});

final subscriptionsProvider =
    FutureProvider.autoDispose<List<SubscriptionView>>((ref) async {
      final subs = await ref
          .watch(financePlanningRepoProvider)
          .getSubscriptions();
      final open = await leftOutOf(ref, 'recurring_payment');
      return subs
          .map(
            (s) => SubscriptionView(
              id: s.id,
              title: s.title,
              amount: s.amount,
              period: s.period,
              category: s.category,
              currency: s.currency,
              nextChargeDate: s.nextChargeDate,
              kind: s.kind,
              txType: s.txType,
              counted: !open.contains(s.id),
            ),
          )
          .toList();
    });

/// v2 L4.1 — bugünü (dahil) geçmiş vadeli tekrarlayanlar. Hub'daki
/// "bekleyen onaylar" kartı bunu okur; SESSİZ otomatik kayıt YOKTUR —
/// her satır kullanıcının tek-dokunuş Onayla/Atla kararını bekler.
final dueSubscriptionsProvider =
    FutureProvider.autoDispose<List<SubscriptionView>>((ref) async {
      ref.watch(appDayProvider);
      final now = DateTime.now();
      final today =
          '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final subs = await ref
          .watch(financePlanningRepoProvider)
          .getDueSubscriptions(today);
      // Its amount waits for a choice: first that, then the payment.
      final open = await leftOutOf(ref, 'recurring_payment');
      return subs
          .where((s) => !open.contains(s.id))
          .map(
            (s) => SubscriptionView(
              id: s.id,
              title: s.title,
              amount: s.amount,
              period: s.period,
              category: s.category,
              currency: s.currency,
              nextChargeDate: s.nextChargeDate,
              kind: s.kind,
              txType: s.txType,
            ),
          )
          .toList();
    });

/// Actual profile currency identity for explicit quick-capture validation.
/// The default matches the existing symbol provider's no-profile USD policy.
final currencyCodeProvider = FutureProvider.autoDispose<String>((ref) async {
  final currency = await ref
      .watch(financePlanningRepoProvider)
      .profileCurrency();
  return currency ?? 'USD';
});

/// The user's currency symbol (from their finance profile; defaults to $).
final currencySymbolProvider = FutureProvider.autoDispose<String>((ref) async {
  final currency = await ref
      .watch(financePlanningRepoProvider)
      .profileCurrency();
  return CurrencyService.symbol(currency ?? 'USD');
});

/// Net worth = sum of all (non-deleted) asset values.
final netWorthProvider = FutureProvider.autoDispose<double>((ref) async {
  final assets = await ref.watch(financePlanningRepoProvider).getAssets();
  final open = await leftOutOf(ref, 'finance_holding');
  return assets
      .where((a) => !open.contains(a.id))
      .fold<double>(0, (s, a) => s + assetValueOf(a));
});

/// v2 L4.4 — bütçe metodolojisi seçimi (finance_prefs, cihaz-içi).
final budgetMethodologyProvider = FutureProvider.autoDispose<String>((ref) {
  ref.watch(financeOwnerEpochProvider);
  return readBudgetMethodology();
});

/// v2 L4.4 — bu ayın gerçek gelir toplamı ('income' işlemleri).
final monthlyIncomeProvider = FutureProvider.autoDispose<double>((ref) async {
  ref.watch(appDayProvider);
  final now = DateTime.now();
  final ym =
      '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';
  return ref.watch(financePlanningRepoProvider).monthlyIncomeTotal(ym);
});

/// v2 L4.5 — haftalık kakeibo-yansıma kartının verisi: bu haftanın (Pzt→bugün)
/// gerçek harcama toplamı + en büyük kategori + "bu hafta yazıldı" bayrağı.
class WeeklyReflectionData {
  const WeeklyReflectionData({
    required this.total,
    required this.topCategory,
    required this.done,
  });
  final double total;
  final String? topCategory;
  final bool done;
}

final weeklyReflectionProvider = FutureProvider.autoDispose<WeeklyReflectionData>((
  ref,
) async {
  ref.watch(appDayProvider);
  final now = DateTime.now();
  String iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  final totals = await ref
      .watch(financePlanningRepoProvider)
      .expenseTotalsBetween(iso(weekStartOf(now)), iso(now));
  final total = totals.values.fold<double>(0, (s, v) => s + v);
  String? top;
  double best = 0;
  foldUntoldCategories(totals).forEach((k, v) {
    if (v > best) {
      best = v;
      top = k;
    }
  });
  final done = await isReflectionDone(weekKeyOf(now));
  return WeeklyReflectionData(total: total, topCategory: top, done: done);
});

/// Today's real transactions (Drift) for the finance hub timeline.
final todayTransactionsProvider =
    FutureProvider.autoDispose<List<FinanceTransactionData>>((ref) async {
      ref.watch(appDayProvider);
      final now = DateTime.now();
      final date =
          '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      return ref
          .watch(financePlanningRepoProvider)
          .getTransactionsForDate(date);
    });
