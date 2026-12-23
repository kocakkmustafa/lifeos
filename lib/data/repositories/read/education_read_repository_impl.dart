import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/domain/repositories/read/education_read_repository.dart';
import 'package:lifeos/data/database/app_database.dart' as db;
import 'package:drift/drift.dart';
import 'package:lifeos/data/mappers/education/education_mappers.dart';
import 'package:lifeos/domain/models/education/education_profile.dart';
import 'package:lifeos/domain/models/education/course.dart';
import 'package:lifeos/domain/models/education/study_daily_log.dart';

class EducationReadRepositoryImpl implements EducationReadRepository {
  final db.AppDatabase _db;
  EducationReadRepositoryImpl(this._db);

  @override
  Future<EducationProfile?> getEducationProfile(String userId) async {
    final data =
        await (_db.select(_db.educationProfiles)
              ..where((t) => t.userId.equals(userId))
              ..where((t) => t.deletedAt.isNull()))
            .getSingleOrNull();
    return data != null ? EducationProfileMapper.fromData(data) : null;
  }

  @override
  Future<List<Course>> getActiveCourses() async {
    final data = await (_db.selectOwn(
      _db.courses,
    )..where((t) => t.deletedAt.isNull())).get();
    return data.map<Course>(CourseMapper.fromData).toList();
  }

  @override
  Future<List<StudyDailyLog>> getEducationDailyLogsPaginated({
    required int limit,
    String? lastDate,
  }) async {
    final query = _db.selectOwn(_db.studyDailyLogs)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm(expression: t.date, mode: OrderingMode.desc),
      ])
      ..limit(limit);

    if (lastDate != null) {
      query.where((t) => t.date.isSmallerThanValue(lastDate));
    }

    final results = await query.get();
    return results.map<StudyDailyLog>(StudyDailyLogMapper.fromData).toList();
  }
}
