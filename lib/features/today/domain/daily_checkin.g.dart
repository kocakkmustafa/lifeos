// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_checkin.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$DailyCheckInImpl _$$DailyCheckInImplFromJson(Map<String, dynamic> json) =>
    _$DailyCheckInImpl(
      dateKey: json['dateKey'] as String,
      gym: json['gym'] as bool? ?? false,
      diet: json['diet'] as bool? ?? false,
      finance: json['finance'] as bool? ?? false,
      updatedAtEpochMs: (json['updatedAtEpochMs'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$DailyCheckInImplToJson(_$DailyCheckInImpl instance) =>
    <String, dynamic>{
      'dateKey': instance.dateKey,
      'gym': instance.gym,
      'diet': instance.diet,
      'finance': instance.finance,
      'updatedAtEpochMs': instance.updatedAtEpochMs,
    };
