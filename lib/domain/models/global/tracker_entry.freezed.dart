// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tracker_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TrackerEntry {
  String get id;
  DateTime get entryAt;
  AppModule get module;
  String get trackerKey;
  double? get valueNum;
  int? get valueInt;
  bool? get valueBool;
  String? get valueText;
  String get source;
  String? get note;

  /// Create a copy of TrackerEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TrackerEntryCopyWith<TrackerEntry> get copyWith =>
      _$TrackerEntryCopyWithImpl<TrackerEntry>(
          this as TrackerEntry, _$identity);

  /// Serializes this TrackerEntry to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TrackerEntry &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.entryAt, entryAt) || other.entryAt == entryAt) &&
            (identical(other.module, module) || other.module == module) &&
            (identical(other.trackerKey, trackerKey) ||
                other.trackerKey == trackerKey) &&
            (identical(other.valueNum, valueNum) ||
                other.valueNum == valueNum) &&
            (identical(other.valueInt, valueInt) ||
                other.valueInt == valueInt) &&
            (identical(other.valueBool, valueBool) ||
                other.valueBool == valueBool) &&
            (identical(other.valueText, valueText) ||
                other.valueText == valueText) &&
            (identical(other.source, source) || other.source == source) &&
            (identical(other.note, note) || other.note == note));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, entryAt, module, trackerKey,
      valueNum, valueInt, valueBool, valueText, source, note);

  @override
  String toString() {
    return 'TrackerEntry(id: $id, entryAt: $entryAt, module: $module, trackerKey: $trackerKey, valueNum: $valueNum, valueInt: $valueInt, valueBool: $valueBool, valueText: $valueText, source: $source, note: $note)';
  }
}

/// @nodoc
abstract mixin class $TrackerEntryCopyWith<$Res> {
  factory $TrackerEntryCopyWith(
          TrackerEntry value, $Res Function(TrackerEntry) _then) =
      _$TrackerEntryCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      DateTime entryAt,
      AppModule module,
      String trackerKey,
      double? valueNum,
      int? valueInt,
      bool? valueBool,
      String? valueText,
      String source,
      String? note});
}

/// @nodoc
class _$TrackerEntryCopyWithImpl<$Res> implements $TrackerEntryCopyWith<$Res> {
  _$TrackerEntryCopyWithImpl(this._self, this._then);

  final TrackerEntry _self;
  final $Res Function(TrackerEntry) _then;

