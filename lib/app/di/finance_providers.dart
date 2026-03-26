import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/finance/domain/repositories/i_finance_repository.dart';
import 'package:lifeos/features/finance/data/datasources/finance_mock_datasource.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository_impl.dart';

/// Composition root: finance feature repository wired to implementation.
final financeRepositoryProvider = Provider<IFinanceRepository>((ref) {
  return FinanceRepositoryImpl(FinanceMockDataSource());
});
