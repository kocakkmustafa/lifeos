// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'skill_metric.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SkillMetric {
  String get skillName;
  double get score; // 0-100
  String get trendDirection; // up, down, stable
  DateTime get lastUpdated;

  /// Create a copy of SkillMetric
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SkillMetricCopyWith<SkillMetric> get copyWith =>
      _$SkillMetricCopyWithImpl<SkillMetric>(this as SkillMetric, _$identity);

  /// Serializes this SkillMetric to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SkillMetric &&
            (identical(other.skillName, skillName) ||
                other.skillName == skillName) &&
            (identical(other.score, score) || other.score == score) &&
            (identical(other.trendDirection, trendDirection) ||
                other.trendDirection == trendDirection) &&
            (identical(other.lastUpdated, lastUpdated) ||
                other.lastUpdated == lastUpdated));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, skillName, score, trendDirection, lastUpdated);

  @override
  String toString() {
    return 'SkillMetric(skillName: $skillName, score: $score, trendDirection: $trendDirection, lastUpdated: $lastUpdated)';
  }
}

/// @nodoc
abstract mixin class $SkillMetricCopyWith<$Res> {
  factory $SkillMetricCopyWith(
          SkillMetric value, $Res Function(SkillMetric) _then) =
      _$SkillMetricCopyWithImpl;
  @useResult
  $Res call(
      {String skillName,
      double score,
      String trendDirection,
      DateTime lastUpdated});
}

/// @nodoc
class _$SkillMetricCopyWithImpl<$Res> implements $SkillMetricCopyWith<$Res> {
  _$SkillMetricCopyWithImpl(this._self, this._then);

  final SkillMetric _self;
  final $Res Function(SkillMetric) _then;

  /// Create a copy of SkillMetric
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? skillName = null,
    Object? score = null,
    Object? trendDirection = null,
    Object? lastUpdated = null,
  }) {
    return _then(_self.copyWith(
      skillName: null == skillName
          ? _self.skillName
          : skillName // ignore: cast_nullable_to_non_nullable
              as String,
      score: null == score
          ? _self.score
          : score // ignore: cast_nullable_to_non_nullable
              as double,
      trendDirection: null == trendDirection
          ? _self.trendDirection
          : trendDirection // ignore: cast_nullable_to_non_nullable
              as String,
      lastUpdated: null == lastUpdated
          ? _self.lastUpdated
          : lastUpdated // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// Adds pattern-matching-related methods to [SkillMetric].
extension SkillMetricPatterns on SkillMetric {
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
    TResult Function(_SkillMetric value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SkillMetric() when $default != null:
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
    TResult Function(_SkillMetric value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SkillMetric():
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
    TResult? Function(_SkillMetric value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SkillMetric() when $default != null:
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
    TResult Function(String skillName, double score, String trendDirection,
            DateTime lastUpdated)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SkillMetric() when $default != null:
        return $default(_that.skillName, _that.score, _that.trendDirection,
            _that.lastUpdated);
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
    TResult Function(String skillName, double score, String trendDirection,
            DateTime lastUpdated)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SkillMetric():
        return $default(_that.skillName, _that.score, _that.trendDirection,
            _that.lastUpdated);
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
    TResult? Function(String skillName, double score, String trendDirection,
            DateTime lastUpdated)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SkillMetric() when $default != null:
        return $default(_that.skillName, _that.score, _that.trendDirection,
            _that.lastUpdated);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _SkillMetric implements SkillMetric {
  const _SkillMetric(
      {required this.skillName,
      this.score = 0.0,
      this.trendDirection = 'stable',
      required this.lastUpdated});
  factory _SkillMetric.fromJson(Map<String, dynamic> json) =>
      _$SkillMetricFromJson(json);

  @override
  final String skillName;
  @override
  @JsonKey()
  final double score;
// 0-100
  @override
  @JsonKey()
  final String trendDirection;
// up, down, stable
  @override
  final DateTime lastUpdated;

  /// Create a copy of SkillMetric
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SkillMetricCopyWith<_SkillMetric> get copyWith =>
      __$SkillMetricCopyWithImpl<_SkillMetric>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$SkillMetricToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SkillMetric &&
            (identical(other.skillName, skillName) ||
                other.skillName == skillName) &&
            (identical(other.score, score) || other.score == score) &&
            (identical(other.trendDirection, trendDirection) ||
                other.trendDirection == trendDirection) &&
            (identical(other.lastUpdated, lastUpdated) ||
                other.lastUpdated == lastUpdated));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, skillName, score, trendDirection, lastUpdated);

  @override
  String toString() {
    return 'SkillMetric(skillName: $skillName, score: $score, trendDirection: $trendDirection, lastUpdated: $lastUpdated)';
  }
}

/// @nodoc
abstract mixin class _$SkillMetricCopyWith<$Res>
    implements $SkillMetricCopyWith<$Res> {
  factory _$SkillMetricCopyWith(
          _SkillMetric value, $Res Function(_SkillMetric) _then) =
      __$SkillMetricCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String skillName,
      double score,
      String trendDirection,
      DateTime lastUpdated});
}

/// @nodoc
class __$SkillMetricCopyWithImpl<$Res> implements _$SkillMetricCopyWith<$Res> {
  __$SkillMetricCopyWithImpl(this._self, this._then);

  final _SkillMetric _self;
  final $Res Function(_SkillMetric) _then;

  /// Create a copy of SkillMetric
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? skillName = null,
    Object? score = null,
    Object? trendDirection = null,
    Object? lastUpdated = null,
  }) {
    return _then(_SkillMetric(
      skillName: null == skillName
          ? _self.skillName
          : skillName // ignore: cast_nullable_to_non_nullable
              as String,
      score: null == score
          ? _self.score
          : score // ignore: cast_nullable_to_non_nullable
              as double,
      trendDirection: null == trendDirection
          ? _self.trendDirection
          : trendDirection // ignore: cast_nullable_to_non_nullable
              as String,
      lastUpdated: null == lastUpdated
          ? _self.lastUpdated
          : lastUpdated // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

// dart format on
