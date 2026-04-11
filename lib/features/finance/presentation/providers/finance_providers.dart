import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../data/datasources/finance_dao.dart';

final financeDaoProvider = Provider<FinanceDao>((ref) {
  return FinanceDao(ref.watch(databaseProvider));
});

final financeEntriesProvider = FutureProvider.autoDispose<List<FinanceEntry>>((ref) async {
  final dao = ref.watch(financeDaoProvider);
  final now = DateTime.now().toUtc();
  final start = DateTime.utc(now.year, now.month, 1);
  return dao.getEntries(1, start, now);
});

final budgetProvider = FutureProvider.autoDispose<Budget?>((ref) async {
  final dao = ref.watch(financeDaoProvider);
  final now = DateTime.now();
  return dao.getBudget(1, now.year, now.month);
});
