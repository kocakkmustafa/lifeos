// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'routine_schedule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RoutineSchedule {
  String get id;
  String get routineId;
  int get weekMask;
  bool get isEnabled;

  /// Create a copy of RoutineSchedule
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RoutineScheduleCopyWith<RoutineSchedule> get copyWith =>
      _$RoutineScheduleCopyWithImpl<RoutineSchedule>(
          this as RoutineSchedule, _$identity);

  /// Serializes this RoutineSchedule to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RoutineSchedule &&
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

  @override
  String toString() {
    return 'RoutineSchedule(id: $id, routineId: $routineId, weekMask: $weekMask, isEnabled: $isEnabled)';
  }
}

/// @nodoc
abstract mixin class $RoutineScheduleCopyWith<$Res> {
  factory $RoutineScheduleCopyWith(
          RoutineSchedule value, $Res Function(RoutineSchedule) _then) =
      _$RoutineScheduleCopyWithImpl;
  @useResult
  $Res call({String id, String routineId, int weekMask, bool isEnabled});
}

/// @nodoc
class _$RoutineScheduleCopyWithImpl<$Res>
    implements $RoutineScheduleCopyWith<$Res> {
  _$RoutineScheduleCopyWithImpl(this._self, this._then);

  final RoutineSchedule _self;
  final $Res Function(RoutineSchedule) _then;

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
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      routineId: null == routineId
          ? _self.routineId
          : routineId // ignore: cast_nullable_to_non_nullable
              as String,
      weekMask: null == weekMask
          ? _self.weekMask
          : weekMask // ignore: cast_nullable_to_non_nullable
              as int,
      isEnabled: null == isEnabled
          ? _self.isEnabled
          : isEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [RoutineSchedule].
extension RoutineSchedulePatterns on RoutineSchedule {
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
    TResult Function(_RoutineSchedule value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RoutineSchedule() when $default != null:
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
    TResult Function(_RoutineSchedule value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RoutineSchedule():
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
    TResult? Function(_RoutineSchedule value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RoutineSchedule() when $default != null:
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
    TResult Function(String id, String routineId, int weekMask, bool isEnabled)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RoutineSchedule() when $default != null:
        return $default(
            _that.id, _that.routineId, _that.weekMask, _that.isEnabled);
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
    TResult Function(String id, String routineId, int weekMask, bool isEnabled)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RoutineSchedule():
        return $default(
            _that.id, _that.routineId, _that.weekMask, _that.isEnabled);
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
            String id, String routineId, int weekMask, bool isEnabled)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RoutineSchedule() when $default != null:
        return $default(
            _that.id, _that.routineId, _that.weekMask, _that.isEnabled);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _RoutineSchedule implements RoutineSchedule {
  const _RoutineSchedule(
      {required this.id,
      required this.routineId,
      required this.weekMask,
      this.isEnabled = true});
  factory _RoutineSchedule.fromJson(Map<String, dynamic> json) =>
      _$RoutineScheduleFromJson(json);

  @override
  final String id;
  @override
  final String routineId;
  @override
  final int weekMask;
  @override
  @JsonKey()
  final bool isEnabled;

  /// Create a copy of RoutineSchedule
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RoutineScheduleCopyWith<_RoutineSchedule> get copyWith =>
      __$RoutineScheduleCopyWithImpl<_RoutineSchedule>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$RoutineScheduleToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RoutineSchedule &&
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

  @override
  String toString() {
    return 'RoutineSchedule(id: $id, routineId: $routineId, weekMask: $weekMask, isEnabled: $isEnabled)';
  }
}

/// @nodoc
abstract mixin class _$RoutineScheduleCopyWith<$Res>
    implements $RoutineScheduleCopyWith<$Res> {
  factory _$RoutineScheduleCopyWith(
          _RoutineSchedule value, $Res Function(_RoutineSchedule) _then) =
      __$RoutineScheduleCopyWithImpl;
  @override
  @useResult
  $Res call({String id, String routineId, int weekMask, bool isEnabled});
}

/// @nodoc
class __$RoutineScheduleCopyWithImpl<$Res>
    implements _$RoutineScheduleCopyWith<$Res> {
  __$RoutineScheduleCopyWithImpl(this._self, this._then);

  final _RoutineSchedule _self;
  final $Res Function(_RoutineSchedule) _then;

  /// Create a copy of RoutineSchedule
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? routineId = null,
    Object? weekMask = null,
    Object? isEnabled = null,
  }) {
    return _then(_RoutineSchedule(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      routineId: null == routineId
          ? _self.routineId
          : routineId // ignore: cast_nullable_to_non_nullable
              as String,
      weekMask: null == weekMask
          ? _self.weekMask
          : weekMask // ignore: cast_nullable_to_non_nullable
              as int,
      isEnabled: null == isEnabled
          ? _self.isEnabled
          : isEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

// dart format on
