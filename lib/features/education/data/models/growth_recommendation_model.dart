import 'package:hive_ce/hive.dart';
import 'package:lifeos/features/education/domain/entities/growth_recommendation.dart';

part 'growth_recommendation_model.g.dart';

@HiveType(typeId: 32) // Ensure unique ID
class GrowthRecommendationModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String type; // Store as string enum name

  @HiveField(2)
  late String title;

  @HiveField(3)
  late String description;

  @HiveField(4)
  late String sourceName;

  @HiveField(5)
  late String url;

  @HiveField(6)
  late String reasonTag;

  @HiveField(7)
  late String relatedSkill;

  @HiveField(8)
  late int estimatedMinutes;

  @HiveField(9)
  late String difficulty; // Store as string enum name

  @HiveField(10)
  late DateTime createdAt;

  @HiveField(11)
  late bool isSaved;

  @HiveField(12)
  late bool isDone;

  GrowthRecommendation toEntity() {
    return GrowthRecommendation(
      id: id,
      type: RecommendationType.values.firstWhere(
        (e) => e.name == type,
        orElse: () => RecommendationType.article,
      ),
      title: title,
      description: description,
      sourceName: sourceName,
      url: url,
      reasonTag: reasonTag,
      relatedSkill: relatedSkill,
      estimatedMinutes: estimatedMinutes,
      difficulty: RecommendationDifficulty.values.firstWhere(
        (e) => e.name == difficulty,
        orElse: () => RecommendationDifficulty.intermediate,
      ),
      createdAt: createdAt,
      isSaved: isSaved,
      isDone: isDone,
    );
  }

  static GrowthRecommendationModel fromEntity(GrowthRecommendation entity) {
    return GrowthRecommendationModel()
      ..id = entity.id
      ..type = entity.type.name
      ..title = entity.title
      ..description = entity.description
      ..sourceName = entity.sourceName
      ..url = entity.url
      ..reasonTag = entity.reasonTag
      ..relatedSkill = entity.relatedSkill
      ..estimatedMinutes = entity.estimatedMinutes
      ..difficulty = entity.difficulty.name
      ..createdAt = entity.createdAt
      ..isSaved = entity.isSaved
      ..isDone = entity.isDone;
  }
}
