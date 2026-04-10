import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  Users,
  TodayEntries,
  SleepLogs,
  WorkoutLogs,
  NutritionLogs,
  FinanceEntries,
  Budgets,
  Habits,
  HabitLogs,
  Goals,
  WeeklySummaries,
  UserLocations,
  LocationEvents,
  LifeScores,
  ChatMessages,
  Correlations,
  Insights,
  AlterEgos,
  Commitments,
  Decisions,
  JournalEntries,
  Dashboards,
  DashboardWidgets,
  Routines,
  TodayChecklist,
  VaultItems,
  CustomMetrics,
  CustomMetricLogs,
  WorkSessionLogs,
  BloodworkLogs,
  MicroNutrientLogs,
  StudySessions,
  Books,
  Courses,
  Flashcards,
  FlashcardReviews,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.createTable(userLocations);
            await m.createTable(locationEvents);
            await m.createTable(lifeScores);
            await m.createTable(chatMessages);
            await m.createTable(correlations);
            await m.createTable(insights);
          }
          if (from < 3) {
            await m.createTable(alterEgos);
            await m.createTable(commitments);
            await m.createTable(decisions);
            await m.createTable(journalEntries);
          }
          if (from < 4) {
            await m.createTable(dashboards);
            await m.createTable(dashboardWidgets);
            await m.createTable(routines);
            await m.createTable(todayChecklist);
            await m.createTable(vaultItems);
            await m.createTable(customMetrics);
            await m.createTable(customMetricLogs);
            await m.createTable(workSessionLogs);
            await m.createTable(bloodworkLogs);
          }
          if (from < 5) {
            await m.createTable(microNutrientLogs);
            await m.createTable(studySessions);
            await m.createTable(books);
            await m.createTable(courses);
            await m.createTable(flashcards);
            await m.createTable(flashcardReviews);
          }
          if (from < 6) {
            // Performance indices for frequently queried fields.
            await customStatement('CREATE INDEX IF NOT EXISTS idx_today_entries_user_date ON today_entries (user_id, date)');
            await customStatement('CREATE INDEX IF NOT EXISTS idx_sleep_logs_user_date ON sleep_logs (user_id, sleep_start)');
            await customStatement('CREATE INDEX IF NOT EXISTS idx_workout_logs_user_date ON workout_logs (user_id, performed_at)');
            await customStatement('CREATE INDEX IF NOT EXISTS idx_nutrition_logs_user_date ON nutrition_logs (user_id, consumed_at)');
            await customStatement('CREATE INDEX IF NOT EXISTS idx_finance_entries_user_date ON finance_entries (user_id, occurred_at)');
            await customStatement('CREATE INDEX IF NOT EXISTS idx_habit_logs_habit_date ON habit_logs (habit_id, performed_at)');
            await customStatement('CREATE INDEX IF NOT EXISTS idx_life_scores_user_date ON life_scores (user_id, date)');
            await customStatement('CREATE INDEX IF NOT EXISTS idx_routines_dashboard ON routines (dashboard_id)');
            await customStatement('CREATE INDEX IF NOT EXISTS idx_chat_messages_user_sent ON chat_messages (user_id, sent_at)');
            await customStatement('CREATE INDEX IF NOT EXISTS idx_today_checklist_routine_date ON today_checklist (routine_id, date)');
          }
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'lifeos.db'));
    return NativeDatabase.createInBackground(file);
  });
}
