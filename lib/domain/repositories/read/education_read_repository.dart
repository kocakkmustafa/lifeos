import '../../../data/models/models.dart';

abstract class EducationReadRepository {
  Future<EducationProfile?> getEducationProfile(String userId);
  Future<List<Course>> getActiveCourses();
}
