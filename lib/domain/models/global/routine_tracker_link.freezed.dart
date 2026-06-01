// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'routine_tracker_link.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

RoutineTrackerLink _$RoutineTrackerLinkFromJson(Map<String, dynamic> json) {
  return _RoutineTrackerLink.fromJson(json);
}

/// @nodoc
mixin _$RoutineTrackerLink {
  String get id => throw _privateConstructorUsedError;
  String get routineId => throw _privateConstructorUsedError;
  String get trackerDefinitionId => throw _privateConstructorUsedError;
  double? get targetValue => throw _privateConstructorUsedError;

  /// Serializes this RoutineTrackerLink to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RoutineTrackerLink
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RoutineTrackerLinkCopyWith<RoutineTrackerLink> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RoutineTrackerLinkCopyWith<$Res> {
  factory $RoutineTrackerLinkCopyWith(
          RoutineTrackerLink value, $Res Function(RoutineTrackerLink) then) =
      _$RoutineTrackerLinkCopyWithImpl<$Res, RoutineTrackerLink>;
  @useResult
  $Res call(
      {String id,
      String routineId,
      String trackerDefinitionId,
      double? targetValue});
}

/// @nodoc
class _$RoutineTrackerLinkCopyWithImpl<$Res, $Val extends RoutineTrackerLink>
    implements $RoutineTrackerLinkCopyWith<$Res> {
  _$RoutineTrackerLinkCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RoutineTrackerLink
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? routineId = null,
    Object? trackerDefinitionId = null,
    Object? targetValue = freezed,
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
      trackerDefinitionId: null == trackerDefinitionId
          ? _value.trackerDefinitionId
          : trackerDefinitionId // ignore: cast_nullable_to_non_nullable
              as String,
      targetValue: freezed == targetValue
          ? _value.targetValue
          : targetValue // ignore: cast_nullable_to_non_nullable
              as double?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RoutineTrackerLinkImplCopyWith<$Res>
    implements $RoutineTrackerLinkCopyWith<$Res> {
  factory _$$RoutineTrackerLinkImplCopyWith(_$RoutineTrackerLinkImpl value,
          $Res Function(_$RoutineTrackerLinkImpl) then) =
      __$$RoutineTrackerLinkImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String routineId,
      String trackerDefinitionId,
      double? targetValue});
}

/// @nodoc
class __$$RoutineTrackerLinkImplCopyWithImpl<$Res>
    extends _$RoutineTrackerLinkCopyWithImpl<$Res, _$RoutineTrackerLinkImpl>
    implements _$$RoutineTrackerLinkImplCopyWith<$Res> {
  __$$RoutineTrackerLinkImplCopyWithImpl(_$RoutineTrackerLinkImpl _value,
      $Res Function(_$RoutineTrackerLinkImpl) _then)
      : super(_value, _then);

  /// Create a copy of RoutineTrackerLink
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? routineId = null,
    Object? trackerDefinitionId = null,
    Object? targetValue = freezed,
  }) {
    return _then(_$RoutineTrackerLinkImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      routineId: null == routineId
          ? _value.routineId
          : routineId // ignore: cast_nullable_to_non_nullable
              as String,
      trackerDefinitionId: null == trackerDefinitionId
          ? _value.trackerDefinitionId
          : trackerDefinitionId // ignore: cast_nullable_to_non_nullable
              as String,
      targetValue: freezed == targetValue
          ? _value.targetValue
          : targetValue // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RoutineTrackerLinkImpl implements _RoutineTrackerLink {
  const _$RoutineTrackerLinkImpl(
      {required this.id,
      required this.routineId,
      required this.trackerDefinitionId,
      this.targetValue});

  factory _$RoutineTrackerLinkImpl.fromJson(Map<String, dynamic> json) =>
      _$$RoutineTrackerLinkImplFromJson(json);

  @override
  final String id;
  @override
  final String routineId;
  @override
  final String trackerDefinitionId;
  @override
  final double? targetValue;

  @override
  String toString() {
    return 'RoutineTrackerLink(id: $id, routineId: $routineId, trackerDefinitionId: $trackerDefinitionId, targetValue: $targetValue)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RoutineTrackerLinkImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.routineId, routineId) ||
                other.routineId == routineId) &&
            (identical(other.trackerDefinitionId, trackerDefinitionId) ||
                other.trackerDefinitionId == trackerDefinitionId) &&
            (identical(other.targetValue, targetValue) ||
                other.targetValue == targetValue));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, routineId, trackerDefinitionId, targetValue);

  /// Create a copy of RoutineTrackerLink
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RoutineTrackerLinkImplCopyWith<_$RoutineTrackerLinkImpl> get copyWith =>
      __$$RoutineTrackerLinkImplCopyWithImpl<_$RoutineTrackerLinkImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RoutineTrackerLinkImplToJson(
      this,
    );
  }
}

abstract class _RoutineTrackerLink implements RoutineTrackerLink {
  const factory _RoutineTrackerLink(
      {required final String id,
      required final String routineId,
      required final String trackerDefinitionId,
      final double? targetValue}) = _$RoutineTrackerLinkImpl;

  factory _RoutineTrackerLink.fromJson(Map<String, dynamic> json) =
      _$RoutineTrackerLinkImpl.fromJson;

  @override
  String get id;
  @override
  String get routineId;
  @override
  String get trackerDefinitionId;
  @override
  double? get targetValue;

  /// Create a copy of RoutineTrackerLink
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RoutineTrackerLinkImplCopyWith<_$RoutineTrackerLinkImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
