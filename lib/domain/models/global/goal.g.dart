// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$GoalImpl _$$GoalImplFromJson(Map<String, dynamic> json) => _$GoalImpl(
      id: json['id'] as String,
      module: $enumDecode(_$AppModuleEnumMap, json['module']),
      title: json['title'] as String,
      goalType: json['goalType'] as String,
      metricKey: json['metricKey'] as String?,
      targetValue: (json['targetValue'] as num?)?.toDouble(),
      description: json['description'] as String?,
    );

Map<String, dynamic> _$$GoalImplToJson(_$GoalImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'module': _$AppModuleEnumMap[instance.module]!,
      'title': instance.title,
      'goalType': instance.goalType,
      'metricKey': instance.metricKey,
      'targetValue': instance.targetValue,
      'description': instance.description,
    };

const _$AppModuleEnumMap = {
  AppModule.health: 'health',
  AppModule.finance: 'finance',
  AppModule.education: 'education',
  AppModule.life: 'life',
};
