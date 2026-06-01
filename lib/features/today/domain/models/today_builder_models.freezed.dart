// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'today_builder_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$TodayRoutineItem {
  RoutineTemplateRow get template => throw _privateConstructorUsedError;
  List<TodayTrackerItem> get trackers => throw _privateConstructorUsedError;

  /// Create a copy of TodayRoutineItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TodayRoutineItemCopyWith<TodayRoutineItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TodayRoutineItemCopyWith<$Res> {
  factory $TodayRoutineItemCopyWith(
          TodayRoutineItem value, $Res Function(TodayRoutineItem) then) =
      _$TodayRoutineItemCopyWithImpl<$Res, TodayRoutineItem>;
  @useResult
  $Res call({RoutineTemplateRow template, List<TodayTrackerItem> trackers});
}

/// @nodoc
class _$TodayRoutineItemCopyWithImpl<$Res, $Val extends TodayRoutineItem>
    implements $TodayRoutineItemCopyWith<$Res> {
  _$TodayRoutineItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TodayRoutineItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? template = freezed,
    Object? trackers = null,
  }) {
    return _then(_value.copyWith(
      template: freezed == template
          ? _value.template
          : template // ignore: cast_nullable_to_non_nullable
              as RoutineTemplateRow,
      trackers: null == trackers
          ? _value.trackers
          : trackers // ignore: cast_nullable_to_non_nullable
              as List<TodayTrackerItem>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TodayRoutineItemImplCopyWith<$Res>
    implements $TodayRoutineItemCopyWith<$Res> {
  factory _$$TodayRoutineItemImplCopyWith(_$TodayRoutineItemImpl value,
          $Res Function(_$TodayRoutineItemImpl) then) =
      __$$TodayRoutineItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({RoutineTemplateRow template, List<TodayTrackerItem> trackers});
}

/// @nodoc
class __$$TodayRoutineItemImplCopyWithImpl<$Res>
    extends _$TodayRoutineItemCopyWithImpl<$Res, _$TodayRoutineItemImpl>
    implements _$$TodayRoutineItemImplCopyWith<$Res> {
  __$$TodayRoutineItemImplCopyWithImpl(_$TodayRoutineItemImpl _value,
      $Res Function(_$TodayRoutineItemImpl) _then)
      : super(_value, _then);

  /// Create a copy of TodayRoutineItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? template = freezed,
    Object? trackers = null,
  }) {
    return _then(_$TodayRoutineItemImpl(
      template: freezed == template
          ? _value.template
          : template // ignore: cast_nullable_to_non_nullable
              as RoutineTemplateRow,
      trackers: null == trackers
          ? _value._trackers
          : trackers // ignore: cast_nullable_to_non_nullable
              as List<TodayTrackerItem>,
    ));
  }
}

/// @nodoc

class _$TodayRoutineItemImpl implements _TodayRoutineItem {
  const _$TodayRoutineItemImpl(
      {required this.template, required final List<TodayTrackerItem> trackers})
      : _trackers = trackers;

  @override
  final RoutineTemplateRow template;
  final List<TodayTrackerItem> _trackers;
  @override
  List<TodayTrackerItem> get trackers {
    if (_trackers is EqualUnmodifiableListView) return _trackers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_trackers);
  }

  @override
  String toString() {
    return 'TodayRoutineItem(template: $template, trackers: $trackers)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TodayRoutineItemImpl &&
            const DeepCollectionEquality().equals(other.template, template) &&
            const DeepCollectionEquality().equals(other._trackers, _trackers));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(template),
      const DeepCollectionEquality().hash(_trackers));

  /// Create a copy of TodayRoutineItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TodayRoutineItemImplCopyWith<_$TodayRoutineItemImpl> get copyWith =>
      __$$TodayRoutineItemImplCopyWithImpl<_$TodayRoutineItemImpl>(
          this, _$identity);
}

abstract class _TodayRoutineItem implements TodayRoutineItem {
  const factory _TodayRoutineItem(
      {required final RoutineTemplateRow template,
      required final List<TodayTrackerItem> trackers}) = _$TodayRoutineItemImpl;

