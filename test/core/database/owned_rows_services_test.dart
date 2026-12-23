// L2-018: the services that close a day, mark the cards of today, sum up a
// week and run programs and routines see only the rows of the person using
// the app: two accounts on one device.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/compute/day_closure_service.dart';
import 'package:lifeos/application/summary/summary_orchestrator.dart';
import 'package:lifeos/application/today/completion_evaluators.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/summary_repository.dart';
import 'package:lifeos/data/repositories/write/cross_module_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/health_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/life_write_repository_impl.dart';
import 'package:lifeos/domain/compute/routine_compute_service.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/models/cross_module/daily_entry.dart';
import 'package:lifeos/domain/models/health/health_daily_log.dart';
import 'package:lifeos/domain/models/life/daily_alignment_log.dart';
import 'package:lifeos/domain/today/entities/card_completion_status.dart';
import 'package:lifeos/domain/today/entities/today_card_type.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late AppDatabase db;
  final key = List<int>.generate(32, (i) => (i * 11 + 5) % 256);
  const day = '2026-12-21';
  final date = DateTime(2026, 12, 21);
  final at = DateTime.utc(2026, 12, 21, 9);

  /// What the app does on an account change.
  Future<void> use(String? user) async {
    ScopeService.setCurrentUserId(user);
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    await OwnedRows.adopt(db);
  }

  Future<int> count(String table) async =>
      (await db.customSelect('SELECT id FROM "$table"').get()).length;

  Future<String> routine(String name, {bool critical = false}) async {
    final id = await RoutineRepository(
      db,
    ).createCustom(name: name, moduleType: 'life', frequency: 'daily');
    if (critical) await RoutineRepository(db).update(id, critical: true);
    return id;
  }

  HealthDailyLog health(String id, int calories, {double sleep = 7}) =>
      HealthDailyLog(
        id: id,
        date: day,
        caloriesConsumed: calories,
        protein: 1,
        carbs: 1,
        fats: 1,
        waterMl: 1,
        sleepHours: sleep,
        workoutCompleted: true,
        cardioMinutes: 0,
        stretchCompleted: false,
        createdAt: at,
        updatedAt: at,
      );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_018_services_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    ScopeService.setCurrentUserId(null);
    await HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));
    await HiveService.writeAppMeta({'schemaVersion': 1});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement('PRAGMA foreign_keys = OFF');
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await db.close();
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('the cards of today are marked from the own entries only', () async {
    final cards = CompletionEvaluators(db);
    await use('acct-a');
    final walk = await routine('walk');
    await RoutineRepository(db).markCompleted(walk, date);
    await CrossModuleWriteRepositoryImpl(db).insertDailyEntry(
      DailyEntry(
        id: 'a-entry',
        date: day,
        hasHealthEntry: true,
        hasEducationEntry: true,
        hasFinanceEntry: false,
        hasLifeEntry: false,
        createdAt: at,
        updatedAt: at,
      ),
    );
    await LifeWriteRepositoryImpl(db).insertDailyAlignmentLog(
      DailyAlignmentLog(
        id: 'a-align',
        date: day,
        alignmentScore: 0.5,
        createdAt: at,
        updatedAt: at,
      ),
    );
    Future<List<CardCompletionStatus>> marks() async => [
      for (final type in [
        TodayCardType.healthWorkout,
        TodayCardType.healthHydration,
        TodayCardType.educationStudy,
        TodayCardType.lifeAlignment,
      ])
        (await cards.evaluate(type, day, const {})).status,
      (await cards.evaluate(TodayCardType.routine, day, {
        'routineId': walk,
      })).status,
    ];

    expect(await marks(), List.filled(5, CardCompletionStatus.done));
    await use('acct-b');
    expect(await marks(), List.filled(5, CardCompletionStatus.notStarted));
    await use('acct-a');
    expect(await marks(), List.filled(5, CardCompletionStatus.done));
  });

  test('closing a day counts and writes only the own routines', () async {
    final closure = DayClosureService(db, const RoutineComputeService());
    final next = DateTime(2026, 12, 22);
    await use('acct-a');
    final done = await routine('done');
    final missed = await routine('missed');
    await RoutineRepository(db).markCompleted(done, date);
    expect(await closure.getMissedRoutineIds(date), [missed]);
    await closure.closeDay(date);
    await CrossModuleWriteRepositoryImpl(db).insertDailyEntry(
      DailyEntry(
        id: 'a-next',
        date: '2026-12-22',
        hasHealthEntry: true,
        hasEducationEntry: false,
        hasFinanceEntry: false,
        hasLifeEntry: false,
        createdAt: at,
        updatedAt: at,
      ),
    );
    // Its rows take the clock in milliseconds as their id.
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await closure.ensureTodayEntry();
    expect(await db.selectOwn(db.dailyEntries).get(), hasLength(3));

    await use('acct-b');
    expect(await closure.getMissedRoutineIds(date), isEmpty);
    final mine = await routine('b');
    expect(await closure.getMissedRoutineIds(date), [mine]);
    expect(await db.selectOwn(db.dailyEntries).get(), isEmpty);
    // The day of the other account does not count as this account's.
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await closure.closeDay(next);
    // Its rows take the clock in milliseconds as their id.
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await closure.ensureTodayEntry();
    // Its rows take the clock in milliseconds as their id.
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await closure.ensureTodayEntry();
    final own = await db.selectOwn(db.dailyEntries).get();
    expect(own.map((e) => e.date), hasLength(2));
    expect(own.map((e) => e.date), contains('2026-12-22'));
    expect(own.any((e) => e.hasHealthEntry), isFalse);

    await use('acct-a');
    expect(await closure.getMissedRoutineIds(date), [missed]);
    final again = await db.selectOwn(db.dailyEntries).get();
    expect(again.map((e) => e.id), contains('a-next'));
    expect(again, hasLength(3));
  });

  test('a week and a month are summed up from the own records only', () async {
    final repo = SummaryRepository(db);
    final summaries = SummaryOrchestrator(db, repo, FixedClock(at));
    await use('acct-a');
    await HealthWriteRepositoryImpl(db).insertHealthDailyLog(health('a', 100));
    await routine('a walk');
    await summaries.recomputeForDates({date});
    final week = await repo.getWeeklySummary(day);
    final month = await repo.getMonthlySummary('2026-12');
    expect(week, isNotNull);
    expect(month, isNotNull);
    expect(await repo.getWeeklySummariesForMonth('2026-12'), hasLength(1));

    await use('acct-b');
    await summaries.recomputeForDates({date});
    await summaries.recomputeMonth('2026-12');
    // Nothing of this account in that week: no summary is made up.
    expect(await repo.getWeeklySummariesForMonth('2026-12'), isEmpty);
    expect(await repo.getWeeklySummary(day), isNull);
    expect(await repo.getMonthlySummary('2026-12'), isNull);
    await HealthWriteRepositoryImpl(
      db,
    ).insertHealthDailyLog(health('b', 900, sleep: 5));
    await summaries.recomputeForDates({date});
    final other = await repo.getWeeklySummary(day);
    expect(other, isNotNull);
    expect(other!.sourceVersionHash, isNot(week!.sourceVersionHash));

    await use('acct-a');
    final again = await repo.getWeeklySummary(day);
    expect(again?.sourceVersionHash, week.sourceVersionHash);
    expect(again?.metrics, week.metrics);
    expect(
      (await repo.getMonthlySummary('2026-12'))?.sourceWeekHash,
      month!.sourceWeekHash,
    );
    expect(await count('weekly_summaries'), 2);
  });

  test('a summary made for one account is not written after a change of '
      'account', () async {
    final repo = SummaryRepository(db);
    final summaries = SummaryOrchestrator(db, repo, FixedClock(at));
    await use('acct-a');
    await HealthWriteRepositoryImpl(db).insertHealthDailyLog(health('a', 100));
    await RoutineRepository(db).markCompleted(await routine('a walk'), date);
    await use('acct-b');
    // Started for the second account, which has nothing that week; the
    // first account signs in while the records are read.
    final running = summaries.recomputeForDates({date});
    ScopeService.setCurrentUserId('acct-a');
    await running;
    ScopeService.setCurrentUserId('acct-b');
    final month = summaries.recomputeMonth('2026-12');
    ScopeService.setCurrentUserId('acct-a');
    await month;
    expect(await count('weekly_summaries'), 0);
    expect(await count('monthly_summaries'), 0);
  });

  test('programs of one account are not run by another', () async {
    final programs = ProgramsRepository(db);
    await use('acct-a');
    final run = await programs.enroll('p1');
    await programs.markDayCompleted(run, 1);

    await use('acct-b');
    expect(await programs.allEnrollments(), isEmpty);
    await programs.markDayCompleted(run, 2);
    await programs.pauseEnrollment(run);
    final own = await programs.restart('p1');
    expect([for (final e in await programs.allEnrollments()) e.id], [own]);

    await use('acct-a');
    final mine = (await programs.allEnrollments()).single;
    expect(mine.id, run);
    expect(mine.status, 'active');
    expect(mine.completedDays, {1});
    await programs.pauseEnrollment(run);
    expect((await programs.allEnrollments()).single.status, 'paused');
    await use('acct-b');
    await programs.resumeEnrollment(run);
    await use('acct-a');
    expect((await programs.allEnrollments()).single.status, 'paused');
    await programs.resumeEnrollment(run);
    expect((await programs.allEnrollments()).single.status, 'active');
    final next = await programs.restart('p1');
    final runs = {
      for (final e in await programs.allEnrollments()) e.id: e.status,
    };
    expect(runs, {run: 'completed', next: 'active'});

    await use('acct-b');
    expect(
      [for (final e in await programs.allEnrollments()) e.status],
      ['active'],
    );
  });

  test('a routine of one account is not changed or read by another', () async {
    final routines = RoutineRepository(db);
    await use('acct-a');
    final mine = await routines.createCustom(
      name: 'mine',
      moduleType: 'life',
      frequency: 'daily',
      metadata: {'reminderTime': '08:00'},
    );
    await routines.markCompleted(mine, DateTime.now());

    await use('acct-b');
    expect(await routines.logsForRoutine(mine), isEmpty);
    expect(await routines.metadataFor(mine), isEmpty);
    await routines.update(mine, name: 'taken', metadata: {'x': 1});

    await use('acct-a');
    expect((await routines.byId(mine))?.name, 'mine');
    expect(await routines.metadataFor(mine), {'reminderTime': '08:00'});
    expect(await routines.logsForRoutine(mine), hasLength(1));
    await routines.update(mine, name: 'renamed');
    expect((await routines.byId(mine))?.name, 'renamed');
  });
}
