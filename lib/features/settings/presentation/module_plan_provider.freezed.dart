// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'module_plan_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ModulePlanState {
  List<RoutineTemplateRow> get templates;
  List<RoutineScheduleRow> get schedules;
  List<RoutineTrackerLinkRow> get links;
  List<TrackerDefinitionRow> get definitions;
  List<GoalRow> get goals;
  bool get isLoading;

  /// Create a copy of ModulePlanState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ModulePlanStateCopyWith<ModulePlanState> get copyWith =>
      _$ModulePlanStateCopyWithImpl<ModulePlanState>(
          this as ModulePlanState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ModulePlanState &&
            const DeepCollectionEquality().equals(other.templates, templates) &&
            const DeepCollectionEquality().equals(other.schedules, schedules) &&
            const DeepCollectionEquality().equals(other.links, links) &&
            const DeepCollectionEquality()
                .equals(other.definitions, definitions) &&
            const DeepCollectionEquality().equals(other.goals, goals) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(templates),
      const DeepCollectionEquality().hash(schedules),
      const DeepCollectionEquality().hash(links),
      const DeepCollectionEquality().hash(definitions),
      const DeepCollectionEquality().hash(goals),
      isLoading);

  @override
  String toString() {
    return 'ModulePlanState(templates: $templates, schedules: $schedules, links: $links, definitions: $definitions, goals: $goals, isLoading: $isLoading)';
  }
}

/// @nodoc
abstract mixin class $ModulePlanStateCopyWith<$Res> {
  factory $ModulePlanStateCopyWith(
          ModulePlanState value, $Res Function(ModulePlanState) _then) =
      _$ModulePlanStateCopyWithImpl;
  @useResult
  $Res call(
      {List<RoutineTemplateRow> templates,
      List<RoutineScheduleRow> schedules,
      List<RoutineTrackerLinkRow> links,
      List<TrackerDefinitionRow> definitions,
      List<GoalRow> goals,
      bool isLoading});
}

