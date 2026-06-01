// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'module_plan_provider.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ModulePlanState {
  List<RoutineTemplateRow> get templates => throw _privateConstructorUsedError;
  List<RoutineScheduleRow> get schedules => throw _privateConstructorUsedError;
  List<RoutineTrackerLinkRow> get links => throw _privateConstructorUsedError;
  List<TrackerDefinitionRow> get definitions =>
      throw _privateConstructorUsedError;
  List<GoalRow> get goals => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;

  /// Create a copy of ModulePlanState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ModulePlanStateCopyWith<ModulePlanState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ModulePlanStateCopyWith<$Res> {
  factory $ModulePlanStateCopyWith(
          ModulePlanState value, $Res Function(ModulePlanState) then) =
      _$ModulePlanStateCopyWithImpl<$Res, ModulePlanState>;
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
class _$ModulePlanStateCopyWithImpl<$Res, $Val extends ModulePlanState>
    implements $ModulePlanStateCopyWith<$Res> {
  _$ModulePlanStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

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
    return _then(_value.copyWith(
      templates: null == templates
          ? _value.templates
          : templates // ignore: cast_nullable_to_non_nullable
              as List<RoutineTemplateRow>,
      schedules: null == schedules
          ? _value.schedules
          : schedules // ignore: cast_nullable_to_non_nullable
              as List<RoutineScheduleRow>,
      links: null == links
          ? _value.links
          : links // ignore: cast_nullable_to_non_nullable
              as List<RoutineTrackerLinkRow>,
      definitions: null == definitions
          ? _value.definitions
          : definitions // ignore: cast_nullable_to_non_nullable
              as List<TrackerDefinitionRow>,
      goals: null == goals
          ? _value.goals
          : goals // ignore: cast_nullable_to_non_nullable
              as List<GoalRow>,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ModulePlanStateImplCopyWith<$Res>
    implements $ModulePlanStateCopyWith<$Res> {
  factory _$$ModulePlanStateImplCopyWith(_$ModulePlanStateImpl value,
          $Res Function(_$ModulePlanStateImpl) then) =
      __$$ModulePlanStateImplCopyWithImpl<$Res>;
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
class __$$ModulePlanStateImplCopyWithImpl<$Res>
    extends _$ModulePlanStateCopyWithImpl<$Res, _$ModulePlanStateImpl>
    implements _$$ModulePlanStateImplCopyWith<$Res> {
  __$$ModulePlanStateImplCopyWithImpl(
      _$ModulePlanStateImpl _value, $Res Function(_$ModulePlanStateImpl) _then)
      : super(_value, _then);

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
    return _then(_$ModulePlanStateImpl(
      templates: null == templates
          ? _value._templates
          : templates // ignore: cast_nullable_to_non_nullable
              as List<RoutineTemplateRow>,
      schedules: null == schedules
          ? _value._schedules
          : schedules // ignore: cast_nullable_to_non_nullable
              as List<RoutineScheduleRow>,
      links: null == links
          ? _value._links
          : links // ignore: cast_nullable_to_non_nullable
              as List<RoutineTrackerLinkRow>,
      definitions: null == definitions
          ? _value._definitions
          : definitions // ignore: cast_nullable_to_non_nullable
              as List<TrackerDefinitionRow>,
      goals: null == goals
          ? _value._goals
          : goals // ignore: cast_nullable_to_non_nullable
              as List<GoalRow>,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _$ModulePlanStateImpl implements _ModulePlanState {
  const _$ModulePlanStateImpl(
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

  @override
  String toString() {
    return 'ModulePlanState(templates: $templates, schedules: $schedules, links: $links, definitions: $definitions, goals: $goals, isLoading: $isLoading)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ModulePlanStateImpl &&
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

  /// Create a copy of ModulePlanState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ModulePlanStateImplCopyWith<_$ModulePlanStateImpl> get copyWith =>
      __$$ModulePlanStateImplCopyWithImpl<_$ModulePlanStateImpl>(
          this, _$identity);
}

abstract class _ModulePlanState implements ModulePlanState {
  const factory _ModulePlanState(
      {final List<RoutineTemplateRow> templates,
      final List<RoutineScheduleRow> schedules,
      final List<RoutineTrackerLinkRow> links,
      final List<TrackerDefinitionRow> definitions,
      final List<GoalRow> goals,
      final bool isLoading}) = _$ModulePlanStateImpl;

  @override
  List<RoutineTemplateRow> get templates;
  @override
  List<RoutineScheduleRow> get schedules;
  @override
  List<RoutineTrackerLinkRow> get links;
  @override
  List<TrackerDefinitionRow> get definitions;
  @override
  List<GoalRow> get goals;
  @override
  bool get isLoading;

  /// Create a copy of ModulePlanState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ModulePlanStateImplCopyWith<_$ModulePlanStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
