import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'database_setup.dart';
import 'tables/core_tables.dart';
import 'tables/finance_tables.dart';
import 'tables/summary_tables.dart';
part 'app_database.g.dart';

String _generateUuid() => const Uuid().v4();

@DriftDatabase(tables: [
  UserProfiles,
  Trackers,
  FieldDefinitions,
  Entries,
  PortfolioAssets,
  PortfolioTransactions,
  BudgetEntries,
  Debts,
  AssetGoals,
  WeeklySummaries,
  MonthlySummaries,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());

  @override
  int get schemaVersion => 1;
}
