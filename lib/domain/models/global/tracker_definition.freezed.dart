// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tracker_definition.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TrackerDefinition {
  String get id;
  String get key;
  AppModule get module;
  TrackerType get type;
  Aggregation get aggregation;
  String? get unit;
  double? get min;
  double? get max;
  double? get step;
  bool get isActive;

  /// Create a copy of TrackerDefinition
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TrackerDefinitionCopyWith<TrackerDefinition> get copyWith =>
      _$TrackerDefinitionCopyWithImpl<TrackerDefinition>(
          this as TrackerDefinition, _$identity);

  /// Serializes this TrackerDefinition to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TrackerDefinition &&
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

  @override
  String toString() {
    return 'TrackerDefinition(id: $id, key: $key, module: $module, type: $type, aggregation: $aggregation, unit: $unit, min: $min, max: $max, step: $step, isActive: $isActive)';
  }
}

/// @nodoc
abstract mixin class $TrackerDefinitionCopyWith<$Res> {
  factory $TrackerDefinitionCopyWith(
          TrackerDefinition value, $Res Function(TrackerDefinition) _then) =
      _$TrackerDefinitionCopyWithImpl;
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
class _$TrackerDefinitionCopyWithImpl<$Res>
    implements $TrackerDefinitionCopyWith<$Res> {
  _$TrackerDefinitionCopyWithImpl(this._self, this._then);

  final TrackerDefinition _self;
  final $Res Function(TrackerDefinition) _then;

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
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      key: null == key
          ? _self.key
          : key // ignore: cast_nullable_to_non_nullable
              as String,
      module: null == module
          ? _self.module
          : module // ignore: cast_nullable_to_non_nullable
              as AppModule,
      type: null == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as TrackerType,
      aggregation: null == aggregation
          ? _self.aggregation
          : aggregation // ignore: cast_nullable_to_non_nullable
              as Aggregation,
      unit: freezed == unit
          ? _self.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String?,
      min: freezed == min
          ? _self.min
          : min // ignore: cast_nullable_to_non_nullable
              as double?,
      max: freezed == max
          ? _self.max
          : max // ignore: cast_nullable_to_non_nullable
              as double?,
      step: freezed == step
          ? _self.step
          : step // ignore: cast_nullable_to_non_nullable
              as double?,
      isActive: null == isActive
          ? _self.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [TrackerDefinition].
extension TrackerDefinitionPatterns on TrackerDefinition {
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
    TResult Function(_TrackerDefinition value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrackerDefinition() when $default != null:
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
    TResult Function(_TrackerDefinition value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrackerDefinition():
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
    TResult? Function(_TrackerDefinition value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrackerDefinition() when $default != null:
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
            String key,
            AppModule module,
            TrackerType type,
            Aggregation aggregation,
            String? unit,
            double? min,
            double? max,
            double? step,
            bool isActive)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrackerDefinition() when $default != null:
        return $default(
            _that.id,
            _that.key,
            _that.module,
            _that.type,
            _that.aggregation,
            _that.unit,
            _that.min,
            _that.max,
            _that.step,
            _that.isActive);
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
            String key,
            AppModule module,
            TrackerType type,
            Aggregation aggregation,
            String? unit,
            double? min,
            double? max,
            double? step,
            bool isActive)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrackerDefinition():
        return $default(
            _that.id,
            _that.key,
            _that.module,
            _that.type,
            _that.aggregation,
            _that.unit,
            _that.min,
            _that.max,
            _that.step,
            _that.isActive);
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
            String key,
            AppModule module,
            TrackerType type,
            Aggregation aggregation,
            String? unit,
            double? min,
            double? max,
            double? step,
            bool isActive)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrackerDefinition() when $default != null:
        return $default(
            _that.id,
            _that.key,
            _that.module,
            _that.type,
            _that.aggregation,
            _that.unit,
            _that.min,
            _that.max,
            _that.step,
            _that.isActive);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TrackerDefinition implements TrackerDefinition {
  const _TrackerDefinition(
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
  factory _TrackerDefinition.fromJson(Map<String, dynamic> json) =>
      _$TrackerDefinitionFromJson(json);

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

  /// Create a copy of TrackerDefinition
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TrackerDefinitionCopyWith<_TrackerDefinition> get copyWith =>
      __$TrackerDefinitionCopyWithImpl<_TrackerDefinition>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TrackerDefinitionToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TrackerDefinition &&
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

  @override
  String toString() {
    return 'TrackerDefinition(id: $id, key: $key, module: $module, type: $type, aggregation: $aggregation, unit: $unit, min: $min, max: $max, step: $step, isActive: $isActive)';
  }
}

/// @nodoc
abstract mixin class _$TrackerDefinitionCopyWith<$Res>
    implements $TrackerDefinitionCopyWith<$Res> {
  factory _$TrackerDefinitionCopyWith(
          _TrackerDefinition value, $Res Function(_TrackerDefinition) _then) =
      __$TrackerDefinitionCopyWithImpl;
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
class __$TrackerDefinitionCopyWithImpl<$Res>
    implements _$TrackerDefinitionCopyWith<$Res> {
  __$TrackerDefinitionCopyWithImpl(this._self, this._then);

  final _TrackerDefinition _self;
  final $Res Function(_TrackerDefinition) _then;

  /// Create a copy of TrackerDefinition
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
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
    return _then(_TrackerDefinition(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      key: null == key
          ? _self.key
          : key // ignore: cast_nullable_to_non_nullable
              as String,
      module: null == module
          ? _self.module
          : module // ignore: cast_nullable_to_non_nullable
              as AppModule,
      type: null == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as TrackerType,
      aggregation: null == aggregation
          ? _self.aggregation
          : aggregation // ignore: cast_nullable_to_non_nullable
              as Aggregation,
      unit: freezed == unit
          ? _self.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String?,
      min: freezed == min
          ? _self.min
          : min // ignore: cast_nullable_to_non_nullable
              as double?,
      max: freezed == max
          ? _self.max
          : max // ignore: cast_nullable_to_non_nullable
              as double?,
      step: freezed == step
          ? _self.step
          : step // ignore: cast_nullable_to_non_nullable
              as double?,
      isActive: null == isActive
          ? _self.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

// dart format on
