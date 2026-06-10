import 'package:freezed_annotation/freezed_annotation.dart';

part 'routine_tracker_link.freezed.dart';
part 'routine_tracker_link.g.dart';

@freezed
abstract class RoutineTrackerLink with _$RoutineTrackerLink {
  const factory RoutineTrackerLink({
    required String id,
    required String routineId,
    required String trackerDefinitionId,
    double? targetValue,
  }) = _RoutineTrackerLink;

  factory RoutineTrackerLink.fromJson(Map<String, dynamic> json) =>
      _$RoutineTrackerLinkFromJson(json);
}
