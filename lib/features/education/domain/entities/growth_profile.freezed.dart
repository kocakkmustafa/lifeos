// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'growth_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GrowthProfile {
  String get careerGoal;
  List<String> get interests;
  String get skillLevel; // beginner, intermediate, advanced
  int get timeHorizonMonths;
  String get learningPreference; // reading, video, podcast, mixed
  List<int> get preferredStudyHours; // 0-23
  String get focusIntensity; // low, medium, high
  DateTime get lastUpdated;

  /// Create a copy of GrowthProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GrowthProfileCopyWith<GrowthProfile> get copyWith =>
      _$GrowthProfileCopyWithImpl<GrowthProfile>(
          this as GrowthProfile, _$identity);

  /// Serializes this GrowthProfile to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GrowthProfile &&
            (identical(other.careerGoal, careerGoal) ||
                other.careerGoal == careerGoal) &&
            const DeepCollectionEquality().equals(other.interests, interests) &&
            (identical(other.skillLevel, skillLevel) ||
                other.skillLevel == skillLevel) &&
            (identical(other.timeHorizonMonths, timeHorizonMonths) ||
                other.timeHorizonMonths == timeHorizonMonths) &&
            (identical(other.learningPreference, learningPreference) ||
                other.learningPreference == learningPreference) &&
            const DeepCollectionEquality()
                .equals(other.preferredStudyHours, preferredStudyHours) &&
            (identical(other.focusIntensity, focusIntensity) ||
                other.focusIntensity == focusIntensity) &&
            (identical(other.lastUpdated, lastUpdated) ||
                other.lastUpdated == lastUpdated));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      careerGoal,
      const DeepCollectionEquality().hash(interests),
      skillLevel,
      timeHorizonMonths,
      learningPreference,
      const DeepCollectionEquality().hash(preferredStudyHours),
      focusIntensity,
      lastUpdated);

  @override
  String toString() {
    return 'GrowthProfile(careerGoal: $careerGoal, interests: $interests, skillLevel: $skillLevel, timeHorizonMonths: $timeHorizonMonths, learningPreference: $learningPreference, preferredStudyHours: $preferredStudyHours, focusIntensity: $focusIntensity, lastUpdated: $lastUpdated)';
  }
}

/// @nodoc
abstract mixin class $GrowthProfileCopyWith<$Res> {
  factory $GrowthProfileCopyWith(
          GrowthProfile value, $Res Function(GrowthProfile) _then) =
      _$GrowthProfileCopyWithImpl;
  @useResult
  $Res call(
      {String careerGoal,
      List<String> interests,
      String skillLevel,
      int timeHorizonMonths,
      String learningPreference,
      List<int> preferredStudyHours,
      String focusIntensity,
      DateTime lastUpdated});
}

