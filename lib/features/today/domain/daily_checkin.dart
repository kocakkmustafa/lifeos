import 'package:freezed_annotation/freezed_annotation.dart';

part 'daily_checkin.freezed.dart';
part 'daily_checkin.g.dart';

@freezed
abstract class DailyCheckIn with _$DailyCheckIn {
  const factory DailyCheckIn({
    required String dateKey, // yyyy-MM-dd
    @Default(false) bool gym,
    @Default(false) bool diet,
    @Default(false) bool finance,
    @Default(0) int updatedAtEpochMs,
  }) = _DailyCheckIn;

  factory DailyCheckIn.fromJson(Map<String, dynamic> json) =>
      _$DailyCheckInFromJson(json);
}
