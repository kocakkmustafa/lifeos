import 'package:freezed_annotation/freezed_annotation.dart';

part 'growth_profile.freezed.dart';
part 'growth_profile.g.dart';

@freezed
abstract class GrowthProfile with _$GrowthProfile {
  const factory GrowthProfile({
    required String careerGoal,
    @Default([]) List<String> interests,
    @Default('beginner') String skillLevel, // beginner, intermediate, advanced
    @Default(12) int timeHorizonMonths,
    @Default('mixed')
    String learningPreference, // reading, video, podcast, mixed
    @Default([]) List<int> preferredStudyHours, // 0-23
    @Default('medium') String focusIntensity, // low, medium, high
    required DateTime lastUpdated,
  }) = _GrowthProfile;

  factory GrowthProfile.fromJson(Map<String, dynamic> json) =>
      _$GrowthProfileFromJson(json);
}
