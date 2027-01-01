import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/life_plan_story_writes.dart'
    show kLifePlanKind;
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/domain/repositories/write/life_write_repository.dart';
import 'package:lifeos/domain/write_gate/write_types.dart' show WriteOp;
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/today/entities/domain_event_bus.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/data/mappers/life/life_mappers.dart';
import 'package:lifeos/domain/models/life/life_profile.dart';
import 'package:lifeos/domain/models/life/daily_alignment_log.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';

class LifeWriteRepositoryImpl implements LifeWriteRepository {
  final AppDatabase db;

  /// v2 E4: bkz. FinanceWriteRepositoryImpl'deki not (L-056 kalan yarısı).
  final DomainEventBus? domainEventBus;
  final _uuid = const Uuid();

  LifeWriteRepositoryImpl(this.db, {this.domainEventBus});

  @override
  Future<void> insertLifeProfile(LifeProfile profile) async {
    final now = DateTime.now().toUtc();
    final companion = profile.toCompanion();
    final prepared = companion.copyWith(
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    await db.into(db.lifeProfiles).insert(prepared, mode: InsertMode.replace);
  }

  @override
  Future<void> insertDailyAlignmentLog(DailyAlignmentLog log) async {
    final now = DateTime.now().toUtc();
    final companion = log.toCompanion();

    final owner = OwnedRows.forWrite();
    String? existingId;
    if (companion.date.present) {
      final existing = await (db.selectOwn(
        db.dailyAlignmentLogs,
      )..where((t) => t.date.equals(companion.date.value))).getSingleOrNull();
      existingId = existing?.id;
    }

    final prepared = companion.copyWith(
      ownerRef: Value(owner),
      id: companion.id.present ? companion.id : Value(existingId ?? _uuid.v4()),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    await db
        .into(db.dailyAlignmentLogs)
        .insert(prepared, mode: InsertMode.replace);

    if (prepared.date.present && domainEventBus != null) {
      domainEventBus!.broadcast(
        LogChangedEvent(
          date: prepared.date.value,
          module: 'life',
          entityType: 'alignment_log',
          change: ChangeType.created,
        ),
      );
    }
  }

  @override
  Future<void> insertLongTermGoal(LongTermGoal goal) async {
    final now = DateTime.now().toUtc();
    final companion = goal.toCompanion();
    final prepared = companion.copyWith(
      id: companion.id.present ? companion.id : Value(_uuid.v4()),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    final owner = OwnerAtWrite.now();
    final goals = SingleStoreRows(db, db.longTermGoals);
    final id = prepared.id.value;
    final written = await db.transaction(() async {
      if (await goals.holds(owner.ownerRef)) return false;
      await db
          .into(db.longTermGoals)
          .insert(prepared, mode: InsertMode.replace);
      return true;
    });
    if (written) return;
    // L2-229: for an owner handed over to the record store only there, and
    // behind the write gate like every record.
    await ownedGateWrite<void>(
      db,
      kind: kLifePlanKind,
      op: await goals.byId(owner.ownerRef, id) == null
          ? WriteOp.create
          : WriteOp.update,
      recordId: id,
      owner: owner,
      body: () => goals.replace(
        owner.ownerRef,
        prepared.copyWith(ownerRef: Value(owner.ownerRef)),
      ),
    );
  }
}
