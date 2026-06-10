// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routine_tracker_link.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RoutineTrackerLink _$RoutineTrackerLinkFromJson(Map<String, dynamic> json) =>
    _RoutineTrackerLink(
      id: json['id'] as String,
      routineId: json['routineId'] as String,
      trackerDefinitionId: json['trackerDefinitionId'] as String,
      targetValue: (json['targetValue'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$RoutineTrackerLinkToJson(_RoutineTrackerLink instance) =>
    <String, dynamic>{
      'id': instance.id,
      'routineId': instance.routineId,
      'trackerDefinitionId': instance.trackerDefinitionId,
      'targetValue': instance.targetValue,
    };
