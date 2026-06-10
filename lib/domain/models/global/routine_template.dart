import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifeos/domain/models/global/tracker_definition.dart';

part 'routine_template.freezed.dart';
part 'routine_template.g.dart';

@freezed
abstract class RoutineTemplate with _$RoutineTemplate {
  const factory RoutineTemplate({
    required String id,
    required AppModule module,
    required String title,
    String? iconKey,
    String? themeKey,
  }) = _RoutineTemplate;

  factory RoutineTemplate.fromJson(Map<String, dynamic> json) =>
      _$RoutineTemplateFromJson(json);
}
