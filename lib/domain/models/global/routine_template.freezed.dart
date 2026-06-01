// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'routine_template.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RoutineTemplate {
  String get id;
  AppModule get module;
  String get title;
  String? get iconKey;
  String? get themeKey;

  /// Create a copy of RoutineTemplate
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RoutineTemplateCopyWith<RoutineTemplate> get copyWith =>
      _$RoutineTemplateCopyWithImpl<RoutineTemplate>(
          this as RoutineTemplate, _$identity);

  /// Serializes this RoutineTemplate to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RoutineTemplate &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.module, module) || other.module == module) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.iconKey, iconKey) || other.iconKey == iconKey) &&
            (identical(other.themeKey, themeKey) ||
                other.themeKey == themeKey));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, module, title, iconKey, themeKey);

  @override
  String toString() {
    return 'RoutineTemplate(id: $id, module: $module, title: $title, iconKey: $iconKey, themeKey: $themeKey)';
  }
}

/// @nodoc
abstract mixin class $RoutineTemplateCopyWith<$Res> {
  factory $RoutineTemplateCopyWith(
          RoutineTemplate value, $Res Function(RoutineTemplate) _then) =
      _$RoutineTemplateCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      AppModule module,
      String title,
      String? iconKey,
      String? themeKey});
}

/// @nodoc
class _$RoutineTemplateCopyWithImpl<$Res>
    implements $RoutineTemplateCopyWith<$Res> {
  _$RoutineTemplateCopyWithImpl(this._self, this._then);

  final RoutineTemplate _self;
  final $Res Function(RoutineTemplate) _then;

  /// Create a copy of RoutineTemplate
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? module = null,
    Object? title = null,
    Object? iconKey = freezed,
    Object? themeKey = freezed,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      module: null == module
          ? _self.module
          : module // ignore: cast_nullable_to_non_nullable
              as AppModule,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      iconKey: freezed == iconKey
          ? _self.iconKey
          : iconKey // ignore: cast_nullable_to_non_nullable
              as String?,
      themeKey: freezed == themeKey
          ? _self.themeKey
          : themeKey // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [RoutineTemplate].
extension RoutineTemplatePatterns on RoutineTemplate {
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
    TResult Function(_RoutineTemplate value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RoutineTemplate() when $default != null:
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
    TResult Function(_RoutineTemplate value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RoutineTemplate():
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
    TResult? Function(_RoutineTemplate value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RoutineTemplate() when $default != null:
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
    TResult Function(String id, AppModule module, String title, String? iconKey,
            String? themeKey)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RoutineTemplate() when $default != null:
        return $default(
            _that.id, _that.module, _that.title, _that.iconKey, _that.themeKey);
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
    TResult Function(String id, AppModule module, String title, String? iconKey,
            String? themeKey)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RoutineTemplate():
        return $default(
            _that.id, _that.module, _that.title, _that.iconKey, _that.themeKey);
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
    TResult? Function(String id, AppModule module, String title,
            String? iconKey, String? themeKey)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RoutineTemplate() when $default != null:
        return $default(
            _that.id, _that.module, _that.title, _that.iconKey, _that.themeKey);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _RoutineTemplate implements RoutineTemplate {
  const _RoutineTemplate(
      {required this.id,
      required this.module,
      required this.title,
      this.iconKey,
      this.themeKey});
  factory _RoutineTemplate.fromJson(Map<String, dynamic> json) =>
      _$RoutineTemplateFromJson(json);

  @override
  final String id;
  @override
  final AppModule module;
  @override
  final String title;
  @override
  final String? iconKey;
  @override
  final String? themeKey;

  /// Create a copy of RoutineTemplate
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RoutineTemplateCopyWith<_RoutineTemplate> get copyWith =>
      __$RoutineTemplateCopyWithImpl<_RoutineTemplate>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$RoutineTemplateToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RoutineTemplate &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.module, module) || other.module == module) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.iconKey, iconKey) || other.iconKey == iconKey) &&
            (identical(other.themeKey, themeKey) ||
                other.themeKey == themeKey));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, module, title, iconKey, themeKey);

  @override
  String toString() {
    return 'RoutineTemplate(id: $id, module: $module, title: $title, iconKey: $iconKey, themeKey: $themeKey)';
  }
}

/// @nodoc
abstract mixin class _$RoutineTemplateCopyWith<$Res>
    implements $RoutineTemplateCopyWith<$Res> {
  factory _$RoutineTemplateCopyWith(
          _RoutineTemplate value, $Res Function(_RoutineTemplate) _then) =
      __$RoutineTemplateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      AppModule module,
      String title,
      String? iconKey,
      String? themeKey});
}

/// @nodoc
class __$RoutineTemplateCopyWithImpl<$Res>
    implements _$RoutineTemplateCopyWith<$Res> {
  __$RoutineTemplateCopyWithImpl(this._self, this._then);

  final _RoutineTemplate _self;
  final $Res Function(_RoutineTemplate) _then;

  /// Create a copy of RoutineTemplate
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? module = null,
    Object? title = null,
    Object? iconKey = freezed,
    Object? themeKey = freezed,
  }) {
    return _then(_RoutineTemplate(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      module: null == module
          ? _self.module
          : module // ignore: cast_nullable_to_non_nullable
              as AppModule,
      title: null == title
          ? _self.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      iconKey: freezed == iconKey
          ? _self.iconKey
          : iconKey // ignore: cast_nullable_to_non_nullable
              as String?,
      themeKey: freezed == themeKey
          ? _self.themeKey
          : themeKey // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