/// @nodoc
class _$ModulePlanStateCopyWithImpl<$Res>
    implements $ModulePlanStateCopyWith<$Res> {
  _$ModulePlanStateCopyWithImpl(this._self, this._then);

  final ModulePlanState _self;
  final $Res Function(ModulePlanState) _then;

  /// Create a copy of ModulePlanState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? templates = null,
    Object? schedules = null,
    Object? links = null,
    Object? definitions = null,
    Object? goals = null,
    Object? isLoading = null,
  }) {
    return _then(_self.copyWith(
      templates: null == templates
          ? _self.templates
          : templates // ignore: cast_nullable_to_non_nullable
              as List<RoutineTemplateRow>,
      schedules: null == schedules
          ? _self.schedules
          : schedules // ignore: cast_nullable_to_non_nullable
              as List<RoutineScheduleRow>,
      links: null == links
          ? _self.links
          : links // ignore: cast_nullable_to_non_nullable
              as List<RoutineTrackerLinkRow>,
      definitions: null == definitions
          ? _self.definitions
          : definitions // ignore: cast_nullable_to_non_nullable
              as List<TrackerDefinitionRow>,
      goals: null == goals
          ? _self.goals
          : goals // ignore: cast_nullable_to_non_nullable
              as List<GoalRow>,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [ModulePlanState].
extension ModulePlanStatePatterns on ModulePlanState {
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
    TResult Function(_ModulePlanState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ModulePlanState() when $default != null:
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
    TResult Function(_ModulePlanState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ModulePlanState():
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
    TResult? Function(_ModulePlanState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ModulePlanState() when $default != null:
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
            List<RoutineTemplateRow> templates,
            List<RoutineScheduleRow> schedules,
            List<RoutineTrackerLinkRow> links,
            List<TrackerDefinitionRow> definitions,
            List<GoalRow> goals,
            bool isLoading)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ModulePlanState() when $default != null:
        return $default(_that.templates, _that.schedules, _that.links,
            _that.definitions, _that.goals, _that.isLoading);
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
            List<RoutineTemplateRow> templates,
            List<RoutineScheduleRow> schedules,
            List<RoutineTrackerLinkRow> links,
            List<TrackerDefinitionRow> definitions,
            List<GoalRow> goals,
            bool isLoading)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ModulePlanState():
        return $default(_that.templates, _that.schedules, _that.links,
            _that.definitions, _that.goals, _that.isLoading);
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
            List<RoutineTemplateRow> templates,
            List<RoutineScheduleRow> schedules,
            List<RoutineTrackerLinkRow> links,
            List<TrackerDefinitionRow> definitions,
            List<GoalRow> goals,
            bool isLoading)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ModulePlanState() when $default != null:
        return $default(_that.templates, _that.schedules, _that.links,
            _that.definitions, _that.goals, _that.isLoading);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ModulePlanState implements ModulePlanState {
  const _ModulePlanState(
      {final List<RoutineTemplateRow> templates = const [],
      final List<RoutineScheduleRow> schedules = const [],
      final List<RoutineTrackerLinkRow> links = const [],
      final List<TrackerDefinitionRow> definitions = const [],
      final List<GoalRow> goals = const [],
      this.isLoading = true})
      : _templates = templates,
        _schedules = schedules,
        _links = links,
        _definitions = definitions,
        _goals = goals;

  final List<RoutineTemplateRow> _templates;
  @override
  @JsonKey()
  List<RoutineTemplateRow> get templates {
    if (_templates is EqualUnmodifiableListView) return _templates;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_templates);
  }

  final List<RoutineScheduleRow> _schedules;
  @override
  @JsonKey()
  List<RoutineScheduleRow> get schedules {
    if (_schedules is EqualUnmodifiableListView) return _schedules;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_schedules);
  }

  final List<RoutineTrackerLinkRow> _links;
  @override
  @JsonKey()
  List<RoutineTrackerLinkRow> get links {
    if (_links is EqualUnmodifiableListView) return _links;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_links);
  }

  final List<TrackerDefinitionRow> _definitions;
  @override
  @JsonKey()
  List<TrackerDefinitionRow> get definitions {
    if (_definitions is EqualUnmodifiableListView) return _definitions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_definitions);
  }

  final List<GoalRow> _goals;
  @override
  @JsonKey()
  List<GoalRow> get goals {
    if (_goals is EqualUnmodifiableListView) return _goals;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_goals);
  }

  @override
  @JsonKey()
  final bool isLoading;

  /// Create a copy of ModulePlanState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ModulePlanStateCopyWith<_ModulePlanState> get copyWith =>
      __$ModulePlanStateCopyWithImpl<_ModulePlanState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ModulePlanState &&
            const DeepCollectionEquality()
                .equals(other._templates, _templates) &&
            const DeepCollectionEquality()
                .equals(other._schedules, _schedules) &&
            const DeepCollectionEquality().equals(other._links, _links) &&
            const DeepCollectionEquality()
                .equals(other._definitions, _definitions) &&
            const DeepCollectionEquality().equals(other._goals, _goals) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_templates),
      const DeepCollectionEquality().hash(_schedules),
      const DeepCollectionEquality().hash(_links),
      const DeepCollectionEquality().hash(_definitions),
      const DeepCollectionEquality().hash(_goals),
      isLoading);

  @override
  String toString() {
    return 'ModulePlanState(templates: $templates, schedules: $schedules, links: $links, definitions: $definitions, goals: $goals, isLoading: $isLoading)';
  }
}

/// @nodoc
abstract mixin class _$ModulePlanStateCopyWith<$Res>
    implements $ModulePlanStateCopyWith<$Res> {
  factory _$ModulePlanStateCopyWith(
          _ModulePlanState value, $Res Function(_ModulePlanState) _then) =
      __$ModulePlanStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {List<RoutineTemplateRow> templates,
      List<RoutineScheduleRow> schedules,
      List<RoutineTrackerLinkRow> links,
      List<TrackerDefinitionRow> definitions,
      List<GoalRow> goals,
      bool isLoading});
}

/// @nodoc
class __$ModulePlanStateCopyWithImpl<$Res>
    implements _$ModulePlanStateCopyWith<$Res> {
  __$ModulePlanStateCopyWithImpl(this._self, this._then);

  final _ModulePlanState _self;
  final $Res Function(_ModulePlanState) _then;

  /// Create a copy of ModulePlanState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? templates = null,
    Object? schedules = null,
    Object? links = null,
    Object? definitions = null,
    Object? goals = null,
    Object? isLoading = null,
  }) {
    return _then(_ModulePlanState(
      templates: null == templates
          ? _self._templates
          : templates // ignore: cast_nullable_to_non_nullable
              as List<RoutineTemplateRow>,
      schedules: null == schedules
          ? _self._schedules
          : schedules // ignore: cast_nullable_to_non_nullable
              as List<RoutineScheduleRow>,
      links: null == links
          ? _self._links
          : links // ignore: cast_nullable_to_non_nullable
              as List<RoutineTrackerLinkRow>,
      definitions: null == definitions
          ? _self._definitions
          : definitions // ignore: cast_nullable_to_non_nullable
              as List<TrackerDefinitionRow>,
      goals: null == goals
          ? _self._goals
          : goals // ignore: cast_nullable_to_non_nullable
              as List<GoalRow>,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

// dart format on
