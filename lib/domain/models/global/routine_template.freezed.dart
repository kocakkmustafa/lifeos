// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'routine_template.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

RoutineTemplate _$RoutineTemplateFromJson(Map<String, dynamic> json) {
  return _RoutineTemplate.fromJson(json);
}

/// @nodoc
mixin _$RoutineTemplate {
  String get id => throw _privateConstructorUsedError;
  AppModule get module => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get iconKey => throw _privateConstructorUsedError;
  String? get themeKey => throw _privateConstructorUsedError;

  /// Serializes this RoutineTemplate to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RoutineTemplate
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RoutineTemplateCopyWith<RoutineTemplate> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RoutineTemplateCopyWith<$Res> {
  factory $RoutineTemplateCopyWith(
          RoutineTemplate value, $Res Function(RoutineTemplate) then) =
      _$RoutineTemplateCopyWithImpl<$Res, RoutineTemplate>;
  @useResult
  $Res call(
      {String id,
      AppModule module,
      String title,
      String? iconKey,
      String? themeKey});
}

/// @nodoc
class _$RoutineTemplateCopyWithImpl<$Res, $Val extends RoutineTemplate>
    implements $RoutineTemplateCopyWith<$Res> {
  _$RoutineTemplateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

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
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      module: null == module
          ? _value.module
          : module // ignore: cast_nullable_to_non_nullable
              as AppModule,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      iconKey: freezed == iconKey
          ? _value.iconKey
          : iconKey // ignore: cast_nullable_to_non_nullable
              as String?,
      themeKey: freezed == themeKey
          ? _value.themeKey
          : themeKey // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RoutineTemplateImplCopyWith<$Res>
    implements $RoutineTemplateCopyWith<$Res> {
  factory _$$RoutineTemplateImplCopyWith(_$RoutineTemplateImpl value,
          $Res Function(_$RoutineTemplateImpl) then) =
      __$$RoutineTemplateImplCopyWithImpl<$Res>;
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
class __$$RoutineTemplateImplCopyWithImpl<$Res>
    extends _$RoutineTemplateCopyWithImpl<$Res, _$RoutineTemplateImpl>
    implements _$$RoutineTemplateImplCopyWith<$Res> {
  __$$RoutineTemplateImplCopyWithImpl(
      _$RoutineTemplateImpl _value, $Res Function(_$RoutineTemplateImpl) _then)
      : super(_value, _then);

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
    return _then(_$RoutineTemplateImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      module: null == module
          ? _value.module
          : module // ignore: cast_nullable_to_non_nullable
              as AppModule,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      iconKey: freezed == iconKey
          ? _value.iconKey
          : iconKey // ignore: cast_nullable_to_non_nullable
              as String?,
      themeKey: freezed == themeKey
          ? _value.themeKey
          : themeKey // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RoutineTemplateImpl implements _RoutineTemplate {
  const _$RoutineTemplateImpl(
      {required this.id,
      required this.module,
      required this.title,
      this.iconKey,
      this.themeKey});

  factory _$RoutineTemplateImpl.fromJson(Map<String, dynamic> json) =>
      _$$RoutineTemplateImplFromJson(json);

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

  @override
  String toString() {
    return 'RoutineTemplate(id: $id, module: $module, title: $title, iconKey: $iconKey, themeKey: $themeKey)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RoutineTemplateImpl &&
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

  /// Create a copy of RoutineTemplate
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RoutineTemplateImplCopyWith<_$RoutineTemplateImpl> get copyWith =>
      __$$RoutineTemplateImplCopyWithImpl<_$RoutineTemplateImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RoutineTemplateImplToJson(
      this,
    );
  }
}

abstract class _RoutineTemplate implements RoutineTemplate {
  const factory _RoutineTemplate(
      {required final String id,
      required final AppModule module,
      required final String title,
      final String? iconKey,
      final String? themeKey}) = _$RoutineTemplateImpl;

  factory _RoutineTemplate.fromJson(Map<String, dynamic> json) =
      _$RoutineTemplateImpl.fromJson;

  @override
  String get id;
  @override
  AppModule get module;
  @override
  String get title;
  @override
  String? get iconKey;
  @override
  String? get themeKey;

  /// Create a copy of RoutineTemplate
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RoutineTemplateImplCopyWith<_$RoutineTemplateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
