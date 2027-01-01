// Invented records for the layout checks: a little of everything the main
// screens list.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/data/hidden_insights_store.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';

String _day(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

/// Writes the records and returns the id of the routine to open.
Future<String> seedRecords(AppDatabase db) async {
  // Past the first start: otherwise the router opens the age question.
  await HiveService.writeAgeDeclaration('adult');
  await HiveService.writeMedicalDisclaimerAccepted(true);
  await HiveService.writeOnboardingExitMode('finish_later');
  final container = ProviderContainer(
    overrides: [appDatabaseProvider.overrideWithValue(db)],
  );
  // A box a screen opens for the first time on the test's clock never finishes
  // opening, and closing the storage would wait for it: opened here.
  await loadHiddenInsightKeys();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  final routines = RoutineRepository(db);
  final id = await routines.createCustom(
    name: 'Morning stretch and a glass of water',
    moduleType: 'health',
    frequency: 'daily',
    metadata: {
      'type': {
        'kind': 'targetByDate',
        'target': 40,
        'unit': 'km',
        'deadline': now
            .add(const Duration(days: 5, hours: 1))
            .toIso8601String(),
      },
    },
  );
  await routines.createCustom(
    name: 'Read twenty pages before sleep',
    moduleType: 'education',
    frequency: 'daily',
  );
  for (var i = 0; i < 4; i++) {
    await routines.markCompleted(id, today.subtract(Duration(days: i)));
  }

  final habits = HabitRepository();
  final habit = await habits.addHabit(
    Habit(name: 'Walk after the evening meal'),
  );
  await habits.toggleHabit(habit.id, today);

  final entries = DailyEntryRepository();
  await entries.ensureBoxOpen();
  for (final (type, value, unit) in [
    (TrackerTypes.hydrationMl, 350.0, 'ml'),
    (TrackerTypes.sleepTstMin, 425.0, 'min'),
  ]) {
    await entries.addEntry(
      DailyEntry(date: today, trackerType: type, value: value, unit: unit),
    );
  }

  final money = container.read(financeEntryServiceProvider);
  for (final (type, amount, category, note) in [
    ('income', 38500.0, 'salary', 'Monthly pay'),
    ('expense', 1240.5, 'market', 'Corner grocery store'),
    ('expense', 95.0, 'food', 'Coffee with a friend'),
  ]) {
    await money.record(
      type: type,
      amount: amount,
      category: category,
      note: note,
      date: today,
    );
  }
  final plans = FinancePlanningRepository(db);
  await plans.upsertBudget(category: 'market', monthlyLimit: 5000);
  await plans.upsertGoal(
    name: 'Emergency fund for the household',
    targetAmount: 60000,
    currentAmount: 42000,
    monthlyContribution: 4000,
  );
  await plans.upsertSubscription(
    title: 'Home internet connection',
    amount: 349,
    nextChargeDate: _day(today.add(const Duration(days: 3))),
  );

  await CoursesRepository(db).upsertCourse(
    name: 'Introduction to statistics for everyday decisions',
    type: 'course',
    platform: 'Library',
    startDate: _day(today.subtract(const Duration(days: 20))),
    progressPct: 45,
  );

  await AssetsRepository(db).upsertAsset(
    name: 'City bicycle with a child seat',
    kind: 'vehicle',
    purchaseCost: 7200,
    warrantyUntil: _day(today.add(const Duration(days: 30))),
    insuranceRenewal: _day(today.add(const Duration(days: 12))),
  );

  // Five days of the week before this one.
  final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1) - 7);
  for (var i = 0; i < 5; i++) {
    final d = DateTime(monday.year, monday.month, monday.day + i);
    await db
        .into(db.dailyEntries)
        .insert(
          DailyEntriesCompanion.insert(
            id: 'day-$i',
            date: _day(d),
            hasHealthEntry: true,
            hasEducationEntry: false,
            hasFinanceEntry: false,
            hasLifeEntry: true,
            createdAt: d,
            updatedAt: d,
          ),
        );
    await db
        .into(db.healthDailyLogs)
        .insert(
          HealthDailyLogsCompanion.insert(
            id: 'h-$i',
            date: _day(d),
            caloriesConsumed: 1900,
            protein: 80,
            carbs: 220,
            fats: 60,
            waterMl: 1800,
            sleepHours: 7.5,
            workoutCompleted: i.isEven,
            cardioMinutes: 20,
            stretchCompleted: false,
            createdAt: d,
            updatedAt: d,
          ),
        );
  }
  container.dispose();
  return id;
}

/// Takes today's water and sleep entries away again.
Future<void> removeTodaysEntries() async {
  final entries = DailyEntryRepository();
  await entries.ensureBoxOpen();
  for (final e in entries.listEntriesByDate(DateTime.now())) {
    await entries.deleteEntry(e.id);
  }
}
