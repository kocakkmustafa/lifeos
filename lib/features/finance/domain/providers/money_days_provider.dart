import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/storage/owned_records_provider.dart';
import 'package:lifeos/data/repositories/money_entry_rows.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

/// L2-229: the days with a money entry of the current owner, for the series
/// of record days. `days` is null while the owner's entries are not records:
/// then the series reads the day's box, as it always did.
final FutureProvider<({Set<String>? days})> moneyDaysProvider =
    FutureProvider.autoDispose<({Set<String>? days})>((ref) async {
      ref.watch(ownedRecordsProvider);
      ref.watch(appRefreshProvider);
      final owner = FinanceOwner.tryCapture()?.ref;
      if (owner == null) return (days: null);
      final money = MoneyEntryRows(ref.watch(appDatabaseProvider));
      return (
        days: await money.holds(owner) ? await money.entryDays(owner) : null,
      );
    });
