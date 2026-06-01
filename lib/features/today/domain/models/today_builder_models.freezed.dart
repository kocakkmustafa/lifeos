// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'today_builder_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TodayRoutineItem {
  RoutineTemplateRow get template;
  List<TodayTrackerItem> get trackers;

  /// Create a copy of TodayRoutineItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TodayRoutineItemCopyWith<TodayRoutineItem> get copyWith =>
      _$TodayRoutineItemCopyWithImpl<TodayRoutineItem>(
          this as TodayRoutineItem, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TodayRoutineItem &&
            const DeepCollectionEquality().equals(other.template, template) &&
            const DeepCollectionEquality().equals(other.trackers, trackers));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(template),
      const DeepCollectionEquality().hash(trackers));

  @override
  String toString() {
    return 'TodayRoutineItem(template: $template, trackers: $trackers)';
  }
}

/// @nodoc
abstract mixin class $TodayRoutineItemCopyWith<$Res> {
  factory $TodayRoutineItemCopyWith(
          TodayRoutineItem value, $Res Function(TodayRoutineItem) _then) =
      _$TodayRoutineItemCopyWithImpl;
  @useResult
  $Res call({RoutineTemplateRow template, List<TodayTrackerItem> trackers});
}

/// @nodoc
class _$TodayRoutineItemCopyWithImpl<$Res>
    implements $TodayRoutineItemCopyWith<$Res> {
  _$TodayRoutineItemCopyWithImpl(this._self, this._then);

  final TodayRoutineItem _self;
  final $Res Function(TodayRoutineItem) _then;

  /// Create a copy of TodayRoutineItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? template = freezed,
    Object? trackers = null,
  }) {
    return _then(_self.copyWith(
      template: freezed == template
          ? _self.template
          : template // ignore: cast_nullable_to_non_nullable
              as RoutineTemplateRow,
      trackers: null == trackers
          ? _self.trackers
          : trackers // ignore: cast_nullable_to_non_nullable
              as List<TodayTrackerItem>,
    ));
  }
}

/// Adds pattern-matching-related methods to [TodayRoutineItem].
extension TodayRoutineItemPatterns on TodayRoutineItem {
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
    TResult Function(_TodayRoutineItem value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TodayRoutineItem() when $default != null:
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
    TResult Function(_TodayRoutineItem value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TodayRoutineItem():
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
    TResult? Function(_TodayRoutineItem value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TodayRoutineItem() when $default != null:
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
            RoutineTemplateRow template, List<TodayTrackerItem> trackers)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TodayRoutineItem() when $default != null:
        return $default(_that.template, _that.trackers);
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
            RoutineTemplateRow template, List<TodayTrackerItem> trackers)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TodayRoutineItem():
        return $default(_that.template, _that.trackers);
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
            RoutineTemplateRow template, List<TodayTrackerItem> trackers)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TodayRoutineItem() when $default != null:
        return $default(_that.template, _that.trackers);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _TodayRoutineItem implements TodayRoutineItem {
  const _TodayRoutineItem(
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

  /// Create a copy of TodayRoutineItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TodayRoutineItemCopyWith<_TodayRoutineItem> get copyWith =>
      __$TodayRoutineItemCopyWithImpl<_TodayRoutineItem>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TodayRoutineItem &&
            const DeepCollectionEquality().equals(other.template, template) &&
            const DeepCollectionEquality().equals(other._trackers, _trackers));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(template),
      const DeepCollectionEquality().hash(_trackers));

  @override
  String toString() {
    return 'TodayRoutineItem(template: $template, trackers: $trackers)';
  }
}

/// @nodoc
abstract mixin class _$TodayRoutineItemCopyWith<$Res>
    implements $TodayRoutineItemCopyWith<$Res> {
  factory _$TodayRoutineItemCopyWith(
          _TodayRoutineItem value, $Res Function(_TodayRoutineItem) _then) =
      __$TodayRoutineItemCopyWithImpl;
  @override
  @useResult
  $Res call({RoutineTemplateRow template, List<TodayTrackerItem> trackers});
}

/// @nodoc
class __$TodayRoutineItemCopyWithImpl<$Res>
    implements _$TodayRoutineItemCopyWith<$Res> {
  __$TodayRoutineItemCopyWithImpl(this._self, this._then);

  final _TodayRoutineItem _self;
  final $Res Function(_TodayRoutineItem) _then;

  /// Create a copy of TodayRoutineItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? template = freezed,
    Object? trackers = null,
  }) {
    return _then(_TodayRoutineItem(
      template: freezed == template
          ? _self.template
          : template // ignore: cast_nullable_to_non_nullable
              as RoutineTemplateRow,
      trackers: null == trackers
          ? _self._trackers
          : trackers // ignore: cast_nullable_to_non_nullable
              as List<TodayTrackerItem>,
    ));
  }
}

