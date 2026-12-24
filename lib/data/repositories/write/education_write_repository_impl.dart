import 'package:lifeos/data/repositories/write/education_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart' show WriteOp;
import 'package:lifeos/domain/repositories/write/education_write_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/domain/today/entities/domain_event_bus.dart';
import 'package:lifeos/data/mappers/education/education_mappers.dart';
import 'package:lifeos/domain/models/education/education_profile.dart';
import 'package:lifeos/domain/models/education/course.dart';
import 'package:lifeos/domain/models/education/study_program.dart';
import 'package:lifeos/domain/models/education/study_daily_log.dart';

class EducationWriteRepositoryImpl implements EducationWriteRepository {
  final AppDatabase db;
  final DomainEventBus? domainEventBus;
  final _uuid = const Uuid();

  /// L2-042: every write goes through the write gate (owner taken once).
  late final EducationWrites _writes = EducationWrites(db);

  EducationWriteRepositoryImpl(this.db, {this.domainEventBus});

  @override
  Future<void> insertEducationProfile(EducationProfile profile) async {
    final now = DateTime.now().toUtc();
    final companion = profile.toCompanion();
    final prepared = companion.copyWith(
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    // Another person's profile of this device is not overwritten; the
    // refusal reaches the caller ([NotOwnedRecord]), nothing is dropped.
    await _writes.putEducationProfile(OwnerAtWrite.now(), prepared);
  }

  @override
  Future<void> insertCourse(Course course) async {
    final now = DateTime.now().toUtc();
    final companion = course.toCompanion();
    final resolvedId = companion.id.present ? companion.id.value : _uuid.v4();
    // v2 L8.2 — domain `Course` platform/progressPct/certificateUrl
    // taşımaz; bu alanlar Companion'da hep absent kalır. `mode: replace`
    // absent kolonları SQL default'a (NULL/0.0) sıfırlar → var olan satırda
    // bu alanlar doluysa latent veri kaybı olurdu. Var olan satırı önce
    // çekip üç alanı korur (yeni id'de `existing` null → davranış aynı).
    final prepared = companion.copyWith(
      id: Value(resolvedId),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    await _writes.upsertCourse(
      OwnerAtWrite.now(),
      prepared,
      op: companion.id.present ? WriteOp.update : WriteOp.create,
      keep: (existing, row) => row.copyWith(
        platform: Value(existing.platform),
        progressPct: Value(existing.progressPct),
        certificateUrl: Value(existing.certificateUrl),
      ),
    );
  }

  @override
  Future<void> insertStudyProgram(StudyProgram program) async {
    final now = DateTime.now().toUtc();
    final companion = program.toCompanion();
    final prepared = companion.copyWith(
      id: companion.id.present ? companion.id : Value(_uuid.v4()),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    // The course is not one of the person using the app: said, not dropped.
    if (!await _writes.putStudyProgram(OwnerAtWrite.now(), prepared)) {
      throw const NotOwnedRecord();
    }
  }

  @override
  Future<void> insertStudyDailyLog(StudyDailyLog log) async {
    final now = DateTime.now().toUtc();
    final companion = log.toCompanion();
    final prepared = companion.copyWith(
      id: companion.id.present ? companion.id : Value(_uuid.v4()),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    final written = await _writes.insertStudyLog(
      OwnerAtWrite.now(),
      prepared,
      mode: InsertMode.replace,
    );
    // A course deleted or of another person: said, not silently dropped.
    if (!written) throw const NotOwnedRecord();
    if (companion.date.present && domainEventBus != null) {
      domainEventBus!.broadcast(
        LogChangedEvent(
          date: companion.date.value,
          module: 'education',
          entityType: 'daily_log',
          change: ChangeType.created,
        ),
      );
    }
  }
}
