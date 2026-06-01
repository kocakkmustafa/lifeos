import 'package:hive_ce/hive.dart';
import 'package:lifeos/features/education/domain/entities/growth_profile.dart';

part 'growth_profile_model.g.dart';

@HiveType(typeId: 30) // Ensure unique ID
class GrowthProfileModel extends HiveObject {
  @HiveField(0)
  late String careerGoal;

  @HiveField(1)
  late List<String> interests;

  @HiveField(2)
  late String skillLevel;

  @HiveField(3)
  late int timeHorizonMonths;

  @HiveField(4)
  late String learningPreference;

  @HiveField(5)
  late List<int> preferredStudyHours;

  @HiveField(6)
  late String focusIntensity;

  @HiveField(7)
  late DateTime lastUpdated;

  GrowthProfile toEntity() {
    return GrowthProfile(
      careerGoal: careerGoal,
      interests: interests,
      skillLevel: skillLevel,
      timeHorizonMonths: timeHorizonMonths,
      learningPreference: learningPreference,
      preferredStudyHours: preferredStudyHours,
      focusIntensity: focusIntensity,
      lastUpdated: lastUpdated,
    );
  }

  static GrowthProfileModel fromEntity(GrowthProfile entity) {
    return GrowthProfileModel()
      ..careerGoal = entity.careerGoal
      ..interests = entity.interests
      ..skillLevel = entity.skillLevel
      ..timeHorizonMonths = entity.timeHorizonMonths
      ..learningPreference = entity.learningPreference
      ..preferredStudyHours = entity.preferredStudyHours
      ..focusIntensity = entity.focusIntensity
      ..lastUpdated = entity.lastUpdated;
  }
}
