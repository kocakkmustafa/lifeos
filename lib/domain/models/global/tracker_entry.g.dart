// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tracker_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TrackerEntryImpl _$$TrackerEntryImplFromJson(Map<String, dynamic> json) =>
    _$TrackerEntryImpl(
      id: json['id'] as String,
      entryAt: DateTime.parse(json['entryAt'] as String),
      module: $enumDecode(_$AppModuleEnumMap, json['module']),
      trackerKey: json['trackerKey'] as String,
      valueNum: (json['valueNum'] as num?)?.toDouble(),
      valueInt: (json['valueInt'] as num?)?.toInt(),
      valueBool: json['valueBool'] as bool?,
      valueText: json['valueText'] as String?,
      source: json['source'] as String? ?? 'manual',
      note: json['note'] as String?,
    );

Map<String, dynamic> _$$TrackerEntryImplToJson(_$TrackerEntryImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'entryAt': instance.entryAt.toIso8601String(),
      'module': _$AppModuleEnumMap[instance.module]!,
      'trackerKey': instance.trackerKey,
      'valueNum': instance.valueNum,
      'valueInt': instance.valueInt,
      'valueBool': instance.valueBool,
      'valueText': instance.valueText,
      'source': instance.source,
      'note': instance.note,
    };

const _$AppModuleEnumMap = {
  AppModule.health: 'health',
  AppModule.finance: 'finance',
  AppModule.education: 'education',
  AppModule.life: 'life',
};