/// @nodoc
mixin _$TodayTrackerItem {
  TrackerDefinitionRow get definition;
  double? get targetValue;

  /// Create a copy of TodayTrackerItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TodayTrackerItemCopyWith<TodayTrackerItem> get copyWith =>
      _$TodayTrackerItemCopyWithImpl<TodayTrackerItem>(
          this as TodayTrackerItem, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TodayTrackerItem &&
            const DeepCollectionEquality()
                .equals(other.definition, definition) &&
            (identical(other.targetValue, targetValue) ||
                other.targetValue == targetValue));
  }

  @override
  int get hashCode => Object.hash(runtimeType,
      const DeepCollectionEquality().hash(definition), targetValue);

  @override
  String toString() {
    return 'TodayTrackerItem(definition: $definition, targetValue: $targetValue)';
  }
}

/// @nodoc
abstract mixin class $TodayTrackerItemCopyWith<$Res> {
  factory $TodayTrackerItemCopyWith(
          TodayTrackerItem value, $Res Function(TodayTrackerItem) _then) =
      _$TodayTrackerItemCopyWithImpl;
  @useResult
  $Res call({TrackerDefinitionRow definition, double? targetValue});
}

/// @nodoc
class _$TodayTrackerItemCopyWithImpl<$Res>
    implements $TodayTrackerItemCopyWith<$Res> {
  _$TodayTrackerItemCopyWithImpl(this._self, this._then);

  final TodayTrackerItem _self;
  final $Res Function(TodayTrackerItem) _then;

  /// Create a copy of TodayTrackerItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? definition = freezed,
    Object? targetValue = freezed,
  }) {
    return _then(_self.copyWith(
      definition: freezed == definition
          ? _self.definition
          : definition // ignore: cast_nullable_to_non_nullable
              as TrackerDefinitionRow,
      targetValue: freezed == targetValue
          ? _self.targetValue
          : targetValue // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// Adds pattern-matching-related methods to [TodayTrackerItem].
extension TodayTrackerItemPatterns on TodayTrackerItem {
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
    TResult Function(_TodayTrackerItem value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TodayTrackerItem() when $default != null:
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
    TResult Function(_TodayTrackerItem value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TodayTrackerItem():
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
    TResult? Function(_TodayTrackerItem value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TodayTrackerItem() when $default != null:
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
    TResult Function(TrackerDefinitionRow definition, double? targetValue)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TodayTrackerItem() when $default != null:
        return $default(_that.definition, _that.targetValue);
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
    TResult Function(TrackerDefinitionRow definition, double? targetValue)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TodayTrackerItem():
        return $default(_that.definition, _that.targetValue);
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
    TResult? Function(TrackerDefinitionRow definition, double? targetValue)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TodayTrackerItem() when $default != null:
        return $default(_that.definition, _that.targetValue);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _TodayTrackerItem implements TodayTrackerItem {
  const _TodayTrackerItem({required this.definition, this.targetValue});

  @override
  final TrackerDefinitionRow definition;
  @override
  final double? targetValue;

  /// Create a copy of TodayTrackerItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TodayTrackerItemCopyWith<_TodayTrackerItem> get copyWith =>
      __$TodayTrackerItemCopyWithImpl<_TodayTrackerItem>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TodayTrackerItem &&
            const DeepCollectionEquality()
                .equals(other.definition, definition) &&
            (identical(other.targetValue, targetValue) ||
                other.targetValue == targetValue));
  }

  @override
  int get hashCode => Object.hash(runtimeType,
      const DeepCollectionEquality().hash(definition), targetValue);

  @override
  String toString() {
    return 'TodayTrackerItem(definition: $definition, targetValue: $targetValue)';
  }
}

/// @nodoc
abstract mixin class _$TodayTrackerItemCopyWith<$Res>
    implements $TodayTrackerItemCopyWith<$Res> {
  factory _$TodayTrackerItemCopyWith(
          _TodayTrackerItem value, $Res Function(_TodayTrackerItem) _then) =
      __$TodayTrackerItemCopyWithImpl;
  @override
  @useResult
  $Res call({TrackerDefinitionRow definition, double? targetValue});
}

/// @nodoc
class __$TodayTrackerItemCopyWithImpl<$Res>
    implements _$TodayTrackerItemCopyWith<$Res> {
  __$TodayTrackerItemCopyWithImpl(this._self, this._then);

  final _TodayTrackerItem _self;
  final $Res Function(_TodayTrackerItem) _then;

  /// Create a copy of TodayTrackerItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? definition = freezed,
    Object? targetValue = freezed,
  }) {
    return _then(_TodayTrackerItem(
      definition: freezed == definition
          ? _self.definition
          : definition // ignore: cast_nullable_to_non_nullable
              as TrackerDefinitionRow,
      targetValue: freezed == targetValue
          ? _self.targetValue
          : targetValue // ignore: cast_nullable_to_non_nullable
              as double?,
    ));
  }
}

/// @nodoc
mixin _$TodayModuleSection {
  AppModule get module;
  List<TodayRoutineItem> get routines;

  /// Create a copy of TodayModuleSection
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TodayModuleSectionCopyWith<TodayModuleSection> get copyWith =>
      _$TodayModuleSectionCopyWithImpl<TodayModuleSection>(
          this as TodayModuleSection, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TodayModuleSection &&
            (identical(other.module, module) || other.module == module) &&
            const DeepCollectionEquality().equals(other.routines, routines));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, module, const DeepCollectionEquality().hash(routines));

  @override
  String toString() {
    return 'TodayModuleSection(module: $module, routines: $routines)';
  }
}

/// @nodoc
abstract mixin class $TodayModuleSectionCopyWith<$Res> {
  factory $TodayModuleSectionCopyWith(
          TodayModuleSection value, $Res Function(TodayModuleSection) _then) =
      _$TodayModuleSectionCopyWithImpl;
  @useResult
  $Res call({AppModule module, List<TodayRoutineItem> routines});
}

/// @nodoc
class _$TodayModuleSectionCopyWithImpl<$Res>
    implements $TodayModuleSectionCopyWith<$Res> {
  _$TodayModuleSectionCopyWithImpl(this._self, this._then);

  final TodayModuleSection _self;
  final $Res Function(TodayModuleSection) _then;

  /// Create a copy of TodayModuleSection
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? module = null,
    Object? routines = null,
  }) {
    return _then(_self.copyWith(
      module: null == module
          ? _self.module
          : module // ignore: cast_nullable_to_non_nullable
              as AppModule,
      routines: null == routines
          ? _self.routines
          : routines // ignore: cast_nullable_to_non_nullable
              as List<TodayRoutineItem>,
    ));
  }
}

