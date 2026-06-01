// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'skill_metric.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

SkillMetric _$SkillMetricFromJson(Map<String, dynamic> json) {
  return _SkillMetric.fromJson(json);
}

/// @nodoc
mixin _$SkillMetric {
  String get skillName => throw _privateConstructorUsedError;
  double get score => throw _privateConstructorUsedError; // 0-100
  String get trendDirection =>
      throw _privateConstructorUsedError; // up, down, stable
  DateTime get lastUpdated => throw _privateConstructorUsedError;

  /// Serializes this SkillMetric to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SkillMetric
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SkillMetricCopyWith<SkillMetric> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SkillMetricCopyWith<$Res> {
  factory $SkillMetricCopyWith(
          SkillMetric value, $Res Function(SkillMetric) then) =
      _$SkillMetricCopyWithImpl<$Res, SkillMetric>;
  @useResult
  $Res call(
      {String skillName,
      double score,
      String trendDirection,
      DateTime lastUpdated});
}

/// @nodoc
class _$SkillMetricCopyWithImpl<$Res, $Val extends SkillMetric>
    implements $SkillMetricCopyWith<$Res> {
  _$SkillMetricCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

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
    return _then(_value.copyWith(
      skillName: null == skillName
          ? _value.skillName
          : skillName // ignore: cast_nullable_to_non_nullable
              as String,
      score: null == score
          ? _value.score
          : score // ignore: cast_nullable_to_non_nullable
              as double,
      trendDirection: null == trendDirection
          ? _value.trendDirection
          : trendDirection // ignore: cast_nullable_to_non_nullable
              as String,
      lastUpdated: null == lastUpdated
          ? _value.lastUpdated
          : lastUpdated // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SkillMetricImplCopyWith<$Res>
    implements $SkillMetricCopyWith<$Res> {
  factory _$$SkillMetricImplCopyWith(
          _$SkillMetricImpl value, $Res Function(_$SkillMetricImpl) then) =
      __$$SkillMetricImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String skillName,
      double score,
      String trendDirection,
      DateTime lastUpdated});
}

/// @nodoc
class __$$SkillMetricImplCopyWithImpl<$Res>
    extends _$SkillMetricCopyWithImpl<$Res, _$SkillMetricImpl>
    implements _$$SkillMetricImplCopyWith<$Res> {
  __$$SkillMetricImplCopyWithImpl(
      _$SkillMetricImpl _value, $Res Function(_$SkillMetricImpl) _then)
      : super(_value, _then);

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
    return _then(_$SkillMetricImpl(
      skillName: null == skillName
          ? _value.skillName
          : skillName // ignore: cast_nullable_to_non_nullable
              as String,
      score: null == score
          ? _value.score
          : score // ignore: cast_nullable_to_non_nullable
              as double,
      trendDirection: null == trendDirection
          ? _value.trendDirection
          : trendDirection // ignore: cast_nullable_to_non_nullable
              as String,
      lastUpdated: null == lastUpdated
          ? _value.lastUpdated
          : lastUpdated // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SkillMetricImpl implements _SkillMetric {
  const _$SkillMetricImpl(
      {required this.skillName,
      this.score = 0.0,
      this.trendDirection = 'stable',
      required this.lastUpdated});

  factory _$SkillMetricImpl.fromJson(Map<String, dynamic> json) =>
      _$$SkillMetricImplFromJson(json);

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

  @override
  String toString() {
    return 'SkillMetric(skillName: $skillName, score: $score, trendDirection: $trendDirection, lastUpdated: $lastUpdated)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SkillMetricImpl &&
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

  /// Create a copy of SkillMetric
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SkillMetricImplCopyWith<_$SkillMetricImpl> get copyWith =>
      __$$SkillMetricImplCopyWithImpl<_$SkillMetricImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SkillMetricImplToJson(
      this,
    );
  }
}

abstract class _SkillMetric implements SkillMetric {
  const factory _SkillMetric(
      {required final String skillName,
      final double score,
      final String trendDirection,
      required final DateTime lastUpdated}) = _$SkillMetricImpl;

  factory _SkillMetric.fromJson(Map<String, dynamic> json) =
      _$SkillMetricImpl.fromJson;

  @override
  String get skillName;
  @override
  double get score; // 0-100
  @override
  String get trendDirection; // up, down, stable
  @override
  DateTime get lastUpdated;

  /// Create a copy of SkillMetric
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SkillMetricImplCopyWith<_$SkillMetricImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
