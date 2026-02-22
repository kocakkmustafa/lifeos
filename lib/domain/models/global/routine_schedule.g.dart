// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routine_schedule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RoutineScheduleImpl _$$RoutineScheduleImplFromJson(
        Map<String, dynamic> json) =>
    _$RoutineScheduleImpl(
      id: json['id'] as String,
      routineId: json['routineId'] as String,
      weekMask: (json['weekMask'] as num).toInt(),
      isEnabled: json['isEnabled'] as bool? ?? true,
    );

Map<String, dynamic> _$$RoutineScheduleImplToJson(
        _$RoutineScheduleImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'routineId': instance.routineId,
      'weekMask': instance.weekMask,
      'isEnabled': instance.isEnabled,
    };
