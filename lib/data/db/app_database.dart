import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/data/db/connection.dart';
import 'package:lifeos/data/tables/portfolio_assets.dart';
import 'package:lifeos/data/tables/portfolio_transactions.dart';
import 'package:lifeos/data/tables/budget_entries.dart';
import 'package:lifeos/data/tables/debts.dart';
import 'package:lifeos/data/tables/asset_goals.dart';
import 'package:lifeos/data/tables/weekly_summaries.dart';
import 'package:lifeos/data/tables/monthly_summaries.dart';

import 'package:lifeos/data/tables/global/tracker_definitions_table.dart';
import 'package:lifeos/data/tables/global/routine_templates_table.dart';
import 'package:lifeos/data/tables/global/routine_schedules_table.dart';
import 'package:lifeos/data/tables/global/routine_tracker_links_table.dart';
import 'package:lifeos/data/tables/global/goals_table.dart';
import 'package:lifeos/data/tables/global/tracker_entries_table.dart';
import 'package:lifeos/data/tables/global/user_preferences_table.dart';

import 'package:lifeos/data/dao/portfolio_dao.dart';
import 'package:lifeos/data/dao/budget_dao.dart';
import 'package:lifeos/data/dao/debt_dao.dart';
import 'package:lifeos/data/dao/goal_dao.dart';
import 'package:lifeos/data/dao/summary_dao.dart';
import 'package:lifeos/data/dao/global_dao.dart';
import 'package:lifeos/data/dao/preferences_dao.dart';
import 'package:lifeos/data/dao/today_dao.dart';

part 'app_database.g.dart';

String _generateUuid() => const Uuid().v4();

@DriftDatabase(
  tables: [
    PortfolioAssets,
    PortfolioTransactions,
    BudgetEntries,
    Debts,
    AssetGoals,
    WeeklySummaries,
    MonthlySummaries,
    TrackerDefinitions,
    RoutineTemplates,
    RoutineSchedules,
    RoutineTrackerLinks,
    Goals,
    TrackerEntries,
    UserPreferences,
  ],
  daos: [
    PortfolioDao,
    BudgetDao,
    DebtDao,
    GoalDao,
    SummaryDao,
    GlobalDao,
    PreferencesDao,
    TodayDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from == 1) {
          await m.createTable(trackerDefinitions);
          await m.createTable(routineTemplates);
          await m.createTable(routineSchedules);
          await m.createTable(routineTrackerLinks);
          await m.createTable(goals);
          await m.createTable(trackerEntries);
          await m.createTable(userPreferences);
        } else if (from == 2) {
          await m.createTable(userPreferences);
        }
      },
      beforeOpen: (details) async {
        // Optional: enable foreign keys etc
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}
