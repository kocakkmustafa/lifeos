import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifeos/domain/models/global/tracker_definition.dart';

part 'goal.freezed.dart';
part 'goal.g.dart';

@freezed
abstract class Goal with _$Goal {
  const factory Goal({
    required String id,
    required AppModule module,
    required String title,
    required String goalType,
    String? metricKey,
    double? targetValue,
    String? description,
  }) = _Goal;

  factory Goal.fromJson(Map<String, dynamic> json) => _$GoalFromJson(json);
}
