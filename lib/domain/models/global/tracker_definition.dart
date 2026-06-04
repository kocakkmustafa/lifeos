import 'package:freezed_annotation/freezed_annotation.dart';

part 'tracker_definition.freezed.dart';
part 'tracker_definition.g.dart';

enum AppModule { health, finance, education, life }

enum TrackerType { number, boolean, duration, scale, checklist, text, money }

enum Aggregation { sum, last, avg, max, min }

@freezed
abstract class TrackerDefinition with _$TrackerDefinition {
  const factory TrackerDefinition({
    required String id,
    required String key,
    required AppModule module,
    required TrackerType type,
    required Aggregation aggregation,
    String? unit,
    double? min,
    double? max,
    double? step,
    @Default(true) bool isActive,
  }) = _TrackerDefinition;

  factory TrackerDefinition.fromJson(Map<String, dynamic> json) =>
      _$TrackerDefinitionFromJson(json);
}
