// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tracker_definition.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TrackerDefinitionImpl _$$TrackerDefinitionImplFromJson(
        Map<String, dynamic> json) =>
    _$TrackerDefinitionImpl(
      id: json['id'] as String,
      key: json['key'] as String,
      module: $enumDecode(_$AppModuleEnumMap, json['module']),
      type: $enumDecode(_$TrackerTypeEnumMap, json['type']),
      aggregation: $enumDecode(_$AggregationEnumMap, json['aggregation']),
      unit: json['unit'] as String?,
      min: (json['min'] as num?)?.toDouble(),
      max: (json['max'] as num?)?.toDouble(),
      step: (json['step'] as num?)?.toDouble(),
      isActive: json['isActive'] as bool? ?? true,
    );

Map<String, dynamic> _$$TrackerDefinitionImplToJson(
        _$TrackerDefinitionImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'key': instance.key,
      'module': _$AppModuleEnumMap[instance.module]!,
      'type': _$TrackerTypeEnumMap[instance.type]!,
      'aggregation': _$AggregationEnumMap[instance.aggregation]!,
      'unit': instance.unit,
      'min': instance.min,
      'max': instance.max,
      'step': instance.step,
      'isActive': instance.isActive,
    };

const _$AppModuleEnumMap = {
  AppModule.health: 'health',
  AppModule.finance: 'finance',
  AppModule.education: 'education',
  AppModule.life: 'life',
};

const _$TrackerTypeEnumMap = {
  TrackerType.number: 'number',
  TrackerType.boolean: 'boolean',
  TrackerType.duration: 'duration',
  TrackerType.scale: 'scale',
  TrackerType.checklist: 'checklist',
  TrackerType.text: 'text',
  TrackerType.money: 'money',
};

const _$AggregationEnumMap = {
  Aggregation.sum: 'sum',
  Aggregation.last: 'last',
  Aggregation.avg: 'avg',
  Aggregation.max: 'max',
  Aggregation.min: 'min',
};
