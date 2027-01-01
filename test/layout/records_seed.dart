// Invented records for the layout checks: a little of everything the main
// screens list.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/data/hidden_insights_store.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/finance/data/finance_prefs_store.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';

String _day(DateTime d) =>
    '${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}';

/// Writes the records and returns the id of the routine to open. [day] is
/// the day the app is told it is; what a screen dates from the machine's clock
/// (study sessions, routine ticks and deadlines) is dated from that one.
Future<String> seedRecords(AppDatabase db, DateTime day) async {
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
  // The same for the box the weekend card of Money reads.
  await isReflectionDone('-');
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
      DailyEntry(date: day, trackerType: type, value: value, unit: unit),
    );
  }

  final money = container.read(financeEntryServiceProvider);
  for (final (type, amount, category, note) in [
    ('income', 38500.0, 'salary', 'Monthly pay'),
    ('expense', 1240.5, 'market', 'Corner grocery store'),
    ('expense', 60.0, 'food', 'Coffee with a friend'),
  ]) {
    await money.record(
      type: type,
      amount: amount,
      category: category,
      note: note,
      date: day,
    );
  }
  // The list of today's movements goes by the machine's clock.
  await money.record(
    type: 'expense',
    amount: 95,
    category: 'food',
    note: 'Bus ticket',
    date: today,
  );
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
    nextChargeDate: _day(DateTime(day.year, day.month, day.day + 3)),
  );

  final course = await CoursesRepository(db).upsertCourse(
    name: 'Introduction to statistics for everyday decisions',
    type: 'course',
    platform: 'Library',
    startDate: _day(DateTime(day.year, day.month, day.day - 20)),
    progressPct: 45,
  );
  await StudyLogService(db).logStudy(minutes: 35, courseId: course);

  await AssetsRepository(db).upsertAsset(
    name: 'City bicycle with a child seat',
    kind: 'vehicle',
    purchaseCost: 7200,
    warrantyUntil: _day(today.add(const Duration(days: 30))),
    insuranceRenewal: _day(today.add(const Duration(days: 12))),
  );

  // Five days of the week before this one, with a routine ticked on each.
  final monday = DateTime(day.year, day.month, day.day - (day.weekday - 1) - 7);
  for (var i = 0; i < 5; i++) {
    final d = DateTime(monday.year, monday.month, monday.day + i);
    await routines.markCompleted(id, d);
    await habits.toggleHabit(habit.id, d);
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

/// Takes the water and sleep entries of [day] away again.
Future<void> removeEntries(DateTime day) async {
  final entries = DailyEntryRepository();
  await entries.ensureBoxOpen();
  for (final e in entries.listEntriesByDate(day)) {
    await entries.deleteEntry(e.id);
  }
}

/// Sixteen days of sleep and mood that move together: enough for Insights to
/// list a pattern.
Future<({InMemoryBrainRepository cells, InMemorySemanticIndex index})>
seedBrain() async {
  final cells = InMemoryBrainRepository();
  const pattern = [6.0, 7.0, 8.0, 5.0, 9.0, 7.0];
  for (final kind in ['sleep', 'mood']) {
    for (var d = 1; d <= 16; d++) {
      final at = DateTime(2026, 5, d, 21);
      await cells.upsertCell(
        Cell(
          id: '$kind-$d',
          family: CellFamily.measurement,
          domain: LifeDomain.health,
          kind: kind,
          label: kind,
          occurredAt: at,
          recordedAt: at,
          provenance: Provenance.aiInferred,
          data: {'value': pattern[(d - 1) % 6]},
        ),
      );
    }
  }
  return (cells: cells, index: InMemorySemanticIndex());
}
