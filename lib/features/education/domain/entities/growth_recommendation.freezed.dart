// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'growth_recommendation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GrowthRecommendation {
  String get id;
  RecommendationType get type;
  String get title;
  String get description;
  String get sourceName;
  String get url;
  String get reasonTag; // why recommended (e.g. "Aligns with ML Engineer goal")
  String get relatedSkill; // e.g. "System Design"
  int get estimatedMinutes;
  RecommendationDifficulty get difficulty;
  DateTime get createdAt;
  bool get isSaved;
  bool get isDone;

  /// Create a copy of GrowthRecommendation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GrowthRecommendationCopyWith<GrowthRecommendation> get copyWith =>
      _$GrowthRecommendationCopyWithImpl<GrowthRecommendation>(
          this as GrowthRecommendation, _$identity);

  /// Serializes this GrowthRecommendation to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GrowthRecommendation &&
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

  @override
  String toString() {
    return 'GrowthRecommendation(id: $id, type: $type, title: $title, description: $description, sourceName: $sourceName, url: $url, reasonTag: $reasonTag, relatedSkill: $relatedSkill, estimatedMinutes: $estimatedMinutes, difficulty: $difficulty, createdAt: $createdAt, isSaved: $isSaved, isDone: $isDone)';
  }
}

/// @nodoc
abstract mixin class $GrowthRecommendationCopyWith<$Res> {
  factory $GrowthRecommendationCopyWith(GrowthRecommendation value,
          $Res Function(GrowthRecommendation) _then) =
      _$GrowthRecommendationCopyWithImpl;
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
class _$GrowthRecommendationCopyWithImpl<$Res>
    implements $GrowthRecommendationCopyWith<$Res> {
  _$GrowthRecommendationCopyWithImpl(this._self, this._then);

  final GrowthRecommendation _self;
  final $Res Function(GrowthRecommendation) _then;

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
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as RecommendationType,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      sourceName: null == sourceName
          ? _self.sourceName
          : sourceName // ignore: cast_nullable_to_non_nullable
              as String,
      url: null == url
          ? _self.url
          : url // ignore: cast_nullable_to_non_nullable
              as String,
      reasonTag: null == reasonTag
          ? _self.reasonTag
          : reasonTag // ignore: cast_nullable_to_non_nullable
              as String,
      relatedSkill: null == relatedSkill
          ? _self.relatedSkill
          : relatedSkill // ignore: cast_nullable_to_non_nullable
              as String,
      estimatedMinutes: null == estimatedMinutes
          ? _self.estimatedMinutes
          : estimatedMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      difficulty: null == difficulty
          ? _self.difficulty
          : difficulty // ignore: cast_nullable_to_non_nullable
              as RecommendationDifficulty,
      createdAt: null == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isSaved: null == isSaved
          ? _self.isSaved
          : isSaved // ignore: cast_nullable_to_non_nullable
              as bool,
      isDone: null == isDone
          ? _self.isDone
          : isDone // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [GrowthRecommendation].
extension GrowthRecommendationPatterns on GrowthRecommendation {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_GrowthRecommendation value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GrowthRecommendation() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_GrowthRecommendation value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GrowthRecommendation():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_GrowthRecommendation value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GrowthRecommendation() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            String id,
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
            bool isDone)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GrowthRecommendation() when $default != null:
        return $default(
            _that.id,
            _that.type,
            _that.title,
            _that.description,
            _that.sourceName,
            _that.url,
            _that.reasonTag,
            _that.relatedSkill,
            _that.estimatedMinutes,
            _that.difficulty,
            _that.createdAt,
            _that.isSaved,
            _that.isDone);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
            String id,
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
            bool isDone)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GrowthRecommendation():
        return $default(
            _that.id,
            _that.type,
            _that.title,
            _that.description,
            _that.sourceName,
            _that.url,
            _that.reasonTag,
            _that.relatedSkill,
            _that.estimatedMinutes,
            _that.difficulty,
            _that.createdAt,
            _that.isSaved,
            _that.isDone);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            String id,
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
            bool isDone)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GrowthRecommendation() when $default != null:
        return $default(
            _that.id,
            _that.type,
            _that.title,
            _that.description,
            _that.sourceName,
            _that.url,
            _that.reasonTag,
            _that.relatedSkill,
            _that.estimatedMinutes,
            _that.difficulty,
            _that.createdAt,
            _that.isSaved,
            _that.isDone);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _GrowthRecommendation implements GrowthRecommendation {
  const _GrowthRecommendation(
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
  factory _GrowthRecommendation.fromJson(Map<String, dynamic> json) =>
      _$GrowthRecommendationFromJson(json);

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

  /// Create a copy of GrowthRecommendation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$GrowthRecommendationCopyWith<_GrowthRecommendation> get copyWith =>
      __$GrowthRecommendationCopyWithImpl<_GrowthRecommendation>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$GrowthRecommendationToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _GrowthRecommendation &&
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

  @override
  String toString() {
    return 'GrowthRecommendation(id: $id, type: $type, title: $title, description: $description, sourceName: $sourceName, url: $url, reasonTag: $reasonTag, relatedSkill: $relatedSkill, estimatedMinutes: $estimatedMinutes, difficulty: $difficulty, createdAt: $createdAt, isSaved: $isSaved, isDone: $isDone)';
  }
}

/// @nodoc
abstract mixin class _$GrowthRecommendationCopyWith<$Res>
    implements $GrowthRecommendationCopyWith<$Res> {
  factory _$GrowthRecommendationCopyWith(_GrowthRecommendation value,
          $Res Function(_GrowthRecommendation) _then) =
      __$GrowthRecommendationCopyWithImpl;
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
class __$GrowthRecommendationCopyWithImpl<$Res>
    implements _$GrowthRecommendationCopyWith<$Res> {
  __$GrowthRecommendationCopyWithImpl(this._self, this._then);

  final _GrowthRecommendation _self;
  final $Res Function(_GrowthRecommendation) _then;

  /// Create a copy of GrowthRecommendation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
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
    return _then(_GrowthRecommendation(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as RecommendationType,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: null == description
          ? _self.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      sourceName: null == sourceName
          ? _self.sourceName
          : sourceName // ignore: cast_nullable_to_non_nullable
              as String,
      url: null == url
          ? _self.url
          : url // ignore: cast_nullable_to_non_nullable
              as String,
      reasonTag: null == reasonTag
          ? _self.reasonTag
          : reasonTag // ignore: cast_nullable_to_non_nullable
              as String,
      relatedSkill: null == relatedSkill
          ? _self.relatedSkill
          : relatedSkill // ignore: cast_nullable_to_non_nullable
              as String,
      estimatedMinutes: null == estimatedMinutes
          ? _self.estimatedMinutes
          : estimatedMinutes // ignore: cast_nullable_to_non_nullable
              as int,
      difficulty: null == difficulty
          ? _self.difficulty
          : difficulty // ignore: cast_nullable_to_non_nullable
              as RecommendationDifficulty,
      createdAt: null == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isSaved: null == isSaved
          ? _self.isSaved
          : isSaved // ignore: cast_nullable_to_non_nullable
              as bool,
      isDone: null == isDone
          ? _self.isDone
          : isDone // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

// dart format on
