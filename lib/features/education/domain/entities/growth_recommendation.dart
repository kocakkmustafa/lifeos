import 'package:freezed_annotation/freezed_annotation.dart';

part 'growth_recommendation.freezed.dart';
part 'growth_recommendation.g.dart';

enum RecommendationType { article, book, research, talk, podcast, video }

enum RecommendationDifficulty { beginner, intermediate, advanced }

@freezed
abstract class GrowthRecommendation with _$GrowthRecommendation {
  const factory GrowthRecommendation({
    required String id,
    required RecommendationType type,
    required String title,
    required String description,
    required String sourceName,
    required String url,
    required String
        reasonTag, // why recommended (e.g. "Aligns with ML Engineer goal")
    required String relatedSkill, // e.g. "System Design"
    @Default(10) int estimatedMinutes,
    @Default(RecommendationDifficulty.intermediate)
    RecommendationDifficulty difficulty,
    required DateTime createdAt,
    @Default(false) bool isSaved,
    @Default(false) bool isDone,
  }) = _GrowthRecommendation;

  factory GrowthRecommendation.fromJson(Map<String, dynamic> json) =>
      _$GrowthRecommendationFromJson(json);
}
