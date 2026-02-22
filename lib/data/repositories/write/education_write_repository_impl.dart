import '../../../domain/repositories/write/education_write_repository.dart';
import '../../database/app_database.dart';
import 'package:drift/drift.dart';

class EducationWriteRepositoryImpl implements EducationWriteRepository {
  final AppDatabase db;
  EducationWriteRepositoryImpl(this.db);

  @override
  Future<void> insertEducationProfile(EducationProfilesCompanion profile) async {
    await db.into(db.educationProfiles).insert(profile, mode: InsertMode.replace);
  }

  @override
  Future<void> insertCourse(CoursesCompanion course) async {
    await db.into(db.courses).insert(course, mode: InsertMode.replace);
  }

  @override
  Future<void> insertStudyProgram(StudyProgramsCompanion program) async {
    await db.into(db.studyPrograms).insert(program, mode: InsertMode.replace);
  }

  @override
  Future<void> insertStudyDailyLog(StudyDailyLogsCompanion log) async {
    await db.into(db.studyDailyLogs).insert(log, mode: InsertMode.replace);
  }
}
