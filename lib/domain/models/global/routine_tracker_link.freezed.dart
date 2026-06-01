// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'routine_tracker_link.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RoutineTrackerLink {
  String get id;
  String get routineId;
  String get trackerDefinitionId;
  double? get targetValue;

  /// Create a copy of RoutineTrackerLink
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RoutineTrackerLinkCopyWith<RoutineTrackerLink> get copyWith =>
      _$RoutineTrackerLinkCopyWithImpl<RoutineTrackerLink>(
          this as RoutineTrackerLink, _$identity);

  /// Serializes this RoutineTrackerLink to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RoutineTrackerLink &&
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

  @override
  String toString() {
    return 'RoutineTrackerLink(id: $id, routineId: $routineId, trackerDefinitionId: $trackerDefinitionId, targetValue: $targetValue)';
  }
}

/// @nodoc
abstract mixin class $RoutineTrackerLinkCopyWith<$Res> {
  factory $RoutineTrackerLinkCopyWith(
          RoutineTrackerLink value, $Res Function(RoutineTrackerLink) _then) =
      _$RoutineTrackerLinkCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String routineId,
      String trackerDefinitionId,
      double? targetValue});
}

/// @nodoc
class _$RoutineTrackerLinkCopyWithImpl<$Res>
    implements $RoutineTrackerLinkCopyWith<$Res> {
  _$RoutineTrackerLinkCopyWithImpl(this._self, this._then);

  final RoutineTrackerLink _self;
  final $Res Function(RoutineTrackerLink) _then;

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
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      routineId: null == routineId
          ? _self.routineId
          : routineId // ignore: cast_nullable_to_non_nullable
              as String,
      trackerDefinitionId: null == trackerDefinitionId
          ? _self.trackerDefinitionId
          : trackerDefinitionId // ignore: cast_nullable_to_non_nullable
              as String,
      targetValue: freezed == targetValue
          ? _self.targetValue
          : targetValue // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// Adds pattern-matching-related methods to [RoutineTrackerLink].
extension RoutineTrackerLinkPatterns on RoutineTrackerLink {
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
    TResult Function(_RoutineTrackerLink value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RoutineTrackerLink() when $default != null:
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
    TResult Function(_RoutineTrackerLink value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RoutineTrackerLink():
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
    TResult? Function(_RoutineTrackerLink value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RoutineTrackerLink() when $default != null:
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
    TResult Function(String id, String routineId, String trackerDefinitionId,
            double? targetValue)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RoutineTrackerLink() when $default != null:
        return $default(_that.id, _that.routineId, _that.trackerDefinitionId,
            _that.targetValue);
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
    TResult Function(String id, String routineId, String trackerDefinitionId,
            double? targetValue)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RoutineTrackerLink():
        return $default(_that.id, _that.routineId, _that.trackerDefinitionId,
            _that.targetValue);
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
    TResult? Function(String id, String routineId, String trackerDefinitionId,
            double? targetValue)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RoutineTrackerLink() when $default != null:
        return $default(_that.id, _that.routineId, _that.trackerDefinitionId,
            _that.targetValue);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _RoutineTrackerLink implements RoutineTrackerLink {
  const _RoutineTrackerLink(
      {required this.id,
      required this.routineId,
      required this.trackerDefinitionId,
      this.targetValue});
  factory _RoutineTrackerLink.fromJson(Map<String, dynamic> json) =>
      _$RoutineTrackerLinkFromJson(json);

  @override
  final String id;
  @override
  final String routineId;
  @override
  final String trackerDefinitionId;
  @override
  final double? targetValue;

  /// Create a copy of RoutineTrackerLink
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RoutineTrackerLinkCopyWith<_RoutineTrackerLink> get copyWith =>
      __$RoutineTrackerLinkCopyWithImpl<_RoutineTrackerLink>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$RoutineTrackerLinkToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RoutineTrackerLink &&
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

  @override
  String toString() {
    return 'RoutineTrackerLink(id: $id, routineId: $routineId, trackerDefinitionId: $trackerDefinitionId, targetValue: $targetValue)';
  }
}

/// @nodoc
abstract mixin class _$RoutineTrackerLinkCopyWith<$Res>
    implements $RoutineTrackerLinkCopyWith<$Res> {
  factory _$RoutineTrackerLinkCopyWith(
          _RoutineTrackerLink value, $Res Function(_RoutineTrackerLink) _then) =
      __$RoutineTrackerLinkCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String routineId,
      String trackerDefinitionId,
      double? targetValue});
}

/// @nodoc
class __$RoutineTrackerLinkCopyWithImpl<$Res>
    implements _$RoutineTrackerLinkCopyWith<$Res> {
  __$RoutineTrackerLinkCopyWithImpl(this._self, this._then);

  final _RoutineTrackerLink _self;
  final $Res Function(_RoutineTrackerLink) _then;

  /// Create a copy of RoutineTrackerLink
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? routineId = null,
    Object? trackerDefinitionId = null,
    Object? targetValue = freezed,
  }) {
    return _then(_RoutineTrackerLink(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      routineId: null == routineId
          ? _self.routineId
          : routineId // ignore: cast_nullable_to_non_nullable
              as String,
      trackerDefinitionId: null == trackerDefinitionId
          ? _self.trackerDefinitionId
          : trackerDefinitionId // ignore: cast_nullable_to_non_nullable
              as String,
      targetValue: freezed == targetValue
          ? _self.targetValue
          : targetValue // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

// dart format on
