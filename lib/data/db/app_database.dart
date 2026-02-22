import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'connection.dart';
import '../tables/portfolio_assets.dart';
import '../tables/portfolio_transactions.dart';
import '../tables/budget_entries.dart';
import '../tables/debts.dart';
import '../tables/asset_goals.dart';
import '../tables/weekly_summaries.dart';
import '../tables/monthly_summaries.dart';

import '../tables/global/tracker_definitions_table.dart';
import '../tables/global/routine_templates_table.dart';
import '../tables/global/routine_schedules_table.dart';
import '../tables/global/routine_tracker_links_table.dart';
import '../tables/global/goals_table.dart';
import '../tables/global/tracker_entries_table.dart';
import '../tables/global/user_preferences_table.dart';

import '../dao/portfolio_dao.dart';
import '../dao/budget_dao.dart';
import '../dao/debt_dao.dart';
import '../dao/goal_dao.dart';
import '../dao/summary_dao.dart';
import '../dao/global_dao.dart';
import '../dao/preferences_dao.dart';
import '../dao/today_dao.dart';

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
