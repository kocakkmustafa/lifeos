// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'growth_recommendation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

GrowthRecommendation _$GrowthRecommendationFromJson(Map<String, dynamic> json) {
  return _GrowthRecommendation.fromJson(json);
}

/// @nodoc
mixin _$GrowthRecommendation {
  String get id => throw _privateConstructorUsedError;
  RecommendationType get type => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  String get sourceName => throw _privateConstructorUsedError;
  String get url => throw _privateConstructorUsedError;
  String get reasonTag =>
      throw _privateConstructorUsedError; // why recommended (e.g. "Aligns with ML Engineer goal")
  String get relatedSkill =>
      throw _privateConstructorUsedError; // e.g. "System Design"
  int get estimatedMinutes => throw _privateConstructorUsedError;
  RecommendationDifficulty get difficulty => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  bool get isSaved => throw _privateConstructorUsedError;
  bool get isDone => throw _privateConstructorUsedError;

  /// Serializes this GrowthRecommendation to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of GrowthRecommendation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $GrowthRecommendationCopyWith<GrowthRecommendation> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GrowthRecommendationCopyWith<$Res> {
  factory $GrowthRecommendationCopyWith(GrowthRecommendation value,
          $Res Function(GrowthRecommendation) then) =
      _$GrowthRecommendationCopyWithImpl<$Res, GrowthRecommendation>;
  @useResult
  $Res call(
      {String id,
      RecommendationType type,
      String title,
      String description,
      String sourceName,
      String url,
      String reasonTag,
      String relatedSkill,
      int estimatedMinutes,
      RecommendationDifficulty difficulty,
      DateTime createdAt,
      bool isSaved,
      bool isDone});
}

/// @nodoc
class _$GrowthRecommendationCopyWithImpl<$Res,
        $Val extends GrowthRecommendation>
    implements $GrowthRecommendationCopyWith<$Res> {
  _$GrowthRecommendationCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of GrowthRecommendation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? title = null,
    Object? description = null,
    Object? sourceName = null,
    Object? url = null,
    Object? reasonTag = null,
    Object? relatedSkill = null,
    Object? estimatedMinutes = null,
    Object? difficulty = null,
    Object? createdAt = null,
    Object? isSaved = null,
    Object? isDone = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as RecommendationType,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      sourceName: null == sourceName
          ? _value.sourceName
          : sourceName // ignore: cast_nullable_to_non_nullable
              as String,
      url: null == url
          ? _value.url
          : url // ignore: cast_nullable_to_non_nullable
              as String,
      reasonTag: null == reasonTag
          ? _value.reasonTag
          : reasonTag // ignore: cast_nullable_to_non_nullable
              as String,
      relatedSkill: null == relatedSkill
          ? _value.relatedSkill
          : relatedSkill // ignore: cast_nullable_to_non_nullable
              as String,
      estimatedMinutes: null == estimatedMinutes
          ? _value.estimatedMinutes
          : estimatedMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      difficulty: null == difficulty
          ? _value.difficulty
          : difficulty // ignore: cast_nullable_to_non_nullable
              as RecommendationDifficulty,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isSaved: null == isSaved
          ? _value.isSaved
          : isSaved // ignore: cast_nullable_to_non_nullable
              as bool,
      isDone: null == isDone
          ? _value.isDone
          : isDone // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$GrowthRecommendationImplCopyWith<$Res>
    implements $GrowthRecommendationCopyWith<$Res> {
  factory _$$GrowthRecommendationImplCopyWith(_$GrowthRecommendationImpl value,
          $Res Function(_$GrowthRecommendationImpl) then) =
      __$$GrowthRecommendationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      RecommendationType type,
      String title,
      String description,
      String sourceName,
      String url,
      String reasonTag,
      String relatedSkill,
      int estimatedMinutes,
      RecommendationDifficulty difficulty,
      DateTime createdAt,
      bool isSaved,
      bool isDone});
}

