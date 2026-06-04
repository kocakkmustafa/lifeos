// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routine_template.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RoutineTemplate _$RoutineTemplateFromJson(Map<String, dynamic> json) =>
    _RoutineTemplate(
      id: json['id'] as String,
      module: $enumDecode(_$AppModuleEnumMap, json['module']),
      title: json['title'] as String,
      iconKey: json['iconKey'] as String?,
      themeKey: json['themeKey'] as String?,
    );

Map<String, dynamic> _$RoutineTemplateToJson(_RoutineTemplate instance) =>
    <String, dynamic>{
      'id': instance.id,
      'module': _$AppModuleEnumMap[instance.module]!,
      'title': instance.title,
      'iconKey': instance.iconKey,
      'themeKey': instance.themeKey,
    };

const _$AppModuleEnumMap = {
  AppModule.health: 'health',
  AppModule.finance: 'finance',
  AppModule.education: 'education',
  AppModule.life: 'life',
};
