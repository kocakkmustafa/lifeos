import 'package:hive_ce/hive.dart';
import 'package:lifeos/features/education/domain/entities/skill_metric.dart';

part 'skill_metric_model.g.dart';

@HiveType(typeId: 31) // Ensure unique ID
class SkillMetricModel extends HiveObject {
  @HiveField(0)
  late String skillName;

  @HiveField(1)
  late double score;

  @HiveField(2)
  late String trendDirection;

  @HiveField(3)
  late DateTime lastUpdated;

  SkillMetric toEntity() {
    return SkillMetric(
      skillName: skillName,
      score: score,
      trendDirection: trendDirection,
      lastUpdated: lastUpdated,
    );
  }

  static SkillMetricModel fromEntity(SkillMetric entity) {
    return SkillMetricModel()
      ..skillName = entity.skillName
      ..score = entity.score
      ..trendDirection = entity.trendDirection
      ..lastUpdated = entity.lastUpdated;
  }
}
