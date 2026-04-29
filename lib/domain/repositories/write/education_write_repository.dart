import 'package:lifeos/domain/models/education/education_profile.dart';
import 'package:lifeos/domain/models/education/course.dart';
import 'package:lifeos/domain/models/education/study_program.dart';
import 'package:lifeos/domain/models/education/study_daily_log.dart';

abstract class EducationWriteRepository {
  Future<void> insertEducationProfile(EducationProfile profile);
  Future<void> insertCourse(Course course);
  Future<void> insertStudyProgram(StudyProgram program);
  Future<void> insertStudyDailyLog(StudyDailyLog log);
}
