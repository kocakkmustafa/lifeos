import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/alignment/repositories/alignment_repository.dart';
import 'package:lifeos/data/alignment/alignment_repository_impl.dart';
import 'package:lifeos/domain/alignment/services/alignment_calculator.dart';
import 'package:lifeos/domain/alignment/services/alignment_orchestrator.dart';
import 'package:lifeos/domain/today/entities/domain_event_bus.dart';

void main() {
  late AppDatabase db;
  late DomainEventBus eventBus;
  late AlignmentRepository repository;
  late AlignmentOrchestrator orchestrator;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    eventBus = DomainEventBus();
    repository = AlignmentRepositoryImpl(db);
    orchestrator = AlignmentOrchestrator(
      eventBus,
      repository,
      AlignmentCalculator(),
      const SystemClock(),
    );
  });

  tearDown(() async {
    orchestrator.dispose();
    eventBus.dispose();
    await db.close();
  });

  group('AlignmentOrchestrator Integration Flow', () {
    test(
      'Debounces rapid LogChangedEvents and writes exactly 1 AlignmentDay row to DB',
      () async {
        // 1. Setup minimal seed routines
        await db
            .into(db.routines)
            .insert(
              RoutinesCompanion.insert(
                id: 'r1',
                moduleType: 'health',
                name: 'Morning Walk',
                frequency: 'daily',
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
            );

        // 2. User rapidly ticks 'Morning Walk' checkbox and adds a self rating (Simulating 3 rapid events)
        eventBus.broadcast(
          LogChangedEvent(
            date: '2026-02-22',
            module: 'routines',
            entityType: 'routineLog',
            change: ChangeType.created,
          ),
        );
        eventBus.broadcast(
          LogChangedEvent(
            date: '2026-02-22',
            module: 'life',
            entityType: 'selfRating',
            change: ChangeType.updated,
          ),
        );
        eventBus.broadcast(
          LogChangedEvent(
            date: '2026-02-22',
            module: 'routines',
            entityType: 'routineLog',
            change: ChangeType.updated,
          ),
        );

        // 3. Yield to the 2-second buffer window defined in orchestrator.dart
        await Future.delayed(const Duration(seconds: 3));

        // 4. Verify exactly 1 computation was written to the DB
        final rows = await db.select(db.alignmentDays).get();

        expect(
          rows,
          hasLength(1),
          reason: 'Debounce failed: inserted multiple rows or no rows',
        );
        expect(rows.first.date, '2026-02-22');

        // Since there are 0 logs actually stored against that routine yet, the ratio will reflect 0/1 done
        expect(rows.first.routineScore, 0);
      },
    );

    test('Orchestrator correctly ignores non-alignment events', () async {
      // Broadcast a finance logging event (doesn't affect routines or ratings)
      eventBus.broadcast(
        LogChangedEvent(
          date: '2026-02-23',
          module: 'finance',
          entityType: 'transaction',
          change: ChangeType.created,
        ),
      );

      await Future.delayed(const Duration(seconds: 3));

      final rows = await db.select(db.alignmentDays).get();
      expect(
        rows,
        isEmpty,
        reason:
            'Orchestrator computed alignments for an unrelated finance event.',
      );
    });
  });
}
