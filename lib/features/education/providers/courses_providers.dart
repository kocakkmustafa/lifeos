import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/education_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart' show WriteOp;
import 'package:lifeos/features/education/domain/saved_study_change.dart';

/// Eğitim modülü (v2 L8.2) — gerçek kurs/sertifika CRUD. `assets_providers.dart`
/// desenini taşır: repo sınıfı + provider tek dosyada, soft-delete
/// (`deletedAt`), `createdAt` koruma (upsert var olan satırı EZMEZ — mevcut
/// satır insertOrReplace'ten önce çekilir).
class CoursesRepository {
  CoursesRepository(this._db) : _writes = EducationWrites(_db);

  final AppDatabase _db;

  /// L2-042: every write goes through the write gate (owner taken once).
  final EducationWrites _writes;
  final _uuid = const Uuid();

  Future<List<CourseData>> getCourses() {
    return (_db.selectOwn(_db.courses)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm(expression: t.name)]))
        .get();
  }

  Future<CourseData?> getCourse(String id) {
    return (_db.selectOwn(
      _db.courses,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  /// Var olan bir kaydı günceller (id verilirse) ya da yeni oluşturur.
  /// Döndürülen değer kullanılan/oluşturulan satırın id'sidir.
  Future<String> upsertCourse({
    String? id,
    required String name,
    required String type,
    String? platform,
    required String startDate,
    String? endDate,
    double progressPct = 0.0,
    String? certificateUrl,
  }) async {
    final now = DateTime.now().toUtc();
    final resolvedId = id ?? _uuid.v4();
    // createdAt'i ezmemek için mevcut satır yazımın içinde okunur.
    await _writes.upsertCourse(
      OwnerAtWrite.now(),
      CoursesCompanion.insert(
        id: resolvedId,
        name: name,
        type: type,
        startDate: startDate,
        endDate: Value(endDate),
        platform: Value(platform),
        progressPct: Value(progressPct),
        certificateUrl: Value(certificateUrl),
        createdAt: now,
        updatedAt: now,
      ),
      op: id == null ? WriteOp.create : WriteOp.update,
    );
    return resolvedId;
  }

  /// Deletes the course with its sessions and its weekly plan.
  Future<void> softDeleteCourse(
    String id, {
    void Function(String journalId)? onJournal,
  }) => _writes.deleteCourse(
    OwnerAtWrite.now(),
    id,
    DateTime.now().toUtc(),
    onJournal: onJournal,
  );
}

final coursesRepositoryProvider = Provider<CoursesRepository>((ref) {
  // Another person's rows: a list held in memory is old then.
  ref.watch(ownedRecordsProvider);
  return CoursesRepository(ref.watch(appDatabaseProvider));
});

final coursesListProvider = FutureProvider.autoDispose<List<CourseData>>((ref) {
  return ref.watch(coursesRepositoryProvider).getCourses();
});

final courseDetailProvider = FutureProvider.autoDispose
    .family<CourseData?, String>((ref, courseId) {
      return ref.watch(coursesRepositoryProvider).getCourse(courseId);
    });

/// L2-080: made anew at each tap, for the account that is in then.
final savedStudyChangeProvider =
    Provider<SavedStudyChange Function({required void Function() changed})>(
      (ref) =>
          ({required changed}) =>
              SavedStudyChange(ref.read(appDatabaseProvider), changed: changed),
    );
