import '../../../data/models/models.dart';

abstract class EducationWriteRepository {
  Future<void> insertEducationProfile(EducationProfilesCompanion profile);
  Future<void> insertCourse(CoursesCompanion course);
  Future<void> insertStudyProgram(StudyProgramsCompanion program);
  Future<void> insertStudyDailyLog(StudyDailyLogsCompanion log);
}