  /// Create a copy of TrackerEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? entryAt = null,
    Object? module = null,
    Object? trackerKey = null,
    Object? valueNum = freezed,
    Object? valueInt = freezed,
    Object? valueBool = freezed,
    Object? valueText = freezed,
    Object? source = null,
    Object? note = freezed,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      entryAt: null == entryAt
          ? _self.entryAt
          : entryAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      module: null == module
          ? _self.module
          : module // ignore: cast_nullable_to_non_nullable
              as AppModule,
      trackerKey: null == trackerKey
          ? _self.trackerKey
          : trackerKey // ignore: cast_nullable_to_non_nullable
              as String,
      valueNum: freezed == valueNum
          ? _self.valueNum
          : valueNum // ignore: cast_nullable_to_non_nullable
              as double?,
      valueInt: freezed == valueInt
          ? _self.valueInt
          : valueInt // ignore: cast_nullable_to_non_nullable
              as int?,
      valueBool: freezed == valueBool
          ? _self.valueBool
          : valueBool // ignore: cast_nullable_to_non_nullable
              as bool?,
      valueText: freezed == valueText
          ? _self.valueText
          : valueText // ignore: cast_nullable_to_non_nullable
              as String?,
      source: null == source
          ? _self.source
          : source // ignore: cast_nullable_to_non_nullable
              as String,
      note: freezed == note
          ? _self.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [TrackerEntry].
extension TrackerEntryPatterns on TrackerEntry {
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
    TResult Function(_TrackerEntry value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrackerEntry() when $default != null:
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
    TResult Function(_TrackerEntry value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrackerEntry():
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
    TResult? Function(_TrackerEntry value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrackerEntry() when $default != null:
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
            String id,
            DateTime entryAt,
            AppModule module,
            String trackerKey,
            double? valueNum,
            int? valueInt,
            bool? valueBool,
            String? valueText,
            String source,
            String? note)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TrackerEntry() when $default != null:
        return $default(
            _that.id,
            _that.entryAt,
            _that.module,
            _that.trackerKey,
            _that.valueNum,
            _that.valueInt,
            _that.valueBool,
            _that.valueText,
            _that.source,
            _that.note);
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
            String id,
            DateTime entryAt,
            AppModule module,
            String trackerKey,
            double? valueNum,
            int? valueInt,
            bool? valueBool,
            String? valueText,
            String source,
            String? note)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrackerEntry():
        return $default(
            _that.id,
            _that.entryAt,
            _that.module,
            _that.trackerKey,
            _that.valueNum,
            _that.valueInt,
            _that.valueBool,
            _that.valueText,
            _that.source,
            _that.note);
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
            String id,
            DateTime entryAt,
            AppModule module,
            String trackerKey,
            double? valueNum,
            int? valueInt,
            bool? valueBool,
            String? valueText,
            String source,
            String? note)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TrackerEntry() when $default != null:
        return $default(
            _that.id,
            _that.entryAt,
            _that.module,
            _that.trackerKey,
            _that.valueNum,
            _that.valueInt,
            _that.valueBool,
            _that.valueText,
            _that.source,
            _that.note);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TrackerEntry implements TrackerEntry {
  const _TrackerEntry(
      {required this.id,
      required this.entryAt,
      required this.module,
      required this.trackerKey,
      this.valueNum,
      this.valueInt,
      this.valueBool,
      this.valueText,
      this.source = 'manual',
      this.note});
  factory _TrackerEntry.fromJson(Map<String, dynamic> json) =>
      _$TrackerEntryFromJson(json);

  @override
  final String id;
  @override
  final DateTime entryAt;
  @override
  final AppModule module;
  @override
  final String trackerKey;
  @override
  final double? valueNum;
  @override
  final int? valueInt;
  @override
  final bool? valueBool;
  @override
  final String? valueText;
  @override
  @JsonKey()
  final String source;
  @override
  final String? note;

  /// Create a copy of TrackerEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TrackerEntryCopyWith<_TrackerEntry> get copyWith =>
      __$TrackerEntryCopyWithImpl<_TrackerEntry>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TrackerEntryToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TrackerEntry &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.entryAt, entryAt) || other.entryAt == entryAt) &&
            (identical(other.module, module) || other.module == module) &&
            (identical(other.trackerKey, trackerKey) ||
                other.trackerKey == trackerKey) &&
            (identical(other.valueNum, valueNum) ||
                other.valueNum == valueNum) &&
            (identical(other.valueInt, valueInt) ||
                other.valueInt == valueInt) &&
            (identical(other.valueBool, valueBool) ||
                other.valueBool == valueBool) &&
            (identical(other.valueText, valueText) ||
                other.valueText == valueText) &&
            (identical(other.source, source) || other.source == source) &&
            (identical(other.note, note) || other.note == note));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, entryAt, module, trackerKey,
      valueNum, valueInt, valueBool, valueText, source, note);

  @override
  String toString() {
    return 'TrackerEntry(id: $id, entryAt: $entryAt, module: $module, trackerKey: $trackerKey, valueNum: $valueNum, valueInt: $valueInt, valueBool: $valueBool, valueText: $valueText, source: $source, note: $note)';
  }
}

/// @nodoc
abstract mixin class _$TrackerEntryCopyWith<$Res>
    implements $TrackerEntryCopyWith<$Res> {
  factory _$TrackerEntryCopyWith(
          _TrackerEntry value, $Res Function(_TrackerEntry) _then) =
      __$TrackerEntryCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      DateTime entryAt,
      AppModule module,
      String trackerKey,
      double? valueNum,
      int? valueInt,
      bool? valueBool,
      String? valueText,
      String source,
      String? note});
}

/// @nodoc
class __$TrackerEntryCopyWithImpl<$Res>
    implements _$TrackerEntryCopyWith<$Res> {
  __$TrackerEntryCopyWithImpl(this._self, this._then);

  final _TrackerEntry _self;
  final $Res Function(_TrackerEntry) _then;

  /// Create a copy of TrackerEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? entryAt = null,
    Object? module = null,
    Object? trackerKey = null,
    Object? valueNum = freezed,
    Object? valueInt = freezed,
    Object? valueBool = freezed,
    Object? valueText = freezed,
    Object? source = null,
    Object? note = freezed,
  }) {
    return _then(_TrackerEntry(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      entryAt: null == entryAt
          ? _self.entryAt
          : entryAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      module: null == module
          ? _self.module
          : module // ignore: cast_nullable_to_non_nullable
              as AppModule,
      trackerKey: null == trackerKey
          ? _self.trackerKey
          : trackerKey // ignore: cast_nullable_to_non_nullable
              as String,
      valueNum: freezed == valueNum
          ? _self.valueNum
          : valueNum // ignore: cast_nullable_to_non_nullable
              as double?,
      valueInt: freezed == valueInt
          ? _self.valueInt
          : valueInt // ignore: cast_nullable_to_non_nullable
              as int?,
      valueBool: freezed == valueBool
          ? _self.valueBool
          : valueBool // ignore: cast_nullable_to_non_nullable
              as bool?,
      valueText: freezed == valueText
          ? _self.valueText
          : valueText // ignore: cast_nullable_to_non_nullable
              as String?,
      source: null == source
          ? _self.source
          : source // ignore: cast_nullable_to_non_nullable
              as String,
      note: freezed == note
          ? _self.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
