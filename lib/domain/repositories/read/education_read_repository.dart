import 'package:lifeos/domain/models/education/education_profile.dart';
import 'package:lifeos/domain/models/education/course.dart';
import 'package:lifeos/domain/models/education/study_daily_log.dart';

abstract class EducationReadRepository {
  Future<EducationProfile?> getEducationProfile(String userId);
  Future<List<Course>> getActiveCourses();

  /// Paginated fetch for education daily logs.
  Future<List<StudyDailyLog>> getEducationDailyLogsPaginated({
    required int limit,
    String? lastDate,
  });
}