/// @nodoc
class __$$GrowthRecommendationImplCopyWithImpl<$Res>
    extends _$GrowthRecommendationCopyWithImpl<$Res, _$GrowthRecommendationImpl>
    implements _$$GrowthRecommendationImplCopyWith<$Res> {
  __$$GrowthRecommendationImplCopyWithImpl(_$GrowthRecommendationImpl _value,
      $Res Function(_$GrowthRecommendationImpl) _then)
      : super(_value, _then);

  /// Create a copy of GrowthRecommendation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? title = null,
    Object? description = null,
    Object? sourceName = null,
    Object? url = null,
    Object? reasonTag = null,
    Object? relatedSkill = null,
    Object? estimatedMinutes = null,
    Object? difficulty = null,
    Object? createdAt = null,
    Object? isSaved = null,
    Object? isDone = null,
  }) {
    return _then(_$GrowthRecommendationImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as RecommendationType,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      sourceName: null == sourceName
          ? _value.sourceName
          : sourceName // ignore: cast_nullable_to_non_nullable
              as String,
      url: null == url
          ? _value.url
          : url // ignore: cast_nullable_to_non_nullable
              as String,
      reasonTag: null == reasonTag
          ? _value.reasonTag
          : reasonTag // ignore: cast_nullable_to_non_nullable
              as String,
      relatedSkill: null == relatedSkill
          ? _value.relatedSkill
          : relatedSkill // ignore: cast_nullable_to_non_nullable
              as String,
      estimatedMinutes: null == estimatedMinutes
          ? _value.estimatedMinutes
          : estimatedMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      difficulty: null == difficulty
          ? _value.difficulty
          : difficulty // ignore: cast_nullable_to_non_nullable
              as RecommendationDifficulty,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isSaved: null == isSaved
          ? _value.isSaved
          : isSaved // ignore: cast_nullable_to_non_nullable
              as bool,
      isDone: null == isDone
          ? _value.isDone
          : isDone // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$GrowthRecommendationImpl implements _GrowthRecommendation {
  const _$GrowthRecommendationImpl(
      {required this.id,
      required this.type,
      required this.title,
      required this.description,
      required this.sourceName,
      required this.url,
      required this.reasonTag,
      required this.relatedSkill,
      this.estimatedMinutes = 10,
      this.difficulty = RecommendationDifficulty.intermediate,
      required this.createdAt,
      this.isSaved = false,
      this.isDone = false});

  factory _$GrowthRecommendationImpl.fromJson(Map<String, dynamic> json) =>
      _$$GrowthRecommendationImplFromJson(json);

  @override
  final String id;
  @override
  final RecommendationType type;
  @override
  final String title;
  @override
  final String description;
  @override
  final String sourceName;
  @override
  final String url;
  @override
  final String reasonTag;
// why recommended (e.g. "Aligns with ML Engineer goal")
  @override
  final String relatedSkill;
// e.g. "System Design"
  @override
  @JsonKey()
  final int estimatedMinutes;
  @override
  @JsonKey()
  final RecommendationDifficulty difficulty;
  @override
  final DateTime createdAt;
  @override
  @JsonKey()
  final bool isSaved;
  @override
  @JsonKey()
  final bool isDone;

  @override
  String toString() {
    return 'GrowthRecommendation(id: $id, type: $type, title: $title, description: $description, sourceName: $sourceName, url: $url, reasonTag: $reasonTag, relatedSkill: $relatedSkill, estimatedMinutes: $estimatedMinutes, difficulty: $difficulty, createdAt: $createdAt, isSaved: $isSaved, isDone: $isDone)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GrowthRecommendationImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.sourceName, sourceName) ||
                other.sourceName == sourceName) &&
            (identical(other.url, url) || other.url == url) &&
            (identical(other.reasonTag, reasonTag) ||
                other.reasonTag == reasonTag) &&
            (identical(other.relatedSkill, relatedSkill) ||
                other.relatedSkill == relatedSkill) &&
            (identical(other.estimatedMinutes, estimatedMinutes) ||
                other.estimatedMinutes == estimatedMinutes) &&
            (identical(other.difficulty, difficulty) ||
                other.difficulty == difficulty) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.isSaved, isSaved) || other.isSaved == isSaved) &&
            (identical(other.isDone, isDone) || other.isDone == isDone));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      type,
      title,
      description,
      sourceName,
      url,
      reasonTag,
      relatedSkill,
      estimatedMinutes,
      difficulty,
      createdAt,
      isSaved,
      isDone);

  /// Create a copy of GrowthRecommendation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$GrowthRecommendationImplCopyWith<_$GrowthRecommendationImpl>
      get copyWith =>
          __$$GrowthRecommendationImplCopyWithImpl<_$GrowthRecommendationImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$GrowthRecommendationImplToJson(
      this,
    );
  }
}

abstract class _GrowthRecommendation implements GrowthRecommendation {
  const factory _GrowthRecommendation(
      {required final String id,
      required final RecommendationType type,
      required final String title,
      required final String description,
      required final String sourceName,
      required final String url,
      required final String reasonTag,
      required final String relatedSkill,
      final int estimatedMinutes,
      final RecommendationDifficulty difficulty,
      required final DateTime createdAt,
      final bool isSaved,
      final bool isDone}) = _$GrowthRecommendationImpl;

  factory _GrowthRecommendation.fromJson(Map<String, dynamic> json) =
      _$GrowthRecommendationImpl.fromJson;

  @override
  String get id;
  @override
  RecommendationType get type;
  @override
  String get title;
  @override
  String get description;
  @override
  String get sourceName;
  @override
  String get url;
  @override
  String get reasonTag; // why recommended (e.g. "Aligns with ML Engineer goal")
  @override
  String get relatedSkill; // e.g. "System Design"
  @override
  int get estimatedMinutes;
  @override
  RecommendationDifficulty get difficulty;
  @override
  DateTime get createdAt;
  @override
  bool get isSaved;
  @override
  bool get isDone;

  /// Create a copy of GrowthRecommendation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$GrowthRecommendationImplCopyWith<_$GrowthRecommendationImpl>
      get copyWith => throw _privateConstructorUsedError;
}
