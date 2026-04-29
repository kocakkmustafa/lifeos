import 'package:lifeos/domain/repositories/write/life_write_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/data/mappers/life/life_mappers.dart';
import 'package:lifeos/domain/models/life/life_profile.dart';
import 'package:lifeos/domain/models/life/daily_alignment_log.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';

class LifeWriteRepositoryImpl implements LifeWriteRepository {
  final AppDatabase db;
  final _uuid = const Uuid();

  LifeWriteRepositoryImpl(this.db);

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
    
    String? existingId;
    if (companion.date.present) {
      final existing = await (db.select(db.dailyAlignmentLogs)
            ..where((t) => t.date.equals(companion.date.value)))
          .getSingleOrNull();
      existingId = existing?.id;
    }

    final prepared = companion.copyWith(
      id: companion.id.present ? companion.id : Value(existingId ?? _uuid.v4()),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    await db.into(db.dailyAlignmentLogs).insert(prepared, mode: InsertMode.replace);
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
    await db.into(db.longTermGoals).insert(prepared, mode: InsertMode.replace);
  }
}
