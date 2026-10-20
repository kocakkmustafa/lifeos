import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';
import 'package:lifeos/domain/compute/finance_reflection.dart';
import 'package:lifeos/features/finance/data/finance_prefs_store.dart';

/// Real on-device persistence + reads for finance **budgets** and **savings
/// goals** (Drift, schema v15). Budget LIMITS and goals are stored; budget
/// ACTUALS are computed from real [FinanceTransactions]. Deletes are soft
/// (`deletedAt`) — raw user data is never hard-deleted (architecture
/// invariant #2).
class FinancePlanningRepository {
  FinancePlanningRepository(this._db);

  final AppDatabase _db;
  final _uuid = const Uuid();

  static void _requireFinite(double value, String name) {
    if (!value.isFinite) {
      throw ArgumentError.value(value, name, 'Value must be finite.');
    }
  }

  // ── Budgets ──────────────────────────────────────────────
  Future<List<FinanceBudgetData>> getBudgets() {
    return (_db.select(_db.financeBudgets)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.category)]))
        .get();
  }

  Future<void> upsertBudget({
    String? id,
    required String category,
    required double monthlyLimit,
    String currency = 'USD',
  }) async {
    _requireFinite(monthlyLimit, 'monthlyLimit');
    final now = DateTime.now().toUtc();
    await _db
        .into(_db.financeBudgets)
        .insert(
          FinanceBudgetsCompanion.insert(
            id: id ?? _uuid.v4(),
            category: category,
            monthlyLimit: monthlyLimit,
            currency: Value(currency),
            createdAt: now,
            updatedAt: now,
          ),
          mode: InsertMode.insertOrReplace,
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

  Future<void> deleteBudget(String id) async {
    await (_db.update(_db.financeBudgets)..where((t) => t.id.equals(id))).write(
      FinanceBudgetsCompanion(deletedAt: Value(DateTime.now().toUtc())),
    );
  }

  // ── Goals ────────────────────────────────────────────────
  Future<List<FinanceGoalData>> getGoals() {
    return (_db.select(_db.financeGoals)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
        .get();
  }

  Future<void> upsertGoal({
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
    await _db
        .into(_db.financeGoals)
        .insert(
          FinanceGoalsCompanion.insert(
            id: id ?? _uuid.v4(),
            name: name,
            targetAmount: targetAmount,
            currentAmount: Value(currentAmount),
            monthlyContribution: Value(monthlyContribution),
            targetDate: Value(targetDate),
            currency: Value(currency),
            createdAt: now,
            updatedAt: now,
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> deleteGoal(String id) async {
    await (_db.update(_db.financeGoals)..where((t) => t.id.equals(id))).write(
      FinanceGoalsCompanion(deletedAt: Value(DateTime.now().toUtc())),
    );
  }

  // ── Assets (portfolio holdings) ──────────────────────────
  Future<List<AssetData>> getAssets() {
    return (_db.select(_db.assets)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.assetName)]))
        .get();
  }

  Future<void> upsertAsset({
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
    await _db
        .into(_db.assets)
        .insert(
          AssetsCompanion.insert(
            id: id ?? _uuid.v4(),
            assetName: assetName,
            assetType: assetType,
            quantity: Value(quantity),
            avgPrice: Value(avgPrice),
            currentValueOverride: Value(currentValueOverride),
            createdAt: now,
            updatedAt: now,
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> deleteAsset(String id) async {
    await (_db.update(_db.assets)..where((t) => t.id.equals(id))).write(
      AssetsCompanion(deletedAt: Value(DateTime.now().toUtc())),
    );
  }

  // ── Subscriptions (recurring fixed expenses) ─────────────
  Future<List<SubscriptionData>> getSubscriptions() {
    return (_db.select(_db.subscriptions)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.title)]))
        .get();
  }

  Future<void> upsertSubscription({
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
    await _db
        .into(_db.subscriptions)
        .insert(
          SubscriptionsCompanion.insert(
            id: id ?? _uuid.v4(),
            title: title,
            amount: amount,
            period: Value(period),
            category: Value(category),
            nextChargeDate: Value(nextChargeDate),
            currency: Value(currency),
            kind: Value(kind),
            txType: Value(txType),
            createdAt: now,
            updatedAt: now,
          ),
          mode: InsertMode.insertOrReplace,
        );
  }

  Future<void> deleteSubscription(String id) async {
    await (_db.update(_db.subscriptions)..where((t) => t.id.equals(id))).write(
      SubscriptionsCompanion(deletedAt: Value(DateTime.now().toUtc())),
    );
  }

  /// v2 L4.1 — vadesi gelmiş tekrarlayanlar (nextChargeDate <= bugün).
  /// Tarihi olmayan satırlar envanter kaydıdır, vade akışına girmez.
  Future<List<SubscriptionData>> getDueSubscriptions(String todayIso) {
    return (_db.select(_db.subscriptions)
          ..where(
            (t) =>
                t.deletedAt.isNull() &
                t.nextChargeDate.isNotNull() &
                t.nextChargeDate.isSmallerOrEqualValue(todayIso),
          )
          ..orderBy([(t) => OrderingTerm(expression: t.nextChargeDate)]))
        .get();
  }

  /// v2 L4.1 — vadeyi ileri sarar (onay/atlama sonrası). createdAt'e
  /// dokunmaz (upsert'in insertOrReplace'i meta'yı ezerdi).
  Future<void> advanceSubscription(String id, String nextChargeDate) async {
    await (_db.update(_db.subscriptions)..where((t) => t.id.equals(id))).write(
      SubscriptionsCompanion(
        nextChargeDate: Value(nextChargeDate),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  // ── Transactions (real, for the hub timeline) ────────────
  Future<List<FinanceTransactionData>> getTransactionsForDate(
    String date,
  ) async {
    return (_db.select(_db.financeTransactions)
          ..where((t) => t.deletedAt.isNull())
          ..where((t) => t.date.equals(date))
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
        .get();
  }

  // ── Actuals (computed from real transactions) ────────────
  /// Sum of `expense` transactions grouped by category for [yearMonth]
  /// ('yyyy-MM'). Reads the Drift transaction store (written by the AI journal
  /// + finance entry). Note: legacy Hive-only entries are not yet unified here.
  Future<Map<String, double>> monthlyCategoryActuals(String yearMonth) async {
    final rows =
        await (_db.select(_db.financeTransactions)
              ..where((t) => t.deletedAt.isNull())
              ..where((t) => t.date.like('$yearMonth-%'))
              ..where((t) => t.type.equals('expense')))
            .get();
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
    final rows =
        await (_db.select(_db.financeTransactions)
              ..where((t) => t.deletedAt.isNull())
              ..where((t) => t.date.like('$yearMonth-%'))
              ..where((t) => t.type.equals('income')))
            .get();
    return rows.fold<double>(0, (s, r) => s + r.amount);
  }

  /// v2 L4.5 — tarih aralığında ('yyyy-MM-dd', her iki uç dahil) kategori
  /// bazlı harcama toplamları (haftalık yansıma kartının veri-kanıtı).
  Future<Map<String, double>> expenseTotalsBetween(
    String fromIso,
    String toIso,
  ) async {
    final rows =
        await (_db.select(_db.financeTransactions)
              ..where((t) => t.deletedAt.isNull())
              ..where((t) => t.date.isBetweenValues(fromIso, toIso))
              ..where((t) => t.type.equals('expense')))
            .get();
    final out = <String, double>{};
    for (final r in rows) {
      out[r.category] = (out[r.category] ?? 0) + r.amount;
    }
    return out;
  }
}

final financePlanningRepoProvider = Provider<FinancePlanningRepository>((ref) {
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
  });

  final String id;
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
  final repo = ref.watch(financePlanningRepoProvider);
  final budgets = await repo.getBudgets();
  final now = DateTime.now();
  final ym =
      '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';
  final actuals = await repo.monthlyCategoryActuals(ym);
  return budgets
      .map(
        (b) => BudgetRow(
          id: b.id,
          category: b.category,
          limit: b.monthlyLimit,
          actual: actuals[b.category] ?? 0,
          currency: b.currency,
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
  });
  final String id;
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
  });
  final String id;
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
  });
  final String id;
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
        ),
      )
      .toList();
});

final assetsProvider = FutureProvider.autoDispose<List<AssetView>>((ref) async {
  final assets = await ref.watch(financePlanningRepoProvider).getAssets();
  return assets
      .map(
        (a) => AssetView(
          id: a.id,
          assetName: a.assetName,
          assetType: a.assetType,
          value: assetValueOf(a),
        ),
      )
      .toList();
});

final subscriptionsProvider =
    FutureProvider.autoDispose<List<SubscriptionView>>((ref) async {
      final subs = await ref
          .watch(financePlanningRepoProvider)
          .getSubscriptions();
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
            ),
          )
          .toList();
    });

