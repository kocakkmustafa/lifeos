import 'package:lifeos/data/repositories/write/day_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/domain/write_gate/write_types.dart' show WriteOp;
import 'package:lifeos/domain/repositories/write/cross_module_write_repository.dart';
import 'package:lifeos/data/database/app_database.dart' as db;
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/domain/today/entities/domain_event_bus.dart';
import 'package:lifeos/data/mappers/cross_module/cross_module_mappers.dart';
import 'package:lifeos/domain/models/cross_module/daily_entry.dart';
import 'package:lifeos/domain/models/cross_module/legacy_weekly_summary.dart';
import 'package:lifeos/domain/models/cross_module/legacy_monthly_summary.dart';
import 'package:lifeos/domain/models/cross_module/routine_log.dart';

class CrossModuleWriteRepositoryImpl implements CrossModuleWriteRepository {
  final db.AppDatabase _db;
  final DomainEventBus? domainEventBus;
  final _uuid = const Uuid();

  CrossModuleWriteRepositoryImpl(this._db, {this.domainEventBus});

  @override
  Future<void> insertDailyEntry(DailyEntry entry) async {
    final now = DateTime.now().toUtc();
    final companion = entry.toCompanion();
    // L2-044: the owner is taken once; the day's row of this owner is ONE
    // journaled write (kind daily_entry) when the gate is bound.
    final owner = OwnerAtWrite.now();
    Future<void> write() async {
      // An id read earlier under another account never replaces that
      // account's row (the insert replaces by id).
      if (companion.id.present) {
        final id = companion.id.value;
        final own = await (selectOf(
          _db,
          owner,
          _db.dailyEntries,
        )..where((t) => t.id.equals(id))).get();
        // Only whether the id is taken: the other row itself is never read.
        if (own.isEmpty &&
            (await _db
                    .customSelect(
                      'SELECT 1 FROM "daily_entries" WHERE "id" = ? LIMIT 1',
                      variables: [Variable.withString(id)],
                      readsFrom: {_db.dailyEntries},
                    )
                    .get())
                .isNotEmpty) {
          throw const NotOwnedRecord();
        }
      }
      String? existingId;
      if (companion.date.present) {
        final existing = DayWrites.shown(
          await (selectOf(
            _db,
            owner,
            _db.dailyEntries,
          )..where((t) => t.date.equals(companion.date.value))).get(),
          (r) => r.ownerRef,
          owner.rowOwner,
        );
        existingId = existing?.id;
      }
      final prepared = companion.copyWith(
        ownerRef: Value(owner.rowOwner),
        id: companion.id.present
            ? companion.id
            : Value(existingId ?? _uuid.v4()),
        createdAt: companion.createdAt.present
            ? companion.createdAt
            : Value(now),
        updatedAt: Value(now),
      );
      await _db
          .into(_db.dailyEntries)
          .insert(prepared, mode: InsertMode.replace);
    }

    if (companion.date.present) {
      await ownedGateWrite<void>(
        _db,
        kind: Kinds044.dailyEntry,
        op: WriteOp.update,
        recordId: Kinds044.dailyEntryId(owner.scope, companion.date.value),
        owner: owner,
        body: write,
      );
    } else {
      await write();
    }

    if (companion.date.present && domainEventBus != null) {
      domainEventBus!.broadcast(
        LogChangedEvent(
          date: companion.date.value,
          module: 'life',
          entityType: 'daily_entry',
          change: ChangeType.created,
        ),
      );
    }
  }

  @override
  Future<void> insertWeeklySummary(LegacyWeeklySummary summary) async {
    await _db
        .into(_db.legacyWeeklySummaries)
        .insert(summary.toCompanion(), mode: InsertMode.replace);
  }

  @override
  Future<void> insertMonthlySummary(LegacyMonthlySummary summary) async {
    await _db
        .into(_db.legacyMonthlySummaries)
        .insert(summary.toCompanion(), mode: InsertMode.replace);
  }

  @override
  Future<void> upsertRoutineLogsBatch(List<RoutineLog> logs) async {
    if (logs.isEmpty) return;

    final now = DateTime.now().toUtc();
    final preparedLogs = logs.map((log) {
      final companion = log.toCompanion();
      return companion.copyWith(
        id: companion.id.present ? companion.id : Value(_uuid.v4()),
        createdAt: companion.createdAt.present
            ? companion.createdAt
            : Value(now),
        updatedAt: Value(now),
      );
    }).toList();

    await _db.batch((batch) {
      batch.insertAll(_db.routineLogs, preparedLogs, mode: InsertMode.replace);
    });

    if (domainEventBus != null) {
      final uniqueDates = logs.map((l) => l.date).toSet();
      for (final date in uniqueDates) {
        domainEventBus!.broadcast(
          LogChangedEvent(
            date: date,
            module: 'routines',
            entityType: 'routineLog',
            change: ChangeType.updated,
          ),
        );
      }
    }
  }
}
