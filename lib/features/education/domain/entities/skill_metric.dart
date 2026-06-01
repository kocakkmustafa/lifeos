import 'package:freezed_annotation/freezed_annotation.dart';

part 'skill_metric.freezed.dart';
part 'skill_metric.g.dart';

@freezed
abstract class SkillMetric with _$SkillMetric {
  const factory SkillMetric({
    required String skillName,
    @Default(0.0) double score, // 0-100
    @Default('stable') String trendDirection, // up, down, stable
    required DateTime lastUpdated,
  }) = _SkillMetric;

  factory SkillMetric.fromJson(Map<String, dynamic> json) =>
      _$SkillMetricFromJson(json);
}
