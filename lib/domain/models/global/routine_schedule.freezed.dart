// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'routine_schedule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

RoutineSchedule _$RoutineScheduleFromJson(Map<String, dynamic> json) {
  return _RoutineSchedule.fromJson(json);
}

/// @nodoc
mixin _$RoutineSchedule {
  String get id => throw _privateConstructorUsedError;
  String get routineId => throw _privateConstructorUsedError;
  int get weekMask => throw _privateConstructorUsedError;
  bool get isEnabled => throw _privateConstructorUsedError;

  /// Serializes this RoutineSchedule to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RoutineSchedule
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RoutineScheduleCopyWith<RoutineSchedule> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RoutineScheduleCopyWith<$Res> {
  factory $RoutineScheduleCopyWith(
          RoutineSchedule value, $Res Function(RoutineSchedule) then) =
      _$RoutineScheduleCopyWithImpl<$Res, RoutineSchedule>;
  @useResult
  $Res call({String id, String routineId, int weekMask, bool isEnabled});
}

/// @nodoc
class _$RoutineScheduleCopyWithImpl<$Res, $Val extends RoutineSchedule>
    implements $RoutineScheduleCopyWith<$Res> {
  _$RoutineScheduleCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RoutineSchedule
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? routineId = null,
    Object? weekMask = null,
    Object? isEnabled = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      routineId: null == routineId
          ? _value.routineId
          : routineId // ignore: cast_nullable_to_non_nullable
              as String,
      weekMask: null == weekMask
          ? _value.weekMask
          : weekMask // ignore: cast_nullable_to_non_nullable
              as int,
      isEnabled: null == isEnabled
          ? _value.isEnabled
          : isEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RoutineScheduleImplCopyWith<$Res>
    implements $RoutineScheduleCopyWith<$Res> {
  factory _$$RoutineScheduleImplCopyWith(_$RoutineScheduleImpl value,
          $Res Function(_$RoutineScheduleImpl) then) =
      __$$RoutineScheduleImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String id, String routineId, int weekMask, bool isEnabled});
}

/// @nodoc
class __$$RoutineScheduleImplCopyWithImpl<$Res>
    extends _$RoutineScheduleCopyWithImpl<$Res, _$RoutineScheduleImpl>
    implements _$$RoutineScheduleImplCopyWith<$Res> {
  __$$RoutineScheduleImplCopyWithImpl(
      _$RoutineScheduleImpl _value, $Res Function(_$RoutineScheduleImpl) _then)
      : super(_value, _then);

  /// Create a copy of RoutineSchedule
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? routineId = null,
    Object? weekMask = null,
    Object? isEnabled = null,
  }) {
    return _then(_$RoutineScheduleImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      routineId: null == routineId
          ? _value.routineId
          : routineId // ignore: cast_nullable_to_non_nullable
              as String,
      weekMask: null == weekMask
          ? _value.weekMask
          : weekMask // ignore: cast_nullable_to_non_nullable
              as int,
      isEnabled: null == isEnabled
          ? _value.isEnabled
          : isEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RoutineScheduleImpl implements _RoutineSchedule {
  const _$RoutineScheduleImpl(
      {required this.id,
      required this.routineId,
      required this.weekMask,
      this.isEnabled = true});

  factory _$RoutineScheduleImpl.fromJson(Map<String, dynamic> json) =>
      _$$RoutineScheduleImplFromJson(json);

  @override
  final String id;
  @override
  final String routineId;
  @override
  final int weekMask;
  @override
  @JsonKey()
  final bool isEnabled;

  @override
  String toString() {
    return 'RoutineSchedule(id: $id, routineId: $routineId, weekMask: $weekMask, isEnabled: $isEnabled)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RoutineScheduleImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.routineId, routineId) ||
                other.routineId == routineId) &&
            (identical(other.weekMask, weekMask) ||
                other.weekMask == weekMask) &&
            (identical(other.isEnabled, isEnabled) ||
                other.isEnabled == isEnabled));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, routineId, weekMask, isEnabled);

  /// Create a copy of RoutineSchedule
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RoutineScheduleImplCopyWith<_$RoutineScheduleImpl> get copyWith =>
      __$$RoutineScheduleImplCopyWithImpl<_$RoutineScheduleImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RoutineScheduleImplToJson(
      this,
    );
  }
}

abstract class _RoutineSchedule implements RoutineSchedule {
  const factory _RoutineSchedule(
      {required final String id,
      required final String routineId,
      required final int weekMask,
      final bool isEnabled}) = _$RoutineScheduleImpl;

  factory _RoutineSchedule.fromJson(Map<String, dynamic> json) =
      _$RoutineScheduleImpl.fromJson;

  @override
  String get id;
  @override
  String get routineId;
  @override
  int get weekMask;
  @override
  bool get isEnabled;

  /// Create a copy of RoutineSchedule
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RoutineScheduleImplCopyWith<_$RoutineScheduleImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
