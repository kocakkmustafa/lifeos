import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/database/database_setup.dart';
import 'package:lifeos/core/database/tables/core_tables.dart';
import 'package:lifeos/core/database/tables/finance_tables.dart';
import 'package:lifeos/core/database/tables/summary_tables.dart';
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

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // Core Tables
            await m.addColumn(userProfiles, userProfiles.updatedAt);
            await m.addColumn(userProfiles, userProfiles.deletedAt);
            await m.addColumn(trackers, trackers.updatedAt);
            await m.addColumn(trackers, trackers.deletedAt);
            await m.addColumn(fieldDefinitions, fieldDefinitions.createdAt);
            await m.addColumn(fieldDefinitions, fieldDefinitions.updatedAt);
            await m.addColumn(fieldDefinitions, fieldDefinitions.deletedAt);
            await m.addColumn(entries, entries.updatedAt);
            await m.addColumn(entries, entries.deletedAt);

            // Finance Tables
            await m.addColumn(portfolioAssets, portfolioAssets.updatedAt);
            await m.addColumn(portfolioAssets, portfolioAssets.deletedAt);
            await m.addColumn(portfolioTransactions, portfolioTransactions.createdAt);
            await m.addColumn(portfolioTransactions, portfolioTransactions.updatedAt);
            await m.addColumn(portfolioTransactions, portfolioTransactions.deletedAt);
            await m.addColumn(budgetEntries, budgetEntries.createdAt);
            await m.addColumn(budgetEntries, budgetEntries.updatedAt);
            await m.addColumn(budgetEntries, budgetEntries.deletedAt);
            await m.addColumn(debts, debts.createdAt);
            await m.addColumn(debts, debts.updatedAt);
            await m.addColumn(debts, debts.deletedAt);
            await m.addColumn(assetGoals, assetGoals.createdAt);
            await m.addColumn(assetGoals, assetGoals.updatedAt);
            await m.addColumn(assetGoals, assetGoals.deletedAt);

            // Summary Tables
            await m.addColumn(weeklySummaries, weeklySummaries.createdAt);
            await m.addColumn(weeklySummaries, weeklySummaries.updatedAt);
            await m.addColumn(weeklySummaries, weeklySummaries.deletedAt);
            await m.addColumn(monthlySummaries, monthlySummaries.createdAt);
            await m.addColumn(monthlySummaries, monthlySummaries.updatedAt);
            await m.addColumn(monthlySummaries, monthlySummaries.deletedAt);
          }
        },
      );
}
