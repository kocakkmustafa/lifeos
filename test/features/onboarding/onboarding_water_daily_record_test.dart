import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/onboarding/domain/onboarding_v2_seeder.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import '../../helpers/health_value_gate_fake.dart';

void main() {
  late Directory fixture;
  late AppDatabase db;
  late OnboardingV2Seeder seeder;
  final visible = <double>[];
  String today() => DateTime.now().toIso8601String().substring(0, 10);
  AppDatabase open() => AppDatabase.forTesting(
    NativeDatabase(File('${fixture.path}/water.sqlite')),
  );

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_water_record_');
    db = open();
    visible.clear();
    seeder = OnboardingV2Seeder(
      RoutineRepository(db),
      db,
      waterSink: (ml, _) async => visible.add(ml),
    );
  });
  tearDown(() async {
    await db.close();
    await fixture.delete(recursive: true);
  });

  Future<HealthDailyLogData> row() async =>
      (await db.select(db.healthDailyLogs).get()).single;

  test('L2-173: without the consent the first water is not kept', () async {
    bindFakeHealthGate();
    await expectLater(
      seeder.logFirstWater(cups: 2),
      throwsA(isA<HealthValueNotAllowed>()),
    );
    expect(await db.select(db.healthDailyLogs).get(), isEmpty);
    expect(visible, isEmpty);
  });

  test('same date adds 500+750 once each and survives real reopen', () async {
    await seeder.logFirstWater(cups: 2);
    final original = await row();
    await seeder.logFirstWater(cups: 3);
    expect((await row()).waterMl, 1250);
    expect((await row()).id, original.id);
    expect((await row()).createdAt, original.createdAt);
    expect(visible, [500, 750]);
    await db.close();
    db = open();
    expect((await row()).waterMl, 1250);
    expect((await row()).id, original.id);
  });

  test('existing nutrition sleep workout and identity survive water', () async {
    final old = DateTime(2026, 1, 2, 3, 4, 5);
    await db
        .into(db.healthDailyLogs)
        .insert(
          HealthDailyLogsCompanion.insert(
            id: 'existing-day',
            date: today(),
            caloriesConsumed: 1800,
            protein: 90,
            carbs: 120,
            fats: 60,
            waterMl: 200,
            sleepHours: 7.5,
            workoutCompleted: true,
            cardioMinutes: 30,
            stretchCompleted: true,
            createdAt: old,
            updatedAt: old,
          ),
        );
    final original = await row();
    await seeder.logFirstWater(cups: 2);
    final actual = await row();
    expect(
      actual,
      original.copyWith(waterMl: 700, updatedAt: actual.updatedAt),
    );
    expect(actual.updatedAt.isAfter(old), isTrue);
    expect(visible, [500]);
  });

  test('concurrent same-day calls retain every increment', () async {
    await Future.wait([
      seeder.logFirstWater(cups: 1),
      seeder.logFirstWater(cups: 2),
      seeder.logFirstWater(cups: 3),
    ]);
    expect((await row()).waterMl, 1500);
    expect(visible, [250, 500, 750]);
  });

  for (final event in ['INSERT', 'UPDATE']) {
    test('SQL $event ABORT never publishes water and can retry', () async {
      if (event == 'UPDATE') await seeder.logFirstWater(cups: 1);
      visible.clear();
      await db.customStatement('''
        CREATE TRIGGER deny_water BEFORE $event ON health_daily_logs
        BEGIN SELECT RAISE(ABORT, 'fixture'); END
      ''');
      await expectLater(
        seeder.logFirstWater(cups: 2),
        throwsA(isA<Exception>()),
      );
      expect(visible, isEmpty);
      final rows = await db.select(db.healthDailyLogs).get();
      expect(
        rows.map((r) => r.waterMl).toList(),
        event == 'UPDATE' ? [250] : [],
      );
      await db.customStatement('DROP TRIGGER deny_water');
      await seeder.logFirstWater(cups: 2);
      expect((await row()).waterMl, event == 'UPDATE' ? 750 : 500);
      expect(visible, [500]);
    });
  }

  for (final cups in [-1, 0]) {
    test('invalid $cups cups writes neither storage', () async {
      await expectLater(seeder.logFirstWater(cups: cups), throwsArgumentError);
      expect(visible, isEmpty);
      expect(await db.select(db.healthDailyLogs).get(), isEmpty);
    });
  }

  for (final event in ['INSERT', 'UPDATE']) {
    test(
      'silent $event IGNORE is not success; explicit retry recovers',
      () async {
        if (event == 'UPDATE') await seeder.logFirstWater(cups: 1);
        visible.clear();
        await db.customStatement('''
        CREATE TRIGGER ignore_water BEFORE $event ON health_daily_logs
        BEGIN SELECT RAISE(IGNORE); END
      ''');
        await expectLater(seeder.logFirstWater(cups: 2), throwsStateError);
        expect(visible, isEmpty);
        expect(
          (await db.select(db.healthDailyLogs).get()).map((r) => r.waterMl),
          event == 'UPDATE' ? [250] : <int>[],
        );
        await db.customStatement('DROP TRIGGER ignore_water');
        await seeder.logFirstWater(cups: 2);
        expect((await row()).waterMl, event == 'UPDATE' ? 750 : 500);
      },
    );
  }

  test('post-update corruption fails readback and rolls back', () async {
    await seeder.logFirstWater(cups: 1);
    final original = await row();
    visible.clear();
    await db.customStatement('''
      CREATE TRIGGER tamper_water AFTER UPDATE ON health_daily_logs
      BEGIN UPDATE health_daily_logs SET water_ml=999 WHERE id=NEW.id; END
    ''');
    await expectLater(seeder.logFirstWater(cups: 2), throwsStateError);
    expect(await row(), original);
    expect(visible, isEmpty);
  });

  test(
    'archived day is not revived or modified by first-water setup',
    () async {
      await seeder.logFirstWater(cups: 1);
      await db.customStatement(
        'UPDATE health_daily_logs SET deleted_at=1780000000',
      );
      final original = await row();
      visible.clear();
      await expectLater(seeder.logFirstWater(cups: 2), throwsStateError);
      expect(await row(), original);
      expect(visible, isEmpty);
    },
  );

  test(
    'independent seeders use atomic DB increment, not read-modify-write',
    () async {
      final second = OnboardingV2Seeder(RoutineRepository(db), db);
      await Future.wait([
        seeder.logFirstWater(cups: 2),
        second.logFirstWater(cups: 3),
      ]);
      expect((await row()).waterMl, 1250);
    },
  );

  test(
    'queued tap keeps its date over midnight; different day has its own id',
    () async {
      var clock = DateTime(2026, 9, 13, 23, 59, 59);
      final entered = Completer<void>();
      final release = Completer<void>();
      final dates = <DateTime>[];
      final timed = OnboardingV2Seeder(
        RoutineRepository(db),
        db,
        now: () => clock,
        waterSink: (ml, date) async {
          dates.add(date);
          if (!entered.isCompleted) {
            entered.complete();
            await release.future;
          }
        },
      );
      final first = timed.logFirstWater(cups: 1);
      await entered.future;
      final queued = timed.logFirstWater(cups: 2);
      clock = DateTime(2026, 9, 14, 0, 0, 1);
      final tomorrow = timed.logFirstWater(cups: 3);
      release.complete();
      await Future.wait([first, queued, tomorrow]);
      final rows = await (db.select(
        db.healthDailyLogs,
      )..orderBy([(t) => OrderingTerm.asc(t.date)])).get();
      expect(rows.map((r) => r.date), ['2026-09-13', '2026-09-14']);
      expect(rows.map((r) => r.waterMl), [750, 750]);
      expect(rows.map((r) => r.id).toSet(), hasLength(2));
      expect(dates.map((date) => date.day), [13, 13, 14]);
    },
  );

  test('old seeder cannot write after wipe; fresh seeder can', () async {
    await BackupLifecycle.wipe(() async {});
    await expectLater(
      seeder.logFirstWater(cups: 1),
      throwsA(isA<BackupOperationCancelled>()),
    );
    expect(await db.select(db.healthDailyLogs).get(), isEmpty);
    expect(visible, isEmpty);
    final fresh = OnboardingV2Seeder(RoutineRepository(db), db);
    await fresh.logFirstWater(cups: 1);
    expect((await row()).waterMl, 250);
  });

  test(
    'wipe drains blocked SQL lease; old queued work cannot recreate water',
    () async {
      final entered = Completer<void>();
      final release = Completer<void>();
      final blocker = db.transaction(() async {
        await db.select(db.healthDailyLogs).get();
        entered.complete();
        await release.future;
      });
      await entered.future;
      final pending = seeder
          .logFirstWater(cups: 1)
          .then<Object?>(
            (_) => null,
            onError: (Object error, StackTrace _) => error,
          );
      final queued = seeder
          .logFirstWater(cups: 2)
          .then<Object?>(
            (_) => null,
            onError: (Object error, StackTrace _) => error,
          );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      var erased = false;
      final wipe = BackupLifecycle.wipe(() async {
        await db.delete(db.healthDailyLogs).go();
        erased = true;
      });
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(erased, isFalse);
      release.complete();
      await blocker;
      expect(await pending, isA<BackupOperationCancelled>());
      expect(await queued, isA<BackupOperationCancelled>());
      await wipe;
      expect(erased, isTrue);
      expect(visible, isEmpty);
      expect(await db.select(db.healthDailyLogs).get(), isEmpty);
    },
  );
}
