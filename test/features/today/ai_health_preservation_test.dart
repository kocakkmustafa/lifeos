import 'dart:async';
import '../../helpers/ai_answer_confirmed.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import '../../helpers/health_value_gate_fake.dart';

void main() {
  test(
    'partial AI health action preserves omitted manual fields and identity',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final at = DateTime(2026, 10, 16);
      await db
          .into(db.healthDailyLogs)
          .insert(
            HealthDailyLogsCompanion.insert(
              id: 'manual',
              date: '2026-10-16',
              caloriesConsumed: 1800,
              protein: 80,
              carbs: 200,
              fats: 60,
              waterMl: 1500,
              sleepHours: 7,
              workoutCompleted: true,
              cardioMinutes: 30,
              stretchCompleted: true,
              createdAt: at,
              updatedAt: at,
            ),
          );
      final service = AiEntryApplyService(db);
      await service.applyConfirmed(
        const AiParseResult(
          confidence: 1,
          actions: [
            AiAction(
              type: 'health_log',
              date: '2026-10-16',
              data: {
                'type': 'health_log',
                'date': '2026-10-16',
                'sleep_hours': 8,
              },
            ),
          ],
        ),
      );
      final row = await db.select(db.healthDailyLogs).getSingle();
      expect((row.id, row.createdAt), ('manual', at));
      expect(
        (row.caloriesConsumed, row.protein, row.carbs, row.fats, row.waterMl),
        (1800, 80, 200, 60, 1500),
      );
      expect(
        (
          row.sleepHours,
          row.workoutCompleted,
          row.cardioMinutes,
          row.stretchCompleted,
        ),
        (8, true, 30, true),
      );
    },
  );
  test(
    'revoked approval after a write rolls back health and daily summary atomically',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final service = AiEntryApplyService(db);
      var checks = 0;
      await expectLater(
        service.applyConfirmed(
          const AiParseResult(
            confidence: 1,
            actions: [
              AiAction(
                type: 'health_log',
                date: '2026-10-16',
                data: {'sleep_hours': 8},
              ),
            ],
          ),
          checkCurrent: () {
            if (++checks == 4) throw StateError('synthetic revoked');
          },
        ),
        throwsStateError,
      );
      expect(checks, 4);
      expect(await db.select(db.healthDailyLogs).get(), isEmpty);
      expect(await db.select(db.dailyEntries).get(), isEmpty);
    },
  );
  test(
    'reset invalidates an active AI write and waits for its rollback',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      var checks = 0;
      final outsideTransaction = Zone.current;
      Future<void>? wipe;
      final write = AiEntryApplyService(db).applyConfirmed(
        const AiParseResult(
          confidence: 1,
          actions: [
            AiAction(
              type: 'health_log',
              date: '2026-10-16',
              data: {'sleep_hours': 8},
            ),
          ],
        ),
        checkCurrent: () {
          if (++checks == 4) {
            wipe = outsideTransaction.run(
              () => BackupLifecycle.wipe(() async {
                // Runs after the transaction/lease drains, never between its writes.
                expect(await db.select(db.healthDailyLogs).get(), isEmpty);
                expect(await db.select(db.dailyEntries).get(), isEmpty);
              }),
            );
          }
        },
      );
      await expectLater(write, throwsA(isA<BackupOperationCancelled>()));
      expect(wipe, isNotNull);
      await wipe;
    },
  );

  test('L2-173: without the consent the health part of an answer is not '
      'written', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final asked = bindFakeHealthGate();
    const answer = AiParseResult(
      confidence: 1,
      actions: [
        AiAction(
          type: 'health_log',
          date: '2026-10-16',
          data: {'type': 'health_log', 'date': '2026-10-16', 'sleep_hours': 8},
        ),
      ],
    );
    await expectLater(
      AiEntryApplyService(db).applyConfirmed(answer),
      throwsA(isA<HealthValueNotAllowed>()),
    );
    expect(await db.select(db.healthDailyLogs).get(), isEmpty);
    expect(await db.select(db.dailyEntries).get(), isEmpty);
    expect(asked.asked, hasLength(1));
    asked.yes = true;
    expect(await AiEntryApplyService(db).applyConfirmed(answer), 1);
  });
}
