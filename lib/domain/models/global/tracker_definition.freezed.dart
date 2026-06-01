// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tracker_definition.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

TrackerDefinition _$TrackerDefinitionFromJson(Map<String, dynamic> json) {
  return _TrackerDefinition.fromJson(json);
}

/// @nodoc
mixin _$TrackerDefinition {
  String get id => throw _privateConstructorUsedError;
  String get key => throw _privateConstructorUsedError;
  AppModule get module => throw _privateConstructorUsedError;
  TrackerType get type => throw _privateConstructorUsedError;
  Aggregation get aggregation => throw _privateConstructorUsedError;
  String? get unit => throw _privateConstructorUsedError;
  double? get min => throw _privateConstructorUsedError;
  double? get max => throw _privateConstructorUsedError;
  double? get step => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;

  /// Serializes this TrackerDefinition to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of TrackerDefinition
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TrackerDefinitionCopyWith<TrackerDefinition> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrackerDefinitionCopyWith<$Res> {
  factory $TrackerDefinitionCopyWith(
          TrackerDefinition value, $Res Function(TrackerDefinition) then) =
      _$TrackerDefinitionCopyWithImpl<$Res, TrackerDefinition>;
  @useResult
  $Res call(
      {String id,
      String key,
      AppModule module,
      TrackerType type,
      Aggregation aggregation,
      String? unit,
      double? min,
      double? max,
      double? step,
      bool isActive});
}

/// @nodoc
class _$TrackerDefinitionCopyWithImpl<$Res, $Val extends TrackerDefinition>
    implements $TrackerDefinitionCopyWith<$Res> {
  _$TrackerDefinitionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TrackerDefinition
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? key = null,
    Object? module = null,
    Object? type = null,
    Object? aggregation = null,
    Object? unit = freezed,
    Object? min = freezed,
    Object? max = freezed,
    Object? step = freezed,
    Object? isActive = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      key: null == key
          ? _value.key
          : key // ignore: cast_nullable_to_non_nullable
              as String,
      module: null == module
          ? _value.module
          : module // ignore: cast_nullable_to_non_nullable
              as AppModule,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as TrackerType,
      aggregation: null == aggregation
          ? _value.aggregation
          : aggregation // ignore: cast_nullable_to_non_nullable
              as Aggregation,
      unit: freezed == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String?,
      min: freezed == min
          ? _value.min
          : min // ignore: cast_nullable_to_non_nullable
              as double?,
      max: freezed == max
          ? _value.max
          : max // ignore: cast_nullable_to_non_nullable
              as double?,
      step: freezed == step
          ? _value.step
          : step // ignore: cast_nullable_to_non_nullable
              as double?,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TrackerDefinitionImplCopyWith<$Res>
    implements $TrackerDefinitionCopyWith<$Res> {
  factory _$$TrackerDefinitionImplCopyWith(_$TrackerDefinitionImpl value,
          $Res Function(_$TrackerDefinitionImpl) then) =
      __$$TrackerDefinitionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String id,
      String key,
      AppModule module,
      TrackerType type,
      Aggregation aggregation,
      String? unit,
      double? min,
      double? max,
      double? step,
      bool isActive});
}

/// @nodoc
class __$$TrackerDefinitionImplCopyWithImpl<$Res>
    extends _$TrackerDefinitionCopyWithImpl<$Res, _$TrackerDefinitionImpl>
    implements _$$TrackerDefinitionImplCopyWith<$Res> {
  __$$TrackerDefinitionImplCopyWithImpl(_$TrackerDefinitionImpl _value,
      $Res Function(_$TrackerDefinitionImpl) _then)
      : super(_value, _then);

  /// Create a copy of TrackerDefinition
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? key = null,
    Object? module = null,
    Object? type = null,
    Object? aggregation = null,
    Object? unit = freezed,
    Object? min = freezed,
    Object? max = freezed,
    Object? step = freezed,
    Object? isActive = null,
  }) {
    return _then(_$TrackerDefinitionImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      key: null == key
          ? _value.key
          : key // ignore: cast_nullable_to_non_nullable
              as String,
      module: null == module
          ? _value.module
          : module // ignore: cast_nullable_to_non_nullable
              as AppModule,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as TrackerType,
      aggregation: null == aggregation
          ? _value.aggregation
          : aggregation // ignore: cast_nullable_to_non_nullable
              as Aggregation,
      unit: freezed == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String?,
      min: freezed == min
          ? _value.min
          : min // ignore: cast_nullable_to_non_nullable
              as double?,
      max: freezed == max
          ? _value.max
          : max // ignore: cast_nullable_to_non_nullable
              as double?,
      step: freezed == step
          ? _value.step
          : step // ignore: cast_nullable_to_non_nullable
              as double?,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$TrackerDefinitionImpl implements _TrackerDefinition {
  const _$TrackerDefinitionImpl(
      {required this.id,
      required this.key,
      required this.module,
      required this.type,
      required this.aggregation,
      this.unit,
      this.min,
      this.max,
      this.step,
      this.isActive = true});

  factory _$TrackerDefinitionImpl.fromJson(Map<String, dynamic> json) =>
      _$$TrackerDefinitionImplFromJson(json);

  @override
  final String id;
  @override
  final String key;
  @override
  final AppModule module;
  @override
  final TrackerType type;
  @override
  final Aggregation aggregation;
  @override
  final String? unit;
  @override
  final double? min;
  @override
  final double? max;
  @override
  final double? step;
  @override
  @JsonKey()
  final bool isActive;

  @override
  String toString() {
    return 'TrackerDefinition(id: $id, key: $key, module: $module, type: $type, aggregation: $aggregation, unit: $unit, min: $min, max: $max, step: $step, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrackerDefinitionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.key, key) || other.key == key) &&
            (identical(other.module, module) || other.module == module) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.aggregation, aggregation) ||
                other.aggregation == aggregation) &&
            (identical(other.unit, unit) || other.unit == unit) &&
            (identical(other.min, min) || other.min == min) &&
            (identical(other.max, max) || other.max == max) &&
            (identical(other.step, step) || other.step == step) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, key, module, type,
      aggregation, unit, min, max, step, isActive);

  /// Create a copy of TrackerDefinition
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TrackerDefinitionImplCopyWith<_$TrackerDefinitionImpl> get copyWith =>
      __$$TrackerDefinitionImplCopyWithImpl<_$TrackerDefinitionImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TrackerDefinitionImplToJson(
      this,
    );
  }
}

abstract class _TrackerDefinition implements TrackerDefinition {
  const factory _TrackerDefinition(
      {required final String id,
      required final String key,
      required final AppModule module,
      required final TrackerType type,
      required final Aggregation aggregation,
      final String? unit,
      final double? min,
      final double? max,
      final double? step,
      final bool isActive}) = _$TrackerDefinitionImpl;

  factory _TrackerDefinition.fromJson(Map<String, dynamic> json) =
      _$TrackerDefinitionImpl.fromJson;

  @override
  String get id;
  @override
  String get key;
  @override
  AppModule get module;
  @override
  TrackerType get type;
  @override
  Aggregation get aggregation;
  @override
  String? get unit;
  @override
  double? get min;
  @override
  double? get max;
  @override
  double? get step;
  @override
  bool get isActive;

  /// Create a copy of TrackerDefinition
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TrackerDefinitionImplCopyWith<_$TrackerDefinitionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
