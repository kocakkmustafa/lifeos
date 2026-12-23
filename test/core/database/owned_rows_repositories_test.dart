// L2-018: the repositories of health, education, life, assets and alignment
// read and change only the rows of the person using the app: two accounts
// and the guest on one device.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/account_rows_follow.dart';
import 'package:lifeos/app/di/home_widget_providers.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/app/di/summary_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/alignment/alignment_repository_impl.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/read/cross_module_read_repository_impl.dart';
import 'package:lifeos/data/repositories/read/education_read_repository_impl.dart';
import 'package:lifeos/data/repositories/read/health_read_repository_impl.dart';
import 'package:lifeos/data/repositories/read/life_read_repository_impl.dart';
import 'package:lifeos/data/repositories/today_repository_impl.dart';
import 'package:lifeos/data/repositories/write/cross_module_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/education_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/health_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/life_write_repository_impl.dart';
import 'package:lifeos/domain/alignment/entities/alignment_reason.dart';
import 'package:lifeos/domain/models/cross_module/daily_entry.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/domain/models/education/course.dart';
import 'package:lifeos/domain/models/health/health_daily_log.dart';
import 'package:lifeos/domain/models/life/daily_alignment_log.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';

class _Reminders extends NoOpRoutineNotificationService {
  _Reminders(super.db);
  final cancelled = <String>[];
  final armed = <String>[];

  @override
  Future<bool> cancel(String routineId) async {
    cancelled.add(routineId);
    return true;
  }

