import '../../../domain/repositories/read/education_read_repository.dart';
import '../../database/app_database.dart';
import '../../models/models.dart';

class EducationReadRepositoryImpl implements EducationReadRepository {
  final AppDatabase db;
  EducationReadRepositoryImpl(this.db);

  @override
  Future<EducationProfile?> getEducationProfile(String userId) async {
    return (db.select(db.educationProfiles)..where((t) => t.userId.equals(userId))).getSingleOrNull();
  }

  @override
  Future<List<Course>> getActiveCourses() async {
    return db.select(db.courses).get();
  }
}
