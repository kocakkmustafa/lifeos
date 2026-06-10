// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routine_schedule.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RoutineSchedule _$RoutineScheduleFromJson(Map<String, dynamic> json) =>
    _RoutineSchedule(
      id: json['id'] as String,
      routineId: json['routineId'] as String,
      weekMask: (json['weekMask'] as num).toInt(),
      isEnabled: json['isEnabled'] as bool? ?? true,
    );

Map<String, dynamic> _$RoutineScheduleToJson(_RoutineSchedule instance) =>
    <String, dynamic>{
      'id': instance.id,
      'routineId': instance.routineId,
      'weekMask': instance.weekMask,
      'isEnabled': instance.isEnabled,
    };
