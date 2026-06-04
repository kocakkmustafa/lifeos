import 'package:freezed_annotation/freezed_annotation.dart';

part 'routine_schedule.freezed.dart';
part 'routine_schedule.g.dart';

@freezed
abstract class RoutineSchedule with _$RoutineSchedule {
  const factory RoutineSchedule({
    required String id,
    required String routineId,
    required int weekMask,
    @Default(true) bool isEnabled,
  }) = _RoutineSchedule;

  factory RoutineSchedule.fromJson(Map<String, dynamic> json) =>
      _$RoutineScheduleFromJson(json);
}
