// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skill_metric.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SkillMetricImpl _$$SkillMetricImplFromJson(Map<String, dynamic> json) =>
    _$SkillMetricImpl(
      skillName: json['skillName'] as String,
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      trendDirection: json['trendDirection'] as String? ?? 'stable',
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
    );

Map<String, dynamic> _$$SkillMetricImplToJson(_$SkillMetricImpl instance) =>
    <String, dynamic>{
      'skillName': instance.skillName,
      'score': instance.score,
      'trendDirection': instance.trendDirection,
      'lastUpdated': instance.lastUpdated.toIso8601String(),
    };
