// LIFE-UI-05 — Finans A ekranlarının salt-okur özetleri. Yeni tablo yok:
// yalnız [FinancePlanningRepository]'nin mevcut okumaları kullanılır.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';

import 'package:lifeos/data/database/app_database.dart'
    show FinanceTransactionData;
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

String financeIso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Ayın ilk günü (aile anahtarı olarak kullanılır).
DateTime financeMonthStart(DateTime d) => DateTime(d.year, d.month);

int financeDaysIn(DateTime monthStart) =>
    DateTime(monthStart.year, monthStart.month + 1, 0).day;

/// Bir ayın gelir/gider özeti ve geçen ay karşılaştırması.
class FinanceMonthSummary {
  const FinanceMonthSummary({
    required this.income,
    required this.expenseByCategory,
    required this.lastDay,
    required this.prevSameDayExpense,
    required this.prevMonthByCategory,
    required this.prevSameDayByCategory,
  });

  final double income;
  final Map<String, double> expenseByCategory;

  /// Özetin kapsadığı son gün (bu ayda bugün, geçmiş ayda ayın son günü).
  final int lastDay;
  final double prevSameDayExpense;
  final Map<String, double> prevMonthByCategory;
  final Map<String, double> prevSameDayByCategory;

  double get expense => expenseByCategory.values.fold(0, (s, v) => s + v);
  double get remaining => income - expense;
  double get prevMonthExpense =>
      prevMonthByCategory.values.fold(0, (s, v) => s + v);
  bool get isEmpty => income == 0 && expense == 0;
}

final financeMonthSummaryProvider = FutureProvider.autoDispose
    .family<FinanceMonthSummary, DateTime>((ref, month) async {
      ref.watch(appDayProvider);
      final repo = ref.watch(financePlanningRepoProvider);
      final now = DateTime.now();
      final start = financeMonthStart(month);
      final days = financeDaysIn(start);
      final isCurrent = start.year == now.year && start.month == now.month;
      final lastDay = isCurrent ? now.day : days;
      final prevStart = DateTime(start.year, start.month - 1);
      final prevDays = financeDaysIn(prevStart);
      final prevSame = lastDay > prevDays ? prevDays : lastDay;
      final ym = financeIso(start).substring(0, 7);
      final income = await repo.monthlyIncomeTotal(ym);
      final cur = await repo.expenseTotalsBetween(
        financeIso(start),
        financeIso(DateTime(start.year, start.month, lastDay)),
      );
      final prevAll = await repo.expenseTotalsBetween(
        financeIso(prevStart),
        financeIso(DateTime(prevStart.year, prevStart.month, prevDays)),
      );
      final prevSameMap = await repo.expenseTotalsBetween(
        financeIso(prevStart),
        financeIso(DateTime(prevStart.year, prevStart.month, prevSame)),
      );
      return FinanceMonthSummary(
        income: income,
        expenseByCategory: cur,
        lastDay: lastDay,
        prevSameDayExpense: prevSameMap.values.fold(0, (s, v) => s + v),
        prevMonthByCategory: prevAll,
        prevSameDayByCategory: prevSameMap,
      );
    });

/// Ayın tüm hareketleri, en yeni önce (gün başına mevcut repo okuması).
final financeMonthTransactionsProvider = FutureProvider.autoDispose
    .family<List<FinanceTransactionData>, DateTime>((ref, month) async {
      final repo = ref.watch(financePlanningRepoProvider);
      final start = financeMonthStart(month);
      final days = financeDaysIn(start);
      final lists = await Future.wait([
        for (var d = 1; d <= days; d++)
          repo.getTransactionsForDate(
            financeIso(DateTime(start.year, start.month, d)),
          ),
      ]);
      final all = [for (final l in lists) ...l]
        ..sort((a, b) {
          final byDate = b.date.compareTo(a.date);
          return byDate != 0 ? byDate : b.createdAt.compareTo(a.createdAt);
        });
      return all;
    });

/// Portföy varlığı ayrıntısı (miktar, ortalama maliyet, değer).
class AssetDetail {
  const AssetDetail({
    required this.id,
    required this.name,
    required this.type,
    required this.quantity,
    required this.avgPrice,
    required this.hasOverride,
    required this.value,
  });
  final String id;
  final String name;
  final String type;
  final double quantity;
  final double avgPrice;
  final bool hasOverride;
  final double value;

  double get cost => quantity * avgPrice;
}

final assetDetailProvider = FutureProvider.autoDispose
    .family<AssetDetail?, String>((ref, id) async {
      final assets = await ref.watch(financePlanningRepoProvider).getAssets();
      for (final a in assets) {
        if (a.id == id) {
          return AssetDetail(
            id: a.id,
            name: a.assetName,
            type: a.assetType,
            quantity: a.quantity,
            avgPrice: a.avgPrice,
            hasOverride: a.currentValueOverride != null,
            value: assetValueOf(a),
          );
        }
      }
      return null;
    });
