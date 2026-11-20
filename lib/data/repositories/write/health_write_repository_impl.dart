import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/domain/repositories/write/health_write_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/domain/today/entities/domain_event_bus.dart';
import 'package:lifeos/data/mappers/health/health_mappers.dart';
import 'package:lifeos/domain/models/health/health_profile.dart';
import 'package:lifeos/domain/models/health/diet_target.dart';
import 'package:lifeos/domain/models/health/hydration_target.dart';
import 'package:lifeos/domain/models/health/sleep_target.dart';
import 'package:lifeos/domain/models/health/workout_program.dart';
import 'package:lifeos/domain/models/health/workout_exercise.dart';
import 'package:lifeos/domain/models/health/supplement.dart';
import 'package:lifeos/domain/models/health/health_daily_log.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';

class HealthWriteRepositoryImpl implements HealthWriteRepository {
  final AppDatabase db;
  final DomainEventBus? domainEventBus;
  final _uuid = const Uuid();

  HealthWriteRepositoryImpl(this.db, {this.domainEventBus});

  @override
  Future<void> insertHealthProfile(HealthProfile profile) async {
    final now = DateTime.now().toUtc();
    final companion = profile.toCompanion();
    final prepared = companion.copyWith(
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    await db.into(db.healthProfiles).insert(prepared, mode: InsertMode.replace);
  }

  @override
  Future<void> insertDietTarget(DietTarget target) async {
    final now = DateTime.now().toUtc();
    final companion = target.toCompanion();
    final prepared = companion.copyWith(
      id: companion.id.present ? companion.id : Value(_uuid.v4()),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    await db.into(db.dietTargets).insert(prepared, mode: InsertMode.replace);
  }

  @override
  Future<void> insertHydrationTarget(HydrationTarget target) async {
    final now = DateTime.now().toUtc();
    final companion = target.toCompanion();
    final prepared = companion.copyWith(
      id: companion.id.present ? companion.id : Value(_uuid.v4()),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    await db
        .into(db.hydrationTargets)
        .insert(prepared, mode: InsertMode.replace);
  }

  @override
  Future<void> insertSleepTarget(SleepTarget target) async {
    final now = DateTime.now().toUtc();
    final companion = target.toCompanion();
    final prepared = companion.copyWith(
      id: companion.id.present ? companion.id : Value(_uuid.v4()),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    await db.into(db.sleepTargets).insert(prepared, mode: InsertMode.replace);
  }

  @override
  Future<void> insertWorkoutProgram(WorkoutProgram program) async {
    final now = DateTime.now().toUtc();
    final companion = program.toCompanion();
    final prepared = companion.copyWith(
      id: companion.id.present ? companion.id : Value(_uuid.v4()),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    await db
        .into(db.workoutPrograms)
        .insert(prepared, mode: InsertMode.replace);
  }

  @override
  Future<void> insertWorkoutExercise(WorkoutExercise exercise) async {
    final now = DateTime.now().toUtc();
    final companion = exercise.toCompanion();
    final prepared = companion.copyWith(
      id: companion.id.present ? companion.id : Value(_uuid.v4()),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    await db
        .into(db.workoutExercises)
        .insert(prepared, mode: InsertMode.replace);
  }

  @override
  Future<void> insertSupplementList(Supplement supplement) async {
    final now = DateTime.now().toUtc();
    final companion = supplement.toCompanion();
    final prepared = companion.copyWith(
      id: companion.id.present ? companion.id : Value(_uuid.v4()),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    await db
        .into(db.supplementLists)
        .insert(prepared, mode: InsertMode.replace);
  }

  @override
  Future<void> insertHealthDailyLog(HealthDailyLog log) async {
    final now = DateTime.now().toUtc();
    final companion = log.toCompanion();

    // Since date is unique but id is PK, we handle stable ID for the same date.
    String? existingId;
    if (companion.date.present) {
      final existing = await (db.select(
        db.healthDailyLogs,
      )..where((t) => t.date.equals(companion.date.value))).getSingleOrNull();
      existingId = existing?.id;
    }

    final prepared = companion.copyWith(
      id: companion.id.present ? companion.id : Value(existingId ?? _uuid.v4()),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );

    await db
        .into(db.healthDailyLogs)
        .insert(prepared, mode: InsertMode.replace);

    if (companion.date.present && domainEventBus != null) {
      domainEventBus!.broadcast(
        LogChangedEvent(
          date: companion.date.value,
          module: 'health',
          entityType: 'daily_log',
          change: ChangeType.created,
        ),
      );
    }
  }

  /// Hive box holding raw bloodwork entry maps, keyed by UUID.
  static const String bloodworkBoxName = 'bloodwork_entries';

  @override
  Future<void> saveBloodworkEntry(Map<String, dynamic> entry) async {
    try {
      final box = Hive.isBoxOpen(bloodworkBoxName)
          ? Hive.box<Map>(bloodworkBoxName)
          : await EncryptedBoxOpener.open<Map>(bloodworkBoxName);
      final id = (entry['id'] as String?) ?? _uuid.v4();
      final stored = <String, dynamic>{
        ...entry,
        'id': id,
        'savedAt': DateTime.now().toUtc().toIso8601String(),
      };
      await box.put(id, stored);

      if (domainEventBus != null) {
        final dateIso = entry['date'] as String?;
        if (dateIso != null && dateIso.isNotEmpty) {
          final parsed = DateTime.tryParse(dateIso);
          if (parsed != null) {
            final dateKey =
                '${parsed.year.toString().padLeft(4, '0')}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
            domainEventBus!.broadcast(
              LogChangedEvent(
                date: dateKey,
                module: 'health',
                entityType: 'bloodwork',
                change: ChangeType.created,
              ),
            );
          }
        }
      }
    } catch (e) {
      debugPrint('HealthWriteRepository.saveBloodworkEntry failed: $e');
      rethrow;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getBloodworkEntries() async {
    try {
      final box = Hive.isBoxOpen(bloodworkBoxName)
          ? Hive.box<Map>(bloodworkBoxName)
          : await EncryptedBoxOpener.open<Map>(bloodworkBoxName);
      return box.values.map((m) => Map<String, dynamic>.from(m)).toList();
    } catch (e) {
      debugPrint('HealthWriteRepository.getBloodworkEntries failed: $e');
      return const [];
    }
  }

  @override
  Future<void> deleteBloodworkEntry(String id) async {
    try {
      final box = Hive.isBoxOpen(bloodworkBoxName)
          ? Hive.box<Map>(bloodworkBoxName)
          : await EncryptedBoxOpener.open<Map>(bloodworkBoxName);
      final raw = box.get(id);
      if (raw == null) return;
      await box.delete(id);
      final dateIso = raw['date'] as String?;
      final parsed = dateIso == null ? null : DateTime.tryParse(dateIso);
      if (domainEventBus != null && parsed != null) {
        final dateKey =
            '${parsed.year.toString().padLeft(4, '0')}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
        domainEventBus!.broadcast(
          LogChangedEvent(
            date: dateKey,
            module: 'health',
            entityType: 'bloodwork',
            change: ChangeType.deleted,
          ),
        );
      }
    } catch (e) {
      debugPrint('HealthWriteRepository.deleteBloodworkEntry failed: $e');
      rethrow;
    }
  }
}
