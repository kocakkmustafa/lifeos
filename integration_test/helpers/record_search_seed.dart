// Invented records of the five areas for the record search screen test
// (integration_test/record_search_trial_test.dart) and for the host test of
// its questions. All of it is made up; nothing is read from a person.
import 'package:drift/drift.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';

/// Writes the records for the signed-in scope, dated on the days before [now].
Future<void> seedSearchRecords(AppDatabase db, DateTime now) async {
  final owner = FinanceOwnerRefs.forScope(ScopeService.currentScope());
  String day(int back) {
    final d = DateTime(now.year, now.month, now.day - back);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  // Health: what was drunk and how long was slept.
  await db
      .into(db.healthDailyLogs)
      .insert(
        HealthDailyLogsCompanion.insert(
          ownerRef: Value(owner),
          id: 'log-1',
          date: day(0),
          caloriesConsumed: 0,
          protein: 0,
          carbs: 0,
          fats: 0,
          waterMl: 1500,
          sleepHours: 7,
          workoutCompleted: false,
          cardioMinutes: 0,
          stretchCompleted: false,
          createdAt: now,
          updatedAt: now,
        ),
      );

  // Money.
  Future<void> spent(String id, double amount, String category, String note) =>
      db
          .into(db.financeTransactions)
          .insert(
            FinanceTransactionsCompanion.insert(
              ownerRef: Value(owner),
              id: id,
              date: day(0),
              type: 'expense',
              amount: amount,
              category: category,
              note: Value(note),
              createdAt: now,
              updatedAt: now,
            ),
          );
  await spent('tx-food', 180, 'food', 'mercimek çorbası / lentil soup');
  await spent('tx-gym', 900, 'other', 'spor salonu / gym');

  // Learning.
  await db
      .into(db.courses)
      .insert(
        CoursesCompanion.insert(
          ownerRef: Value(owner),
          id: 'course-1',
          name: 'Seramik kursu / pottery course',
          type: 'online',
          startDate: day(10),
          createdAt: now,
          updatedAt: now,
        ),
      );

  await db
      .into(db.studyDailyLogs)
      .insert(
        StudyDailyLogsCompanion.insert(
          id: 'study-1',
          date: day(0),
          courseId: 'course-1',
          minutesStudied: 45,
          completed: true,
          createdAt: now,
          updatedAt: now,
        ),
      );

  // Goals and habits.
  await db
      .into(db.routines)
      .insert(
        RoutinesCompanion.insert(
          ownerRef: Value(owner),
          id: 'routine-1',
          moduleType: 'health',
          name: 'Sabah koşusu / morning run',
          frequency: 'daily',
          createdAt: now,
          updatedAt: now,
        ),
      );

  await db
      .into(db.routineLogs)
      .insert(
        RoutineLogsCompanion.insert(
          id: 'run-1',
          routineId: 'routine-1',
          date: day(0),
          completed: true,
          createdAt: now,
          updatedAt: now,
        ),
      );

  // Things owned.
  await db
      .into(db.physicalAssets)
      .insert(
        PhysicalAssetsCompanion.insert(
          ownerRef: Value(owner),
          id: 'bike-1',
          name: 'Mavi bisiklet / blue bicycle',
          createdAt: now,
          updatedAt: now,
        ),
      );
}