  @override
  Future<bool> schedule(Routine routine) async {
    armed.add(routine.id);
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late AppDatabase db;
  final key = List<int>.generate(32, (i) => (i * 7 + 1) % 256);
  const day = '2026-12-21';
  final at = DateTime.utc(2026, 12, 21, 9);

  /// What the app does on an account change.
  Future<void> use(String? user) async {
    ScopeService.setCurrentUserId(user);
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    await OwnedRows.adopt(db);
  }

  Future<int> count(String table) async =>
      (await db.customSelect('SELECT id FROM "$table"').get()).length;

  HealthDailyLog health(String id, int calories) => HealthDailyLog(
    id: id,
    date: day,
    caloriesConsumed: calories,
    protein: 1,
    carbs: 1,
    fats: 1,
    waterMl: 1,
    sleepHours: 7,
    workoutCompleted: false,
    cardioMinutes: 0,
    stretchCompleted: false,
    createdAt: at,
    updatedAt: at,
  );

  DailyAlignmentLog alignment(String id, double score) => DailyAlignmentLog(
    id: id,
    date: day,
    alignmentScore: score,
    createdAt: at,
    updatedAt: at,
  );

  Course course(String id, String name) => Course(
    id: id,
    name: name,
    type: 'course',
    startDate: day,
    createdAt: at,
    updatedAt: at,
  );

  LongTermGoal goal(String id) => LongTermGoal(
    id: id,
    horizon: '1y',
    title: 'goal $id',
    description: '',
    targetDate: '2027-12-31',
    createdAt: at,
    updatedAt: at,
  );

  ComputedAlignmentDay computed(int score) => ComputedAlignmentDay(
    dateKey: day,
    overallScore: score,
    routineScore: score,
    completenessRatio: 1,
    reasons: const AlignmentReason(
      plannedCount: 1,
      doneCount: 1,
      partialCount: 0,
      missedCount: 0,
      adHocBonusCount: 0,
      confidence: 'high',
      topPositive: [],
      topNegative: [],
      notes: '',
    ),
  );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_018_repos_');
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

  test('a day of health and of alignment is kept for each account and the '
      'guest', () async {
    final healthWrite = HealthWriteRepositoryImpl(db);
    final healthRead = HealthReadRepositoryImpl(db);
    final lifeWrite = LifeWriteRepositoryImpl(db);
    final lifeRead = LifeReadRepositoryImpl(db);

    await use('acct-a');
    await healthWrite.insertHealthDailyLog(health('a-day', 100));
    await lifeWrite.insertDailyAlignmentLog(alignment('a-day', 0.25));
    // A second write of the same day stays one row of the same account.
    await healthWrite.insertHealthDailyLog(health('a-day', 110));

    await use('acct-b');
    expect(await healthRead.getHealthDailyLog(day), isNull);
    expect(await healthRead.getHealthDailyLogsPaginated(limit: 10), isEmpty);
    expect(await lifeRead.getLifeDailyLogsPaginated(limit: 10), isEmpty);
    await healthWrite.insertHealthDailyLog(health('b-day', 200));
    await lifeWrite.insertDailyAlignmentLog(alignment('b-day', 0.5));
    expect((await healthRead.getHealthDailyLog(day))?.caloriesConsumed, 200);

    await use(null);
    expect(await healthRead.getHealthDailyLog(day), isNull);
    expect(await lifeRead.getLifeDailyLogsPaginated(limit: 10), isEmpty);
    await healthWrite.insertHealthDailyLog(health('g-day', 300));
    await lifeWrite.insertDailyAlignmentLog(alignment('g-day', 0.75));

    for (final (user, id, calories, score) in [
      ('acct-a', 'a-day', 110, 0.25),
      ('acct-b', 'b-day', 200, 0.5),
      (null, 'g-day', 300, 0.75),
    ]) {
      await use(user);
      final log = await healthRead.getHealthDailyLog(day);
      expect(log?.id, id, reason: '$user');
      expect(log?.caloriesConsumed, calories, reason: '$user');
      expect(
        [
          for (final l in await healthRead.getHealthDailyLogsPaginated(
            limit: 10,
          ))
            l.id,
        ],
        [id],
        reason: '$user',
      );
      final days = await lifeRead.getLifeDailyLogsPaginated(limit: 10);
      expect([for (final l in days) l.id], [id], reason: '$user');
      expect(days.single.alignmentScore, score, reason: '$user');
    }
    expect(await count('health_daily_logs'), 3);
    expect(await count('daily_alignment_logs'), 3);
  });

  test('goals of one account are not shown to another', () async {
    final lifeWrite = LifeWriteRepositoryImpl(db);
    final lifeRead = LifeReadRepositoryImpl(db);
    await use('acct-a');
    await lifeWrite.insertLongTermGoal(goal('a-goal'));
    await use('acct-b');
    expect(await lifeRead.getLongTermGoals(), isEmpty);
    await lifeWrite.insertLongTermGoal(goal('b-goal'));
    expect(
      [for (final g in await lifeRead.getLongTermGoals()) g.id],
      ['b-goal'],
    );
    await use('acct-a');
    expect(
      [for (final g in await lifeRead.getLongTermGoals()) g.id],
      ['a-goal'],
    );
  });

  test(
    'courses, study logs and the weekly plan stay with their account',
    () async {
      final write = EducationWriteRepositoryImpl(db);
      final read = EducationReadRepositoryImpl(db);
      final courses = CoursesRepository(db);
      final plan = StudyPlanService(db);
      final study = StudyLogService(db);

      await use('acct-a');
      await courses.upsertCourse(
        id: 'a-course',
        name: 'old name',
        type: 'course',
        platform: 'web',
        startDate: day,
        progressPct: 40,
      );
      // The write of the domain keeps what only the screen of courses sets.
      await write.insertCourse(course('a-course', 'a name'));
      await study.logStudy(minutes: 25, courseName: 'a name');
      expect(await plan.saveWeeklyPlan({'a-course': 60}), 1);

      await use('acct-b');
      expect(await read.getActiveCourses(), isEmpty);
      expect(await courses.getCourses(), isEmpty);
      expect(await courses.getCourse('a-course'), isNull);
      expect(await read.getEducationDailyLogsPaginated(limit: 10), isEmpty);
      expect(await plan.loadWeeklyPlan(), isEmpty);
      await courses.softDeleteCourse('a-course');
      await write.insertCourse(course('b-course', 'b name'));
      // A study session is not written into the course of another account.
      expect(await study.logStudy(minutes: 10, courseId: 'a-course'), isFalse);
      expect(await study.logStudy(minutes: 15, courseId: 'b-course'), isTrue);
      final now = DateTime.now();
      expect(await study.minutesByCourse(now, now), {'b name': 15});
      // A course of another account is not planned.
      expect(await plan.saveWeeklyPlan({'a-course': 0, 'b-course': 30}), 1);
      expect(await plan.saveWeeklyPlan({'a-course': 90}), 0);
      expect(await plan.loadWeeklyPlan(), {'b-course': 30});
      expect(
        [for (final c in await read.getActiveCourses()) c.id],
        ['b-course'],
      );

      await use('acct-a');
      final mine = await courses.getCourse('a-course');
      expect(mine?.name, 'a name');
      expect(mine?.platform, 'web');
      expect(mine?.progressPct, 40);
      expect(mine?.deletedAt, isNull);
      expect([for (final c in await courses.getCourses()) c.id], ['a-course']);
      expect(
        await read.getEducationDailyLogsPaginated(limit: 10),
        hasLength(1),
      );
      expect(await study.minutesByCourse(DateTime.now(), DateTime.now()), {
        'a name': 25,
      });
      expect(await plan.loadWeeklyPlan(), {'a-course': 60});
      expect(await plan.saveWeeklyPlan({'a-course': 0}), 0);
      expect(await plan.loadWeeklyPlan(), isEmpty);
      await courses.softDeleteCourse('a-course');
      expect(await read.getActiveCourses(), isEmpty);

      await use('acct-b');
      expect(await plan.loadWeeklyPlan(), {'b-course': 30});
      expect([for (final c in await courses.getCourses()) c.id], ['b-course']);
    },
  );

  test('assets, records and reminders of one account are out of reach of '
      'another', () async {
    final repo = AssetsRepository(db);
    await use('acct-a');
    final asset = await repo.upsertAsset(name: 'car', kind: 'vehicle');
    final record = await repo.insertRecord(
      assetId: asset,
      type: 'service',
      date: DateTime(2026, 12, 1),
    );
    final reminder = await repo.upsertReminder(
      assetId: asset,
      title: 'oil',
      dueDate: '2027-01-10',
    );
    final first = (await repo.getReminders(asset)).single;
    await repo.upsertReminder(
      id: reminder,
      assetId: asset,
      title: 'oil change',
      dueDate: '2027-01-10',
    );
    final changed = (await repo.getReminders(asset)).single;
    expect(changed.title, 'oil change');
    expect(changed.createdAt, first.createdAt);

    await use('acct-b');
    expect(await repo.getAssets(), isEmpty);
    expect(await repo.getAsset(asset), isNull);
    expect(await repo.getRecords(asset), isEmpty);
    expect(await repo.getReminders(asset), isEmpty);
    expect(await repo.getAllActiveReminders(), isEmpty);
    await repo.updateMileage(asset, 999);
    await repo.setRecordFinanceTx(record, 'tx-b');
    expect(await repo.softDeleteRecord(record), isNull);
    await repo.softDeleteReminder(reminder);
    await repo.softDeleteAsset(asset);

    await use('acct-a');
    final mine = await repo.getAsset(asset);
    expect(mine, isNotNull);
    expect(mine!.mileageKm, isNot(999));
    expect([for (final r in await repo.getRecords(asset)) r.id], [record]);
    expect((await repo.getRecords(asset)).single.financeTxId, isNull);
    expect(
      [for (final r in await repo.getAllActiveReminders()) r.id],
      [reminder],
    );

    await repo.upsertAsset(id: asset, name: 'car 2', kind: 'vehicle');
    expect((await repo.getAssets()).single.name, 'car 2');
    await repo.updateMileage(asset, 1200);
    expect((await repo.getAsset(asset))?.mileageKm, 1200);
    await repo.setRecordFinanceTx(record, 'tx-a');
    expect(await repo.softDeleteRecord(record), 'tx-a');
    expect(await repo.getRecords(asset), isEmpty);
    await repo.softDeleteReminder(reminder);
    expect(await repo.getReminders(asset), isEmpty);
    expect(await repo.getAllActiveReminders(), isEmpty);
    await repo.softDeleteAsset(asset);
    expect(await repo.getAssets(), isEmpty);
  });

  test('the alignment of a day and the entries of today are read per '
      'account', () async {
    final routines = RoutineRepository(db);
    final alignment = AlignmentRepositoryImpl(db);
    final today = TodayRepositoryImpl(db);
    final entries = CrossModuleWriteRepositoryImpl(db);
    final entriesRead = CrossModuleReadRepositoryImpl(db);
    Future<int?> score() async =>
        (await db.selectOwn(db.alignmentDays).getSingleOrNull())?.overallScore;

    await use('acct-a');
    final routine = await routines.createCustom(
      name: 'walk',
      moduleType: 'life',
      frequency: 'daily',
    );
    await routines.markCompleted(routine, DateTime(2026, 12, 21));
    await entries.insertDailyEntry(
      DailyEntry(
        id: 'a-entry',
        date: day,
        hasHealthEntry: true,
        hasEducationEntry: false,
        hasFinanceEntry: false,
        hasLifeEntry: true,
        createdAt: at,
        updatedAt: at,
      ),
    );
    final snapshot = await alignment.fetchDaySnapshot(day);
    expect(snapshot.expectedRoutinesCount, 1);
    expect(snapshot.plannedDone, 1);
    await alignment.upsertAlignmentDay(day, computed(80));
    await alignment.upsertAlignmentDay(day, computed(85));
    expect(await score(), 85);

    await use('acct-b');
    final other = await alignment.fetchDaySnapshot(day);
    expect(other.expectedRoutinesCount, 0);
    expect(other.plannedDone, 0);
    expect(await today.getRoutineLog(routine, day), isNull);
    expect(await today.hasDailyEntryFlag(day, 'health'), isFalse);
    expect(await entriesRead.getDailyEntry(day), isNull);
    expect(await score(), isNull);
    await alignment.upsertAlignmentDay(day, computed(10));
    expect(await score(), 10);

    await use('acct-a');
    expect(await score(), 85);
    expect(await today.getRoutineLog(routine, day), isNotNull);
    expect(await today.hasDailyEntryFlag(day, 'health'), isTrue);
    expect(await today.hasDailyEntryFlag(day, 'education'), isFalse);
    expect((await entriesRead.getDailyEntry(day))?.id, 'a-entry');
    expect(await count('alignment_days'), 2);
  });

  test('the repositories of the running app follow the account', () async {
    await use('acct-a');
    await AssetsRepository(db).upsertAsset(name: 'a car', kind: 'vehicle');
    await CoursesRepository(
      db,
    ).upsertCourse(name: 'a course', type: 'course', startDate: day);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        ...homeWidgetWiringOverrides,
      ],
    );
    addTearDown(container.dispose);
    final providers = <Object Function()>[
      () => container.read(assetsRepositoryProvider),
      () => container.read(coursesRepositoryProvider),
      () => container.read(studyPlanServiceProvider),
      () => container.read(crossModuleReadRepositoryProvider),
      () => container.read(healthReadRepositoryProvider),
      () => container.read(educationReadRepositoryProvider),
      () => container.read(lifeReadRepositoryProvider),
      () => container.read(alignmentRepositoryProvider),
    ];
    final before = [for (final read in providers) read()];
    expect(
      await container.read(assetsRepositoryProvider).getAssets(),
      hasLength(1),
    );
    expect(
      await container.read(coursesRepositoryProvider).getCourses(),
      hasLength(1),
    );

    await use('acct-b');
    await container.pump();
    final after = [for (final read in providers) read()];
    for (var i = 0; i < providers.length; i++) {
      expect(identical(before[i], after[i]), isFalse, reason: '$i');
    }
    expect(await container.read(assetsRepositoryProvider).getAssets(), isEmpty);
    expect(
      await container.read(coursesRepositoryProvider).getCourses(),
      isEmpty,
    );
    expect(
      await container.read(educationReadRepositoryProvider).getActiveCourses(),
      isEmpty,
    );
  });

  test('the services of the running app follow the account', () async {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    await use('acct-a');
    await container
        .read(routineRepositoryProvider)
        .createCustom(name: 'a', moduleType: 'life', frequency: 'daily');
    await container.read(programsRepositoryProvider).enroll('p1');
    final reads = <Object Function()>[
      () => container.read(routineRepositoryProvider),
      () => container.read(programsRepositoryProvider),
      () => container.read(summaryRepositoryProvider),
      () => container.read(studyLogServiceProvider),
    ];
    final before = [for (final read in reads) read()];
    await use('acct-b');
    await container.pump();
    for (var i = 0; i < reads.length; i++) {
      expect(identical(before[i], reads[i]()), isFalse, reason: '$i');
    }
    expect(
      await container.read(routineRepositoryProvider).listActive(),
      isEmpty,
    );
    expect(
      await container.read(programsRepositoryProvider).allEnrollments(),
      isEmpty,
    );
  });

  test(
    'the reminders follow each change of account until it is disposed',
    () async {
      final routines = RoutineRepository(db);
      final reminders = _Reminders(db);
      Future<String> add(String name) => routines.createCustom(
        name: name,
        moduleType: 'life',
        frequency: 'daily',
        metadata: {'reminderTime': '08:00'},
      );
      await use('acct-a');
      final a = await add('a');
      await use('acct-b');
      final b = await add('b');
      await use('acct-a');

      final follow = AccountRowsFollow(db, reminders);
      await follow.start();
      expect(reminders.cancelled, [b]);
      expect(reminders.armed, [a]);

      reminders.cancelled.clear();
      reminders.armed.clear();
      ScopeService.setCurrentUserId('acct-b');
      await pumpEventQueue();
      await follow.run();
      expect(reminders.cancelled, contains(a));
      expect(reminders.cancelled, isNot(contains(b)));
      expect(reminders.armed, contains(b));
      expect(reminders.armed, isNot(contains(a)));

      follow.dispose();
      reminders.cancelled.clear();
      reminders.armed.clear();
      ScopeService.setCurrentUserId('acct-a');
      await pumpEventQueue();
      await follow.run();
      expect(reminders.cancelled, isEmpty);
      expect(reminders.armed, isEmpty);
    },
  );

  test('the follower of the running app is one per database', () async {
    final reminders = _Reminders(db);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        routineNotificationServiceProvider.overrideWithValue(reminders),
      ],
    );
    final follow = container.read(accountRowsFollowProvider);
    expect(container.read(accountRowsFollowProvider), same(follow));
    await use('acct-a');
    final a = await RoutineRepository(db).createCustom(
      name: 'a',
      moduleType: 'life',
      frequency: 'daily',
      metadata: {'reminderTime': '08:00'},
    );
    await follow.start();
    expect(reminders.armed, [a]);
    container.dispose();
    reminders.armed.clear();
    ScopeService.setCurrentUserId('acct-b');
    await pumpEventQueue();
    await follow.run();
    expect(reminders.armed, isEmpty);
  });
}