/// v2 L4.1 — bugünü (dahil) geçmiş vadeli tekrarlayanlar. Hub'daki
/// "bekleyen onaylar" kartı bunu okur; SESSİZ otomatik kayıt YOKTUR —
/// her satır kullanıcının tek-dokunuş Onayla/Atla kararını bekler.
final dueSubscriptionsProvider =
    FutureProvider.autoDispose<List<SubscriptionView>>((ref) async {
      final now = DateTime.now();
      final today =
          '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final subs = await ref
          .watch(financePlanningRepoProvider)
          .getDueSubscriptions(today);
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
            ),
          )
          .toList();
    });

/// Actual profile currency identity for explicit quick-capture validation.
/// The default matches the existing symbol provider's no-profile USD policy.
final currencyCodeProvider = FutureProvider.autoDispose<String>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  final profile = await (db.select(
    db.financeProfiles,
  )..where((t) => t.deletedAt.isNull())).getSingleOrNull();
  return profile?.currency ?? 'USD';
});

/// The user's currency symbol (from their finance profile; defaults to $).
final currencySymbolProvider = FutureProvider.autoDispose<String>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  final profile = await (db.select(
    db.financeProfiles,
  )..where((t) => t.deletedAt.isNull())).getSingleOrNull();
  return CurrencyService.symbol(profile?.currency ?? 'USD');
});

/// Net worth = sum of all (non-deleted) asset values.
final netWorthProvider = FutureProvider.autoDispose<double>((ref) async {
  final assets = await ref.watch(financePlanningRepoProvider).getAssets();
  return assets.fold<double>(0, (s, a) => s + assetValueOf(a));
});

/// v2 L4.4 — bütçe metodolojisi seçimi (finance_prefs, cihaz-içi).
final budgetMethodologyProvider = FutureProvider.autoDispose<String>(
  (ref) => readBudgetMethodology(),
);

/// v2 L4.4 — bu ayın gerçek gelir toplamı ('income' işlemleri).
final monthlyIncomeProvider = FutureProvider.autoDispose<double>((ref) async {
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
  final now = DateTime.now();
  String iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  final totals = await ref
      .watch(financePlanningRepoProvider)
      .expenseTotalsBetween(iso(weekStartOf(now)), iso(now));
  final total = totals.values.fold<double>(0, (s, v) => s + v);
  String? top;
  double best = 0;
  totals.forEach((k, v) {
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
      final now = DateTime.now();
      final date =
          '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      return ref
          .watch(financePlanningRepoProvider)
          .getTransactionsForDate(date);
    });
