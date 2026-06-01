// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'daily_checkin.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DailyCheckIn {
  String get dateKey; // yyyy-MM-dd
  bool get gym;
  bool get diet;
  bool get finance;
  int get updatedAtEpochMs;

  /// Create a copy of DailyCheckIn
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DailyCheckInCopyWith<DailyCheckIn> get copyWith =>
      _$DailyCheckInCopyWithImpl<DailyCheckIn>(
          this as DailyCheckIn, _$identity);

  /// Serializes this DailyCheckIn to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DailyCheckIn &&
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

  @override
  String toString() {
    return 'DailyCheckIn(dateKey: $dateKey, gym: $gym, diet: $diet, finance: $finance, updatedAtEpochMs: $updatedAtEpochMs)';
  }
}

/// @nodoc
abstract mixin class $DailyCheckInCopyWith<$Res> {
  factory $DailyCheckInCopyWith(
          DailyCheckIn value, $Res Function(DailyCheckIn) _then) =
      _$DailyCheckInCopyWithImpl;
  @useResult
  $Res call(
      {String dateKey,
      bool gym,
      bool diet,
      bool finance,
      int updatedAtEpochMs});
}

/// @nodoc
class _$DailyCheckInCopyWithImpl<$Res> implements $DailyCheckInCopyWith<$Res> {
  _$DailyCheckInCopyWithImpl(this._self, this._then);

  final DailyCheckIn _self;
  final $Res Function(DailyCheckIn) _then;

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
    return _then(_self.copyWith(
      dateKey: null == dateKey
          ? _self.dateKey
          : dateKey // ignore: cast_nullable_to_non_nullable
              as String,
      gym: null == gym
          ? _self.gym
          : gym // ignore: cast_nullable_to_non_nullable
              as bool,
      diet: null == diet
          ? _self.diet
          : diet // ignore: cast_nullable_to_non_nullable
              as bool,
      finance: null == finance
          ? _self.finance
          : finance // ignore: cast_nullable_to_non_nullable
              as bool,
      updatedAtEpochMs: null == updatedAtEpochMs
          ? _self.updatedAtEpochMs
          : updatedAtEpochMs // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [DailyCheckIn].
extension DailyCheckInPatterns on DailyCheckIn {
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
    TResult Function(_DailyCheckIn value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _DailyCheckIn() when $default != null:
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
    TResult Function(_DailyCheckIn value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DailyCheckIn():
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
    TResult? Function(_DailyCheckIn value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DailyCheckIn() when $default != null:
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
    TResult Function(String dateKey, bool gym, bool diet, bool finance,
            int updatedAtEpochMs)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _DailyCheckIn() when $default != null:
        return $default(_that.dateKey, _that.gym, _that.diet, _that.finance,
            _that.updatedAtEpochMs);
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
    TResult Function(String dateKey, bool gym, bool diet, bool finance,
            int updatedAtEpochMs)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DailyCheckIn():
        return $default(_that.dateKey, _that.gym, _that.diet, _that.finance,
            _that.updatedAtEpochMs);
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
    TResult? Function(String dateKey, bool gym, bool diet, bool finance,
            int updatedAtEpochMs)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _DailyCheckIn() when $default != null:
        return $default(_that.dateKey, _that.gym, _that.diet, _that.finance,
            _that.updatedAtEpochMs);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _DailyCheckIn implements DailyCheckIn {
  const _DailyCheckIn(
      {required this.dateKey,
      this.gym = false,
      this.diet = false,
      this.finance = false,
      this.updatedAtEpochMs = 0});
  factory _DailyCheckIn.fromJson(Map<String, dynamic> json) =>
      _$DailyCheckInFromJson(json);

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

  /// Create a copy of DailyCheckIn
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$DailyCheckInCopyWith<_DailyCheckIn> get copyWith =>
      __$DailyCheckInCopyWithImpl<_DailyCheckIn>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$DailyCheckInToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _DailyCheckIn &&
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

  @override
  String toString() {
    return 'DailyCheckIn(dateKey: $dateKey, gym: $gym, diet: $diet, finance: $finance, updatedAtEpochMs: $updatedAtEpochMs)';
  }
}

/// @nodoc
abstract mixin class _$DailyCheckInCopyWith<$Res>
    implements $DailyCheckInCopyWith<$Res> {
  factory _$DailyCheckInCopyWith(
          _DailyCheckIn value, $Res Function(_DailyCheckIn) _then) =
      __$DailyCheckInCopyWithImpl;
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
class __$DailyCheckInCopyWithImpl<$Res>
    implements _$DailyCheckInCopyWith<$Res> {
  __$DailyCheckInCopyWithImpl(this._self, this._then);

  final _DailyCheckIn _self;
  final $Res Function(_DailyCheckIn) _then;

  /// Create a copy of DailyCheckIn
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? dateKey = null,
    Object? gym = null,
    Object? diet = null,
    Object? finance = null,
    Object? updatedAtEpochMs = null,
  }) {
    return _then(_DailyCheckIn(
      dateKey: null == dateKey
          ? _self.dateKey
          : dateKey // ignore: cast_nullable_to_non_nullable
              as String,
      gym: null == gym
          ? _self.gym
          : gym // ignore: cast_nullable_to_non_nullable
              as bool,
      diet: null == diet
          ? _self.diet
          : diet // ignore: cast_nullable_to_non_nullable
              as bool,
      finance: null == finance
          ? _self.finance
          : finance // ignore: cast_nullable_to_non_nullable
              as bool,
      updatedAtEpochMs: null == updatedAtEpochMs
          ? _self.updatedAtEpochMs
          : updatedAtEpochMs // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

// dart format on
