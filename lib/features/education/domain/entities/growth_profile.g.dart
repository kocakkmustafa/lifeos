// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'growth_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$GrowthProfileImpl _$$GrowthProfileImplFromJson(Map<String, dynamic> json) =>
    _$GrowthProfileImpl(
      careerGoal: json['careerGoal'] as String,
      interests: (json['interests'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      skillLevel: json['skillLevel'] as String? ?? 'beginner',
      timeHorizonMonths: (json['timeHorizonMonths'] as num?)?.toInt() ?? 12,
      learningPreference: json['learningPreference'] as String? ?? 'mixed',
      preferredStudyHours: (json['preferredStudyHours'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      focusIntensity: json['focusIntensity'] as String? ?? 'medium',
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
    );

Map<String, dynamic> _$$GrowthProfileImplToJson(_$GrowthProfileImpl instance) =>
    <String, dynamic>{
      'careerGoal': instance.careerGoal,
      'interests': instance.interests,
      'skillLevel': instance.skillLevel,
      'timeHorizonMonths': instance.timeHorizonMonths,
      'learningPreference': instance.learningPreference,
      'preferredStudyHours': instance.preferredStudyHours,
      'focusIntensity': instance.focusIntensity,
      'lastUpdated': instance.lastUpdated.toIso8601String(),
    };
