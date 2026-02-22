// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'growth_recommendation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$GrowthRecommendationImpl _$$GrowthRecommendationImplFromJson(
        Map<String, dynamic> json) =>
    _$GrowthRecommendationImpl(
      id: json['id'] as String,
      type: $enumDecode(_$RecommendationTypeEnumMap, json['type']),
      title: json['title'] as String,
      description: json['description'] as String,
      sourceName: json['sourceName'] as String,
      url: json['url'] as String,
      reasonTag: json['reasonTag'] as String,
      relatedSkill: json['relatedSkill'] as String,
      estimatedMinutes: (json['estimatedMinutes'] as num?)?.toInt() ?? 10,
      difficulty: $enumDecodeNullable(
              _$RecommendationDifficultyEnumMap, json['difficulty']) ??
          RecommendationDifficulty.intermediate,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isSaved: json['isSaved'] as bool? ?? false,
      isDone: json['isDone'] as bool? ?? false,
    );

Map<String, dynamic> _$$GrowthRecommendationImplToJson(
        _$GrowthRecommendationImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$RecommendationTypeEnumMap[instance.type]!,
      'title': instance.title,
      'description': instance.description,
      'sourceName': instance.sourceName,
      'url': instance.url,
      'reasonTag': instance.reasonTag,
      'relatedSkill': instance.relatedSkill,
      'estimatedMinutes': instance.estimatedMinutes,
      'difficulty': _$RecommendationDifficultyEnumMap[instance.difficulty]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'isSaved': instance.isSaved,
      'isDone': instance.isDone,
    };

const _$RecommendationTypeEnumMap = {
  RecommendationType.article: 'article',
  RecommendationType.book: 'book',
  RecommendationType.research: 'research',
  RecommendationType.talk: 'talk',
  RecommendationType.podcast: 'podcast',
  RecommendationType.video: 'video',
};

const _$RecommendationDifficultyEnumMap = {
  RecommendationDifficulty.beginner: 'beginner',
  RecommendationDifficulty.intermediate: 'intermediate',
  RecommendationDifficulty.advanced: 'advanced',
};