  @override
  RoutineTemplateRow get template;
  @override
  List<TodayTrackerItem> get trackers;

  /// Create a copy of TodayRoutineItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TodayRoutineItemImplCopyWith<_$TodayRoutineItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$TodayTrackerItem {
  TrackerDefinitionRow get definition => throw _privateConstructorUsedError;
  double? get targetValue => throw _privateConstructorUsedError;

  /// Create a copy of TodayTrackerItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TodayTrackerItemCopyWith<TodayTrackerItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TodayTrackerItemCopyWith<$Res> {
  factory $TodayTrackerItemCopyWith(
          TodayTrackerItem value, $Res Function(TodayTrackerItem) then) =
      _$TodayTrackerItemCopyWithImpl<$Res, TodayTrackerItem>;
  @useResult
  $Res call({TrackerDefinitionRow definition, double? targetValue});
}

/// @nodoc
class _$TodayTrackerItemCopyWithImpl<$Res, $Val extends TodayTrackerItem>
    implements $TodayTrackerItemCopyWith<$Res> {
  _$TodayTrackerItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TodayTrackerItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? definition = freezed,
    Object? targetValue = freezed,
  }) {
    return _then(_value.copyWith(
      definition: freezed == definition
          ? _value.definition
          : definition // ignore: cast_nullable_to_non_nullable
              as TrackerDefinitionRow,
      targetValue: freezed == targetValue
          ? _value.targetValue
          : targetValue // ignore: cast_nullable_to_non_nullable
              as double?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TodayTrackerItemImplCopyWith<$Res>
    implements $TodayTrackerItemCopyWith<$Res> {
  factory _$$TodayTrackerItemImplCopyWith(_$TodayTrackerItemImpl value,
          $Res Function(_$TodayTrackerItemImpl) then) =
      __$$TodayTrackerItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({TrackerDefinitionRow definition, double? targetValue});
}

/// @nodoc
class __$$TodayTrackerItemImplCopyWithImpl<$Res>
    extends _$TodayTrackerItemCopyWithImpl<$Res, _$TodayTrackerItemImpl>
    implements _$$TodayTrackerItemImplCopyWith<$Res> {
  __$$TodayTrackerItemImplCopyWithImpl(_$TodayTrackerItemImpl _value,
      $Res Function(_$TodayTrackerItemImpl) _then)
      : super(_value, _then);

  /// Create a copy of TodayTrackerItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? definition = freezed,
    Object? targetValue = freezed,
  }) {
    return _then(_$TodayTrackerItemImpl(
      definition: freezed == definition
          ? _value.definition
          : definition // ignore: cast_nullable_to_non_nullable
              as TrackerDefinitionRow,
      targetValue: freezed == targetValue
          ? _value.targetValue
          : targetValue // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// @nodoc

class _$TodayTrackerItemImpl implements _TodayTrackerItem {
  const _$TodayTrackerItemImpl({required this.definition, this.targetValue});

  @override
  final TrackerDefinitionRow definition;
  @override
  final double? targetValue;

  @override
  String toString() {
    return 'TodayTrackerItem(definition: $definition, targetValue: $targetValue)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TodayTrackerItemImpl &&
            const DeepCollectionEquality()
                .equals(other.definition, definition) &&
            (identical(other.targetValue, targetValue) ||
                other.targetValue == targetValue));
  }

  @override
  int get hashCode => Object.hash(runtimeType,
      const DeepCollectionEquality().hash(definition), targetValue);

  /// Create a copy of TodayTrackerItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TodayTrackerItemImplCopyWith<_$TodayTrackerItemImpl> get copyWith =>
      __$$TodayTrackerItemImplCopyWithImpl<_$TodayTrackerItemImpl>(
          this, _$identity);
}

abstract class _TodayTrackerItem implements TodayTrackerItem {
  const factory _TodayTrackerItem(
      {required final TrackerDefinitionRow definition,
      final double? targetValue}) = _$TodayTrackerItemImpl;

  @override
  TrackerDefinitionRow get definition;
  @override
  double? get targetValue;

  /// Create a copy of TodayTrackerItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TodayTrackerItemImplCopyWith<_$TodayTrackerItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$TodayModuleSection {
  AppModule get module => throw _privateConstructorUsedError;
  List<TodayRoutineItem> get routines => throw _privateConstructorUsedError;

  /// Create a copy of TodayModuleSection
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TodayModuleSectionCopyWith<TodayModuleSection> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TodayModuleSectionCopyWith<$Res> {
  factory $TodayModuleSectionCopyWith(
          TodayModuleSection value, $Res Function(TodayModuleSection) then) =
      _$TodayModuleSectionCopyWithImpl<$Res, TodayModuleSection>;
  @useResult
  $Res call({AppModule module, List<TodayRoutineItem> routines});
}

/// @nodoc
class _$TodayModuleSectionCopyWithImpl<$Res, $Val extends TodayModuleSection>
    implements $TodayModuleSectionCopyWith<$Res> {
  _$TodayModuleSectionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TodayModuleSection
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? module = null,
    Object? routines = null,
  }) {
    return _then(_value.copyWith(
      module: null == module
          ? _value.module
          : module // ignore: cast_nullable_to_non_nullable
              as AppModule,
      routines: null == routines
          ? _value.routines
          : routines // ignore: cast_nullable_to_non_nullable
              as List<TodayRoutineItem>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TodayModuleSectionImplCopyWith<$Res>
    implements $TodayModuleSectionCopyWith<$Res> {
  factory _$$TodayModuleSectionImplCopyWith(_$TodayModuleSectionImpl value,
          $Res Function(_$TodayModuleSectionImpl) then) =
      __$$TodayModuleSectionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({AppModule module, List<TodayRoutineItem> routines});
}

/// @nodoc
class __$$TodayModuleSectionImplCopyWithImpl<$Res>
    extends _$TodayModuleSectionCopyWithImpl<$Res, _$TodayModuleSectionImpl>
    implements _$$TodayModuleSectionImplCopyWith<$Res> {
  __$$TodayModuleSectionImplCopyWithImpl(_$TodayModuleSectionImpl _value,
      $Res Function(_$TodayModuleSectionImpl) _then)
      : super(_value, _then);

  /// Create a copy of TodayModuleSection
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? module = null,
    Object? routines = null,
  }) {
    return _then(_$TodayModuleSectionImpl(
      module: null == module
          ? _value.module
          : module // ignore: cast_nullable_to_non_nullable
              as AppModule,
      routines: null == routines
          ? _value._routines
          : routines // ignore: cast_nullable_to_non_nullable
              as List<TodayRoutineItem>,
    ));
  }
}

/// @nodoc

class _$TodayModuleSectionImpl implements _TodayModuleSection {
  const _$TodayModuleSectionImpl(
      {required this.module, required final List<TodayRoutineItem> routines})
      : _routines = routines;

  @override
  final AppModule module;
  final List<TodayRoutineItem> _routines;
  @override
  List<TodayRoutineItem> get routines {
    if (_routines is EqualUnmodifiableListView) return _routines;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_routines);
  }

  @override
  String toString() {
    return 'TodayModuleSection(module: $module, routines: $routines)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TodayModuleSectionImpl &&
            (identical(other.module, module) || other.module == module) &&
            const DeepCollectionEquality().equals(other._routines, _routines));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, module, const DeepCollectionEquality().hash(_routines));

  /// Create a copy of TodayModuleSection
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TodayModuleSectionImplCopyWith<_$TodayModuleSectionImpl> get copyWith =>
      __$$TodayModuleSectionImplCopyWithImpl<_$TodayModuleSectionImpl>(
          this, _$identity);
}

abstract class _TodayModuleSection implements TodayModuleSection {
  const factory _TodayModuleSection(
          {required final AppModule module,
          required final List<TodayRoutineItem> routines}) =
      _$TodayModuleSectionImpl;

  @override
  AppModule get module;
  @override
  List<TodayRoutineItem> get routines;

  /// Create a copy of TodayModuleSection
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TodayModuleSectionImplCopyWith<_$TodayModuleSectionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
