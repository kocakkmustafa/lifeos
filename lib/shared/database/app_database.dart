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
  int get schemaVersion => 5;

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