/// Adds pattern-matching-related methods to [TodayModuleSection].
extension TodayModuleSectionPatterns on TodayModuleSection {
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
    TResult Function(_TodayModuleSection value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TodayModuleSection() when $default != null:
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
    TResult Function(_TodayModuleSection value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TodayModuleSection():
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
    TResult? Function(_TodayModuleSection value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TodayModuleSection() when $default != null:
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
    TResult Function(AppModule module, List<TodayRoutineItem> routines)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TodayModuleSection() when $default != null:
        return $default(_that.module, _that.routines);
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
    TResult Function(AppModule module, List<TodayRoutineItem> routines)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TodayModuleSection():
        return $default(_that.module, _that.routines);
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
    TResult? Function(AppModule module, List<TodayRoutineItem> routines)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TodayModuleSection() when $default != null:
        return $default(_that.module, _that.routines);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _TodayModuleSection implements TodayModuleSection {
  const _TodayModuleSection(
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

  /// Create a copy of TodayModuleSection
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TodayModuleSectionCopyWith<_TodayModuleSection> get copyWith =>
      __$TodayModuleSectionCopyWithImpl<_TodayModuleSection>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TodayModuleSection &&
            (identical(other.module, module) || other.module == module) &&
            const DeepCollectionEquality().equals(other._routines, _routines));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, module, const DeepCollectionEquality().hash(_routines));

  @override
  String toString() {
    return 'TodayModuleSection(module: $module, routines: $routines)';
  }
}

/// @nodoc
abstract mixin class _$TodayModuleSectionCopyWith<$Res>
    implements $TodayModuleSectionCopyWith<$Res> {
  factory _$TodayModuleSectionCopyWith(
          _TodayModuleSection value, $Res Function(_TodayModuleSection) _then) =
      __$TodayModuleSectionCopyWithImpl;
  @override
  @useResult
  $Res call({AppModule module, List<TodayRoutineItem> routines});
}

/// @nodoc
class __$TodayModuleSectionCopyWithImpl<$Res>
    implements _$TodayModuleSectionCopyWith<$Res> {
  __$TodayModuleSectionCopyWithImpl(this._self, this._then);

  final _TodayModuleSection _self;
  final $Res Function(_TodayModuleSection) _then;

  /// Create a copy of TodayModuleSection
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? module = null,
    Object? routines = null,
  }) {
    return _then(_TodayModuleSection(
      module: null == module
          ? _self.module
          : module // ignore: cast_nullable_to_non_nullable
              as AppModule,
      routines: null == routines
          ? _self._routines
          : routines // ignore: cast_nullable_to_non_nullable
              as List<TodayRoutineItem>,
    ));
  }
}

// dart format on
