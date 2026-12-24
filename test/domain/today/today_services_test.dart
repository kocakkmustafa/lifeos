import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/today/entities/today_card_type.dart';
import 'package:lifeos/domain/today/entities/card_completion_status.dart';
import 'package:lifeos/domain/today/services/completion_evaluators.dart';
import 'package:lifeos/domain/today/services/config_integrity_service.dart';
import 'package:lifeos/data/repositories/today_config_repository.dart';
import 'package:lifeos/data/repositories/today_repository_impl.dart';

void main() {
  late AppDatabase db;
  late CompletionEvaluators evaluators;
  late ConfigIntegrityService integrityService;
  late TodayConfigRepository configRepo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final repository = TodayRepositoryImpl(db);
    evaluators = CompletionEvaluators(repository);
    integrityService = ConfigIntegrityService(repository);
    configRepo = TodayConfigRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('Today Builder - CompletionEvaluators', () {
    test('Workout starting state is notStarted', () async {
      final res = await evaluators.evaluate(
        TodayCardType.healthWorkout,
        '2026-02-22',
        {},
      );
      expect(res.status, CardCompletionStatus.notStarted);
      expect(res.progress, 0.0);
    });

    test('Workout evaluates to done when module flag is true', () async {
      // Insert a daily entry simulating a completed workout/health block
      await db
          .into(db.dailyEntries)
          .insert(
            DailyEntriesCompanion.insert(
              id: '2026-02-22',
              date: '2026-02-22',
              hasHealthEntry: true,
              hasEducationEntry: false,
              hasFinanceEntry: false,
              hasLifeEntry: false,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );

      final res = await evaluators.evaluate(
        TodayCardType.healthWorkout,
        '2026-02-22',
        {},
      );
      expect(res.status, CardCompletionStatus.done);
      expect(res.progress, 1.0);
    });

    test('Routine evaluates to partial or done cleanly', () async {
      await db
          .into(db.routines)
          .insert(
            RoutinesCompanion.insert(
              id: 'r1',
              name: 'Morning Walk',
              moduleType: 'health',
              frequency: 'daily',
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );

      // Test zero state
      var res = await evaluators.evaluate(TodayCardType.routine, '2026-02-22', {
        'routineId': 'r1',
      });
      expect(res.status, CardCompletionStatus.notStarted);

      // Test partial
      await db
          .into(db.routineLogs)
          .insert(
            RoutineLogsCompanion.insert(
              id: 'l1',
              routineId: 'r1',
              date: '2026-02-22',
              completed: false,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );

      res = await evaluators.evaluate(TodayCardType.routine, '2026-02-22', {
        'routineId': 'r1',
      });
      expect(res.status, CardCompletionStatus.partial);
      expect(res.progress, 0.5);

      // Test done
      await db
          .into(db.routineLogs)
          .insert(
            RoutineLogsCompanion.insert(
              id: 'l1',
              routineId: 'r1',
              date: '2026-02-22',
              completed: true,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
            mode: InsertMode.replace,
          );

      res = await evaluators.evaluate(TodayCardType.routine, '2026-02-22', {
        'routineId': 'r1',
      });
      expect(res.status, CardCompletionStatus.done);
      expect(res.progress, 1.0);
    });
  });

  group('Today Builder - ConfigIntegrityService', () {
    test('normalize catches routines that were deleted', () async {
      // Create a config pointing to a routine that does NOT exist
      await configRepo.upsert(
        TodayCardConfigsCompanion.insert(
          id: 'c1',
          cardType: 'routine',
          module: 'health',
          position: 0,
          payloadJson: const Value('{"routineId": "r_missing"}'),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      final report = await integrityService.normalize();

      expect(report.disabledConfigs, 1);

      final savedConfigs = await configRepo.getAll();
      expect(savedConfigs.first.isEnabled, false);
      expect(savedConfigs.first.disableReason, 'missing_routine: r_missing');
    });

    test('normalize repairs overlapping positions', () async {
      await configRepo.upsert(
        TodayCardConfigsCompanion.insert(
          id: 'c1',
          cardType: 'healthWorkout',
          module: 'health',
          position: 0,
          payloadJson: const Value('{}'),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      await configRepo.upsert(
        TodayCardConfigsCompanion.insert(
          id: 'c2',
          cardType: 'educationStudy',
          module: 'education',
          position: 0, // Duplicate position!
          payloadJson: const Value('{}'),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      await integrityService.normalize();

      final configs = await configRepo.getAll();
      expect(configs[0].id, 'c1');
      expect(configs[0].position, 0);
      expect(configs[1].id, 'c2');
      expect(configs[1].position, 1);
    });

    test(
      'normalize safely turns off unknown config types without deleting',
      () async {
        await configRepo.upsert(
          TodayCardConfigsCompanion.insert(
            id: 'c1',
            cardType: 'magic_teleport', // Does not exist in enum
            module: 'life',
            position: 2,
            isEnabled: const Value(true),
            payloadJson: const Value('{}'),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );

        final report = await integrityService.normalize();
        expect(report.disabledConfigs, 1);

        final configs = await configRepo.getAll();
        expect(configs.length, 1); // Not deleted!
        expect(configs.first.isEnabled, false); // Disabled
        expect(configs.first.disableReason, 'unknown_type: magic_teleport');
      },
    );
  });
}
