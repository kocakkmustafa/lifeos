import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../data/datasources/finance_dao.dart';

final financeDaoProvider = Provider<FinanceDao>((ref) {
  return FinanceDao(ref.watch(databaseProvider));
});

/// This month's finance entries.
final monthlyEntriesProvider = FutureProvider<List<FinanceEntry>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return [];
  final now = DateTime.now().toUtc();
  final start = DateTime.utc(now.year, now.month, 1);
  final end = DateTime.utc(now.year, now.month + 1, 0, 23, 59, 59);
  return ref.watch(financeDaoProvider).getEntries(userId, start, end);
});

/// Current month budget.
final monthlyBudgetProvider = FutureProvider<Budget?>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return null;
  final now = DateTime.now().toUtc();
  return ref.watch(financeDaoProvider).getBudget(userId, now.year, now.month);
});
