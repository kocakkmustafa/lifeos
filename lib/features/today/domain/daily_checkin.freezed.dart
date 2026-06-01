// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'daily_checkin.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

DailyCheckIn _$DailyCheckInFromJson(Map<String, dynamic> json) {
  return _DailyCheckIn.fromJson(json);
}

/// @nodoc
mixin _$DailyCheckIn {
  String get dateKey => throw _privateConstructorUsedError; // yyyy-MM-dd
  bool get gym => throw _privateConstructorUsedError;
  bool get diet => throw _privateConstructorUsedError;
  bool get finance => throw _privateConstructorUsedError;
  int get updatedAtEpochMs => throw _privateConstructorUsedError;

  /// Serializes this DailyCheckIn to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DailyCheckIn
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DailyCheckInCopyWith<DailyCheckIn> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DailyCheckInCopyWith<$Res> {
  factory $DailyCheckInCopyWith(
          DailyCheckIn value, $Res Function(DailyCheckIn) then) =
      _$DailyCheckInCopyWithImpl<$Res, DailyCheckIn>;
  @useResult
  $Res call(
      {String dateKey,
      bool gym,
      bool diet,
      bool finance,
      int updatedAtEpochMs});
}

/// @nodoc
class _$DailyCheckInCopyWithImpl<$Res, $Val extends DailyCheckIn>
    implements $DailyCheckInCopyWith<$Res> {
  _$DailyCheckInCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DailyCheckIn
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dateKey = null,
    Object? gym = null,
    Object? diet = null,
    Object? finance = null,
    Object? updatedAtEpochMs = null,
  }) {
    return _then(_value.copyWith(
      dateKey: null == dateKey
          ? _value.dateKey
          : dateKey // ignore: cast_nullable_to_non_nullable
              as String,
      gym: null == gym
          ? _value.gym
          : gym // ignore: cast_nullable_to_non_nullable
              as bool,
      diet: null == diet
          ? _value.diet
          : diet // ignore: cast_nullable_to_non_nullable
              as bool,
      finance: null == finance
          ? _value.finance
          : finance // ignore: cast_nullable_to_non_nullable
              as bool,
      updatedAtEpochMs: null == updatedAtEpochMs
          ? _value.updatedAtEpochMs
          : updatedAtEpochMs // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DailyCheckInImplCopyWith<$Res>
    implements $DailyCheckInCopyWith<$Res> {
  factory _$$DailyCheckInImplCopyWith(
          _$DailyCheckInImpl value, $Res Function(_$DailyCheckInImpl) then) =
      __$$DailyCheckInImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String dateKey,
      bool gym,
      bool diet,
      bool finance,
      int updatedAtEpochMs});
}

/// @nodoc
class __$$DailyCheckInImplCopyWithImpl<$Res>
    extends _$DailyCheckInCopyWithImpl<$Res, _$DailyCheckInImpl>
    implements _$$DailyCheckInImplCopyWith<$Res> {
  __$$DailyCheckInImplCopyWithImpl(
      _$DailyCheckInImpl _value, $Res Function(_$DailyCheckInImpl) _then)
      : super(_value, _then);

  /// Create a copy of DailyCheckIn
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? dateKey = null,
    Object? gym = null,
    Object? diet = null,
    Object? finance = null,
    Object? updatedAtEpochMs = null,
  }) {
    return _then(_$DailyCheckInImpl(
      dateKey: null == dateKey
          ? _value.dateKey
          : dateKey // ignore: cast_nullable_to_non_nullable
              as String,
      gym: null == gym
          ? _value.gym
          : gym // ignore: cast_nullable_to_non_nullable
              as bool,
      diet: null == diet
          ? _value.diet
          : diet // ignore: cast_nullable_to_non_nullable
              as bool,
      finance: null == finance
          ? _value.finance
          : finance // ignore: cast_nullable_to_non_nullable
              as bool,
      updatedAtEpochMs: null == updatedAtEpochMs
          ? _value.updatedAtEpochMs
          : updatedAtEpochMs // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DailyCheckInImpl implements _DailyCheckIn {
  const _$DailyCheckInImpl(
      {required this.dateKey,
      this.gym = false,
      this.diet = false,
      this.finance = false,
      this.updatedAtEpochMs = 0});

  factory _$DailyCheckInImpl.fromJson(Map<String, dynamic> json) =>
      _$$DailyCheckInImplFromJson(json);

  @override
  final String dateKey;
// yyyy-MM-dd
  @override
  @JsonKey()
  final bool gym;
  @override
  @JsonKey()
  final bool diet;
  @override
  @JsonKey()
  final bool finance;
  @override
  @JsonKey()
  final int updatedAtEpochMs;

  @override
  String toString() {
    return 'DailyCheckIn(dateKey: $dateKey, gym: $gym, diet: $diet, finance: $finance, updatedAtEpochMs: $updatedAtEpochMs)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DailyCheckInImpl &&
            (identical(other.dateKey, dateKey) || other.dateKey == dateKey) &&
            (identical(other.gym, gym) || other.gym == gym) &&
            (identical(other.diet, diet) || other.diet == diet) &&
            (identical(other.finance, finance) || other.finance == finance) &&
            (identical(other.updatedAtEpochMs, updatedAtEpochMs) ||
                other.updatedAtEpochMs == updatedAtEpochMs));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, dateKey, gym, diet, finance, updatedAtEpochMs);

  /// Create a copy of DailyCheckIn
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DailyCheckInImplCopyWith<_$DailyCheckInImpl> get copyWith =>
      __$$DailyCheckInImplCopyWithImpl<_$DailyCheckInImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DailyCheckInImplToJson(
      this,
    );
  }
}

abstract class _DailyCheckIn implements DailyCheckIn {
  const factory _DailyCheckIn(
      {required final String dateKey,
      final bool gym,
      final bool diet,
      final bool finance,
      final int updatedAtEpochMs}) = _$DailyCheckInImpl;

  factory _DailyCheckIn.fromJson(Map<String, dynamic> json) =
      _$DailyCheckInImpl.fromJson;

  @override
  String get dateKey; // yyyy-MM-dd
  @override
  bool get gym;
  @override
  bool get diet;
  @override
  bool get finance;
  @override
  int get updatedAtEpochMs;

  /// Create a copy of DailyCheckIn
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DailyCheckInImplCopyWith<_$DailyCheckInImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