/// @nodoc
class _$GrowthProfileCopyWithImpl<$Res>
    implements $GrowthProfileCopyWith<$Res> {
  _$GrowthProfileCopyWithImpl(this._self, this._then);

  final GrowthProfile _self;
  final $Res Function(GrowthProfile) _then;

  /// Create a copy of GrowthProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? careerGoal = null,
    Object? interests = null,
    Object? skillLevel = null,
    Object? timeHorizonMonths = null,
    Object? learningPreference = null,
    Object? preferredStudyHours = null,
    Object? focusIntensity = null,
    Object? lastUpdated = null,
  }) {
    return _then(_self.copyWith(
      careerGoal: null == careerGoal
          ? _self.careerGoal
          : careerGoal // ignore: cast_nullable_to_non_nullable
              as String,
      interests: null == interests
          ? _self.interests
          : interests // ignore: cast_nullable_to_non_nullable
              as List<String>,
      skillLevel: null == skillLevel
          ? _self.skillLevel
          : skillLevel // ignore: cast_nullable_to_non_nullable
              as String,
      timeHorizonMonths: null == timeHorizonMonths
          ? _self.timeHorizonMonths
          : timeHorizonMonths // ignore: cast_nullable_to_non_nullable
              as int,
      learningPreference: null == learningPreference
          ? _self.learningPreference
          : learningPreference // ignore: cast_nullable_to_non_nullable
              as String,
      preferredStudyHours: null == preferredStudyHours
          ? _self.preferredStudyHours
          : preferredStudyHours // ignore: cast_nullable_to_non_nullable
              as List<int>,
      focusIntensity: null == focusIntensity
          ? _self.focusIntensity
          : focusIntensity // ignore: cast_nullable_to_non_nullable
              as String,
      lastUpdated: null == lastUpdated
          ? _self.lastUpdated
          : lastUpdated // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// Adds pattern-matching-related methods to [GrowthProfile].
extension GrowthProfilePatterns on GrowthProfile {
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
    TResult Function(_GrowthProfile value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GrowthProfile() when $default != null:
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
    TResult Function(_GrowthProfile value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GrowthProfile():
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
    TResult? Function(_GrowthProfile value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GrowthProfile() when $default != null:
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
            String careerGoal,
            List<String> interests,
            String skillLevel,
            int timeHorizonMonths,
            String learningPreference,
            List<int> preferredStudyHours,
            String focusIntensity,
            DateTime lastUpdated)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GrowthProfile() when $default != null:
        return $default(
            _that.careerGoal,
            _that.interests,
            _that.skillLevel,
            _that.timeHorizonMonths,
            _that.learningPreference,
            _that.preferredStudyHours,
            _that.focusIntensity,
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
    TResult Function(
            String careerGoal,
            List<String> interests,
            String skillLevel,
            int timeHorizonMonths,
            String learningPreference,
            List<int> preferredStudyHours,
            String focusIntensity,
            DateTime lastUpdated)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GrowthProfile():
        return $default(
            _that.careerGoal,
            _that.interests,
            _that.skillLevel,
            _that.timeHorizonMonths,
            _that.learningPreference,
            _that.preferredStudyHours,
            _that.focusIntensity,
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
    TResult? Function(
            String careerGoal,
            List<String> interests,
            String skillLevel,
            int timeHorizonMonths,
            String learningPreference,
            List<int> preferredStudyHours,
            String focusIntensity,
            DateTime lastUpdated)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GrowthProfile() when $default != null:
        return $default(
            _that.careerGoal,
            _that.interests,
            _that.skillLevel,
            _that.timeHorizonMonths,
            _that.learningPreference,
            _that.preferredStudyHours,
            _that.focusIntensity,
            _that.lastUpdated);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _GrowthProfile implements GrowthProfile {
  const _GrowthProfile(
      {required this.careerGoal,
      final List<String> interests = const [],
      this.skillLevel = 'beginner',
      this.timeHorizonMonths = 12,
      this.learningPreference = 'mixed',
      final List<int> preferredStudyHours = const [],
      this.focusIntensity = 'medium',
      required this.lastUpdated})
      : _interests = interests,
        _preferredStudyHours = preferredStudyHours;
  factory _GrowthProfile.fromJson(Map<String, dynamic> json) =>
      _$GrowthProfileFromJson(json);

  @override
  final String careerGoal;
  final List<String> _interests;
  @override
  @JsonKey()
  List<String> get interests {
    if (_interests is EqualUnmodifiableListView) return _interests;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_interests);
  }

  @override
  @JsonKey()
  final String skillLevel;
// beginner, intermediate, advanced
  @override
  @JsonKey()
  final int timeHorizonMonths;
  @override
  @JsonKey()
  final String learningPreference;
// reading, video, podcast, mixed
  final List<int> _preferredStudyHours;
// reading, video, podcast, mixed
  @override
  @JsonKey()
  List<int> get preferredStudyHours {
    if (_preferredStudyHours is EqualUnmodifiableListView)
      return _preferredStudyHours;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_preferredStudyHours);
  }

// 0-23
  @override
  @JsonKey()
  final String focusIntensity;
// low, medium, high
  @override
  final DateTime lastUpdated;

  /// Create a copy of GrowthProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$GrowthProfileCopyWith<_GrowthProfile> get copyWith =>
      __$GrowthProfileCopyWithImpl<_GrowthProfile>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$GrowthProfileToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _GrowthProfile &&
            (identical(other.careerGoal, careerGoal) ||
                other.careerGoal == careerGoal) &&
            const DeepCollectionEquality()
                .equals(other._interests, _interests) &&
            (identical(other.skillLevel, skillLevel) ||
                other.skillLevel == skillLevel) &&
            (identical(other.timeHorizonMonths, timeHorizonMonths) ||
                other.timeHorizonMonths == timeHorizonMonths) &&
            (identical(other.learningPreference, learningPreference) ||
                other.learningPreference == learningPreference) &&
            const DeepCollectionEquality()
                .equals(other._preferredStudyHours, _preferredStudyHours) &&
            (identical(other.focusIntensity, focusIntensity) ||
                other.focusIntensity == focusIntensity) &&
            (identical(other.lastUpdated, lastUpdated) ||
                other.lastUpdated == lastUpdated));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      careerGoal,
      const DeepCollectionEquality().hash(_interests),
      skillLevel,
      timeHorizonMonths,
      learningPreference,
      const DeepCollectionEquality().hash(_preferredStudyHours),
      focusIntensity,
      lastUpdated);

  @override
  String toString() {
    return 'GrowthProfile(careerGoal: $careerGoal, interests: $interests, skillLevel: $skillLevel, timeHorizonMonths: $timeHorizonMonths, learningPreference: $learningPreference, preferredStudyHours: $preferredStudyHours, focusIntensity: $focusIntensity, lastUpdated: $lastUpdated)';
  }
}

/// @nodoc
abstract mixin class _$GrowthProfileCopyWith<$Res>
    implements $GrowthProfileCopyWith<$Res> {
  factory _$GrowthProfileCopyWith(
          _GrowthProfile value, $Res Function(_GrowthProfile) _then) =
      __$GrowthProfileCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String careerGoal,
      List<String> interests,
      String skillLevel,
      int timeHorizonMonths,
      String learningPreference,
      List<int> preferredStudyHours,
      String focusIntensity,
      DateTime lastUpdated});
}

/// @nodoc
class __$GrowthProfileCopyWithImpl<$Res>
    implements _$GrowthProfileCopyWith<$Res> {
  __$GrowthProfileCopyWithImpl(this._self, this._then);

  final _GrowthProfile _self;
  final $Res Function(_GrowthProfile) _then;

  /// Create a copy of GrowthProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? careerGoal = null,
    Object? interests = null,
    Object? skillLevel = null,
    Object? timeHorizonMonths = null,
    Object? learningPreference = null,
    Object? preferredStudyHours = null,
    Object? focusIntensity = null,
    Object? lastUpdated = null,
  }) {
    return _then(_GrowthProfile(
      careerGoal: null == careerGoal
          ? _self.careerGoal
          : careerGoal // ignore: cast_nullable_to_non_nullable
              as String,
      interests: null == interests
          ? _self._interests
          : interests // ignore: cast_nullable_to_non_nullable
              as List<String>,
      skillLevel: null == skillLevel
          ? _self.skillLevel
          : skillLevel // ignore: cast_nullable_to_non_nullable
              as String,
      timeHorizonMonths: null == timeHorizonMonths
          ? _self.timeHorizonMonths
          : timeHorizonMonths // ignore: cast_nullable_to_non_nullable
              as int,
      learningPreference: null == learningPreference
          ? _self.learningPreference
          : learningPreference // ignore: cast_nullable_to_non_nullable
              as String,
      preferredStudyHours: null == preferredStudyHours
          ? _self._preferredStudyHours
          : preferredStudyHours // ignore: cast_nullable_to_non_nullable
              as List<int>,
      focusIntensity: null == focusIntensity
          ? _self.focusIntensity
          : focusIntensity // ignore: cast_nullable_to_non_nullable
              as String,
      lastUpdated: null == lastUpdated
          ? _self.lastUpdated
          : lastUpdated // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

// dart format on
