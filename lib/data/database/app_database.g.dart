// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfileData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
      'age', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _genderMeta = const VerificationMeta('gender');
  @override
  late final GeneratedColumn<String> gender = GeneratedColumn<String>(
      'gender', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _heightCmMeta =
      const VerificationMeta('heightCm');
  @override
  late final GeneratedColumn<double> heightCm = GeneratedColumn<double>(
      'height_cm', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _weightKgMeta =
      const VerificationMeta('weightKg');
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
      'weight_kg', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        createdAt,
        updatedAt,
        deletedAt,
        name,
        age,
        gender,
        heightCm,
        weightKg
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(Insertable<UserProfileData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('age')) {
      context.handle(
          _ageMeta, age.isAcceptableOrUnknown(data['age']!, _ageMeta));
    } else if (isInserting) {
      context.missing(_ageMeta);
    }
    if (data.containsKey('gender')) {
      context.handle(_genderMeta,
          gender.isAcceptableOrUnknown(data['gender']!, _genderMeta));
    } else if (isInserting) {
      context.missing(_genderMeta);
    }
    if (data.containsKey('height_cm')) {
      context.handle(_heightCmMeta,
          heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta));
    } else if (isInserting) {
      context.missing(_heightCmMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(_weightKgMeta,
          weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta));
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfileData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfileData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      age: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}age'])!,
      gender: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}gender'])!,
      heightCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}height_cm'])!,
      weightKg: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}weight_kg'])!,
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }
}

class UserProfileData extends DataClass implements Insertable<UserProfileData> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String name;
  final int age;
  final String gender;
  final double heightCm;
  final double weightKg;
  const UserProfileData(
      {required this.id,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt,
      required this.name,
      required this.age,
      required this.gender,
      required this.heightCm,
      required this.weightKg});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['name'] = Variable<String>(name);
    map['age'] = Variable<int>(age);
    map['gender'] = Variable<String>(gender);
    map['height_cm'] = Variable<double>(heightCm);
    map['weight_kg'] = Variable<double>(weightKg);
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      name: Value(name),
      age: Value(age),
      gender: Value(gender),
      heightCm: Value(heightCm),
      weightKg: Value(weightKg),
    );
  }

  factory UserProfileData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfileData(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      age: serializer.fromJson<int>(json['age']),
      gender: serializer.fromJson<String>(json['gender']),
      heightCm: serializer.fromJson<double>(json['heightCm']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'age': serializer.toJson<int>(age),
      'gender': serializer.toJson<String>(gender),
      'heightCm': serializer.toJson<double>(heightCm),
      'weightKg': serializer.toJson<double>(weightKg),
    };
  }

  UserProfileData copyWith(
          {String? id,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent(),
          String? name,
          int? age,
          String? gender,
          double? heightCm,
          double? weightKg}) =>
      UserProfileData(
        id: id ?? this.id,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
        name: name ?? this.name,
        age: age ?? this.age,
        gender: gender ?? this.gender,
        heightCm: heightCm ?? this.heightCm,
        weightKg: weightKg ?? this.weightKg,
      );
  UserProfileData copyWithCompanion(UserProfilesCompanion data) {
    return UserProfileData(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      age: data.age.present ? data.age.value : this.age,
      gender: data.gender.present ? data.gender.value : this.gender,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileData(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('age: $age, ')
          ..write('gender: $gender, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, createdAt, updatedAt, deletedAt, name,
      age, gender, heightCm, weightKg);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfileData &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.age == this.age &&
          other.gender == this.gender &&
          other.heightCm == this.heightCm &&
          other.weightKg == this.weightKg);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfileData> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> name;
  final Value<int> age;
  final Value<String> gender;
  final Value<double> heightCm;
  final Value<double> weightKg;
  final Value<int> rowid;
  const UserProfilesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.age = const Value.absent(),
    this.gender = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    required String name,
    required int age,
    required String gender,
    required double heightCm,
    required double weightKg,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt),
        name = Value(name),
        age = Value(age),
        gender = Value(gender),
        heightCm = Value(heightCm),
        weightKg = Value(weightKg);
  static Insertable<UserProfileData> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? name,
    Expression<int>? age,
    Expression<String>? gender,
    Expression<double>? heightCm,
    Expression<double>? weightKg,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (age != null) 'age': age,
      if (gender != null) 'gender': gender,
      if (heightCm != null) 'height_cm': heightCm,
      if (weightKg != null) 'weight_kg': weightKg,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProfilesCompanion copyWith(
      {Value<String>? id,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<String>? name,
      Value<int>? age,
      Value<String>? gender,
      Value<double>? heightCm,
      Value<double>? weightKg,
      Value<int>? rowid}) {
    return UserProfilesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(gender.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('age: $age, ')
          ..write('gender: $gender, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _themeModeMeta =
      const VerificationMeta('themeMode');
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
      'theme_mode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('system'));
  static const VerificationMeta _reduceMotionMeta =
      const VerificationMeta('reduceMotion');
  @override
  late final GeneratedColumn<bool> reduceMotion = GeneratedColumn<bool>(
      'reduce_motion', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("reduce_motion" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
      'onboarding_completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("onboarding_completed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  @override
  List<GeneratedColumn> get $columns =>
      [themeMode, reduceMotion, onboardingCompleted, id];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(Insertable<AppSettingData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('theme_mode')) {
      context.handle(_themeModeMeta,
          themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta));
    }
    if (data.containsKey('reduce_motion')) {
      context.handle(
          _reduceMotionMeta,
          reduceMotion.isAcceptableOrUnknown(
              data['reduce_motion']!, _reduceMotionMeta));
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
          _onboardingCompletedMeta,
          onboardingCompleted.isAcceptableOrUnknown(
              data['onboarding_completed']!, _onboardingCompletedMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingData(
      themeMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}theme_mode'])!,
      reduceMotion: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}reduce_motion'])!,
      onboardingCompleted: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}onboarding_completed'])!,
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingData extends DataClass implements Insertable<AppSettingData> {
  final String themeMode;
  final bool reduceMotion;
  final bool onboardingCompleted;
  final int id;
  const AppSettingData(
      {required this.themeMode,
      required this.reduceMotion,
      required this.onboardingCompleted,
      required this.id});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['theme_mode'] = Variable<String>(themeMode);
    map['reduce_motion'] = Variable<bool>(reduceMotion);
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    map['id'] = Variable<int>(id);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      themeMode: Value(themeMode),
      reduceMotion: Value(reduceMotion),
      onboardingCompleted: Value(onboardingCompleted),
      id: Value(id),
    );
  }

  factory AppSettingData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingData(
      themeMode: serializer.fromJson<String>(json['themeMode']),
      reduceMotion: serializer.fromJson<bool>(json['reduceMotion']),
      onboardingCompleted:
          serializer.fromJson<bool>(json['onboardingCompleted']),
      id: serializer.fromJson<int>(json['id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'themeMode': serializer.toJson<String>(themeMode),
      'reduceMotion': serializer.toJson<bool>(reduceMotion),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'id': serializer.toJson<int>(id),
    };
  }

  AppSettingData copyWith(
          {String? themeMode,
          bool? reduceMotion,
          bool? onboardingCompleted,
          int? id}) =>
      AppSettingData(
        themeMode: themeMode ?? this.themeMode,
        reduceMotion: reduceMotion ?? this.reduceMotion,
        onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
        id: id ?? this.id,
      );
  AppSettingData copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingData(
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      reduceMotion: data.reduceMotion.present
          ? data.reduceMotion.value
          : this.reduceMotion,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      id: data.id.present ? data.id.value : this.id,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingData(')
          ..write('themeMode: $themeMode, ')
          ..write('reduceMotion: $reduceMotion, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('id: $id')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(themeMode, reduceMotion, onboardingCompleted, id);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingData &&
          other.themeMode == this.themeMode &&
          other.reduceMotion == this.reduceMotion &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.id == this.id);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingData> {
  final Value<String> themeMode;
  final Value<bool> reduceMotion;
  final Value<bool> onboardingCompleted;
  final Value<int> id;
  const AppSettingsCompanion({
    this.themeMode = const Value.absent(),
    this.reduceMotion = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.id = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.themeMode = const Value.absent(),
    this.reduceMotion = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.id = const Value.absent(),
  });
  static Insertable<AppSettingData> custom({
    Expression<String>? themeMode,
    Expression<bool>? reduceMotion,
    Expression<bool>? onboardingCompleted,
    Expression<int>? id,
  }) {
    return RawValuesInsertable({
      if (themeMode != null) 'theme_mode': themeMode,
      if (reduceMotion != null) 'reduce_motion': reduceMotion,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
      if (id != null) 'id': id,
    });
  }

  AppSettingsCompanion copyWith(
      {Value<String>? themeMode,
      Value<bool>? reduceMotion,
      Value<bool>? onboardingCompleted,
      Value<int>? id}) {
    return AppSettingsCompanion(
      themeMode: themeMode ?? this.themeMode,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      id: id ?? this.id,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (reduceMotion.present) {
      map['reduce_motion'] = Variable<bool>(reduceMotion.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('themeMode: $themeMode, ')
          ..write('reduceMotion: $reduceMotion, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('id: $id')
          ..write(')'))
        .toString();
  }
}

class $HealthProfilesTable extends HealthProfiles
    with TableInfo<$HealthProfilesTable, HealthProfileData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES user_profiles (id)'));
  static const VerificationMeta _bmrMeta = const VerificationMeta('bmr');
  @override
  late final GeneratedColumn<double> bmr = GeneratedColumn<double>(
      'bmr', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _tdeeMeta = const VerificationMeta('tdee');
  @override
  late final GeneratedColumn<double> tdee = GeneratedColumn<double>(
      'tdee', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _goalTypeMeta =
      const VerificationMeta('goalType');
  @override
  late final GeneratedColumn<String> goalType = GeneratedColumn<String>(
      'goal_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [userId, bmr, tdee, goalType, createdAt, updatedAt, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_profiles';
  @override
  VerificationContext validateIntegrity(Insertable<HealthProfileData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('bmr')) {
      context.handle(
          _bmrMeta, bmr.isAcceptableOrUnknown(data['bmr']!, _bmrMeta));
    } else if (isInserting) {
      context.missing(_bmrMeta);
    }
    if (data.containsKey('tdee')) {
      context.handle(
          _tdeeMeta, tdee.isAcceptableOrUnknown(data['tdee']!, _tdeeMeta));
    } else if (isInserting) {
      context.missing(_tdeeMeta);
    }
    if (data.containsKey('goal_type')) {
      context.handle(_goalTypeMeta,
          goalType.isAcceptableOrUnknown(data['goal_type']!, _goalTypeMeta));
    } else if (isInserting) {
      context.missing(_goalTypeMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  HealthProfileData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthProfileData(
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      bmr: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}bmr'])!,
      tdee: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}tdee'])!,
      goalType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal_type'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $HealthProfilesTable createAlias(String alias) {
    return $HealthProfilesTable(attachedDatabase, alias);
  }
}

class HealthProfileData extends DataClass
    implements Insertable<HealthProfileData> {
  final String userId;
  final double bmr;
  final double tdee;
  final String goalType;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const HealthProfileData(
      {required this.userId,
      required this.bmr,
      required this.tdee,
      required this.goalType,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['bmr'] = Variable<double>(bmr);
    map['tdee'] = Variable<double>(tdee);
    map['goal_type'] = Variable<String>(goalType);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  HealthProfilesCompanion toCompanion(bool nullToAbsent) {
    return HealthProfilesCompanion(
      userId: Value(userId),
      bmr: Value(bmr),
      tdee: Value(tdee),
      goalType: Value(goalType),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory HealthProfileData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthProfileData(
      userId: serializer.fromJson<String>(json['userId']),
      bmr: serializer.fromJson<double>(json['bmr']),
      tdee: serializer.fromJson<double>(json['tdee']),
      goalType: serializer.fromJson<String>(json['goalType']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'bmr': serializer.toJson<double>(bmr),
      'tdee': serializer.toJson<double>(tdee),
      'goalType': serializer.toJson<String>(goalType),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  HealthProfileData copyWith(
          {String? userId,
          double? bmr,
          double? tdee,
          String? goalType,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      HealthProfileData(
        userId: userId ?? this.userId,
        bmr: bmr ?? this.bmr,
        tdee: tdee ?? this.tdee,
        goalType: goalType ?? this.goalType,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  HealthProfileData copyWithCompanion(HealthProfilesCompanion data) {
    return HealthProfileData(
      userId: data.userId.present ? data.userId.value : this.userId,
      bmr: data.bmr.present ? data.bmr.value : this.bmr,
      tdee: data.tdee.present ? data.tdee.value : this.tdee,
      goalType: data.goalType.present ? data.goalType.value : this.goalType,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthProfileData(')
          ..write('userId: $userId, ')
          ..write('bmr: $bmr, ')
          ..write('tdee: $tdee, ')
          ..write('goalType: $goalType, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(userId, bmr, tdee, goalType, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthProfileData &&
          other.userId == this.userId &&
          other.bmr == this.bmr &&
          other.tdee == this.tdee &&
          other.goalType == this.goalType &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class HealthProfilesCompanion extends UpdateCompanion<HealthProfileData> {
  final Value<String> userId;
  final Value<double> bmr;
  final Value<double> tdee;
  final Value<String> goalType;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const HealthProfilesCompanion({
    this.userId = const Value.absent(),
    this.bmr = const Value.absent(),
    this.tdee = const Value.absent(),
    this.goalType = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthProfilesCompanion.insert({
    required String userId,
    required double bmr,
    required double tdee,
    required String goalType,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : userId = Value(userId),
        bmr = Value(bmr),
        tdee = Value(tdee),
        goalType = Value(goalType),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<HealthProfileData> custom({
    Expression<String>? userId,
    Expression<double>? bmr,
    Expression<double>? tdee,
    Expression<String>? goalType,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (bmr != null) 'bmr': bmr,
      if (tdee != null) 'tdee': tdee,
      if (goalType != null) 'goal_type': goalType,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthProfilesCompanion copyWith(
      {Value<String>? userId,
      Value<double>? bmr,
      Value<double>? tdee,
      Value<String>? goalType,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return HealthProfilesCompanion(
      userId: userId ?? this.userId,
      bmr: bmr ?? this.bmr,
      tdee: tdee ?? this.tdee,
      goalType: goalType ?? this.goalType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (bmr.present) {
      map['bmr'] = Variable<double>(bmr.value);
    }
    if (tdee.present) {
      map['tdee'] = Variable<double>(tdee.value);
    }
    if (goalType.present) {
      map['goal_type'] = Variable<String>(goalType.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthProfilesCompanion(')
          ..write('userId: $userId, ')
          ..write('bmr: $bmr, ')
          ..write('tdee: $tdee, ')
          ..write('goalType: $goalType, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutProgramsTable extends WorkoutPrograms
    with TableInfo<$WorkoutProgramsTable, WorkoutProgramData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutProgramsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES user_profiles (id)'));
  static const VerificationMeta _splitTypeMeta =
      const VerificationMeta('splitType');
  @override
  late final GeneratedColumn<String> splitType = GeneratedColumn<String>(
      'split_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _weeklyFrequencyMeta =
      const VerificationMeta('weeklyFrequency');
  @override
  late final GeneratedColumn<int> weeklyFrequency = GeneratedColumn<int>(
      'weekly_frequency', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, userId, splitType, weeklyFrequency, createdAt, updatedAt, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_programs';
  @override
  VerificationContext validateIntegrity(Insertable<WorkoutProgramData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('split_type')) {
      context.handle(_splitTypeMeta,
          splitType.isAcceptableOrUnknown(data['split_type']!, _splitTypeMeta));
    } else if (isInserting) {
      context.missing(_splitTypeMeta);
    }
    if (data.containsKey('weekly_frequency')) {
      context.handle(
          _weeklyFrequencyMeta,
          weeklyFrequency.isAcceptableOrUnknown(
              data['weekly_frequency']!, _weeklyFrequencyMeta));
    } else if (isInserting) {
      context.missing(_weeklyFrequencyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutProgramData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutProgramData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      splitType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}split_type'])!,
      weeklyFrequency: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}weekly_frequency'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $WorkoutProgramsTable createAlias(String alias) {
    return $WorkoutProgramsTable(attachedDatabase, alias);
  }
}

class WorkoutProgramData extends DataClass
    implements Insertable<WorkoutProgramData> {
  final String id;
  final String userId;
  final String splitType;
  final int weeklyFrequency;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const WorkoutProgramData(
      {required this.id,
      required this.userId,
      required this.splitType,
      required this.weeklyFrequency,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['split_type'] = Variable<String>(splitType);
    map['weekly_frequency'] = Variable<int>(weeklyFrequency);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  WorkoutProgramsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutProgramsCompanion(
      id: Value(id),
      userId: Value(userId),
      splitType: Value(splitType),
      weeklyFrequency: Value(weeklyFrequency),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory WorkoutProgramData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutProgramData(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      splitType: serializer.fromJson<String>(json['splitType']),
      weeklyFrequency: serializer.fromJson<int>(json['weeklyFrequency']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'splitType': serializer.toJson<String>(splitType),
      'weeklyFrequency': serializer.toJson<int>(weeklyFrequency),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  WorkoutProgramData copyWith(
          {String? id,
          String? userId,
          String? splitType,
          int? weeklyFrequency,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      WorkoutProgramData(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        splitType: splitType ?? this.splitType,
        weeklyFrequency: weeklyFrequency ?? this.weeklyFrequency,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  WorkoutProgramData copyWithCompanion(WorkoutProgramsCompanion data) {
    return WorkoutProgramData(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      splitType: data.splitType.present ? data.splitType.value : this.splitType,
      weeklyFrequency: data.weeklyFrequency.present
          ? data.weeklyFrequency.value
          : this.weeklyFrequency,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutProgramData(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('splitType: $splitType, ')
          ..write('weeklyFrequency: $weeklyFrequency, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, userId, splitType, weeklyFrequency, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutProgramData &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.splitType == this.splitType &&
          other.weeklyFrequency == this.weeklyFrequency &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class WorkoutProgramsCompanion extends UpdateCompanion<WorkoutProgramData> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> splitType;
  final Value<int> weeklyFrequency;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const WorkoutProgramsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.splitType = const Value.absent(),
    this.weeklyFrequency = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutProgramsCompanion.insert({
    required String id,
    required String userId,
    required String splitType,
    required int weeklyFrequency,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        splitType = Value(splitType),
        weeklyFrequency = Value(weeklyFrequency),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<WorkoutProgramData> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? splitType,
    Expression<int>? weeklyFrequency,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (splitType != null) 'split_type': splitType,
      if (weeklyFrequency != null) 'weekly_frequency': weeklyFrequency,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutProgramsCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? splitType,
      Value<int>? weeklyFrequency,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return WorkoutProgramsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      splitType: splitType ?? this.splitType,
      weeklyFrequency: weeklyFrequency ?? this.weeklyFrequency,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (splitType.present) {
      map['split_type'] = Variable<String>(splitType.value);
    }
    if (weeklyFrequency.present) {
      map['weekly_frequency'] = Variable<int>(weeklyFrequency.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutProgramsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('splitType: $splitType, ')
          ..write('weeklyFrequency: $weeklyFrequency, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutExercisesTable extends WorkoutExercises
    with TableInfo<$WorkoutExercisesTable, WorkoutExerciseData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _programIdMeta =
      const VerificationMeta('programId');
  @override
  late final GeneratedColumn<String> programId = GeneratedColumn<String>(
      'program_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES workout_programs (id)'));
  static const VerificationMeta _dayNameMeta =
      const VerificationMeta('dayName');
  @override
  late final GeneratedColumn<String> dayName = GeneratedColumn<String>(
      'day_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _muscleGroupMeta =
      const VerificationMeta('muscleGroup');
  @override
  late final GeneratedColumn<String> muscleGroup = GeneratedColumn<String>(
      'muscle_group', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _exerciseNameMeta =
      const VerificationMeta('exerciseName');
  @override
  late final GeneratedColumn<String> exerciseName = GeneratedColumn<String>(
      'exercise_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _setsMeta = const VerificationMeta('sets');
  @override
  late final GeneratedColumn<int> sets = GeneratedColumn<int>(
      'sets', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<String> reps = GeneratedColumn<String>(
      'reps', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        programId,
        dayName,
        muscleGroup,
        exerciseName,
        sets,
        reps,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_exercises';
  @override
  VerificationContext validateIntegrity(
      Insertable<WorkoutExerciseData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('program_id')) {
      context.handle(_programIdMeta,
          programId.isAcceptableOrUnknown(data['program_id']!, _programIdMeta));
    } else if (isInserting) {
      context.missing(_programIdMeta);
    }
    if (data.containsKey('day_name')) {
      context.handle(_dayNameMeta,
          dayName.isAcceptableOrUnknown(data['day_name']!, _dayNameMeta));
    } else if (isInserting) {
      context.missing(_dayNameMeta);
    }
    if (data.containsKey('muscle_group')) {
      context.handle(
          _muscleGroupMeta,
          muscleGroup.isAcceptableOrUnknown(
              data['muscle_group']!, _muscleGroupMeta));
    } else if (isInserting) {
      context.missing(_muscleGroupMeta);
    }
    if (data.containsKey('exercise_name')) {
      context.handle(
          _exerciseNameMeta,
          exerciseName.isAcceptableOrUnknown(
              data['exercise_name']!, _exerciseNameMeta));
    } else if (isInserting) {
      context.missing(_exerciseNameMeta);
    }
    if (data.containsKey('sets')) {
      context.handle(
          _setsMeta, sets.isAcceptableOrUnknown(data['sets']!, _setsMeta));
    } else if (isInserting) {
      context.missing(_setsMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
          _repsMeta, reps.isAcceptableOrUnknown(data['reps']!, _repsMeta));
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutExerciseData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutExerciseData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      programId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}program_id'])!,
      dayName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}day_name'])!,
      muscleGroup: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}muscle_group'])!,
      exerciseName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}exercise_name'])!,
      sets: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sets'])!,
      reps: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reps'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $WorkoutExercisesTable createAlias(String alias) {
    return $WorkoutExercisesTable(attachedDatabase, alias);
  }
}

class WorkoutExerciseData extends DataClass
    implements Insertable<WorkoutExerciseData> {
  final String id;
  final String programId;
  final String dayName;
  final String muscleGroup;
  final String exerciseName;
  final int sets;
  final String reps;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const WorkoutExerciseData(
      {required this.id,
      required this.programId,
      required this.dayName,
      required this.muscleGroup,
      required this.exerciseName,
      required this.sets,
      required this.reps,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['program_id'] = Variable<String>(programId);
    map['day_name'] = Variable<String>(dayName);
    map['muscle_group'] = Variable<String>(muscleGroup);
    map['exercise_name'] = Variable<String>(exerciseName);
    map['sets'] = Variable<int>(sets);
    map['reps'] = Variable<String>(reps);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  WorkoutExercisesCompanion toCompanion(bool nullToAbsent) {
    return WorkoutExercisesCompanion(
      id: Value(id),
      programId: Value(programId),
      dayName: Value(dayName),
      muscleGroup: Value(muscleGroup),
      exerciseName: Value(exerciseName),
      sets: Value(sets),
      reps: Value(reps),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory WorkoutExerciseData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutExerciseData(
      id: serializer.fromJson<String>(json['id']),
      programId: serializer.fromJson<String>(json['programId']),
      dayName: serializer.fromJson<String>(json['dayName']),
      muscleGroup: serializer.fromJson<String>(json['muscleGroup']),
      exerciseName: serializer.fromJson<String>(json['exerciseName']),
      sets: serializer.fromJson<int>(json['sets']),
      reps: serializer.fromJson<String>(json['reps']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'programId': serializer.toJson<String>(programId),
      'dayName': serializer.toJson<String>(dayName),
      'muscleGroup': serializer.toJson<String>(muscleGroup),
      'exerciseName': serializer.toJson<String>(exerciseName),
      'sets': serializer.toJson<int>(sets),
      'reps': serializer.toJson<String>(reps),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  WorkoutExerciseData copyWith(
          {String? id,
          String? programId,
          String? dayName,
          String? muscleGroup,
          String? exerciseName,
          int? sets,
          String? reps,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      WorkoutExerciseData(
        id: id ?? this.id,
        programId: programId ?? this.programId,
        dayName: dayName ?? this.dayName,
        muscleGroup: muscleGroup ?? this.muscleGroup,
        exerciseName: exerciseName ?? this.exerciseName,
        sets: sets ?? this.sets,
        reps: reps ?? this.reps,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  WorkoutExerciseData copyWithCompanion(WorkoutExercisesCompanion data) {
    return WorkoutExerciseData(
      id: data.id.present ? data.id.value : this.id,
      programId: data.programId.present ? data.programId.value : this.programId,
      dayName: data.dayName.present ? data.dayName.value : this.dayName,
      muscleGroup:
          data.muscleGroup.present ? data.muscleGroup.value : this.muscleGroup,
      exerciseName: data.exerciseName.present
          ? data.exerciseName.value
          : this.exerciseName,
      sets: data.sets.present ? data.sets.value : this.sets,
      reps: data.reps.present ? data.reps.value : this.reps,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutExerciseData(')
          ..write('id: $id, ')
          ..write('programId: $programId, ')
          ..write('dayName: $dayName, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('exerciseName: $exerciseName, ')
          ..write('sets: $sets, ')
          ..write('reps: $reps, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, programId, dayName, muscleGroup,
      exerciseName, sets, reps, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutExerciseData &&
          other.id == this.id &&
          other.programId == this.programId &&
          other.dayName == this.dayName &&
          other.muscleGroup == this.muscleGroup &&
          other.exerciseName == this.exerciseName &&
          other.sets == this.sets &&
          other.reps == this.reps &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class WorkoutExercisesCompanion extends UpdateCompanion<WorkoutExerciseData> {
  final Value<String> id;
  final Value<String> programId;
  final Value<String> dayName;
  final Value<String> muscleGroup;
  final Value<String> exerciseName;
  final Value<int> sets;
  final Value<String> reps;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const WorkoutExercisesCompanion({
    this.id = const Value.absent(),
    this.programId = const Value.absent(),
    this.dayName = const Value.absent(),
    this.muscleGroup = const Value.absent(),
    this.exerciseName = const Value.absent(),
    this.sets = const Value.absent(),
    this.reps = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutExercisesCompanion.insert({
    required String id,
    required String programId,
    required String dayName,
    required String muscleGroup,
    required String exerciseName,
    required int sets,
    required String reps,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        programId = Value(programId),
        dayName = Value(dayName),
        muscleGroup = Value(muscleGroup),
        exerciseName = Value(exerciseName),
        sets = Value(sets),
        reps = Value(reps),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<WorkoutExerciseData> custom({
    Expression<String>? id,
    Expression<String>? programId,
    Expression<String>? dayName,
    Expression<String>? muscleGroup,
    Expression<String>? exerciseName,
    Expression<int>? sets,
    Expression<String>? reps,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (programId != null) 'program_id': programId,
      if (dayName != null) 'day_name': dayName,
      if (muscleGroup != null) 'muscle_group': muscleGroup,
      if (exerciseName != null) 'exercise_name': exerciseName,
      if (sets != null) 'sets': sets,
      if (reps != null) 'reps': reps,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutExercisesCompanion copyWith(
      {Value<String>? id,
      Value<String>? programId,
      Value<String>? dayName,
      Value<String>? muscleGroup,
      Value<String>? exerciseName,
      Value<int>? sets,
      Value<String>? reps,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return WorkoutExercisesCompanion(
      id: id ?? this.id,
      programId: programId ?? this.programId,
      dayName: dayName ?? this.dayName,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      exerciseName: exerciseName ?? this.exerciseName,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (programId.present) {
      map['program_id'] = Variable<String>(programId.value);
    }
    if (dayName.present) {
      map['day_name'] = Variable<String>(dayName.value);
    }
    if (muscleGroup.present) {
      map['muscle_group'] = Variable<String>(muscleGroup.value);
    }
    if (exerciseName.present) {
      map['exercise_name'] = Variable<String>(exerciseName.value);
    }
    if (sets.present) {
      map['sets'] = Variable<int>(sets.value);
    }
    if (reps.present) {
      map['reps'] = Variable<String>(reps.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutExercisesCompanion(')
          ..write('id: $id, ')
          ..write('programId: $programId, ')
          ..write('dayName: $dayName, ')
          ..write('muscleGroup: $muscleGroup, ')
          ..write('exerciseName: $exerciseName, ')
          ..write('sets: $sets, ')
          ..write('reps: $reps, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DietTargetsTable extends DietTargets
    with TableInfo<$DietTargetsTable, DietTargetData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DietTargetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _caloriesMeta =
      const VerificationMeta('calories');
  @override
  late final GeneratedColumn<int> calories = GeneratedColumn<int>(
      'calories', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _proteinGMeta =
      const VerificationMeta('proteinG');
  @override
  late final GeneratedColumn<int> proteinG = GeneratedColumn<int>(
      'protein_g', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _carbsGMeta = const VerificationMeta('carbsG');
  @override
  late final GeneratedColumn<int> carbsG = GeneratedColumn<int>(
      'carbs_g', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _fatsGMeta = const VerificationMeta('fatsG');
  @override
  late final GeneratedColumn<int> fatsG = GeneratedColumn<int>(
      'fats_g', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, calories, proteinG, carbsG, fatsG, createdAt, updatedAt, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'diet_targets';
  @override
  VerificationContext validateIntegrity(Insertable<DietTargetData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('calories')) {
      context.handle(_caloriesMeta,
          calories.isAcceptableOrUnknown(data['calories']!, _caloriesMeta));
    } else if (isInserting) {
      context.missing(_caloriesMeta);
    }
    if (data.containsKey('protein_g')) {
      context.handle(_proteinGMeta,
          proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta));
    } else if (isInserting) {
      context.missing(_proteinGMeta);
    }
    if (data.containsKey('carbs_g')) {
      context.handle(_carbsGMeta,
          carbsG.isAcceptableOrUnknown(data['carbs_g']!, _carbsGMeta));
    } else if (isInserting) {
      context.missing(_carbsGMeta);
    }
    if (data.containsKey('fats_g')) {
      context.handle(
          _fatsGMeta, fatsG.isAcceptableOrUnknown(data['fats_g']!, _fatsGMeta));
    } else if (isInserting) {
      context.missing(_fatsGMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DietTargetData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DietTargetData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      calories: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}calories'])!,
      proteinG: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}protein_g'])!,
      carbsG: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}carbs_g'])!,
      fatsG: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}fats_g'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $DietTargetsTable createAlias(String alias) {
    return $DietTargetsTable(attachedDatabase, alias);
  }
}

class DietTargetData extends DataClass implements Insertable<DietTargetData> {
  final String id;
  final int calories;
  final int proteinG;
  final int carbsG;
  final int fatsG;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const DietTargetData(
      {required this.id,
      required this.calories,
      required this.proteinG,
      required this.carbsG,
      required this.fatsG,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['calories'] = Variable<int>(calories);
    map['protein_g'] = Variable<int>(proteinG);
    map['carbs_g'] = Variable<int>(carbsG);
    map['fats_g'] = Variable<int>(fatsG);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  DietTargetsCompanion toCompanion(bool nullToAbsent) {
    return DietTargetsCompanion(
      id: Value(id),
      calories: Value(calories),
      proteinG: Value(proteinG),
      carbsG: Value(carbsG),
      fatsG: Value(fatsG),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory DietTargetData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DietTargetData(
      id: serializer.fromJson<String>(json['id']),
      calories: serializer.fromJson<int>(json['calories']),
      proteinG: serializer.fromJson<int>(json['proteinG']),
      carbsG: serializer.fromJson<int>(json['carbsG']),
      fatsG: serializer.fromJson<int>(json['fatsG']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'calories': serializer.toJson<int>(calories),
      'proteinG': serializer.toJson<int>(proteinG),
      'carbsG': serializer.toJson<int>(carbsG),
      'fatsG': serializer.toJson<int>(fatsG),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  DietTargetData copyWith(
          {String? id,
          int? calories,
          int? proteinG,
          int? carbsG,
          int? fatsG,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      DietTargetData(
        id: id ?? this.id,
        calories: calories ?? this.calories,
        proteinG: proteinG ?? this.proteinG,
        carbsG: carbsG ?? this.carbsG,
        fatsG: fatsG ?? this.fatsG,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  DietTargetData copyWithCompanion(DietTargetsCompanion data) {
    return DietTargetData(
      id: data.id.present ? data.id.value : this.id,
      calories: data.calories.present ? data.calories.value : this.calories,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      carbsG: data.carbsG.present ? data.carbsG.value : this.carbsG,
      fatsG: data.fatsG.present ? data.fatsG.value : this.fatsG,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DietTargetData(')
          ..write('id: $id, ')
          ..write('calories: $calories, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatsG: $fatsG, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, calories, proteinG, carbsG, fatsG, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DietTargetData &&
          other.id == this.id &&
          other.calories == this.calories &&
          other.proteinG == this.proteinG &&
          other.carbsG == this.carbsG &&
          other.fatsG == this.fatsG &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class DietTargetsCompanion extends UpdateCompanion<DietTargetData> {
  final Value<String> id;
  final Value<int> calories;
  final Value<int> proteinG;
  final Value<int> carbsG;
  final Value<int> fatsG;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const DietTargetsCompanion({
    this.id = const Value.absent(),
    this.calories = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbsG = const Value.absent(),
    this.fatsG = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DietTargetsCompanion.insert({
    required String id,
    required int calories,
    required int proteinG,
    required int carbsG,
    required int fatsG,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        calories = Value(calories),
        proteinG = Value(proteinG),
        carbsG = Value(carbsG),
        fatsG = Value(fatsG),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<DietTargetData> custom({
    Expression<String>? id,
    Expression<int>? calories,
    Expression<int>? proteinG,
    Expression<int>? carbsG,
    Expression<int>? fatsG,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (calories != null) 'calories': calories,
      if (proteinG != null) 'protein_g': proteinG,
      if (carbsG != null) 'carbs_g': carbsG,
      if (fatsG != null) 'fats_g': fatsG,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DietTargetsCompanion copyWith(
      {Value<String>? id,
      Value<int>? calories,
      Value<int>? proteinG,
      Value<int>? carbsG,
      Value<int>? fatsG,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return DietTargetsCompanion(
      id: id ?? this.id,
      calories: calories ?? this.calories,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatsG: fatsG ?? this.fatsG,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (calories.present) {
      map['calories'] = Variable<int>(calories.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<int>(proteinG.value);
    }
    if (carbsG.present) {
      map['carbs_g'] = Variable<int>(carbsG.value);
    }
    if (fatsG.present) {
      map['fats_g'] = Variable<int>(fatsG.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DietTargetsCompanion(')
          ..write('id: $id, ')
          ..write('calories: $calories, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatsG: $fatsG, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HydrationTargetsTable extends HydrationTargets
    with TableInfo<$HydrationTargetsTable, HydrationTargetData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HydrationTargetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dailyMlMeta =
      const VerificationMeta('dailyMl');
  @override
  late final GeneratedColumn<int> dailyMl = GeneratedColumn<int>(
      'daily_ml', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, dailyMl, createdAt, updatedAt, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hydration_targets';
  @override
  VerificationContext validateIntegrity(
      Insertable<HydrationTargetData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('daily_ml')) {
      context.handle(_dailyMlMeta,
          dailyMl.isAcceptableOrUnknown(data['daily_ml']!, _dailyMlMeta));
    } else if (isInserting) {
      context.missing(_dailyMlMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HydrationTargetData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HydrationTargetData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      dailyMl: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}daily_ml'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $HydrationTargetsTable createAlias(String alias) {
    return $HydrationTargetsTable(attachedDatabase, alias);
  }
}

class HydrationTargetData extends DataClass
    implements Insertable<HydrationTargetData> {
  final String id;
  final int dailyMl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const HydrationTargetData(
      {required this.id,
      required this.dailyMl,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['daily_ml'] = Variable<int>(dailyMl);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  HydrationTargetsCompanion toCompanion(bool nullToAbsent) {
    return HydrationTargetsCompanion(
      id: Value(id),
      dailyMl: Value(dailyMl),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory HydrationTargetData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HydrationTargetData(
      id: serializer.fromJson<String>(json['id']),
      dailyMl: serializer.fromJson<int>(json['dailyMl']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dailyMl': serializer.toJson<int>(dailyMl),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  HydrationTargetData copyWith(
          {String? id,
          int? dailyMl,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      HydrationTargetData(
        id: id ?? this.id,
        dailyMl: dailyMl ?? this.dailyMl,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  HydrationTargetData copyWithCompanion(HydrationTargetsCompanion data) {
    return HydrationTargetData(
      id: data.id.present ? data.id.value : this.id,
      dailyMl: data.dailyMl.present ? data.dailyMl.value : this.dailyMl,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HydrationTargetData(')
          ..write('id: $id, ')
          ..write('dailyMl: $dailyMl, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, dailyMl, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HydrationTargetData &&
          other.id == this.id &&
          other.dailyMl == this.dailyMl &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class HydrationTargetsCompanion extends UpdateCompanion<HydrationTargetData> {
  final Value<String> id;
  final Value<int> dailyMl;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const HydrationTargetsCompanion({
    this.id = const Value.absent(),
    this.dailyMl = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HydrationTargetsCompanion.insert({
    required String id,
    required int dailyMl,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        dailyMl = Value(dailyMl),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<HydrationTargetData> custom({
    Expression<String>? id,
    Expression<int>? dailyMl,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dailyMl != null) 'daily_ml': dailyMl,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HydrationTargetsCompanion copyWith(
      {Value<String>? id,
      Value<int>? dailyMl,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return HydrationTargetsCompanion(
      id: id ?? this.id,
      dailyMl: dailyMl ?? this.dailyMl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dailyMl.present) {
      map['daily_ml'] = Variable<int>(dailyMl.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HydrationTargetsCompanion(')
          ..write('id: $id, ')
          ..write('dailyMl: $dailyMl, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SleepTargetsTable extends SleepTargets
    with TableInfo<$SleepTargetsTable, SleepTargetData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SleepTargetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _targetHoursMeta =
      const VerificationMeta('targetHours');
  @override
  late final GeneratedColumn<double> targetHours = GeneratedColumn<double>(
      'target_hours', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, targetHours, createdAt, updatedAt, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sleep_targets';
  @override
  VerificationContext validateIntegrity(Insertable<SleepTargetData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('target_hours')) {
      context.handle(
          _targetHoursMeta,
          targetHours.isAcceptableOrUnknown(
              data['target_hours']!, _targetHoursMeta));
    } else if (isInserting) {
      context.missing(_targetHoursMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SleepTargetData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SleepTargetData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      targetHours: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}target_hours'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $SleepTargetsTable createAlias(String alias) {
    return $SleepTargetsTable(attachedDatabase, alias);
  }
}

class SleepTargetData extends DataClass implements Insertable<SleepTargetData> {
  final String id;
  final double targetHours;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const SleepTargetData(
      {required this.id,
      required this.targetHours,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['target_hours'] = Variable<double>(targetHours);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  SleepTargetsCompanion toCompanion(bool nullToAbsent) {
    return SleepTargetsCompanion(
      id: Value(id),
      targetHours: Value(targetHours),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory SleepTargetData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SleepTargetData(
      id: serializer.fromJson<String>(json['id']),
      targetHours: serializer.fromJson<double>(json['targetHours']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'targetHours': serializer.toJson<double>(targetHours),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  SleepTargetData copyWith(
          {String? id,
          double? targetHours,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      SleepTargetData(
        id: id ?? this.id,
        targetHours: targetHours ?? this.targetHours,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  SleepTargetData copyWithCompanion(SleepTargetsCompanion data) {
    return SleepTargetData(
      id: data.id.present ? data.id.value : this.id,
      targetHours:
          data.targetHours.present ? data.targetHours.value : this.targetHours,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SleepTargetData(')
          ..write('id: $id, ')
          ..write('targetHours: $targetHours, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, targetHours, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SleepTargetData &&
          other.id == this.id &&
          other.targetHours == this.targetHours &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class SleepTargetsCompanion extends UpdateCompanion<SleepTargetData> {
  final Value<String> id;
  final Value<double> targetHours;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const SleepTargetsCompanion({
    this.id = const Value.absent(),
    this.targetHours = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SleepTargetsCompanion.insert({
    required String id,
    required double targetHours,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        targetHours = Value(targetHours),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<SleepTargetData> custom({
    Expression<String>? id,
    Expression<double>? targetHours,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (targetHours != null) 'target_hours': targetHours,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SleepTargetsCompanion copyWith(
      {Value<String>? id,
      Value<double>? targetHours,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return SleepTargetsCompanion(
      id: id ?? this.id,
      targetHours: targetHours ?? this.targetHours,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (targetHours.present) {
      map['target_hours'] = Variable<double>(targetHours.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SleepTargetsCompanion(')
          ..write('id: $id, ')
          ..write('targetHours: $targetHours, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SupplementListsTable extends SupplementLists
    with TableInfo<$SupplementListsTable, SupplementData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SupplementListsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dosageMeta = const VerificationMeta('dosage');
  @override
  late final GeneratedColumn<String> dosage = GeneratedColumn<String>(
      'dosage', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _frequencyMeta =
      const VerificationMeta('frequency');
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
      'frequency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, dosage, frequency, createdAt, updatedAt, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'supplement_lists';
  @override
  VerificationContext validateIntegrity(Insertable<SupplementData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('dosage')) {
      context.handle(_dosageMeta,
          dosage.isAcceptableOrUnknown(data['dosage']!, _dosageMeta));
    } else if (isInserting) {
      context.missing(_dosageMeta);
    }
    if (data.containsKey('frequency')) {
      context.handle(_frequencyMeta,
          frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta));
    } else if (isInserting) {
      context.missing(_frequencyMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SupplementData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SupplementData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      dosage: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}dosage'])!,
      frequency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}frequency'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $SupplementListsTable createAlias(String alias) {
    return $SupplementListsTable(attachedDatabase, alias);
  }
}

class SupplementData extends DataClass implements Insertable<SupplementData> {
  final String id;
  final String name;
  final String dosage;
  final String frequency;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const SupplementData(
      {required this.id,
      required this.name,
      required this.dosage,
      required this.frequency,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['dosage'] = Variable<String>(dosage);
    map['frequency'] = Variable<String>(frequency);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  SupplementListsCompanion toCompanion(bool nullToAbsent) {
    return SupplementListsCompanion(
      id: Value(id),
      name: Value(name),
      dosage: Value(dosage),
      frequency: Value(frequency),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory SupplementData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SupplementData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      dosage: serializer.fromJson<String>(json['dosage']),
      frequency: serializer.fromJson<String>(json['frequency']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'dosage': serializer.toJson<String>(dosage),
      'frequency': serializer.toJson<String>(frequency),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  SupplementData copyWith(
          {String? id,
          String? name,
          String? dosage,
          String? frequency,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      SupplementData(
        id: id ?? this.id,
        name: name ?? this.name,
        dosage: dosage ?? this.dosage,
        frequency: frequency ?? this.frequency,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  SupplementData copyWithCompanion(SupplementListsCompanion data) {
    return SupplementData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      dosage: data.dosage.present ? data.dosage.value : this.dosage,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SupplementData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('dosage: $dosage, ')
          ..write('frequency: $frequency, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, dosage, frequency, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SupplementData &&
          other.id == this.id &&
          other.name == this.name &&
          other.dosage == this.dosage &&
          other.frequency == this.frequency &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class SupplementListsCompanion extends UpdateCompanion<SupplementData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> dosage;
  final Value<String> frequency;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const SupplementListsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.dosage = const Value.absent(),
    this.frequency = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SupplementListsCompanion.insert({
    required String id,
    required String name,
    required String dosage,
    required String frequency,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        dosage = Value(dosage),
        frequency = Value(frequency),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<SupplementData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? dosage,
    Expression<String>? frequency,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (dosage != null) 'dosage': dosage,
      if (frequency != null) 'frequency': frequency,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SupplementListsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? dosage,
      Value<String>? frequency,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return SupplementListsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (dosage.present) {
      map['dosage'] = Variable<String>(dosage.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SupplementListsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('dosage: $dosage, ')
          ..write('frequency: $frequency, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HealthDailyLogsTable extends HealthDailyLogs
    with TableInfo<$HealthDailyLogsTable, HealthDailyLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthDailyLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _caloriesConsumedMeta =
      const VerificationMeta('caloriesConsumed');
  @override
  late final GeneratedColumn<int> caloriesConsumed = GeneratedColumn<int>(
      'calories_consumed', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _proteinMeta =
      const VerificationMeta('protein');
  @override
  late final GeneratedColumn<int> protein = GeneratedColumn<int>(
      'protein', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _carbsMeta = const VerificationMeta('carbs');
  @override
  late final GeneratedColumn<int> carbs = GeneratedColumn<int>(
      'carbs', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _fatsMeta = const VerificationMeta('fats');
  @override
  late final GeneratedColumn<int> fats = GeneratedColumn<int>(
      'fats', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _waterMlMeta =
      const VerificationMeta('waterMl');
  @override
  late final GeneratedColumn<int> waterMl = GeneratedColumn<int>(
      'water_ml', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _sleepHoursMeta =
      const VerificationMeta('sleepHours');
  @override
  late final GeneratedColumn<double> sleepHours = GeneratedColumn<double>(
      'sleep_hours', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _workoutCompletedMeta =
      const VerificationMeta('workoutCompleted');
  @override
  late final GeneratedColumn<bool> workoutCompleted = GeneratedColumn<bool>(
      'workout_completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("workout_completed" IN (0, 1))'));
  static const VerificationMeta _cardioMinutesMeta =
      const VerificationMeta('cardioMinutes');
  @override
  late final GeneratedColumn<int> cardioMinutes = GeneratedColumn<int>(
      'cardio_minutes', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _stretchCompletedMeta =
      const VerificationMeta('stretchCompleted');
  @override
  late final GeneratedColumn<bool> stretchCompleted = GeneratedColumn<bool>(
      'stretch_completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("stretch_completed" IN (0, 1))'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        date,
        caloriesConsumed,
        protein,
        carbs,
        fats,
        waterMl,
        sleepHours,
        workoutCompleted,
        cardioMinutes,
        stretchCompleted,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_daily_logs';
  @override
  VerificationContext validateIntegrity(Insertable<HealthDailyLogData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('calories_consumed')) {
      context.handle(
          _caloriesConsumedMeta,
          caloriesConsumed.isAcceptableOrUnknown(
              data['calories_consumed']!, _caloriesConsumedMeta));
    } else if (isInserting) {
      context.missing(_caloriesConsumedMeta);
    }
    if (data.containsKey('protein')) {
      context.handle(_proteinMeta,
          protein.isAcceptableOrUnknown(data['protein']!, _proteinMeta));
    } else if (isInserting) {
      context.missing(_proteinMeta);
    }
    if (data.containsKey('carbs')) {
      context.handle(
          _carbsMeta, carbs.isAcceptableOrUnknown(data['carbs']!, _carbsMeta));
    } else if (isInserting) {
      context.missing(_carbsMeta);
    }
    if (data.containsKey('fats')) {
      context.handle(
          _fatsMeta, fats.isAcceptableOrUnknown(data['fats']!, _fatsMeta));
    } else if (isInserting) {
      context.missing(_fatsMeta);
    }
    if (data.containsKey('water_ml')) {
      context.handle(_waterMlMeta,
          waterMl.isAcceptableOrUnknown(data['water_ml']!, _waterMlMeta));
    } else if (isInserting) {
      context.missing(_waterMlMeta);
    }
    if (data.containsKey('sleep_hours')) {
      context.handle(
          _sleepHoursMeta,
          sleepHours.isAcceptableOrUnknown(
              data['sleep_hours']!, _sleepHoursMeta));
    } else if (isInserting) {
      context.missing(_sleepHoursMeta);
    }
    if (data.containsKey('workout_completed')) {
      context.handle(
          _workoutCompletedMeta,
          workoutCompleted.isAcceptableOrUnknown(
              data['workout_completed']!, _workoutCompletedMeta));
    } else if (isInserting) {
      context.missing(_workoutCompletedMeta);
    }
    if (data.containsKey('cardio_minutes')) {
      context.handle(
          _cardioMinutesMeta,
          cardioMinutes.isAcceptableOrUnknown(
              data['cardio_minutes']!, _cardioMinutesMeta));
    } else if (isInserting) {
      context.missing(_cardioMinutesMeta);
    }
    if (data.containsKey('stretch_completed')) {
      context.handle(
          _stretchCompletedMeta,
          stretchCompleted.isAcceptableOrUnknown(
              data['stretch_completed']!, _stretchCompletedMeta));
    } else if (isInserting) {
      context.missing(_stretchCompletedMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HealthDailyLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthDailyLogData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      caloriesConsumed: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}calories_consumed'])!,
      protein: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}protein'])!,
      carbs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}carbs'])!,
      fats: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}fats'])!,
      waterMl: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}water_ml'])!,
      sleepHours: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}sleep_hours'])!,
      workoutCompleted: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}workout_completed'])!,
      cardioMinutes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cardio_minutes'])!,
      stretchCompleted: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}stretch_completed'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $HealthDailyLogsTable createAlias(String alias) {
    return $HealthDailyLogsTable(attachedDatabase, alias);
  }
}

class HealthDailyLogData extends DataClass
    implements Insertable<HealthDailyLogData> {
  final String id;
  final String date;
  final int caloriesConsumed;
  final int protein;
  final int carbs;
  final int fats;
  final int waterMl;
  final double sleepHours;
  final bool workoutCompleted;
  final int cardioMinutes;
  final bool stretchCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const HealthDailyLogData(
      {required this.id,
      required this.date,
      required this.caloriesConsumed,
      required this.protein,
      required this.carbs,
      required this.fats,
      required this.waterMl,
      required this.sleepHours,
      required this.workoutCompleted,
      required this.cardioMinutes,
      required this.stretchCompleted,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['calories_consumed'] = Variable<int>(caloriesConsumed);
    map['protein'] = Variable<int>(protein);
    map['carbs'] = Variable<int>(carbs);
    map['fats'] = Variable<int>(fats);
    map['water_ml'] = Variable<int>(waterMl);
    map['sleep_hours'] = Variable<double>(sleepHours);
    map['workout_completed'] = Variable<bool>(workoutCompleted);
    map['cardio_minutes'] = Variable<int>(cardioMinutes);
    map['stretch_completed'] = Variable<bool>(stretchCompleted);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  HealthDailyLogsCompanion toCompanion(bool nullToAbsent) {
    return HealthDailyLogsCompanion(
      id: Value(id),
      date: Value(date),
      caloriesConsumed: Value(caloriesConsumed),
      protein: Value(protein),
      carbs: Value(carbs),
      fats: Value(fats),
      waterMl: Value(waterMl),
      sleepHours: Value(sleepHours),
      workoutCompleted: Value(workoutCompleted),
      cardioMinutes: Value(cardioMinutes),
      stretchCompleted: Value(stretchCompleted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory HealthDailyLogData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthDailyLogData(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      caloriesConsumed: serializer.fromJson<int>(json['caloriesConsumed']),
      protein: serializer.fromJson<int>(json['protein']),
      carbs: serializer.fromJson<int>(json['carbs']),
      fats: serializer.fromJson<int>(json['fats']),
      waterMl: serializer.fromJson<int>(json['waterMl']),
      sleepHours: serializer.fromJson<double>(json['sleepHours']),
      workoutCompleted: serializer.fromJson<bool>(json['workoutCompleted']),
      cardioMinutes: serializer.fromJson<int>(json['cardioMinutes']),
      stretchCompleted: serializer.fromJson<bool>(json['stretchCompleted']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'caloriesConsumed': serializer.toJson<int>(caloriesConsumed),
      'protein': serializer.toJson<int>(protein),
      'carbs': serializer.toJson<int>(carbs),
      'fats': serializer.toJson<int>(fats),
      'waterMl': serializer.toJson<int>(waterMl),
      'sleepHours': serializer.toJson<double>(sleepHours),
      'workoutCompleted': serializer.toJson<bool>(workoutCompleted),
      'cardioMinutes': serializer.toJson<int>(cardioMinutes),
      'stretchCompleted': serializer.toJson<bool>(stretchCompleted),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  HealthDailyLogData copyWith(
          {String? id,
          String? date,
          int? caloriesConsumed,
          int? protein,
          int? carbs,
          int? fats,
          int? waterMl,
          double? sleepHours,
          bool? workoutCompleted,
          int? cardioMinutes,
          bool? stretchCompleted,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      HealthDailyLogData(
        id: id ?? this.id,
        date: date ?? this.date,
        caloriesConsumed: caloriesConsumed ?? this.caloriesConsumed,
        protein: protein ?? this.protein,
        carbs: carbs ?? this.carbs,
        fats: fats ?? this.fats,
        waterMl: waterMl ?? this.waterMl,
        sleepHours: sleepHours ?? this.sleepHours,
        workoutCompleted: workoutCompleted ?? this.workoutCompleted,
        cardioMinutes: cardioMinutes ?? this.cardioMinutes,
        stretchCompleted: stretchCompleted ?? this.stretchCompleted,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  HealthDailyLogData copyWithCompanion(HealthDailyLogsCompanion data) {
    return HealthDailyLogData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      caloriesConsumed: data.caloriesConsumed.present
          ? data.caloriesConsumed.value
          : this.caloriesConsumed,
      protein: data.protein.present ? data.protein.value : this.protein,
      carbs: data.carbs.present ? data.carbs.value : this.carbs,
      fats: data.fats.present ? data.fats.value : this.fats,
      waterMl: data.waterMl.present ? data.waterMl.value : this.waterMl,
      sleepHours:
          data.sleepHours.present ? data.sleepHours.value : this.sleepHours,
      workoutCompleted: data.workoutCompleted.present
          ? data.workoutCompleted.value
          : this.workoutCompleted,
      cardioMinutes: data.cardioMinutes.present
          ? data.cardioMinutes.value
          : this.cardioMinutes,
      stretchCompleted: data.stretchCompleted.present
          ? data.stretchCompleted.value
          : this.stretchCompleted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthDailyLogData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('caloriesConsumed: $caloriesConsumed, ')
          ..write('protein: $protein, ')
          ..write('carbs: $carbs, ')
          ..write('fats: $fats, ')
          ..write('waterMl: $waterMl, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('workoutCompleted: $workoutCompleted, ')
          ..write('cardioMinutes: $cardioMinutes, ')
          ..write('stretchCompleted: $stretchCompleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      date,
      caloriesConsumed,
      protein,
      carbs,
      fats,
      waterMl,
      sleepHours,
      workoutCompleted,
      cardioMinutes,
      stretchCompleted,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthDailyLogData &&
          other.id == this.id &&
          other.date == this.date &&
          other.caloriesConsumed == this.caloriesConsumed &&
          other.protein == this.protein &&
          other.carbs == this.carbs &&
          other.fats == this.fats &&
          other.waterMl == this.waterMl &&
          other.sleepHours == this.sleepHours &&
          other.workoutCompleted == this.workoutCompleted &&
          other.cardioMinutes == this.cardioMinutes &&
          other.stretchCompleted == this.stretchCompleted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class HealthDailyLogsCompanion extends UpdateCompanion<HealthDailyLogData> {
  final Value<String> id;
  final Value<String> date;
  final Value<int> caloriesConsumed;
  final Value<int> protein;
  final Value<int> carbs;
  final Value<int> fats;
  final Value<int> waterMl;
  final Value<double> sleepHours;
  final Value<bool> workoutCompleted;
  final Value<int> cardioMinutes;
  final Value<bool> stretchCompleted;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const HealthDailyLogsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.caloriesConsumed = const Value.absent(),
    this.protein = const Value.absent(),
    this.carbs = const Value.absent(),
    this.fats = const Value.absent(),
    this.waterMl = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.workoutCompleted = const Value.absent(),
    this.cardioMinutes = const Value.absent(),
    this.stretchCompleted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthDailyLogsCompanion.insert({
    required String id,
    required String date,
    required int caloriesConsumed,
    required int protein,
    required int carbs,
    required int fats,
    required int waterMl,
    required double sleepHours,
    required bool workoutCompleted,
    required int cardioMinutes,
    required bool stretchCompleted,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        date = Value(date),
        caloriesConsumed = Value(caloriesConsumed),
        protein = Value(protein),
        carbs = Value(carbs),
        fats = Value(fats),
        waterMl = Value(waterMl),
        sleepHours = Value(sleepHours),
        workoutCompleted = Value(workoutCompleted),
        cardioMinutes = Value(cardioMinutes),
        stretchCompleted = Value(stretchCompleted),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<HealthDailyLogData> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<int>? caloriesConsumed,
    Expression<int>? protein,
    Expression<int>? carbs,
    Expression<int>? fats,
    Expression<int>? waterMl,
    Expression<double>? sleepHours,
    Expression<bool>? workoutCompleted,
    Expression<int>? cardioMinutes,
    Expression<bool>? stretchCompleted,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (caloriesConsumed != null) 'calories_consumed': caloriesConsumed,
      if (protein != null) 'protein': protein,
      if (carbs != null) 'carbs': carbs,
      if (fats != null) 'fats': fats,
      if (waterMl != null) 'water_ml': waterMl,
      if (sleepHours != null) 'sleep_hours': sleepHours,
      if (workoutCompleted != null) 'workout_completed': workoutCompleted,
      if (cardioMinutes != null) 'cardio_minutes': cardioMinutes,
      if (stretchCompleted != null) 'stretch_completed': stretchCompleted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthDailyLogsCompanion copyWith(
      {Value<String>? id,
      Value<String>? date,
      Value<int>? caloriesConsumed,
      Value<int>? protein,
      Value<int>? carbs,
      Value<int>? fats,
      Value<int>? waterMl,
      Value<double>? sleepHours,
      Value<bool>? workoutCompleted,
      Value<int>? cardioMinutes,
      Value<bool>? stretchCompleted,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return HealthDailyLogsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      caloriesConsumed: caloriesConsumed ?? this.caloriesConsumed,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fats: fats ?? this.fats,
      waterMl: waterMl ?? this.waterMl,
      sleepHours: sleepHours ?? this.sleepHours,
      workoutCompleted: workoutCompleted ?? this.workoutCompleted,
      cardioMinutes: cardioMinutes ?? this.cardioMinutes,
      stretchCompleted: stretchCompleted ?? this.stretchCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (caloriesConsumed.present) {
      map['calories_consumed'] = Variable<int>(caloriesConsumed.value);
    }
    if (protein.present) {
      map['protein'] = Variable<int>(protein.value);
    }
    if (carbs.present) {
      map['carbs'] = Variable<int>(carbs.value);
    }
    if (fats.present) {
      map['fats'] = Variable<int>(fats.value);
    }
    if (waterMl.present) {
      map['water_ml'] = Variable<int>(waterMl.value);
    }
    if (sleepHours.present) {
      map['sleep_hours'] = Variable<double>(sleepHours.value);
    }
    if (workoutCompleted.present) {
      map['workout_completed'] = Variable<bool>(workoutCompleted.value);
    }
    if (cardioMinutes.present) {
      map['cardio_minutes'] = Variable<int>(cardioMinutes.value);
    }
    if (stretchCompleted.present) {
      map['stretch_completed'] = Variable<bool>(stretchCompleted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthDailyLogsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('caloriesConsumed: $caloriesConsumed, ')
          ..write('protein: $protein, ')
          ..write('carbs: $carbs, ')
          ..write('fats: $fats, ')
          ..write('waterMl: $waterMl, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('workoutCompleted: $workoutCompleted, ')
          ..write('cardioMinutes: $cardioMinutes, ')
          ..write('stretchCompleted: $stretchCompleted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EducationProfilesTable extends EducationProfiles
    with TableInfo<$EducationProfilesTable, EducationProfileData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EducationProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES user_profiles (id)'));
  static const VerificationMeta _primaryFocusMeta =
      const VerificationMeta('primaryFocus');
  @override
  late final GeneratedColumn<String> primaryFocus = GeneratedColumn<String>(
      'primary_focus', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _interestTagsMeta =
      const VerificationMeta('interestTags');
  @override
  late final GeneratedColumn<String> interestTags = GeneratedColumn<String>(
      'interest_tags', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _weeklyTargetHoursMeta =
      const VerificationMeta('weeklyTargetHours');
  @override
  late final GeneratedColumn<double> weeklyTargetHours =
      GeneratedColumn<double>('weekly_target_hours', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        userId,
        primaryFocus,
        interestTags,
        weeklyTargetHours,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'education_profiles';
  @override
  VerificationContext validateIntegrity(
      Insertable<EducationProfileData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('primary_focus')) {
      context.handle(
          _primaryFocusMeta,
          primaryFocus.isAcceptableOrUnknown(
              data['primary_focus']!, _primaryFocusMeta));
    } else if (isInserting) {
      context.missing(_primaryFocusMeta);
    }
    if (data.containsKey('interest_tags')) {
      context.handle(
          _interestTagsMeta,
          interestTags.isAcceptableOrUnknown(
              data['interest_tags']!, _interestTagsMeta));
    }
    if (data.containsKey('weekly_target_hours')) {
      context.handle(
          _weeklyTargetHoursMeta,
          weeklyTargetHours.isAcceptableOrUnknown(
              data['weekly_target_hours']!, _weeklyTargetHoursMeta));
    } else if (isInserting) {
      context.missing(_weeklyTargetHoursMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  EducationProfileData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EducationProfileData(
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      primaryFocus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}primary_focus'])!,
      interestTags: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}interest_tags']),
      weeklyTargetHours: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}weekly_target_hours'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $EducationProfilesTable createAlias(String alias) {
    return $EducationProfilesTable(attachedDatabase, alias);
  }
}

class EducationProfileData extends DataClass
    implements Insertable<EducationProfileData> {
  final String userId;
  final String primaryFocus;
  final String? interestTags;
  final double weeklyTargetHours;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const EducationProfileData(
      {required this.userId,
      required this.primaryFocus,
      this.interestTags,
      required this.weeklyTargetHours,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['primary_focus'] = Variable<String>(primaryFocus);
    if (!nullToAbsent || interestTags != null) {
      map['interest_tags'] = Variable<String>(interestTags);
    }
    map['weekly_target_hours'] = Variable<double>(weeklyTargetHours);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  EducationProfilesCompanion toCompanion(bool nullToAbsent) {
    return EducationProfilesCompanion(
      userId: Value(userId),
      primaryFocus: Value(primaryFocus),
      interestTags: interestTags == null && nullToAbsent
          ? const Value.absent()
          : Value(interestTags),
      weeklyTargetHours: Value(weeklyTargetHours),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory EducationProfileData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EducationProfileData(
      userId: serializer.fromJson<String>(json['userId']),
      primaryFocus: serializer.fromJson<String>(json['primaryFocus']),
      interestTags: serializer.fromJson<String?>(json['interestTags']),
      weeklyTargetHours: serializer.fromJson<double>(json['weeklyTargetHours']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'primaryFocus': serializer.toJson<String>(primaryFocus),
      'interestTags': serializer.toJson<String?>(interestTags),
      'weeklyTargetHours': serializer.toJson<double>(weeklyTargetHours),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  EducationProfileData copyWith(
          {String? userId,
          String? primaryFocus,
          Value<String?> interestTags = const Value.absent(),
          double? weeklyTargetHours,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      EducationProfileData(
        userId: userId ?? this.userId,
        primaryFocus: primaryFocus ?? this.primaryFocus,
        interestTags:
            interestTags.present ? interestTags.value : this.interestTags,
        weeklyTargetHours: weeklyTargetHours ?? this.weeklyTargetHours,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  EducationProfileData copyWithCompanion(EducationProfilesCompanion data) {
    return EducationProfileData(
      userId: data.userId.present ? data.userId.value : this.userId,
      primaryFocus: data.primaryFocus.present
          ? data.primaryFocus.value
          : this.primaryFocus,
      interestTags: data.interestTags.present
          ? data.interestTags.value
          : this.interestTags,
      weeklyTargetHours: data.weeklyTargetHours.present
          ? data.weeklyTargetHours.value
          : this.weeklyTargetHours,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EducationProfileData(')
          ..write('userId: $userId, ')
          ..write('primaryFocus: $primaryFocus, ')
          ..write('interestTags: $interestTags, ')
          ..write('weeklyTargetHours: $weeklyTargetHours, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, primaryFocus, interestTags,
      weeklyTargetHours, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EducationProfileData &&
          other.userId == this.userId &&
          other.primaryFocus == this.primaryFocus &&
          other.interestTags == this.interestTags &&
          other.weeklyTargetHours == this.weeklyTargetHours &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class EducationProfilesCompanion extends UpdateCompanion<EducationProfileData> {
  final Value<String> userId;
  final Value<String> primaryFocus;
  final Value<String?> interestTags;
  final Value<double> weeklyTargetHours;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const EducationProfilesCompanion({
    this.userId = const Value.absent(),
    this.primaryFocus = const Value.absent(),
    this.interestTags = const Value.absent(),
    this.weeklyTargetHours = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EducationProfilesCompanion.insert({
    required String userId,
    required String primaryFocus,
    this.interestTags = const Value.absent(),
    required double weeklyTargetHours,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : userId = Value(userId),
        primaryFocus = Value(primaryFocus),
        weeklyTargetHours = Value(weeklyTargetHours),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<EducationProfileData> custom({
    Expression<String>? userId,
    Expression<String>? primaryFocus,
    Expression<String>? interestTags,
    Expression<double>? weeklyTargetHours,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (primaryFocus != null) 'primary_focus': primaryFocus,
      if (interestTags != null) 'interest_tags': interestTags,
      if (weeklyTargetHours != null) 'weekly_target_hours': weeklyTargetHours,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EducationProfilesCompanion copyWith(
      {Value<String>? userId,
      Value<String>? primaryFocus,
      Value<String?>? interestTags,
      Value<double>? weeklyTargetHours,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return EducationProfilesCompanion(
      userId: userId ?? this.userId,
      primaryFocus: primaryFocus ?? this.primaryFocus,
      interestTags: interestTags ?? this.interestTags,
      weeklyTargetHours: weeklyTargetHours ?? this.weeklyTargetHours,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (primaryFocus.present) {
      map['primary_focus'] = Variable<String>(primaryFocus.value);
    }
    if (interestTags.present) {
      map['interest_tags'] = Variable<String>(interestTags.value);
    }
    if (weeklyTargetHours.present) {
      map['weekly_target_hours'] = Variable<double>(weeklyTargetHours.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EducationProfilesCompanion(')
          ..write('userId: $userId, ')
          ..write('primaryFocus: $primaryFocus, ')
          ..write('interestTags: $interestTags, ')
          ..write('weeklyTargetHours: $weeklyTargetHours, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CoursesTable extends Courses with TableInfo<$CoursesTable, CourseData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CoursesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _startDateMeta =
      const VerificationMeta('startDate');
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
      'start_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _endDateMeta =
      const VerificationMeta('endDate');
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
      'end_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, type, startDate, endDate, createdAt, updatedAt, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'courses';
  @override
  VerificationContext validateIntegrity(Insertable<CourseData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(_startDateMeta,
          startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta));
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(_endDateMeta,
          endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CourseData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CourseData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      startDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start_date'])!,
      endDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}end_date']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $CoursesTable createAlias(String alias) {
    return $CoursesTable(attachedDatabase, alias);
  }
}

class CourseData extends DataClass implements Insertable<CourseData> {
  final String id;
  final String name;
  final String type;
  final String startDate;
  final String? endDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const CourseData(
      {required this.id,
      required this.name,
      required this.type,
      required this.startDate,
      this.endDate,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['start_date'] = Variable<String>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  CoursesCompanion toCompanion(bool nullToAbsent) {
    return CoursesCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory CourseData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CourseData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String?>(endDate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  CourseData copyWith(
          {String? id,
          String? name,
          String? type,
          String? startDate,
          Value<String?> endDate = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      CourseData(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type ?? this.type,
        startDate: startDate ?? this.startDate,
        endDate: endDate.present ? endDate.value : this.endDate,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  CourseData copyWithCompanion(CoursesCompanion data) {
    return CourseData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CourseData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, name, type, startDate, endDate, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CourseData &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class CoursesCompanion extends UpdateCompanion<CourseData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> type;
  final Value<String> startDate;
  final Value<String?> endDate;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const CoursesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CoursesCompanion.insert({
    required String id,
    required String name,
    required String type,
    required String startDate,
    this.endDate = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        type = Value(type),
        startDate = Value(startDate),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<CourseData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CoursesCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String>? type,
      Value<String>? startDate,
      Value<String?>? endDate,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return CoursesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CoursesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StudyProgramsTable extends StudyPrograms
    with TableInfo<$StudyProgramsTable, StudyProgramData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudyProgramsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _courseIdMeta =
      const VerificationMeta('courseId');
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
      'course_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES courses (id)'));
  static const VerificationMeta _scheduledDayMeta =
      const VerificationMeta('scheduledDay');
  @override
  late final GeneratedColumn<String> scheduledDay = GeneratedColumn<String>(
      'scheduled_day', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _plannedMinutesMeta =
      const VerificationMeta('plannedMinutes');
  @override
  late final GeneratedColumn<int> plannedMinutes = GeneratedColumn<int>(
      'planned_minutes', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        courseId,
        scheduledDay,
        plannedMinutes,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'study_programs';
  @override
  VerificationContext validateIntegrity(Insertable<StudyProgramData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('course_id')) {
      context.handle(_courseIdMeta,
          courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta));
    } else if (isInserting) {
      context.missing(_courseIdMeta);
    }
    if (data.containsKey('scheduled_day')) {
      context.handle(
          _scheduledDayMeta,
          scheduledDay.isAcceptableOrUnknown(
              data['scheduled_day']!, _scheduledDayMeta));
    } else if (isInserting) {
      context.missing(_scheduledDayMeta);
    }
    if (data.containsKey('planned_minutes')) {
      context.handle(
          _plannedMinutesMeta,
          plannedMinutes.isAcceptableOrUnknown(
              data['planned_minutes']!, _plannedMinutesMeta));
    } else if (isInserting) {
      context.missing(_plannedMinutesMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudyProgramData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudyProgramData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      courseId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}course_id'])!,
      scheduledDay: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}scheduled_day'])!,
      plannedMinutes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}planned_minutes'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $StudyProgramsTable createAlias(String alias) {
    return $StudyProgramsTable(attachedDatabase, alias);
  }
}

class StudyProgramData extends DataClass
    implements Insertable<StudyProgramData> {
  final String id;
  final String courseId;
  final String scheduledDay;
  final int plannedMinutes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const StudyProgramData(
      {required this.id,
      required this.courseId,
      required this.scheduledDay,
      required this.plannedMinutes,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['course_id'] = Variable<String>(courseId);
    map['scheduled_day'] = Variable<String>(scheduledDay);
    map['planned_minutes'] = Variable<int>(plannedMinutes);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  StudyProgramsCompanion toCompanion(bool nullToAbsent) {
    return StudyProgramsCompanion(
      id: Value(id),
      courseId: Value(courseId),
      scheduledDay: Value(scheduledDay),
      plannedMinutes: Value(plannedMinutes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory StudyProgramData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudyProgramData(
      id: serializer.fromJson<String>(json['id']),
      courseId: serializer.fromJson<String>(json['courseId']),
      scheduledDay: serializer.fromJson<String>(json['scheduledDay']),
      plannedMinutes: serializer.fromJson<int>(json['plannedMinutes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'courseId': serializer.toJson<String>(courseId),
      'scheduledDay': serializer.toJson<String>(scheduledDay),
      'plannedMinutes': serializer.toJson<int>(plannedMinutes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  StudyProgramData copyWith(
          {String? id,
          String? courseId,
          String? scheduledDay,
          int? plannedMinutes,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      StudyProgramData(
        id: id ?? this.id,
        courseId: courseId ?? this.courseId,
        scheduledDay: scheduledDay ?? this.scheduledDay,
        plannedMinutes: plannedMinutes ?? this.plannedMinutes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  StudyProgramData copyWithCompanion(StudyProgramsCompanion data) {
    return StudyProgramData(
      id: data.id.present ? data.id.value : this.id,
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      scheduledDay: data.scheduledDay.present
          ? data.scheduledDay.value
          : this.scheduledDay,
      plannedMinutes: data.plannedMinutes.present
          ? data.plannedMinutes.value
          : this.plannedMinutes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudyProgramData(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('scheduledDay: $scheduledDay, ')
          ..write('plannedMinutes: $plannedMinutes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, courseId, scheduledDay, plannedMinutes,
      createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudyProgramData &&
          other.id == this.id &&
          other.courseId == this.courseId &&
          other.scheduledDay == this.scheduledDay &&
          other.plannedMinutes == this.plannedMinutes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class StudyProgramsCompanion extends UpdateCompanion<StudyProgramData> {
  final Value<String> id;
  final Value<String> courseId;
  final Value<String> scheduledDay;
  final Value<int> plannedMinutes;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const StudyProgramsCompanion({
    this.id = const Value.absent(),
    this.courseId = const Value.absent(),
    this.scheduledDay = const Value.absent(),
    this.plannedMinutes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StudyProgramsCompanion.insert({
    required String id,
    required String courseId,
    required String scheduledDay,
    required int plannedMinutes,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        courseId = Value(courseId),
        scheduledDay = Value(scheduledDay),
        plannedMinutes = Value(plannedMinutes),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<StudyProgramData> custom({
    Expression<String>? id,
    Expression<String>? courseId,
    Expression<String>? scheduledDay,
    Expression<int>? plannedMinutes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (courseId != null) 'course_id': courseId,
      if (scheduledDay != null) 'scheduled_day': scheduledDay,
      if (plannedMinutes != null) 'planned_minutes': plannedMinutes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StudyProgramsCompanion copyWith(
      {Value<String>? id,
      Value<String>? courseId,
      Value<String>? scheduledDay,
      Value<int>? plannedMinutes,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return StudyProgramsCompanion(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      scheduledDay: scheduledDay ?? this.scheduledDay,
      plannedMinutes: plannedMinutes ?? this.plannedMinutes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (scheduledDay.present) {
      map['scheduled_day'] = Variable<String>(scheduledDay.value);
    }
    if (plannedMinutes.present) {
      map['planned_minutes'] = Variable<int>(plannedMinutes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudyProgramsCompanion(')
          ..write('id: $id, ')
          ..write('courseId: $courseId, ')
          ..write('scheduledDay: $scheduledDay, ')
          ..write('plannedMinutes: $plannedMinutes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StudyDailyLogsTable extends StudyDailyLogs
    with TableInfo<$StudyDailyLogsTable, StudyDailyLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudyDailyLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _courseIdMeta =
      const VerificationMeta('courseId');
  @override
  late final GeneratedColumn<String> courseId = GeneratedColumn<String>(
      'course_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES courses (id)'));
  static const VerificationMeta _minutesStudiedMeta =
      const VerificationMeta('minutesStudied');
  @override
  late final GeneratedColumn<int> minutesStudied = GeneratedColumn<int>(
      'minutes_studied', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _completedMeta =
      const VerificationMeta('completed');
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
      'completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("completed" IN (0, 1))'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        date,
        courseId,
        minutesStudied,
        completed,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'study_daily_logs';
  @override
  VerificationContext validateIntegrity(Insertable<StudyDailyLogData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('course_id')) {
      context.handle(_courseIdMeta,
          courseId.isAcceptableOrUnknown(data['course_id']!, _courseIdMeta));
    } else if (isInserting) {
      context.missing(_courseIdMeta);
    }
    if (data.containsKey('minutes_studied')) {
      context.handle(
          _minutesStudiedMeta,
          minutesStudied.isAcceptableOrUnknown(
              data['minutes_studied']!, _minutesStudiedMeta));
    } else if (isInserting) {
      context.missing(_minutesStudiedMeta);
    }
    if (data.containsKey('completed')) {
      context.handle(_completedMeta,
          completed.isAcceptableOrUnknown(data['completed']!, _completedMeta));
    } else if (isInserting) {
      context.missing(_completedMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StudyDailyLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudyDailyLogData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      courseId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}course_id'])!,
      minutesStudied: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}minutes_studied'])!,
      completed: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}completed'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $StudyDailyLogsTable createAlias(String alias) {
    return $StudyDailyLogsTable(attachedDatabase, alias);
  }
}

class StudyDailyLogData extends DataClass
    implements Insertable<StudyDailyLogData> {
  final String id;
  final String date;
  final String courseId;
  final int minutesStudied;
  final bool completed;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const StudyDailyLogData(
      {required this.id,
      required this.date,
      required this.courseId,
      required this.minutesStudied,
      required this.completed,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['course_id'] = Variable<String>(courseId);
    map['minutes_studied'] = Variable<int>(minutesStudied);
    map['completed'] = Variable<bool>(completed);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  StudyDailyLogsCompanion toCompanion(bool nullToAbsent) {
    return StudyDailyLogsCompanion(
      id: Value(id),
      date: Value(date),
      courseId: Value(courseId),
      minutesStudied: Value(minutesStudied),
      completed: Value(completed),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory StudyDailyLogData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudyDailyLogData(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      courseId: serializer.fromJson<String>(json['courseId']),
      minutesStudied: serializer.fromJson<int>(json['minutesStudied']),
      completed: serializer.fromJson<bool>(json['completed']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'courseId': serializer.toJson<String>(courseId),
      'minutesStudied': serializer.toJson<int>(minutesStudied),
      'completed': serializer.toJson<bool>(completed),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  StudyDailyLogData copyWith(
          {String? id,
          String? date,
          String? courseId,
          int? minutesStudied,
          bool? completed,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      StudyDailyLogData(
        id: id ?? this.id,
        date: date ?? this.date,
        courseId: courseId ?? this.courseId,
        minutesStudied: minutesStudied ?? this.minutesStudied,
        completed: completed ?? this.completed,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  StudyDailyLogData copyWithCompanion(StudyDailyLogsCompanion data) {
    return StudyDailyLogData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      courseId: data.courseId.present ? data.courseId.value : this.courseId,
      minutesStudied: data.minutesStudied.present
          ? data.minutesStudied.value
          : this.minutesStudied,
      completed: data.completed.present ? data.completed.value : this.completed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StudyDailyLogData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('courseId: $courseId, ')
          ..write('minutesStudied: $minutesStudied, ')
          ..write('completed: $completed, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, courseId, minutesStudied, completed,
      createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StudyDailyLogData &&
          other.id == this.id &&
          other.date == this.date &&
          other.courseId == this.courseId &&
          other.minutesStudied == this.minutesStudied &&
          other.completed == this.completed &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class StudyDailyLogsCompanion extends UpdateCompanion<StudyDailyLogData> {
  final Value<String> id;
  final Value<String> date;
  final Value<String> courseId;
  final Value<int> minutesStudied;
  final Value<bool> completed;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const StudyDailyLogsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.courseId = const Value.absent(),
    this.minutesStudied = const Value.absent(),
    this.completed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StudyDailyLogsCompanion.insert({
    required String id,
    required String date,
    required String courseId,
    required int minutesStudied,
    required bool completed,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        date = Value(date),
        courseId = Value(courseId),
        minutesStudied = Value(minutesStudied),
        completed = Value(completed),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<StudyDailyLogData> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<String>? courseId,
    Expression<int>? minutesStudied,
    Expression<bool>? completed,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (courseId != null) 'course_id': courseId,
      if (minutesStudied != null) 'minutes_studied': minutesStudied,
      if (completed != null) 'completed': completed,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StudyDailyLogsCompanion copyWith(
      {Value<String>? id,
      Value<String>? date,
      Value<String>? courseId,
      Value<int>? minutesStudied,
      Value<bool>? completed,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return StudyDailyLogsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      courseId: courseId ?? this.courseId,
      minutesStudied: minutesStudied ?? this.minutesStudied,
      completed: completed ?? this.completed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (courseId.present) {
      map['course_id'] = Variable<String>(courseId.value);
    }
    if (minutesStudied.present) {
      map['minutes_studied'] = Variable<int>(minutesStudied.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudyDailyLogsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('courseId: $courseId, ')
          ..write('minutesStudied: $minutesStudied, ')
          ..write('completed: $completed, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FinanceProfilesTable extends FinanceProfiles
    with TableInfo<$FinanceProfilesTable, FinanceProfileData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FinanceProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES user_profiles (id)'));
  static const VerificationMeta _monthlyIncomeMeta =
      const VerificationMeta('monthlyIncome');
  @override
  late final GeneratedColumn<double> monthlyIncome = GeneratedColumn<double>(
      'monthly_income', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _monthlyFixedExpenseMeta =
      const VerificationMeta('monthlyFixedExpense');
  @override
  late final GeneratedColumn<double> monthlyFixedExpense =
      GeneratedColumn<double>('monthly_fixed_expense', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _riskProfileMeta =
      const VerificationMeta('riskProfile');
  @override
  late final GeneratedColumn<String> riskProfile = GeneratedColumn<String>(
      'risk_profile', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _incomeTypeMeta =
      const VerificationMeta('incomeType');
  @override
  late final GeneratedColumn<String> incomeType = GeneratedColumn<String>(
      'income_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('salary'));
  static const VerificationMeta _payFrequencyMeta =
      const VerificationMeta('payFrequency');
  @override
  late final GeneratedColumn<String> payFrequency = GeneratedColumn<String>(
      'pay_frequency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('monthly'));
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('USD'));
  static const VerificationMeta _investmentHorizonMeta =
      const VerificationMeta('investmentHorizon');
  @override
  late final GeneratedColumn<String> investmentHorizon =
      GeneratedColumn<String>('investment_horizon', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('medium'));
  static const VerificationMeta _targetSavingsRatePercentMeta =
      const VerificationMeta('targetSavingsRatePercent');
  @override
  late final GeneratedColumn<double> targetSavingsRatePercent =
      GeneratedColumn<double>('target_savings_rate_percent', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(20.0));
  static const VerificationMeta _emergencyFundMonthsMeta =
      const VerificationMeta('emergencyFundMonths');
  @override
  late final GeneratedColumn<int> emergencyFundMonths = GeneratedColumn<int>(
      'emergency_fund_months', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(3));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        userId,
        monthlyIncome,
        monthlyFixedExpense,
        riskProfile,
        incomeType,
        payFrequency,
        currency,
        investmentHorizon,
        targetSavingsRatePercent,
        emergencyFundMonths,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'finance_profiles';
  @override
  VerificationContext validateIntegrity(Insertable<FinanceProfileData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('monthly_income')) {
      context.handle(
          _monthlyIncomeMeta,
          monthlyIncome.isAcceptableOrUnknown(
              data['monthly_income']!, _monthlyIncomeMeta));
    } else if (isInserting) {
      context.missing(_monthlyIncomeMeta);
    }
    if (data.containsKey('monthly_fixed_expense')) {
      context.handle(
          _monthlyFixedExpenseMeta,
          monthlyFixedExpense.isAcceptableOrUnknown(
              data['monthly_fixed_expense']!, _monthlyFixedExpenseMeta));
    } else if (isInserting) {
      context.missing(_monthlyFixedExpenseMeta);
    }
    if (data.containsKey('risk_profile')) {
      context.handle(
          _riskProfileMeta,
          riskProfile.isAcceptableOrUnknown(
              data['risk_profile']!, _riskProfileMeta));
    } else if (isInserting) {
      context.missing(_riskProfileMeta);
    }
    if (data.containsKey('income_type')) {
      context.handle(
          _incomeTypeMeta,
          incomeType.isAcceptableOrUnknown(
              data['income_type']!, _incomeTypeMeta));
    }
    if (data.containsKey('pay_frequency')) {
      context.handle(
          _payFrequencyMeta,
          payFrequency.isAcceptableOrUnknown(
              data['pay_frequency']!, _payFrequencyMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('investment_horizon')) {
      context.handle(
          _investmentHorizonMeta,
          investmentHorizon.isAcceptableOrUnknown(
              data['investment_horizon']!, _investmentHorizonMeta));
    }
    if (data.containsKey('target_savings_rate_percent')) {
      context.handle(
          _targetSavingsRatePercentMeta,
          targetSavingsRatePercent.isAcceptableOrUnknown(
              data['target_savings_rate_percent']!,
              _targetSavingsRatePercentMeta));
    }
    if (data.containsKey('emergency_fund_months')) {
      context.handle(
          _emergencyFundMonthsMeta,
          emergencyFundMonths.isAcceptableOrUnknown(
              data['emergency_fund_months']!, _emergencyFundMonthsMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  FinanceProfileData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FinanceProfileData(
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      monthlyIncome: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}monthly_income'])!,
      monthlyFixedExpense: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}monthly_fixed_expense'])!,
      riskProfile: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}risk_profile'])!,
      incomeType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}income_type'])!,
      payFrequency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pay_frequency'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      investmentHorizon: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}investment_horizon'])!,
      targetSavingsRatePercent: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}target_savings_rate_percent'])!,
      emergencyFundMonths: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}emergency_fund_months'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $FinanceProfilesTable createAlias(String alias) {
    return $FinanceProfilesTable(attachedDatabase, alias);
  }
}

class FinanceProfileData extends DataClass
    implements Insertable<FinanceProfileData> {
  final String userId;
  final double monthlyIncome;
  final double monthlyFixedExpense;
  final String riskProfile;
  final String incomeType;
  final String payFrequency;
  final String currency;
  final String investmentHorizon;
  final double targetSavingsRatePercent;
  final int emergencyFundMonths;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const FinanceProfileData(
      {required this.userId,
      required this.monthlyIncome,
      required this.monthlyFixedExpense,
      required this.riskProfile,
      required this.incomeType,
      required this.payFrequency,
      required this.currency,
      required this.investmentHorizon,
      required this.targetSavingsRatePercent,
      required this.emergencyFundMonths,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['monthly_income'] = Variable<double>(monthlyIncome);
    map['monthly_fixed_expense'] = Variable<double>(monthlyFixedExpense);
    map['risk_profile'] = Variable<String>(riskProfile);
    map['income_type'] = Variable<String>(incomeType);
    map['pay_frequency'] = Variable<String>(payFrequency);
    map['currency'] = Variable<String>(currency);
    map['investment_horizon'] = Variable<String>(investmentHorizon);
    map['target_savings_rate_percent'] =
        Variable<double>(targetSavingsRatePercent);
    map['emergency_fund_months'] = Variable<int>(emergencyFundMonths);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  FinanceProfilesCompanion toCompanion(bool nullToAbsent) {
    return FinanceProfilesCompanion(
      userId: Value(userId),
      monthlyIncome: Value(monthlyIncome),
      monthlyFixedExpense: Value(monthlyFixedExpense),
      riskProfile: Value(riskProfile),
      incomeType: Value(incomeType),
      payFrequency: Value(payFrequency),
      currency: Value(currency),
      investmentHorizon: Value(investmentHorizon),
      targetSavingsRatePercent: Value(targetSavingsRatePercent),
      emergencyFundMonths: Value(emergencyFundMonths),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory FinanceProfileData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FinanceProfileData(
      userId: serializer.fromJson<String>(json['userId']),
      monthlyIncome: serializer.fromJson<double>(json['monthlyIncome']),
      monthlyFixedExpense:
          serializer.fromJson<double>(json['monthlyFixedExpense']),
      riskProfile: serializer.fromJson<String>(json['riskProfile']),
      incomeType: serializer.fromJson<String>(json['incomeType']),
      payFrequency: serializer.fromJson<String>(json['payFrequency']),
      currency: serializer.fromJson<String>(json['currency']),
      investmentHorizon: serializer.fromJson<String>(json['investmentHorizon']),
      targetSavingsRatePercent:
          serializer.fromJson<double>(json['targetSavingsRatePercent']),
      emergencyFundMonths:
          serializer.fromJson<int>(json['emergencyFundMonths']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'monthlyIncome': serializer.toJson<double>(monthlyIncome),
      'monthlyFixedExpense': serializer.toJson<double>(monthlyFixedExpense),
      'riskProfile': serializer.toJson<String>(riskProfile),
      'incomeType': serializer.toJson<String>(incomeType),
      'payFrequency': serializer.toJson<String>(payFrequency),
      'currency': serializer.toJson<String>(currency),
      'investmentHorizon': serializer.toJson<String>(investmentHorizon),
      'targetSavingsRatePercent':
          serializer.toJson<double>(targetSavingsRatePercent),
      'emergencyFundMonths': serializer.toJson<int>(emergencyFundMonths),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  FinanceProfileData copyWith(
          {String? userId,
          double? monthlyIncome,
          double? monthlyFixedExpense,
          String? riskProfile,
          String? incomeType,
          String? payFrequency,
          String? currency,
          String? investmentHorizon,
          double? targetSavingsRatePercent,
          int? emergencyFundMonths,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      FinanceProfileData(
        userId: userId ?? this.userId,
        monthlyIncome: monthlyIncome ?? this.monthlyIncome,
        monthlyFixedExpense: monthlyFixedExpense ?? this.monthlyFixedExpense,
        riskProfile: riskProfile ?? this.riskProfile,
        incomeType: incomeType ?? this.incomeType,
        payFrequency: payFrequency ?? this.payFrequency,
        currency: currency ?? this.currency,
        investmentHorizon: investmentHorizon ?? this.investmentHorizon,
        targetSavingsRatePercent:
            targetSavingsRatePercent ?? this.targetSavingsRatePercent,
        emergencyFundMonths: emergencyFundMonths ?? this.emergencyFundMonths,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  FinanceProfileData copyWithCompanion(FinanceProfilesCompanion data) {
    return FinanceProfileData(
      userId: data.userId.present ? data.userId.value : this.userId,
      monthlyIncome: data.monthlyIncome.present
          ? data.monthlyIncome.value
          : this.monthlyIncome,
      monthlyFixedExpense: data.monthlyFixedExpense.present
          ? data.monthlyFixedExpense.value
          : this.monthlyFixedExpense,
      riskProfile:
          data.riskProfile.present ? data.riskProfile.value : this.riskProfile,
      incomeType:
          data.incomeType.present ? data.incomeType.value : this.incomeType,
      payFrequency: data.payFrequency.present
          ? data.payFrequency.value
          : this.payFrequency,
      currency: data.currency.present ? data.currency.value : this.currency,
      investmentHorizon: data.investmentHorizon.present
          ? data.investmentHorizon.value
          : this.investmentHorizon,
      targetSavingsRatePercent: data.targetSavingsRatePercent.present
          ? data.targetSavingsRatePercent.value
          : this.targetSavingsRatePercent,
      emergencyFundMonths: data.emergencyFundMonths.present
          ? data.emergencyFundMonths.value
          : this.emergencyFundMonths,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FinanceProfileData(')
          ..write('userId: $userId, ')
          ..write('monthlyIncome: $monthlyIncome, ')
          ..write('monthlyFixedExpense: $monthlyFixedExpense, ')
          ..write('riskProfile: $riskProfile, ')
          ..write('incomeType: $incomeType, ')
          ..write('payFrequency: $payFrequency, ')
          ..write('currency: $currency, ')
          ..write('investmentHorizon: $investmentHorizon, ')
          ..write('targetSavingsRatePercent: $targetSavingsRatePercent, ')
          ..write('emergencyFundMonths: $emergencyFundMonths, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      userId,
      monthlyIncome,
      monthlyFixedExpense,
      riskProfile,
      incomeType,
      payFrequency,
      currency,
      investmentHorizon,
      targetSavingsRatePercent,
      emergencyFundMonths,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FinanceProfileData &&
          other.userId == this.userId &&
          other.monthlyIncome == this.monthlyIncome &&
          other.monthlyFixedExpense == this.monthlyFixedExpense &&
          other.riskProfile == this.riskProfile &&
          other.incomeType == this.incomeType &&
          other.payFrequency == this.payFrequency &&
          other.currency == this.currency &&
          other.investmentHorizon == this.investmentHorizon &&
          other.targetSavingsRatePercent == this.targetSavingsRatePercent &&
          other.emergencyFundMonths == this.emergencyFundMonths &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class FinanceProfilesCompanion extends UpdateCompanion<FinanceProfileData> {
  final Value<String> userId;
  final Value<double> monthlyIncome;
  final Value<double> monthlyFixedExpense;
  final Value<String> riskProfile;
  final Value<String> incomeType;
  final Value<String> payFrequency;
  final Value<String> currency;
  final Value<String> investmentHorizon;
  final Value<double> targetSavingsRatePercent;
  final Value<int> emergencyFundMonths;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const FinanceProfilesCompanion({
    this.userId = const Value.absent(),
    this.monthlyIncome = const Value.absent(),
    this.monthlyFixedExpense = const Value.absent(),
    this.riskProfile = const Value.absent(),
    this.incomeType = const Value.absent(),
    this.payFrequency = const Value.absent(),
    this.currency = const Value.absent(),
    this.investmentHorizon = const Value.absent(),
    this.targetSavingsRatePercent = const Value.absent(),
    this.emergencyFundMonths = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FinanceProfilesCompanion.insert({
    required String userId,
    required double monthlyIncome,
    required double monthlyFixedExpense,
    required String riskProfile,
    this.incomeType = const Value.absent(),
    this.payFrequency = const Value.absent(),
    this.currency = const Value.absent(),
    this.investmentHorizon = const Value.absent(),
    this.targetSavingsRatePercent = const Value.absent(),
    this.emergencyFundMonths = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : userId = Value(userId),
        monthlyIncome = Value(monthlyIncome),
        monthlyFixedExpense = Value(monthlyFixedExpense),
        riskProfile = Value(riskProfile),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<FinanceProfileData> custom({
    Expression<String>? userId,
    Expression<double>? monthlyIncome,
    Expression<double>? monthlyFixedExpense,
    Expression<String>? riskProfile,
    Expression<String>? incomeType,
    Expression<String>? payFrequency,
    Expression<String>? currency,
    Expression<String>? investmentHorizon,
    Expression<double>? targetSavingsRatePercent,
    Expression<int>? emergencyFundMonths,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (monthlyIncome != null) 'monthly_income': monthlyIncome,
      if (monthlyFixedExpense != null)
        'monthly_fixed_expense': monthlyFixedExpense,
      if (riskProfile != null) 'risk_profile': riskProfile,
      if (incomeType != null) 'income_type': incomeType,
      if (payFrequency != null) 'pay_frequency': payFrequency,
      if (currency != null) 'currency': currency,
      if (investmentHorizon != null) 'investment_horizon': investmentHorizon,
      if (targetSavingsRatePercent != null)
        'target_savings_rate_percent': targetSavingsRatePercent,
      if (emergencyFundMonths != null)
        'emergency_fund_months': emergencyFundMonths,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FinanceProfilesCompanion copyWith(
      {Value<String>? userId,
      Value<double>? monthlyIncome,
      Value<double>? monthlyFixedExpense,
      Value<String>? riskProfile,
      Value<String>? incomeType,
      Value<String>? payFrequency,
      Value<String>? currency,
      Value<String>? investmentHorizon,
      Value<double>? targetSavingsRatePercent,
      Value<int>? emergencyFundMonths,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return FinanceProfilesCompanion(
      userId: userId ?? this.userId,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      monthlyFixedExpense: monthlyFixedExpense ?? this.monthlyFixedExpense,
      riskProfile: riskProfile ?? this.riskProfile,
      incomeType: incomeType ?? this.incomeType,
      payFrequency: payFrequency ?? this.payFrequency,
      currency: currency ?? this.currency,
      investmentHorizon: investmentHorizon ?? this.investmentHorizon,
      targetSavingsRatePercent:
          targetSavingsRatePercent ?? this.targetSavingsRatePercent,
      emergencyFundMonths: emergencyFundMonths ?? this.emergencyFundMonths,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (monthlyIncome.present) {
      map['monthly_income'] = Variable<double>(monthlyIncome.value);
    }
    if (monthlyFixedExpense.present) {
      map['monthly_fixed_expense'] =
          Variable<double>(monthlyFixedExpense.value);
    }
    if (riskProfile.present) {
      map['risk_profile'] = Variable<String>(riskProfile.value);
    }
    if (incomeType.present) {
      map['income_type'] = Variable<String>(incomeType.value);
    }
    if (payFrequency.present) {
      map['pay_frequency'] = Variable<String>(payFrequency.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (investmentHorizon.present) {
      map['investment_horizon'] = Variable<String>(investmentHorizon.value);
    }
    if (targetSavingsRatePercent.present) {
      map['target_savings_rate_percent'] =
          Variable<double>(targetSavingsRatePercent.value);
    }
    if (emergencyFundMonths.present) {
      map['emergency_fund_months'] = Variable<int>(emergencyFundMonths.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FinanceProfilesCompanion(')
          ..write('userId: $userId, ')
          ..write('monthlyIncome: $monthlyIncome, ')
          ..write('monthlyFixedExpense: $monthlyFixedExpense, ')
          ..write('riskProfile: $riskProfile, ')
          ..write('incomeType: $incomeType, ')
          ..write('payFrequency: $payFrequency, ')
          ..write('currency: $currency, ')
          ..write('investmentHorizon: $investmentHorizon, ')
          ..write('targetSavingsRatePercent: $targetSavingsRatePercent, ')
          ..write('emergencyFundMonths: $emergencyFundMonths, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssetsTable extends Assets with TableInfo<$AssetsTable, AssetData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _assetNameMeta =
      const VerificationMeta('assetName');
  @override
  late final GeneratedColumn<String> assetName = GeneratedColumn<String>(
      'asset_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _assetTypeMeta =
      const VerificationMeta('assetType');
  @override
  late final GeneratedColumn<String> assetType = GeneratedColumn<String>(
      'asset_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
      'quantity', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _avgPriceMeta =
      const VerificationMeta('avgPrice');
  @override
  late final GeneratedColumn<double> avgPrice = GeneratedColumn<double>(
      'avg_price', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _currentValueOverrideMeta =
      const VerificationMeta('currentValueOverride');
  @override
  late final GeneratedColumn<double> currentValueOverride =
      GeneratedColumn<double>('current_value_override', aliasedName, true,
          type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        assetName,
        assetType,
        quantity,
        avgPrice,
        currentValueOverride,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assets';
  @override
  VerificationContext validateIntegrity(Insertable<AssetData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('asset_name')) {
      context.handle(_assetNameMeta,
          assetName.isAcceptableOrUnknown(data['asset_name']!, _assetNameMeta));
    } else if (isInserting) {
      context.missing(_assetNameMeta);
    }
    if (data.containsKey('asset_type')) {
      context.handle(_assetTypeMeta,
          assetType.isAcceptableOrUnknown(data['asset_type']!, _assetTypeMeta));
    } else if (isInserting) {
      context.missing(_assetTypeMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    }
    if (data.containsKey('avg_price')) {
      context.handle(_avgPriceMeta,
          avgPrice.isAcceptableOrUnknown(data['avg_price']!, _avgPriceMeta));
    }
    if (data.containsKey('current_value_override')) {
      context.handle(
          _currentValueOverrideMeta,
          currentValueOverride.isAcceptableOrUnknown(
              data['current_value_override']!, _currentValueOverrideMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssetData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssetData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      assetName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}asset_name'])!,
      assetType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}asset_type'])!,
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quantity'])!,
      avgPrice: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}avg_price'])!,
      currentValueOverride: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}current_value_override']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $AssetsTable createAlias(String alias) {
    return $AssetsTable(attachedDatabase, alias);
  }
}

class AssetData extends DataClass implements Insertable<AssetData> {
  final String id;
  final String assetName;
  final String assetType;
  final double quantity;
  final double avgPrice;
  final double? currentValueOverride;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const AssetData(
      {required this.id,
      required this.assetName,
      required this.assetType,
      required this.quantity,
      required this.avgPrice,
      this.currentValueOverride,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['asset_name'] = Variable<String>(assetName);
    map['asset_type'] = Variable<String>(assetType);
    map['quantity'] = Variable<double>(quantity);
    map['avg_price'] = Variable<double>(avgPrice);
    if (!nullToAbsent || currentValueOverride != null) {
      map['current_value_override'] = Variable<double>(currentValueOverride);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  AssetsCompanion toCompanion(bool nullToAbsent) {
    return AssetsCompanion(
      id: Value(id),
      assetName: Value(assetName),
      assetType: Value(assetType),
      quantity: Value(quantity),
      avgPrice: Value(avgPrice),
      currentValueOverride: currentValueOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(currentValueOverride),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory AssetData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssetData(
      id: serializer.fromJson<String>(json['id']),
      assetName: serializer.fromJson<String>(json['assetName']),
      assetType: serializer.fromJson<String>(json['assetType']),
      quantity: serializer.fromJson<double>(json['quantity']),
      avgPrice: serializer.fromJson<double>(json['avgPrice']),
      currentValueOverride:
          serializer.fromJson<double?>(json['currentValueOverride']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'assetName': serializer.toJson<String>(assetName),
      'assetType': serializer.toJson<String>(assetType),
      'quantity': serializer.toJson<double>(quantity),
      'avgPrice': serializer.toJson<double>(avgPrice),
      'currentValueOverride': serializer.toJson<double?>(currentValueOverride),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  AssetData copyWith(
          {String? id,
          String? assetName,
          String? assetType,
          double? quantity,
          double? avgPrice,
          Value<double?> currentValueOverride = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      AssetData(
        id: id ?? this.id,
        assetName: assetName ?? this.assetName,
        assetType: assetType ?? this.assetType,
        quantity: quantity ?? this.quantity,
        avgPrice: avgPrice ?? this.avgPrice,
        currentValueOverride: currentValueOverride.present
            ? currentValueOverride.value
            : this.currentValueOverride,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  AssetData copyWithCompanion(AssetsCompanion data) {
    return AssetData(
      id: data.id.present ? data.id.value : this.id,
      assetName: data.assetName.present ? data.assetName.value : this.assetName,
      assetType: data.assetType.present ? data.assetType.value : this.assetType,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      avgPrice: data.avgPrice.present ? data.avgPrice.value : this.avgPrice,
      currentValueOverride: data.currentValueOverride.present
          ? data.currentValueOverride.value
          : this.currentValueOverride,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssetData(')
          ..write('id: $id, ')
          ..write('assetName: $assetName, ')
          ..write('assetType: $assetType, ')
          ..write('quantity: $quantity, ')
          ..write('avgPrice: $avgPrice, ')
          ..write('currentValueOverride: $currentValueOverride, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, assetName, assetType, quantity, avgPrice,
      currentValueOverride, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssetData &&
          other.id == this.id &&
          other.assetName == this.assetName &&
          other.assetType == this.assetType &&
          other.quantity == this.quantity &&
          other.avgPrice == this.avgPrice &&
          other.currentValueOverride == this.currentValueOverride &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class AssetsCompanion extends UpdateCompanion<AssetData> {
  final Value<String> id;
  final Value<String> assetName;
  final Value<String> assetType;
  final Value<double> quantity;
  final Value<double> avgPrice;
  final Value<double?> currentValueOverride;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const AssetsCompanion({
    this.id = const Value.absent(),
    this.assetName = const Value.absent(),
    this.assetType = const Value.absent(),
    this.quantity = const Value.absent(),
    this.avgPrice = const Value.absent(),
    this.currentValueOverride = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssetsCompanion.insert({
    required String id,
    required String assetName,
    required String assetType,
    this.quantity = const Value.absent(),
    this.avgPrice = const Value.absent(),
    this.currentValueOverride = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        assetName = Value(assetName),
        assetType = Value(assetType),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<AssetData> custom({
    Expression<String>? id,
    Expression<String>? assetName,
    Expression<String>? assetType,
    Expression<double>? quantity,
    Expression<double>? avgPrice,
    Expression<double>? currentValueOverride,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assetName != null) 'asset_name': assetName,
      if (assetType != null) 'asset_type': assetType,
      if (quantity != null) 'quantity': quantity,
      if (avgPrice != null) 'avg_price': avgPrice,
      if (currentValueOverride != null)
        'current_value_override': currentValueOverride,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssetsCompanion copyWith(
      {Value<String>? id,
      Value<String>? assetName,
      Value<String>? assetType,
      Value<double>? quantity,
      Value<double>? avgPrice,
      Value<double?>? currentValueOverride,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return AssetsCompanion(
      id: id ?? this.id,
      assetName: assetName ?? this.assetName,
      assetType: assetType ?? this.assetType,
      quantity: quantity ?? this.quantity,
      avgPrice: avgPrice ?? this.avgPrice,
      currentValueOverride: currentValueOverride ?? this.currentValueOverride,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (assetName.present) {
      map['asset_name'] = Variable<String>(assetName.value);
    }
    if (assetType.present) {
      map['asset_type'] = Variable<String>(assetType.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (avgPrice.present) {
      map['avg_price'] = Variable<double>(avgPrice.value);
    }
    if (currentValueOverride.present) {
      map['current_value_override'] =
          Variable<double>(currentValueOverride.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetsCompanion(')
          ..write('id: $id, ')
          ..write('assetName: $assetName, ')
          ..write('assetType: $assetType, ')
          ..write('quantity: $quantity, ')
          ..write('avgPrice: $avgPrice, ')
          ..write('currentValueOverride: $currentValueOverride, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FinanceTransactionsTable extends FinanceTransactions
    with TableInfo<$FinanceTransactionsTable, FinanceTransactionData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FinanceTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, date, type, amount, category, note, createdAt, updatedAt, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'finance_transactions';
  @override
  VerificationContext validateIntegrity(
      Insertable<FinanceTransactionData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FinanceTransactionData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FinanceTransactionData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $FinanceTransactionsTable createAlias(String alias) {
    return $FinanceTransactionsTable(attachedDatabase, alias);
  }
}

class FinanceTransactionData extends DataClass
    implements Insertable<FinanceTransactionData> {
  final String id;
  final String date;
  final String type;
  final double amount;
  final String category;
  final String note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const FinanceTransactionData(
      {required this.id,
      required this.date,
      required this.type,
      required this.amount,
      required this.category,
      required this.note,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<double>(amount);
    map['category'] = Variable<String>(category);
    map['note'] = Variable<String>(note);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  FinanceTransactionsCompanion toCompanion(bool nullToAbsent) {
    return FinanceTransactionsCompanion(
      id: Value(id),
      date: Value(date),
      type: Value(type),
      amount: Value(amount),
      category: Value(category),
      note: Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory FinanceTransactionData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FinanceTransactionData(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<double>(json['amount']),
      category: serializer.fromJson<String>(json['category']),
      note: serializer.fromJson<String>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<double>(amount),
      'category': serializer.toJson<String>(category),
      'note': serializer.toJson<String>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  FinanceTransactionData copyWith(
          {String? id,
          String? date,
          String? type,
          double? amount,
          String? category,
          String? note,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      FinanceTransactionData(
        id: id ?? this.id,
        date: date ?? this.date,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        category: category ?? this.category,
        note: note ?? this.note,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  FinanceTransactionData copyWithCompanion(FinanceTransactionsCompanion data) {
    return FinanceTransactionData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      category: data.category.present ? data.category.value : this.category,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FinanceTransactionData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('category: $category, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, date, type, amount, category, note, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FinanceTransactionData &&
          other.id == this.id &&
          other.date == this.date &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.category == this.category &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class FinanceTransactionsCompanion
    extends UpdateCompanion<FinanceTransactionData> {
  final Value<String> id;
  final Value<String> date;
  final Value<String> type;
  final Value<double> amount;
  final Value<String> category;
  final Value<String> note;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const FinanceTransactionsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.category = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FinanceTransactionsCompanion.insert({
    required String id,
    required String date,
    required String type,
    required double amount,
    required String category,
    this.note = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        date = Value(date),
        type = Value(type),
        amount = Value(amount),
        category = Value(category),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<FinanceTransactionData> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<String>? type,
    Expression<double>? amount,
    Expression<String>? category,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (category != null) 'category': category,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FinanceTransactionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? date,
      Value<String>? type,
      Value<double>? amount,
      Value<String>? category,
      Value<String>? note,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return FinanceTransactionsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FinanceTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('category: $category, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PortfolioSnapshotsTable extends PortfolioSnapshots
    with TableInfo<$PortfolioSnapshotsTable, PortfolioSnapshotData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PortfolioSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _totalValueMeta =
      const VerificationMeta('totalValue');
  @override
  late final GeneratedColumn<double> totalValue = GeneratedColumn<double>(
      'total_value', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _dailyChangeMeta =
      const VerificationMeta('dailyChange');
  @override
  late final GeneratedColumn<double> dailyChange = GeneratedColumn<double>(
      'daily_change', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, date, totalValue, dailyChange, createdAt, updatedAt, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'portfolio_snapshots';
  @override
  VerificationContext validateIntegrity(
      Insertable<PortfolioSnapshotData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('total_value')) {
      context.handle(
          _totalValueMeta,
          totalValue.isAcceptableOrUnknown(
              data['total_value']!, _totalValueMeta));
    } else if (isInserting) {
      context.missing(_totalValueMeta);
    }
    if (data.containsKey('daily_change')) {
      context.handle(
          _dailyChangeMeta,
          dailyChange.isAcceptableOrUnknown(
              data['daily_change']!, _dailyChangeMeta));
    } else if (isInserting) {
      context.missing(_dailyChangeMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PortfolioSnapshotData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PortfolioSnapshotData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      totalValue: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_value'])!,
      dailyChange: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}daily_change'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $PortfolioSnapshotsTable createAlias(String alias) {
    return $PortfolioSnapshotsTable(attachedDatabase, alias);
  }
}

class PortfolioSnapshotData extends DataClass
    implements Insertable<PortfolioSnapshotData> {
  final String id;
  final String date;
  final double totalValue;
  final double dailyChange;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const PortfolioSnapshotData(
      {required this.id,
      required this.date,
      required this.totalValue,
      required this.dailyChange,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['total_value'] = Variable<double>(totalValue);
    map['daily_change'] = Variable<double>(dailyChange);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  PortfolioSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return PortfolioSnapshotsCompanion(
      id: Value(id),
      date: Value(date),
      totalValue: Value(totalValue),
      dailyChange: Value(dailyChange),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory PortfolioSnapshotData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PortfolioSnapshotData(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      totalValue: serializer.fromJson<double>(json['totalValue']),
      dailyChange: serializer.fromJson<double>(json['dailyChange']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'totalValue': serializer.toJson<double>(totalValue),
      'dailyChange': serializer.toJson<double>(dailyChange),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  PortfolioSnapshotData copyWith(
          {String? id,
          String? date,
          double? totalValue,
          double? dailyChange,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      PortfolioSnapshotData(
        id: id ?? this.id,
        date: date ?? this.date,
        totalValue: totalValue ?? this.totalValue,
        dailyChange: dailyChange ?? this.dailyChange,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  PortfolioSnapshotData copyWithCompanion(PortfolioSnapshotsCompanion data) {
    return PortfolioSnapshotData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      totalValue:
          data.totalValue.present ? data.totalValue.value : this.totalValue,
      dailyChange:
          data.dailyChange.present ? data.dailyChange.value : this.dailyChange,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PortfolioSnapshotData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('totalValue: $totalValue, ')
          ..write('dailyChange: $dailyChange, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, date, totalValue, dailyChange, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PortfolioSnapshotData &&
          other.id == this.id &&
          other.date == this.date &&
          other.totalValue == this.totalValue &&
          other.dailyChange == this.dailyChange &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class PortfolioSnapshotsCompanion
    extends UpdateCompanion<PortfolioSnapshotData> {
  final Value<String> id;
  final Value<String> date;
  final Value<double> totalValue;
  final Value<double> dailyChange;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const PortfolioSnapshotsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.totalValue = const Value.absent(),
    this.dailyChange = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PortfolioSnapshotsCompanion.insert({
    required String id,
    required String date,
    required double totalValue,
    required double dailyChange,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        date = Value(date),
        totalValue = Value(totalValue),
        dailyChange = Value(dailyChange),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<PortfolioSnapshotData> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<double>? totalValue,
    Expression<double>? dailyChange,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (totalValue != null) 'total_value': totalValue,
      if (dailyChange != null) 'daily_change': dailyChange,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PortfolioSnapshotsCompanion copyWith(
      {Value<String>? id,
      Value<String>? date,
      Value<double>? totalValue,
      Value<double>? dailyChange,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return PortfolioSnapshotsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      totalValue: totalValue ?? this.totalValue,
      dailyChange: dailyChange ?? this.dailyChange,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (totalValue.present) {
      map['total_value'] = Variable<double>(totalValue.value);
    }
    if (dailyChange.present) {
      map['daily_change'] = Variable<double>(dailyChange.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PortfolioSnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('totalValue: $totalValue, ')
          ..write('dailyChange: $dailyChange, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LifeProfilesTable extends LifeProfiles
    with TableInfo<$LifeProfilesTable, LifeProfileData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LifeProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES user_profiles (id)'));
  static const VerificationMeta _lifeScoreMeta =
      const VerificationMeta('lifeScore');
  @override
  late final GeneratedColumn<double> lifeScore = GeneratedColumn<double>(
      'life_score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _identityStatementMeta =
      const VerificationMeta('identityStatement');
  @override
  late final GeneratedColumn<String> identityStatement =
      GeneratedColumn<String>('identity_statement', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _identityTagsMeta =
      const VerificationMeta('identityTags');
  @override
  late final GeneratedColumn<String> identityTags = GeneratedColumn<String>(
      'identity_tags', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _primaryFocusThisYearMeta =
      const VerificationMeta('primaryFocusThisYear');
  @override
  late final GeneratedColumn<String> primaryFocusThisYear =
      GeneratedColumn<String>('primary_focus_this_year', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _whatMustChangeMeta =
      const VerificationMeta('whatMustChange');
  @override
  late final GeneratedColumn<String> whatMustChange = GeneratedColumn<String>(
      'what_must_change', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _alignmentRuleMeta =
      const VerificationMeta('alignmentRule');
  @override
  late final GeneratedColumn<String> alignmentRule = GeneratedColumn<String>(
      'alignment_rule', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _domainWeightsMeta =
      const VerificationMeta('domainWeights');
  @override
  late final GeneratedColumn<String> domainWeights = GeneratedColumn<String>(
      'domain_weights', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        userId,
        lifeScore,
        identityStatement,
        identityTags,
        primaryFocusThisYear,
        whatMustChange,
        alignmentRule,
        domainWeights,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'life_profiles';
  @override
  VerificationContext validateIntegrity(Insertable<LifeProfileData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('life_score')) {
      context.handle(_lifeScoreMeta,
          lifeScore.isAcceptableOrUnknown(data['life_score']!, _lifeScoreMeta));
    } else if (isInserting) {
      context.missing(_lifeScoreMeta);
    }
    if (data.containsKey('identity_statement')) {
      context.handle(
          _identityStatementMeta,
          identityStatement.isAcceptableOrUnknown(
              data['identity_statement']!, _identityStatementMeta));
    }
    if (data.containsKey('identity_tags')) {
      context.handle(
          _identityTagsMeta,
          identityTags.isAcceptableOrUnknown(
              data['identity_tags']!, _identityTagsMeta));
    }
    if (data.containsKey('primary_focus_this_year')) {
      context.handle(
          _primaryFocusThisYearMeta,
          primaryFocusThisYear.isAcceptableOrUnknown(
              data['primary_focus_this_year']!, _primaryFocusThisYearMeta));
    }
    if (data.containsKey('what_must_change')) {
      context.handle(
          _whatMustChangeMeta,
          whatMustChange.isAcceptableOrUnknown(
              data['what_must_change']!, _whatMustChangeMeta));
    }
    if (data.containsKey('alignment_rule')) {
      context.handle(
          _alignmentRuleMeta,
          alignmentRule.isAcceptableOrUnknown(
              data['alignment_rule']!, _alignmentRuleMeta));
    }
    if (data.containsKey('domain_weights')) {
      context.handle(
          _domainWeightsMeta,
          domainWeights.isAcceptableOrUnknown(
              data['domain_weights']!, _domainWeightsMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  LifeProfileData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LifeProfileData(
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      lifeScore: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}life_score'])!,
      identityStatement: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}identity_statement']),
      identityTags: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}identity_tags']),
      primaryFocusThisYear: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}primary_focus_this_year']),
      whatMustChange: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}what_must_change']),
      alignmentRule: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}alignment_rule']),
      domainWeights: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}domain_weights']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LifeProfilesTable createAlias(String alias) {
    return $LifeProfilesTable(attachedDatabase, alias);
  }
}

class LifeProfileData extends DataClass implements Insertable<LifeProfileData> {
  final String userId;
  final double lifeScore;
  final String? identityStatement;
  final String? identityTags;
  final String? primaryFocusThisYear;
  final String? whatMustChange;
  final String? alignmentRule;
  final String? domainWeights;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const LifeProfileData(
      {required this.userId,
      required this.lifeScore,
      this.identityStatement,
      this.identityTags,
      this.primaryFocusThisYear,
      this.whatMustChange,
      this.alignmentRule,
      this.domainWeights,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['life_score'] = Variable<double>(lifeScore);
    if (!nullToAbsent || identityStatement != null) {
      map['identity_statement'] = Variable<String>(identityStatement);
    }
    if (!nullToAbsent || identityTags != null) {
      map['identity_tags'] = Variable<String>(identityTags);
    }
    if (!nullToAbsent || primaryFocusThisYear != null) {
      map['primary_focus_this_year'] = Variable<String>(primaryFocusThisYear);
    }
    if (!nullToAbsent || whatMustChange != null) {
      map['what_must_change'] = Variable<String>(whatMustChange);
    }
    if (!nullToAbsent || alignmentRule != null) {
      map['alignment_rule'] = Variable<String>(alignmentRule);
    }
    if (!nullToAbsent || domainWeights != null) {
      map['domain_weights'] = Variable<String>(domainWeights);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LifeProfilesCompanion toCompanion(bool nullToAbsent) {
    return LifeProfilesCompanion(
      userId: Value(userId),
      lifeScore: Value(lifeScore),
      identityStatement: identityStatement == null && nullToAbsent
          ? const Value.absent()
          : Value(identityStatement),
      identityTags: identityTags == null && nullToAbsent
          ? const Value.absent()
          : Value(identityTags),
      primaryFocusThisYear: primaryFocusThisYear == null && nullToAbsent
          ? const Value.absent()
          : Value(primaryFocusThisYear),
      whatMustChange: whatMustChange == null && nullToAbsent
          ? const Value.absent()
          : Value(whatMustChange),
      alignmentRule: alignmentRule == null && nullToAbsent
          ? const Value.absent()
          : Value(alignmentRule),
      domainWeights: domainWeights == null && nullToAbsent
          ? const Value.absent()
          : Value(domainWeights),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LifeProfileData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LifeProfileData(
      userId: serializer.fromJson<String>(json['userId']),
      lifeScore: serializer.fromJson<double>(json['lifeScore']),
      identityStatement:
          serializer.fromJson<String?>(json['identityStatement']),
      identityTags: serializer.fromJson<String?>(json['identityTags']),
      primaryFocusThisYear:
          serializer.fromJson<String?>(json['primaryFocusThisYear']),
      whatMustChange: serializer.fromJson<String?>(json['whatMustChange']),
      alignmentRule: serializer.fromJson<String?>(json['alignmentRule']),
      domainWeights: serializer.fromJson<String?>(json['domainWeights']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'lifeScore': serializer.toJson<double>(lifeScore),
      'identityStatement': serializer.toJson<String?>(identityStatement),
      'identityTags': serializer.toJson<String?>(identityTags),
      'primaryFocusThisYear': serializer.toJson<String?>(primaryFocusThisYear),
      'whatMustChange': serializer.toJson<String?>(whatMustChange),
      'alignmentRule': serializer.toJson<String?>(alignmentRule),
      'domainWeights': serializer.toJson<String?>(domainWeights),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LifeProfileData copyWith(
          {String? userId,
          double? lifeScore,
          Value<String?> identityStatement = const Value.absent(),
          Value<String?> identityTags = const Value.absent(),
          Value<String?> primaryFocusThisYear = const Value.absent(),
          Value<String?> whatMustChange = const Value.absent(),
          Value<String?> alignmentRule = const Value.absent(),
          Value<String?> domainWeights = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      LifeProfileData(
        userId: userId ?? this.userId,
        lifeScore: lifeScore ?? this.lifeScore,
        identityStatement: identityStatement.present
            ? identityStatement.value
            : this.identityStatement,
        identityTags:
            identityTags.present ? identityTags.value : this.identityTags,
        primaryFocusThisYear: primaryFocusThisYear.present
            ? primaryFocusThisYear.value
            : this.primaryFocusThisYear,
        whatMustChange:
            whatMustChange.present ? whatMustChange.value : this.whatMustChange,
        alignmentRule:
            alignmentRule.present ? alignmentRule.value : this.alignmentRule,
        domainWeights:
            domainWeights.present ? domainWeights.value : this.domainWeights,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LifeProfileData copyWithCompanion(LifeProfilesCompanion data) {
    return LifeProfileData(
      userId: data.userId.present ? data.userId.value : this.userId,
      lifeScore: data.lifeScore.present ? data.lifeScore.value : this.lifeScore,
      identityStatement: data.identityStatement.present
          ? data.identityStatement.value
          : this.identityStatement,
      identityTags: data.identityTags.present
          ? data.identityTags.value
          : this.identityTags,
      primaryFocusThisYear: data.primaryFocusThisYear.present
          ? data.primaryFocusThisYear.value
          : this.primaryFocusThisYear,
      whatMustChange: data.whatMustChange.present
          ? data.whatMustChange.value
          : this.whatMustChange,
      alignmentRule: data.alignmentRule.present
          ? data.alignmentRule.value
          : this.alignmentRule,
      domainWeights: data.domainWeights.present
          ? data.domainWeights.value
          : this.domainWeights,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LifeProfileData(')
          ..write('userId: $userId, ')
          ..write('lifeScore: $lifeScore, ')
          ..write('identityStatement: $identityStatement, ')
          ..write('identityTags: $identityTags, ')
          ..write('primaryFocusThisYear: $primaryFocusThisYear, ')
          ..write('whatMustChange: $whatMustChange, ')
          ..write('alignmentRule: $alignmentRule, ')
          ..write('domainWeights: $domainWeights, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      userId,
      lifeScore,
      identityStatement,
      identityTags,
      primaryFocusThisYear,
      whatMustChange,
      alignmentRule,
      domainWeights,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LifeProfileData &&
          other.userId == this.userId &&
          other.lifeScore == this.lifeScore &&
          other.identityStatement == this.identityStatement &&
          other.identityTags == this.identityTags &&
          other.primaryFocusThisYear == this.primaryFocusThisYear &&
          other.whatMustChange == this.whatMustChange &&
          other.alignmentRule == this.alignmentRule &&
          other.domainWeights == this.domainWeights &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LifeProfilesCompanion extends UpdateCompanion<LifeProfileData> {
  final Value<String> userId;
  final Value<double> lifeScore;
  final Value<String?> identityStatement;
  final Value<String?> identityTags;
  final Value<String?> primaryFocusThisYear;
  final Value<String?> whatMustChange;
  final Value<String?> alignmentRule;
  final Value<String?> domainWeights;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LifeProfilesCompanion({
    this.userId = const Value.absent(),
    this.lifeScore = const Value.absent(),
    this.identityStatement = const Value.absent(),
    this.identityTags = const Value.absent(),
    this.primaryFocusThisYear = const Value.absent(),
    this.whatMustChange = const Value.absent(),
    this.alignmentRule = const Value.absent(),
    this.domainWeights = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LifeProfilesCompanion.insert({
    required String userId,
    required double lifeScore,
    this.identityStatement = const Value.absent(),
    this.identityTags = const Value.absent(),
    this.primaryFocusThisYear = const Value.absent(),
    this.whatMustChange = const Value.absent(),
    this.alignmentRule = const Value.absent(),
    this.domainWeights = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : userId = Value(userId),
        lifeScore = Value(lifeScore),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<LifeProfileData> custom({
    Expression<String>? userId,
    Expression<double>? lifeScore,
    Expression<String>? identityStatement,
    Expression<String>? identityTags,
    Expression<String>? primaryFocusThisYear,
    Expression<String>? whatMustChange,
    Expression<String>? alignmentRule,
    Expression<String>? domainWeights,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (lifeScore != null) 'life_score': lifeScore,
      if (identityStatement != null) 'identity_statement': identityStatement,
      if (identityTags != null) 'identity_tags': identityTags,
      if (primaryFocusThisYear != null)
        'primary_focus_this_year': primaryFocusThisYear,
      if (whatMustChange != null) 'what_must_change': whatMustChange,
      if (alignmentRule != null) 'alignment_rule': alignmentRule,
      if (domainWeights != null) 'domain_weights': domainWeights,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LifeProfilesCompanion copyWith(
      {Value<String>? userId,
      Value<double>? lifeScore,
      Value<String?>? identityStatement,
      Value<String?>? identityTags,
      Value<String?>? primaryFocusThisYear,
      Value<String?>? whatMustChange,
      Value<String?>? alignmentRule,
      Value<String?>? domainWeights,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return LifeProfilesCompanion(
      userId: userId ?? this.userId,
      lifeScore: lifeScore ?? this.lifeScore,
      identityStatement: identityStatement ?? this.identityStatement,
      identityTags: identityTags ?? this.identityTags,
      primaryFocusThisYear: primaryFocusThisYear ?? this.primaryFocusThisYear,
      whatMustChange: whatMustChange ?? this.whatMustChange,
      alignmentRule: alignmentRule ?? this.alignmentRule,
      domainWeights: domainWeights ?? this.domainWeights,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (lifeScore.present) {
      map['life_score'] = Variable<double>(lifeScore.value);
    }
    if (identityStatement.present) {
      map['identity_statement'] = Variable<String>(identityStatement.value);
    }
    if (identityTags.present) {
      map['identity_tags'] = Variable<String>(identityTags.value);
    }
    if (primaryFocusThisYear.present) {
      map['primary_focus_this_year'] =
          Variable<String>(primaryFocusThisYear.value);
    }
    if (whatMustChange.present) {
      map['what_must_change'] = Variable<String>(whatMustChange.value);
    }
    if (alignmentRule.present) {
      map['alignment_rule'] = Variable<String>(alignmentRule.value);
    }
    if (domainWeights.present) {
      map['domain_weights'] = Variable<String>(domainWeights.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LifeProfilesCompanion(')
          ..write('userId: $userId, ')
          ..write('lifeScore: $lifeScore, ')
          ..write('identityStatement: $identityStatement, ')
          ..write('identityTags: $identityTags, ')
          ..write('primaryFocusThisYear: $primaryFocusThisYear, ')
          ..write('whatMustChange: $whatMustChange, ')
          ..write('alignmentRule: $alignmentRule, ')
          ..write('domainWeights: $domainWeights, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LongTermGoalsTable extends LongTermGoals
    with TableInfo<$LongTermGoalsTable, LongTermGoalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LongTermGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _horizonMeta =
      const VerificationMeta('horizon');
  @override
  late final GeneratedColumn<String> horizon = GeneratedColumn<String>(
      'horizon', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _targetDateMeta =
      const VerificationMeta('targetDate');
  @override
  late final GeneratedColumn<String> targetDate = GeneratedColumn<String>(
      'target_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _linkedModuleMeta =
      const VerificationMeta('linkedModule');
  @override
  late final GeneratedColumn<String> linkedModule = GeneratedColumn<String>(
      'linked_module', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _measurableTargetMeta =
      const VerificationMeta('measurableTarget');
  @override
  late final GeneratedColumn<String> measurableTarget = GeneratedColumn<String>(
      'measurable_target', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        horizon,
        title,
        description,
        targetDate,
        linkedModule,
        measurableTarget,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'long_term_goals';
  @override
  VerificationContext validateIntegrity(Insertable<LongTermGoalData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('horizon')) {
      context.handle(_horizonMeta,
          horizon.isAcceptableOrUnknown(data['horizon']!, _horizonMeta));
    } else if (isInserting) {
      context.missing(_horizonMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('target_date')) {
      context.handle(
          _targetDateMeta,
          targetDate.isAcceptableOrUnknown(
              data['target_date']!, _targetDateMeta));
    } else if (isInserting) {
      context.missing(_targetDateMeta);
    }
    if (data.containsKey('linked_module')) {
      context.handle(
          _linkedModuleMeta,
          linkedModule.isAcceptableOrUnknown(
              data['linked_module']!, _linkedModuleMeta));
    }
    if (data.containsKey('measurable_target')) {
      context.handle(
          _measurableTargetMeta,
          measurableTarget.isAcceptableOrUnknown(
              data['measurable_target']!, _measurableTargetMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LongTermGoalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LongTermGoalData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      horizon: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}horizon'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      targetDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}target_date'])!,
      linkedModule: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}linked_module']),
      measurableTarget: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}measurable_target']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $LongTermGoalsTable createAlias(String alias) {
    return $LongTermGoalsTable(attachedDatabase, alias);
  }
}

class LongTermGoalData extends DataClass
    implements Insertable<LongTermGoalData> {
  final String id;
  final String horizon;
  final String title;
  final String description;
  final String targetDate;
  final String? linkedModule;
  final String? measurableTarget;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const LongTermGoalData(
      {required this.id,
      required this.horizon,
      required this.title,
      required this.description,
      required this.targetDate,
      this.linkedModule,
      this.measurableTarget,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['horizon'] = Variable<String>(horizon);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['target_date'] = Variable<String>(targetDate);
    if (!nullToAbsent || linkedModule != null) {
      map['linked_module'] = Variable<String>(linkedModule);
    }
    if (!nullToAbsent || measurableTarget != null) {
      map['measurable_target'] = Variable<String>(measurableTarget);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  LongTermGoalsCompanion toCompanion(bool nullToAbsent) {
    return LongTermGoalsCompanion(
      id: Value(id),
      horizon: Value(horizon),
      title: Value(title),
      description: Value(description),
      targetDate: Value(targetDate),
      linkedModule: linkedModule == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedModule),
      measurableTarget: measurableTarget == null && nullToAbsent
          ? const Value.absent()
          : Value(measurableTarget),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory LongTermGoalData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LongTermGoalData(
      id: serializer.fromJson<String>(json['id']),
      horizon: serializer.fromJson<String>(json['horizon']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      targetDate: serializer.fromJson<String>(json['targetDate']),
      linkedModule: serializer.fromJson<String?>(json['linkedModule']),
      measurableTarget: serializer.fromJson<String?>(json['measurableTarget']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'horizon': serializer.toJson<String>(horizon),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'targetDate': serializer.toJson<String>(targetDate),
      'linkedModule': serializer.toJson<String?>(linkedModule),
      'measurableTarget': serializer.toJson<String?>(measurableTarget),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  LongTermGoalData copyWith(
          {String? id,
          String? horizon,
          String? title,
          String? description,
          String? targetDate,
          Value<String?> linkedModule = const Value.absent(),
          Value<String?> measurableTarget = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      LongTermGoalData(
        id: id ?? this.id,
        horizon: horizon ?? this.horizon,
        title: title ?? this.title,
        description: description ?? this.description,
        targetDate: targetDate ?? this.targetDate,
        linkedModule:
            linkedModule.present ? linkedModule.value : this.linkedModule,
        measurableTarget: measurableTarget.present
            ? measurableTarget.value
            : this.measurableTarget,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  LongTermGoalData copyWithCompanion(LongTermGoalsCompanion data) {
    return LongTermGoalData(
      id: data.id.present ? data.id.value : this.id,
      horizon: data.horizon.present ? data.horizon.value : this.horizon,
      title: data.title.present ? data.title.value : this.title,
      description:
          data.description.present ? data.description.value : this.description,
      targetDate:
          data.targetDate.present ? data.targetDate.value : this.targetDate,
      linkedModule: data.linkedModule.present
          ? data.linkedModule.value
          : this.linkedModule,
      measurableTarget: data.measurableTarget.present
          ? data.measurableTarget.value
          : this.measurableTarget,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LongTermGoalData(')
          ..write('id: $id, ')
          ..write('horizon: $horizon, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('targetDate: $targetDate, ')
          ..write('linkedModule: $linkedModule, ')
          ..write('measurableTarget: $measurableTarget, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, horizon, title, description, targetDate,
      linkedModule, measurableTarget, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LongTermGoalData &&
          other.id == this.id &&
          other.horizon == this.horizon &&
          other.title == this.title &&
          other.description == this.description &&
          other.targetDate == this.targetDate &&
          other.linkedModule == this.linkedModule &&
          other.measurableTarget == this.measurableTarget &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class LongTermGoalsCompanion extends UpdateCompanion<LongTermGoalData> {
  final Value<String> id;
  final Value<String> horizon;
  final Value<String> title;
  final Value<String> description;
  final Value<String> targetDate;
  final Value<String?> linkedModule;
  final Value<String?> measurableTarget;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const LongTermGoalsCompanion({
    this.id = const Value.absent(),
    this.horizon = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.linkedModule = const Value.absent(),
    this.measurableTarget = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LongTermGoalsCompanion.insert({
    required String id,
    required String horizon,
    this.title = const Value.absent(),
    required String description,
    required String targetDate,
    this.linkedModule = const Value.absent(),
    this.measurableTarget = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        horizon = Value(horizon),
        description = Value(description),
        targetDate = Value(targetDate),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<LongTermGoalData> custom({
    Expression<String>? id,
    Expression<String>? horizon,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? targetDate,
    Expression<String>? linkedModule,
    Expression<String>? measurableTarget,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (horizon != null) 'horizon': horizon,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (targetDate != null) 'target_date': targetDate,
      if (linkedModule != null) 'linked_module': linkedModule,
      if (measurableTarget != null) 'measurable_target': measurableTarget,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LongTermGoalsCompanion copyWith(
      {Value<String>? id,
      Value<String>? horizon,
      Value<String>? title,
      Value<String>? description,
      Value<String>? targetDate,
      Value<String?>? linkedModule,
      Value<String?>? measurableTarget,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return LongTermGoalsCompanion(
      id: id ?? this.id,
      horizon: horizon ?? this.horizon,
      title: title ?? this.title,
      description: description ?? this.description,
      targetDate: targetDate ?? this.targetDate,
      linkedModule: linkedModule ?? this.linkedModule,
      measurableTarget: measurableTarget ?? this.measurableTarget,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (horizon.present) {
      map['horizon'] = Variable<String>(horizon.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(targetDate.value);
    }
    if (linkedModule.present) {
      map['linked_module'] = Variable<String>(linkedModule.value);
    }
    if (measurableTarget.present) {
      map['measurable_target'] = Variable<String>(measurableTarget.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LongTermGoalsCompanion(')
          ..write('id: $id, ')
          ..write('horizon: $horizon, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('targetDate: $targetDate, ')
          ..write('linkedModule: $linkedModule, ')
          ..write('measurableTarget: $measurableTarget, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalProgressLogsTable extends GoalProgressLogs
    with TableInfo<$GoalProgressLogsTable, GoalProgressLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalProgressLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
      'goal_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES long_term_goals (id)'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _progressPercentMeta =
      const VerificationMeta('progressPercent');
  @override
  late final GeneratedColumn<double> progressPercent = GeneratedColumn<double>(
      'progress_percent', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, goalId, date, progressPercent, createdAt, updatedAt, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_progress_logs';
  @override
  VerificationContext validateIntegrity(
      Insertable<GoalProgressLogData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('goal_id')) {
      context.handle(_goalIdMeta,
          goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta));
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('progress_percent')) {
      context.handle(
          _progressPercentMeta,
          progressPercent.isAcceptableOrUnknown(
              data['progress_percent']!, _progressPercentMeta));
    } else if (isInserting) {
      context.missing(_progressPercentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GoalProgressLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalProgressLogData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      goalId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      progressPercent: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}progress_percent'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $GoalProgressLogsTable createAlias(String alias) {
    return $GoalProgressLogsTable(attachedDatabase, alias);
  }
}

class GoalProgressLogData extends DataClass
    implements Insertable<GoalProgressLogData> {
  final String id;
  final String goalId;
  final String date;
  final double progressPercent;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const GoalProgressLogData(
      {required this.id,
      required this.goalId,
      required this.date,
      required this.progressPercent,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['goal_id'] = Variable<String>(goalId);
    map['date'] = Variable<String>(date);
    map['progress_percent'] = Variable<double>(progressPercent);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  GoalProgressLogsCompanion toCompanion(bool nullToAbsent) {
    return GoalProgressLogsCompanion(
      id: Value(id),
      goalId: Value(goalId),
      date: Value(date),
      progressPercent: Value(progressPercent),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory GoalProgressLogData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalProgressLogData(
      id: serializer.fromJson<String>(json['id']),
      goalId: serializer.fromJson<String>(json['goalId']),
      date: serializer.fromJson<String>(json['date']),
      progressPercent: serializer.fromJson<double>(json['progressPercent']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'goalId': serializer.toJson<String>(goalId),
      'date': serializer.toJson<String>(date),
      'progressPercent': serializer.toJson<double>(progressPercent),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  GoalProgressLogData copyWith(
          {String? id,
          String? goalId,
          String? date,
          double? progressPercent,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      GoalProgressLogData(
        id: id ?? this.id,
        goalId: goalId ?? this.goalId,
        date: date ?? this.date,
        progressPercent: progressPercent ?? this.progressPercent,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  GoalProgressLogData copyWithCompanion(GoalProgressLogsCompanion data) {
    return GoalProgressLogData(
      id: data.id.present ? data.id.value : this.id,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      date: data.date.present ? data.date.value : this.date,
      progressPercent: data.progressPercent.present
          ? data.progressPercent.value
          : this.progressPercent,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalProgressLogData(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('date: $date, ')
          ..write('progressPercent: $progressPercent, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, goalId, date, progressPercent, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalProgressLogData &&
          other.id == this.id &&
          other.goalId == this.goalId &&
          other.date == this.date &&
          other.progressPercent == this.progressPercent &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class GoalProgressLogsCompanion extends UpdateCompanion<GoalProgressLogData> {
  final Value<String> id;
  final Value<String> goalId;
  final Value<String> date;
  final Value<double> progressPercent;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const GoalProgressLogsCompanion({
    this.id = const Value.absent(),
    this.goalId = const Value.absent(),
    this.date = const Value.absent(),
    this.progressPercent = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalProgressLogsCompanion.insert({
    required String id,
    required String goalId,
    required String date,
    required double progressPercent,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        goalId = Value(goalId),
        date = Value(date),
        progressPercent = Value(progressPercent),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<GoalProgressLogData> custom({
    Expression<String>? id,
    Expression<String>? goalId,
    Expression<String>? date,
    Expression<double>? progressPercent,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (goalId != null) 'goal_id': goalId,
      if (date != null) 'date': date,
      if (progressPercent != null) 'progress_percent': progressPercent,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalProgressLogsCompanion copyWith(
      {Value<String>? id,
      Value<String>? goalId,
      Value<String>? date,
      Value<double>? progressPercent,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return GoalProgressLogsCompanion(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      date: date ?? this.date,
      progressPercent: progressPercent ?? this.progressPercent,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (progressPercent.present) {
      map['progress_percent'] = Variable<double>(progressPercent.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalProgressLogsCompanion(')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('date: $date, ')
          ..write('progressPercent: $progressPercent, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyAlignmentLogsTable extends DailyAlignmentLogs
    with TableInfo<$DailyAlignmentLogsTable, DailyAlignmentLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyAlignmentLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _alignmentScoreMeta =
      const VerificationMeta('alignmentScore');
  @override
  late final GeneratedColumn<double> alignmentScore = GeneratedColumn<double>(
      'alignment_score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, date, alignmentScore, createdAt, updatedAt, deletedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_alignment_logs';
  @override
  VerificationContext validateIntegrity(
      Insertable<DailyAlignmentLogData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('alignment_score')) {
      context.handle(
          _alignmentScoreMeta,
          alignmentScore.isAcceptableOrUnknown(
              data['alignment_score']!, _alignmentScoreMeta));
    } else if (isInserting) {
      context.missing(_alignmentScoreMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyAlignmentLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyAlignmentLogData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      alignmentScore: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}alignment_score'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $DailyAlignmentLogsTable createAlias(String alias) {
    return $DailyAlignmentLogsTable(attachedDatabase, alias);
  }
}

class DailyAlignmentLogData extends DataClass
    implements Insertable<DailyAlignmentLogData> {
  final String id;
  final String date;
  final double alignmentScore;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const DailyAlignmentLogData(
      {required this.id,
      required this.date,
      required this.alignmentScore,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['alignment_score'] = Variable<double>(alignmentScore);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  DailyAlignmentLogsCompanion toCompanion(bool nullToAbsent) {
    return DailyAlignmentLogsCompanion(
      id: Value(id),
      date: Value(date),
      alignmentScore: Value(alignmentScore),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory DailyAlignmentLogData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyAlignmentLogData(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      alignmentScore: serializer.fromJson<double>(json['alignmentScore']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'alignmentScore': serializer.toJson<double>(alignmentScore),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  DailyAlignmentLogData copyWith(
          {String? id,
          String? date,
          double? alignmentScore,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      DailyAlignmentLogData(
        id: id ?? this.id,
        date: date ?? this.date,
        alignmentScore: alignmentScore ?? this.alignmentScore,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  DailyAlignmentLogData copyWithCompanion(DailyAlignmentLogsCompanion data) {
    return DailyAlignmentLogData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      alignmentScore: data.alignmentScore.present
          ? data.alignmentScore.value
          : this.alignmentScore,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyAlignmentLogData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('alignmentScore: $alignmentScore, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, date, alignmentScore, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyAlignmentLogData &&
          other.id == this.id &&
          other.date == this.date &&
          other.alignmentScore == this.alignmentScore &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class DailyAlignmentLogsCompanion
    extends UpdateCompanion<DailyAlignmentLogData> {
  final Value<String> id;
  final Value<String> date;
  final Value<double> alignmentScore;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const DailyAlignmentLogsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.alignmentScore = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyAlignmentLogsCompanion.insert({
    required String id,
    required String date,
    required double alignmentScore,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        date = Value(date),
        alignmentScore = Value(alignmentScore),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<DailyAlignmentLogData> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<double>? alignmentScore,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (alignmentScore != null) 'alignment_score': alignmentScore,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyAlignmentLogsCompanion copyWith(
      {Value<String>? id,
      Value<String>? date,
      Value<double>? alignmentScore,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return DailyAlignmentLogsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      alignmentScore: alignmentScore ?? this.alignmentScore,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (alignmentScore.present) {
      map['alignment_score'] = Variable<double>(alignmentScore.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyAlignmentLogsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('alignmentScore: $alignmentScore, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutinesTable extends Routines
    with TableInfo<$RoutinesTable, RoutineData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _moduleTypeMeta =
      const VerificationMeta('moduleType');
  @override
  late final GeneratedColumn<String> moduleType = GeneratedColumn<String>(
      'module_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _frequencyMeta =
      const VerificationMeta('frequency');
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
      'frequency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _frequencyTypeMeta =
      const VerificationMeta('frequencyType');
  @override
  late final GeneratedColumn<String> frequencyType = GeneratedColumn<String>(
      'frequency_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('daily'));
  static const VerificationMeta _specificDaysMeta =
      const VerificationMeta('specificDays');
  @override
  late final GeneratedColumn<String> specificDays = GeneratedColumn<String>(
      'specific_days', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _criticalMeta =
      const VerificationMeta('critical');
  @override
  late final GeneratedColumn<bool> critical = GeneratedColumn<bool>(
      'critical', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("critical" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _streakTypeMeta =
      const VerificationMeta('streakType');
  @override
  late final GeneratedColumn<String> streakType = GeneratedColumn<String>(
      'streak_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('strict'));
  static const VerificationMeta _metadataJsonMeta =
      const VerificationMeta('metadataJson');
  @override
  late final GeneratedColumn<String> metadataJson = GeneratedColumn<String>(
      'metadata_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        moduleType,
        name,
        frequency,
        frequencyType,
        specificDays,
        critical,
        streakType,
        metadataJson,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routines';
  @override
  VerificationContext validateIntegrity(Insertable<RoutineData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('module_type')) {
      context.handle(
          _moduleTypeMeta,
          moduleType.isAcceptableOrUnknown(
              data['module_type']!, _moduleTypeMeta));
    } else if (isInserting) {
      context.missing(_moduleTypeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('frequency')) {
      context.handle(_frequencyMeta,
          frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta));
    } else if (isInserting) {
      context.missing(_frequencyMeta);
    }
    if (data.containsKey('frequency_type')) {
      context.handle(
          _frequencyTypeMeta,
          frequencyType.isAcceptableOrUnknown(
              data['frequency_type']!, _frequencyTypeMeta));
    }
    if (data.containsKey('specific_days')) {
      context.handle(
          _specificDaysMeta,
          specificDays.isAcceptableOrUnknown(
              data['specific_days']!, _specificDaysMeta));
    }
    if (data.containsKey('critical')) {
      context.handle(_criticalMeta,
          critical.isAcceptableOrUnknown(data['critical']!, _criticalMeta));
    }
    if (data.containsKey('streak_type')) {
      context.handle(
          _streakTypeMeta,
          streakType.isAcceptableOrUnknown(
              data['streak_type']!, _streakTypeMeta));
    }
    if (data.containsKey('metadata_json')) {
      context.handle(
          _metadataJsonMeta,
          metadataJson.isAcceptableOrUnknown(
              data['metadata_json']!, _metadataJsonMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      moduleType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}module_type'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      frequency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}frequency'])!,
      frequencyType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}frequency_type'])!,
      specificDays: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}specific_days'])!,
      critical: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}critical'])!,
      streakType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}streak_type'])!,
      metadataJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}metadata_json'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $RoutinesTable createAlias(String alias) {
    return $RoutinesTable(attachedDatabase, alias);
  }
}

class RoutineData extends DataClass implements Insertable<RoutineData> {
  final String id;
  final String moduleType;
  final String name;
  final String frequency;
  final String frequencyType;
  final String specificDays;
  final bool critical;
  final String streakType;

  /// Free-form JSON metadata bag. Used in v12+ to carry forward features
  /// without re-migrating the schema for every addition:
  ///   - sealed `RoutineType` payload (Checkbox / Quantity / Duration /
  ///     TargetByDate) — Faz 1.2
  ///   - `ReminderRule[]` schedule + habit-stacking triggers — Faz 1.1
  ///   - `trackerLinkIds: []` for auto-completion plumbing — Faz 1.3
  /// Always reads as a valid JSON object (default '{}'), so callers can
  /// safely `jsonDecode` without null-check ceremony.
  final String metadataJson;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const RoutineData(
      {required this.id,
      required this.moduleType,
      required this.name,
      required this.frequency,
      required this.frequencyType,
      required this.specificDays,
      required this.critical,
      required this.streakType,
      required this.metadataJson,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['module_type'] = Variable<String>(moduleType);
    map['name'] = Variable<String>(name);
    map['frequency'] = Variable<String>(frequency);
    map['frequency_type'] = Variable<String>(frequencyType);
    map['specific_days'] = Variable<String>(specificDays);
    map['critical'] = Variable<bool>(critical);
    map['streak_type'] = Variable<String>(streakType);
    map['metadata_json'] = Variable<String>(metadataJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  RoutinesCompanion toCompanion(bool nullToAbsent) {
    return RoutinesCompanion(
      id: Value(id),
      moduleType: Value(moduleType),
      name: Value(name),
      frequency: Value(frequency),
      frequencyType: Value(frequencyType),
      specificDays: Value(specificDays),
      critical: Value(critical),
      streakType: Value(streakType),
      metadataJson: Value(metadataJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory RoutineData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineData(
      id: serializer.fromJson<String>(json['id']),
      moduleType: serializer.fromJson<String>(json['moduleType']),
      name: serializer.fromJson<String>(json['name']),
      frequency: serializer.fromJson<String>(json['frequency']),
      frequencyType: serializer.fromJson<String>(json['frequencyType']),
      specificDays: serializer.fromJson<String>(json['specificDays']),
      critical: serializer.fromJson<bool>(json['critical']),
      streakType: serializer.fromJson<String>(json['streakType']),
      metadataJson: serializer.fromJson<String>(json['metadataJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'moduleType': serializer.toJson<String>(moduleType),
      'name': serializer.toJson<String>(name),
      'frequency': serializer.toJson<String>(frequency),
      'frequencyType': serializer.toJson<String>(frequencyType),
      'specificDays': serializer.toJson<String>(specificDays),
      'critical': serializer.toJson<bool>(critical),
      'streakType': serializer.toJson<String>(streakType),
      'metadataJson': serializer.toJson<String>(metadataJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  RoutineData copyWith(
          {String? id,
          String? moduleType,
          String? name,
          String? frequency,
          String? frequencyType,
          String? specificDays,
          bool? critical,
          String? streakType,
          String? metadataJson,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      RoutineData(
        id: id ?? this.id,
        moduleType: moduleType ?? this.moduleType,
        name: name ?? this.name,
        frequency: frequency ?? this.frequency,
        frequencyType: frequencyType ?? this.frequencyType,
        specificDays: specificDays ?? this.specificDays,
        critical: critical ?? this.critical,
        streakType: streakType ?? this.streakType,
        metadataJson: metadataJson ?? this.metadataJson,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  RoutineData copyWithCompanion(RoutinesCompanion data) {
    return RoutineData(
      id: data.id.present ? data.id.value : this.id,
      moduleType:
          data.moduleType.present ? data.moduleType.value : this.moduleType,
      name: data.name.present ? data.name.value : this.name,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      frequencyType: data.frequencyType.present
          ? data.frequencyType.value
          : this.frequencyType,
      specificDays: data.specificDays.present
          ? data.specificDays.value
          : this.specificDays,
      critical: data.critical.present ? data.critical.value : this.critical,
      streakType:
          data.streakType.present ? data.streakType.value : this.streakType,
      metadataJson: data.metadataJson.present
          ? data.metadataJson.value
          : this.metadataJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineData(')
          ..write('id: $id, ')
          ..write('moduleType: $moduleType, ')
          ..write('name: $name, ')
          ..write('frequency: $frequency, ')
          ..write('frequencyType: $frequencyType, ')
          ..write('specificDays: $specificDays, ')
          ..write('critical: $critical, ')
          ..write('streakType: $streakType, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      moduleType,
      name,
      frequency,
      frequencyType,
      specificDays,
      critical,
      streakType,
      metadataJson,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineData &&
          other.id == this.id &&
          other.moduleType == this.moduleType &&
          other.name == this.name &&
          other.frequency == this.frequency &&
          other.frequencyType == this.frequencyType &&
          other.specificDays == this.specificDays &&
          other.critical == this.critical &&
          other.streakType == this.streakType &&
          other.metadataJson == this.metadataJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class RoutinesCompanion extends UpdateCompanion<RoutineData> {
  final Value<String> id;
  final Value<String> moduleType;
  final Value<String> name;
  final Value<String> frequency;
  final Value<String> frequencyType;
  final Value<String> specificDays;
  final Value<bool> critical;
  final Value<String> streakType;
  final Value<String> metadataJson;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const RoutinesCompanion({
    this.id = const Value.absent(),
    this.moduleType = const Value.absent(),
    this.name = const Value.absent(),
    this.frequency = const Value.absent(),
    this.frequencyType = const Value.absent(),
    this.specificDays = const Value.absent(),
    this.critical = const Value.absent(),
    this.streakType = const Value.absent(),
    this.metadataJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutinesCompanion.insert({
    required String id,
    required String moduleType,
    required String name,
    required String frequency,
    this.frequencyType = const Value.absent(),
    this.specificDays = const Value.absent(),
    this.critical = const Value.absent(),
    this.streakType = const Value.absent(),
    this.metadataJson = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        moduleType = Value(moduleType),
        name = Value(name),
        frequency = Value(frequency),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<RoutineData> custom({
    Expression<String>? id,
    Expression<String>? moduleType,
    Expression<String>? name,
    Expression<String>? frequency,
    Expression<String>? frequencyType,
    Expression<String>? specificDays,
    Expression<bool>? critical,
    Expression<String>? streakType,
    Expression<String>? metadataJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (moduleType != null) 'module_type': moduleType,
      if (name != null) 'name': name,
      if (frequency != null) 'frequency': frequency,
      if (frequencyType != null) 'frequency_type': frequencyType,
      if (specificDays != null) 'specific_days': specificDays,
      if (critical != null) 'critical': critical,
      if (streakType != null) 'streak_type': streakType,
      if (metadataJson != null) 'metadata_json': metadataJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutinesCompanion copyWith(
      {Value<String>? id,
      Value<String>? moduleType,
      Value<String>? name,
      Value<String>? frequency,
      Value<String>? frequencyType,
      Value<String>? specificDays,
      Value<bool>? critical,
      Value<String>? streakType,
      Value<String>? metadataJson,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return RoutinesCompanion(
      id: id ?? this.id,
      moduleType: moduleType ?? this.moduleType,
      name: name ?? this.name,
      frequency: frequency ?? this.frequency,
      frequencyType: frequencyType ?? this.frequencyType,
      specificDays: specificDays ?? this.specificDays,
      critical: critical ?? this.critical,
      streakType: streakType ?? this.streakType,
      metadataJson: metadataJson ?? this.metadataJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (moduleType.present) {
      map['module_type'] = Variable<String>(moduleType.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (frequencyType.present) {
      map['frequency_type'] = Variable<String>(frequencyType.value);
    }
    if (specificDays.present) {
      map['specific_days'] = Variable<String>(specificDays.value);
    }
    if (critical.present) {
      map['critical'] = Variable<bool>(critical.value);
    }
    if (streakType.present) {
      map['streak_type'] = Variable<String>(streakType.value);
    }
    if (metadataJson.present) {
      map['metadata_json'] = Variable<String>(metadataJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutinesCompanion(')
          ..write('id: $id, ')
          ..write('moduleType: $moduleType, ')
          ..write('name: $name, ')
          ..write('frequency: $frequency, ')
          ..write('frequencyType: $frequencyType, ')
          ..write('specificDays: $specificDays, ')
          ..write('critical: $critical, ')
          ..write('streakType: $streakType, ')
          ..write('metadataJson: $metadataJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RoutineLogsTable extends RoutineLogs
    with TableInfo<$RoutineLogsTable, RoutineLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoutineLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _routineIdMeta =
      const VerificationMeta('routineId');
  @override
  late final GeneratedColumn<String> routineId = GeneratedColumn<String>(
      'routine_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES routines (id)'));
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _completedMeta =
      const VerificationMeta('completed');
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
      'completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("completed" IN (0, 1))'));
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
      'value', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        routineId,
        date,
        completed,
        value,
        note,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'routine_logs';
  @override
  VerificationContext validateIntegrity(Insertable<RoutineLogData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('routine_id')) {
      context.handle(_routineIdMeta,
          routineId.isAcceptableOrUnknown(data['routine_id']!, _routineIdMeta));
    } else if (isInserting) {
      context.missing(_routineIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('completed')) {
      context.handle(_completedMeta,
          completed.isAcceptableOrUnknown(data['completed']!, _completedMeta));
    } else if (isInserting) {
      context.missing(_completedMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RoutineLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RoutineLogData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      routineId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}routine_id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      completed: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}completed'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}value']),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $RoutineLogsTable createAlias(String alias) {
    return $RoutineLogsTable(attachedDatabase, alias);
  }
}

class RoutineLogData extends DataClass implements Insertable<RoutineLogData> {
  final String id;
  final String routineId;
  final String date;
  final bool completed;

  /// Faz 1.2.3 — per-day value for Quantity / Duration / TargetByDate
  /// routine types. Null for Checkbox routines (which only need
  /// `completed`). When set, detail screen heatmap intensity scales
  /// by value vs target ratio; "%75 tamamlandı" badges become possible.
  final double? value;

  /// Optional free-text note for the day's completion ("yoğun gün,
  /// yarım tamamladım"). Surfaces in the future routine-detail log list.
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const RoutineLogData(
      {required this.id,
      required this.routineId,
      required this.date,
      required this.completed,
      this.value,
      this.note,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['routine_id'] = Variable<String>(routineId);
    map['date'] = Variable<String>(date);
    map['completed'] = Variable<bool>(completed);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<double>(value);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  RoutineLogsCompanion toCompanion(bool nullToAbsent) {
    return RoutineLogsCompanion(
      id: Value(id),
      routineId: Value(routineId),
      date: Value(date),
      completed: Value(completed),
      value:
          value == null && nullToAbsent ? const Value.absent() : Value(value),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory RoutineLogData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RoutineLogData(
      id: serializer.fromJson<String>(json['id']),
      routineId: serializer.fromJson<String>(json['routineId']),
      date: serializer.fromJson<String>(json['date']),
      completed: serializer.fromJson<bool>(json['completed']),
      value: serializer.fromJson<double?>(json['value']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'routineId': serializer.toJson<String>(routineId),
      'date': serializer.toJson<String>(date),
      'completed': serializer.toJson<bool>(completed),
      'value': serializer.toJson<double?>(value),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  RoutineLogData copyWith(
          {String? id,
          String? routineId,
          String? date,
          bool? completed,
          Value<double?> value = const Value.absent(),
          Value<String?> note = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      RoutineLogData(
        id: id ?? this.id,
        routineId: routineId ?? this.routineId,
        date: date ?? this.date,
        completed: completed ?? this.completed,
        value: value.present ? value.value : this.value,
        note: note.present ? note.value : this.note,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  RoutineLogData copyWithCompanion(RoutineLogsCompanion data) {
    return RoutineLogData(
      id: data.id.present ? data.id.value : this.id,
      routineId: data.routineId.present ? data.routineId.value : this.routineId,
      date: data.date.present ? data.date.value : this.date,
      completed: data.completed.present ? data.completed.value : this.completed,
      value: data.value.present ? data.value.value : this.value,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RoutineLogData(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('date: $date, ')
          ..write('completed: $completed, ')
          ..write('value: $value, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, routineId, date, completed, value, note,
      createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RoutineLogData &&
          other.id == this.id &&
          other.routineId == this.routineId &&
          other.date == this.date &&
          other.completed == this.completed &&
          other.value == this.value &&
          other.note == this.note &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class RoutineLogsCompanion extends UpdateCompanion<RoutineLogData> {
  final Value<String> id;
  final Value<String> routineId;
  final Value<String> date;
  final Value<bool> completed;
  final Value<double?> value;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const RoutineLogsCompanion({
    this.id = const Value.absent(),
    this.routineId = const Value.absent(),
    this.date = const Value.absent(),
    this.completed = const Value.absent(),
    this.value = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoutineLogsCompanion.insert({
    required String id,
    required String routineId,
    required String date,
    required bool completed,
    this.value = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        routineId = Value(routineId),
        date = Value(date),
        completed = Value(completed),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<RoutineLogData> custom({
    Expression<String>? id,
    Expression<String>? routineId,
    Expression<String>? date,
    Expression<bool>? completed,
    Expression<double>? value,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routineId != null) 'routine_id': routineId,
      if (date != null) 'date': date,
      if (completed != null) 'completed': completed,
      if (value != null) 'value': value,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoutineLogsCompanion copyWith(
      {Value<String>? id,
      Value<String>? routineId,
      Value<String>? date,
      Value<bool>? completed,
      Value<double?>? value,
      Value<String?>? note,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return RoutineLogsCompanion(
      id: id ?? this.id,
      routineId: routineId ?? this.routineId,
      date: date ?? this.date,
      completed: completed ?? this.completed,
      value: value ?? this.value,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (routineId.present) {
      map['routine_id'] = Variable<String>(routineId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoutineLogsCompanion(')
          ..write('id: $id, ')
          ..write('routineId: $routineId, ')
          ..write('date: $date, ')
          ..write('completed: $completed, ')
          ..write('value: $value, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyEntriesTable extends DailyEntries
    with TableInfo<$DailyEntriesTable, DailyEntryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _hasHealthEntryMeta =
      const VerificationMeta('hasHealthEntry');
  @override
  late final GeneratedColumn<bool> hasHealthEntry = GeneratedColumn<bool>(
      'has_health_entry', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("has_health_entry" IN (0, 1))'));
  static const VerificationMeta _hasEducationEntryMeta =
      const VerificationMeta('hasEducationEntry');
  @override
  late final GeneratedColumn<bool> hasEducationEntry = GeneratedColumn<bool>(
      'has_education_entry', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("has_education_entry" IN (0, 1))'));
  static const VerificationMeta _hasFinanceEntryMeta =
      const VerificationMeta('hasFinanceEntry');
  @override
  late final GeneratedColumn<bool> hasFinanceEntry = GeneratedColumn<bool>(
      'has_finance_entry', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("has_finance_entry" IN (0, 1))'));
  static const VerificationMeta _hasLifeEntryMeta =
      const VerificationMeta('hasLifeEntry');
  @override
  late final GeneratedColumn<bool> hasLifeEntry = GeneratedColumn<bool>(
      'has_life_entry', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("has_life_entry" IN (0, 1))'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        date,
        hasHealthEntry,
        hasEducationEntry,
        hasFinanceEntry,
        hasLifeEntry,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_entries';
  @override
  VerificationContext validateIntegrity(Insertable<DailyEntryData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('has_health_entry')) {
      context.handle(
          _hasHealthEntryMeta,
          hasHealthEntry.isAcceptableOrUnknown(
              data['has_health_entry']!, _hasHealthEntryMeta));
    } else if (isInserting) {
      context.missing(_hasHealthEntryMeta);
    }
    if (data.containsKey('has_education_entry')) {
      context.handle(
          _hasEducationEntryMeta,
          hasEducationEntry.isAcceptableOrUnknown(
              data['has_education_entry']!, _hasEducationEntryMeta));
    } else if (isInserting) {
      context.missing(_hasEducationEntryMeta);
    }
    if (data.containsKey('has_finance_entry')) {
      context.handle(
          _hasFinanceEntryMeta,
          hasFinanceEntry.isAcceptableOrUnknown(
              data['has_finance_entry']!, _hasFinanceEntryMeta));
    } else if (isInserting) {
      context.missing(_hasFinanceEntryMeta);
    }
    if (data.containsKey('has_life_entry')) {
      context.handle(
          _hasLifeEntryMeta,
          hasLifeEntry.isAcceptableOrUnknown(
              data['has_life_entry']!, _hasLifeEntryMeta));
    } else if (isInserting) {
      context.missing(_hasLifeEntryMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyEntryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyEntryData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      hasHealthEntry: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}has_health_entry'])!,
      hasEducationEntry: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}has_education_entry'])!,
      hasFinanceEntry: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}has_finance_entry'])!,
      hasLifeEntry: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}has_life_entry'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $DailyEntriesTable createAlias(String alias) {
    return $DailyEntriesTable(attachedDatabase, alias);
  }
}

class DailyEntryData extends DataClass implements Insertable<DailyEntryData> {
  final String id;
  final String date;
  final bool hasHealthEntry;
  final bool hasEducationEntry;
  final bool hasFinanceEntry;
  final bool hasLifeEntry;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const DailyEntryData(
      {required this.id,
      required this.date,
      required this.hasHealthEntry,
      required this.hasEducationEntry,
      required this.hasFinanceEntry,
      required this.hasLifeEntry,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['has_health_entry'] = Variable<bool>(hasHealthEntry);
    map['has_education_entry'] = Variable<bool>(hasEducationEntry);
    map['has_finance_entry'] = Variable<bool>(hasFinanceEntry);
    map['has_life_entry'] = Variable<bool>(hasLifeEntry);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  DailyEntriesCompanion toCompanion(bool nullToAbsent) {
    return DailyEntriesCompanion(
      id: Value(id),
      date: Value(date),
      hasHealthEntry: Value(hasHealthEntry),
      hasEducationEntry: Value(hasEducationEntry),
      hasFinanceEntry: Value(hasFinanceEntry),
      hasLifeEntry: Value(hasLifeEntry),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory DailyEntryData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyEntryData(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      hasHealthEntry: serializer.fromJson<bool>(json['hasHealthEntry']),
      hasEducationEntry: serializer.fromJson<bool>(json['hasEducationEntry']),
      hasFinanceEntry: serializer.fromJson<bool>(json['hasFinanceEntry']),
      hasLifeEntry: serializer.fromJson<bool>(json['hasLifeEntry']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'hasHealthEntry': serializer.toJson<bool>(hasHealthEntry),
      'hasEducationEntry': serializer.toJson<bool>(hasEducationEntry),
      'hasFinanceEntry': serializer.toJson<bool>(hasFinanceEntry),
      'hasLifeEntry': serializer.toJson<bool>(hasLifeEntry),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  DailyEntryData copyWith(
          {String? id,
          String? date,
          bool? hasHealthEntry,
          bool? hasEducationEntry,
          bool? hasFinanceEntry,
          bool? hasLifeEntry,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      DailyEntryData(
        id: id ?? this.id,
        date: date ?? this.date,
        hasHealthEntry: hasHealthEntry ?? this.hasHealthEntry,
        hasEducationEntry: hasEducationEntry ?? this.hasEducationEntry,
        hasFinanceEntry: hasFinanceEntry ?? this.hasFinanceEntry,
        hasLifeEntry: hasLifeEntry ?? this.hasLifeEntry,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  DailyEntryData copyWithCompanion(DailyEntriesCompanion data) {
    return DailyEntryData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      hasHealthEntry: data.hasHealthEntry.present
          ? data.hasHealthEntry.value
          : this.hasHealthEntry,
      hasEducationEntry: data.hasEducationEntry.present
          ? data.hasEducationEntry.value
          : this.hasEducationEntry,
      hasFinanceEntry: data.hasFinanceEntry.present
          ? data.hasFinanceEntry.value
          : this.hasFinanceEntry,
      hasLifeEntry: data.hasLifeEntry.present
          ? data.hasLifeEntry.value
          : this.hasLifeEntry,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyEntryData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('hasHealthEntry: $hasHealthEntry, ')
          ..write('hasEducationEntry: $hasEducationEntry, ')
          ..write('hasFinanceEntry: $hasFinanceEntry, ')
          ..write('hasLifeEntry: $hasLifeEntry, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, hasHealthEntry, hasEducationEntry,
      hasFinanceEntry, hasLifeEntry, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyEntryData &&
          other.id == this.id &&
          other.date == this.date &&
          other.hasHealthEntry == this.hasHealthEntry &&
          other.hasEducationEntry == this.hasEducationEntry &&
          other.hasFinanceEntry == this.hasFinanceEntry &&
          other.hasLifeEntry == this.hasLifeEntry &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class DailyEntriesCompanion extends UpdateCompanion<DailyEntryData> {
  final Value<String> id;
  final Value<String> date;
  final Value<bool> hasHealthEntry;
  final Value<bool> hasEducationEntry;
  final Value<bool> hasFinanceEntry;
  final Value<bool> hasLifeEntry;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const DailyEntriesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.hasHealthEntry = const Value.absent(),
    this.hasEducationEntry = const Value.absent(),
    this.hasFinanceEntry = const Value.absent(),
    this.hasLifeEntry = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyEntriesCompanion.insert({
    required String id,
    required String date,
    required bool hasHealthEntry,
    required bool hasEducationEntry,
    required bool hasFinanceEntry,
    required bool hasLifeEntry,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        date = Value(date),
        hasHealthEntry = Value(hasHealthEntry),
        hasEducationEntry = Value(hasEducationEntry),
        hasFinanceEntry = Value(hasFinanceEntry),
        hasLifeEntry = Value(hasLifeEntry),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<DailyEntryData> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<bool>? hasHealthEntry,
    Expression<bool>? hasEducationEntry,
    Expression<bool>? hasFinanceEntry,
    Expression<bool>? hasLifeEntry,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (hasHealthEntry != null) 'has_health_entry': hasHealthEntry,
      if (hasEducationEntry != null) 'has_education_entry': hasEducationEntry,
      if (hasFinanceEntry != null) 'has_finance_entry': hasFinanceEntry,
      if (hasLifeEntry != null) 'has_life_entry': hasLifeEntry,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyEntriesCompanion copyWith(
      {Value<String>? id,
      Value<String>? date,
      Value<bool>? hasHealthEntry,
      Value<bool>? hasEducationEntry,
      Value<bool>? hasFinanceEntry,
      Value<bool>? hasLifeEntry,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return DailyEntriesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      hasHealthEntry: hasHealthEntry ?? this.hasHealthEntry,
      hasEducationEntry: hasEducationEntry ?? this.hasEducationEntry,
      hasFinanceEntry: hasFinanceEntry ?? this.hasFinanceEntry,
      hasLifeEntry: hasLifeEntry ?? this.hasLifeEntry,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (hasHealthEntry.present) {
      map['has_health_entry'] = Variable<bool>(hasHealthEntry.value);
    }
    if (hasEducationEntry.present) {
      map['has_education_entry'] = Variable<bool>(hasEducationEntry.value);
    }
    if (hasFinanceEntry.present) {
      map['has_finance_entry'] = Variable<bool>(hasFinanceEntry.value);
    }
    if (hasLifeEntry.present) {
      map['has_life_entry'] = Variable<bool>(hasLifeEntry.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyEntriesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('hasHealthEntry: $hasHealthEntry, ')
          ..write('hasEducationEntry: $hasEducationEntry, ')
          ..write('hasFinanceEntry: $hasFinanceEntry, ')
          ..write('hasLifeEntry: $hasLifeEntry, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LegacyWeeklySummariesTable extends LegacyWeeklySummaries
    with TableInfo<$LegacyWeeklySummariesTable, LegacyWeeklySummaryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LegacyWeeklySummariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _weekStartMeta =
      const VerificationMeta('weekStart');
  @override
  late final GeneratedColumn<String> weekStart = GeneratedColumn<String>(
      'week_start', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _healthScoreMeta =
      const VerificationMeta('healthScore');
  @override
  late final GeneratedColumn<double> healthScore = GeneratedColumn<double>(
      'health_score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _educationScoreMeta =
      const VerificationMeta('educationScore');
  @override
  late final GeneratedColumn<double> educationScore = GeneratedColumn<double>(
      'education_score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _financeScoreMeta =
      const VerificationMeta('financeScore');
  @override
  late final GeneratedColumn<double> financeScore = GeneratedColumn<double>(
      'finance_score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _lifeScoreMeta =
      const VerificationMeta('lifeScore');
  @override
  late final GeneratedColumn<double> lifeScore = GeneratedColumn<double>(
      'life_score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [weekStart, healthScore, educationScore, financeScore, lifeScore];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'legacy_weekly_summaries';
  @override
  VerificationContext validateIntegrity(
      Insertable<LegacyWeeklySummaryData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('week_start')) {
      context.handle(_weekStartMeta,
          weekStart.isAcceptableOrUnknown(data['week_start']!, _weekStartMeta));
    } else if (isInserting) {
      context.missing(_weekStartMeta);
    }
    if (data.containsKey('health_score')) {
      context.handle(
          _healthScoreMeta,
          healthScore.isAcceptableOrUnknown(
              data['health_score']!, _healthScoreMeta));
    } else if (isInserting) {
      context.missing(_healthScoreMeta);
    }
    if (data.containsKey('education_score')) {
      context.handle(
          _educationScoreMeta,
          educationScore.isAcceptableOrUnknown(
              data['education_score']!, _educationScoreMeta));
    } else if (isInserting) {
      context.missing(_educationScoreMeta);
    }
    if (data.containsKey('finance_score')) {
      context.handle(
          _financeScoreMeta,
          financeScore.isAcceptableOrUnknown(
              data['finance_score']!, _financeScoreMeta));
    } else if (isInserting) {
      context.missing(_financeScoreMeta);
    }
    if (data.containsKey('life_score')) {
      context.handle(_lifeScoreMeta,
          lifeScore.isAcceptableOrUnknown(data['life_score']!, _lifeScoreMeta));
    } else if (isInserting) {
      context.missing(_lifeScoreMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {weekStart};
  @override
  LegacyWeeklySummaryData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LegacyWeeklySummaryData(
      weekStart: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}week_start'])!,
      healthScore: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}health_score'])!,
      educationScore: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}education_score'])!,
      financeScore: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}finance_score'])!,
      lifeScore: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}life_score'])!,
    );
  }

  @override
  $LegacyWeeklySummariesTable createAlias(String alias) {
    return $LegacyWeeklySummariesTable(attachedDatabase, alias);
  }
}

class LegacyWeeklySummaryData extends DataClass
    implements Insertable<LegacyWeeklySummaryData> {
  final String weekStart;
  final double healthScore;
  final double educationScore;
  final double financeScore;
  final double lifeScore;
  const LegacyWeeklySummaryData(
      {required this.weekStart,
      required this.healthScore,
      required this.educationScore,
      required this.financeScore,
      required this.lifeScore});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['week_start'] = Variable<String>(weekStart);
    map['health_score'] = Variable<double>(healthScore);
    map['education_score'] = Variable<double>(educationScore);
    map['finance_score'] = Variable<double>(financeScore);
    map['life_score'] = Variable<double>(lifeScore);
    return map;
  }

  LegacyWeeklySummariesCompanion toCompanion(bool nullToAbsent) {
    return LegacyWeeklySummariesCompanion(
      weekStart: Value(weekStart),
      healthScore: Value(healthScore),
      educationScore: Value(educationScore),
      financeScore: Value(financeScore),
      lifeScore: Value(lifeScore),
    );
  }

  factory LegacyWeeklySummaryData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LegacyWeeklySummaryData(
      weekStart: serializer.fromJson<String>(json['weekStart']),
      healthScore: serializer.fromJson<double>(json['healthScore']),
      educationScore: serializer.fromJson<double>(json['educationScore']),
      financeScore: serializer.fromJson<double>(json['financeScore']),
      lifeScore: serializer.fromJson<double>(json['lifeScore']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'weekStart': serializer.toJson<String>(weekStart),
      'healthScore': serializer.toJson<double>(healthScore),
      'educationScore': serializer.toJson<double>(educationScore),
      'financeScore': serializer.toJson<double>(financeScore),
      'lifeScore': serializer.toJson<double>(lifeScore),
    };
  }

  LegacyWeeklySummaryData copyWith(
          {String? weekStart,
          double? healthScore,
          double? educationScore,
          double? financeScore,
          double? lifeScore}) =>
      LegacyWeeklySummaryData(
        weekStart: weekStart ?? this.weekStart,
        healthScore: healthScore ?? this.healthScore,
        educationScore: educationScore ?? this.educationScore,
        financeScore: financeScore ?? this.financeScore,
        lifeScore: lifeScore ?? this.lifeScore,
      );
  LegacyWeeklySummaryData copyWithCompanion(
      LegacyWeeklySummariesCompanion data) {
    return LegacyWeeklySummaryData(
      weekStart: data.weekStart.present ? data.weekStart.value : this.weekStart,
      healthScore:
          data.healthScore.present ? data.healthScore.value : this.healthScore,
      educationScore: data.educationScore.present
          ? data.educationScore.value
          : this.educationScore,
      financeScore: data.financeScore.present
          ? data.financeScore.value
          : this.financeScore,
      lifeScore: data.lifeScore.present ? data.lifeScore.value : this.lifeScore,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LegacyWeeklySummaryData(')
          ..write('weekStart: $weekStart, ')
          ..write('healthScore: $healthScore, ')
          ..write('educationScore: $educationScore, ')
          ..write('financeScore: $financeScore, ')
          ..write('lifeScore: $lifeScore')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      weekStart, healthScore, educationScore, financeScore, lifeScore);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LegacyWeeklySummaryData &&
          other.weekStart == this.weekStart &&
          other.healthScore == this.healthScore &&
          other.educationScore == this.educationScore &&
          other.financeScore == this.financeScore &&
          other.lifeScore == this.lifeScore);
}

class LegacyWeeklySummariesCompanion
    extends UpdateCompanion<LegacyWeeklySummaryData> {
  final Value<String> weekStart;
  final Value<double> healthScore;
  final Value<double> educationScore;
  final Value<double> financeScore;
  final Value<double> lifeScore;
  final Value<int> rowid;
  const LegacyWeeklySummariesCompanion({
    this.weekStart = const Value.absent(),
    this.healthScore = const Value.absent(),
    this.educationScore = const Value.absent(),
    this.financeScore = const Value.absent(),
    this.lifeScore = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LegacyWeeklySummariesCompanion.insert({
    required String weekStart,
    required double healthScore,
    required double educationScore,
    required double financeScore,
    required double lifeScore,
    this.rowid = const Value.absent(),
  })  : weekStart = Value(weekStart),
        healthScore = Value(healthScore),
        educationScore = Value(educationScore),
        financeScore = Value(financeScore),
        lifeScore = Value(lifeScore);
  static Insertable<LegacyWeeklySummaryData> custom({
    Expression<String>? weekStart,
    Expression<double>? healthScore,
    Expression<double>? educationScore,
    Expression<double>? financeScore,
    Expression<double>? lifeScore,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (weekStart != null) 'week_start': weekStart,
      if (healthScore != null) 'health_score': healthScore,
      if (educationScore != null) 'education_score': educationScore,
      if (financeScore != null) 'finance_score': financeScore,
      if (lifeScore != null) 'life_score': lifeScore,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LegacyWeeklySummariesCompanion copyWith(
      {Value<String>? weekStart,
      Value<double>? healthScore,
      Value<double>? educationScore,
      Value<double>? financeScore,
      Value<double>? lifeScore,
      Value<int>? rowid}) {
    return LegacyWeeklySummariesCompanion(
      weekStart: weekStart ?? this.weekStart,
      healthScore: healthScore ?? this.healthScore,
      educationScore: educationScore ?? this.educationScore,
      financeScore: financeScore ?? this.financeScore,
      lifeScore: lifeScore ?? this.lifeScore,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (weekStart.present) {
      map['week_start'] = Variable<String>(weekStart.value);
    }
    if (healthScore.present) {
      map['health_score'] = Variable<double>(healthScore.value);
    }
    if (educationScore.present) {
      map['education_score'] = Variable<double>(educationScore.value);
    }
    if (financeScore.present) {
      map['finance_score'] = Variable<double>(financeScore.value);
    }
    if (lifeScore.present) {
      map['life_score'] = Variable<double>(lifeScore.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LegacyWeeklySummariesCompanion(')
          ..write('weekStart: $weekStart, ')
          ..write('healthScore: $healthScore, ')
          ..write('educationScore: $educationScore, ')
          ..write('financeScore: $financeScore, ')
          ..write('lifeScore: $lifeScore, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LegacyMonthlySummariesTable extends LegacyMonthlySummaries
    with TableInfo<$LegacyMonthlySummariesTable, LegacyMonthlySummaryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LegacyMonthlySummariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _monthStartMeta =
      const VerificationMeta('monthStart');
  @override
  late final GeneratedColumn<String> monthStart = GeneratedColumn<String>(
      'month_start', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _healthScoreMeta =
      const VerificationMeta('healthScore');
  @override
  late final GeneratedColumn<double> healthScore = GeneratedColumn<double>(
      'health_score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _educationScoreMeta =
      const VerificationMeta('educationScore');
  @override
  late final GeneratedColumn<double> educationScore = GeneratedColumn<double>(
      'education_score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _financeScoreMeta =
      const VerificationMeta('financeScore');
  @override
  late final GeneratedColumn<double> financeScore = GeneratedColumn<double>(
      'finance_score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _lifeScoreMeta =
      const VerificationMeta('lifeScore');
  @override
  late final GeneratedColumn<double> lifeScore = GeneratedColumn<double>(
      'life_score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [monthStart, healthScore, educationScore, financeScore, lifeScore];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'legacy_monthly_summaries';
  @override
  VerificationContext validateIntegrity(
      Insertable<LegacyMonthlySummaryData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('month_start')) {
      context.handle(
          _monthStartMeta,
          monthStart.isAcceptableOrUnknown(
              data['month_start']!, _monthStartMeta));
    } else if (isInserting) {
      context.missing(_monthStartMeta);
    }
    if (data.containsKey('health_score')) {
      context.handle(
          _healthScoreMeta,
          healthScore.isAcceptableOrUnknown(
              data['health_score']!, _healthScoreMeta));
    } else if (isInserting) {
      context.missing(_healthScoreMeta);
    }
    if (data.containsKey('education_score')) {
      context.handle(
          _educationScoreMeta,
          educationScore.isAcceptableOrUnknown(
              data['education_score']!, _educationScoreMeta));
    } else if (isInserting) {
      context.missing(_educationScoreMeta);
    }
    if (data.containsKey('finance_score')) {
      context.handle(
          _financeScoreMeta,
          financeScore.isAcceptableOrUnknown(
              data['finance_score']!, _financeScoreMeta));
    } else if (isInserting) {
      context.missing(_financeScoreMeta);
    }
    if (data.containsKey('life_score')) {
      context.handle(_lifeScoreMeta,
          lifeScore.isAcceptableOrUnknown(data['life_score']!, _lifeScoreMeta));
    } else if (isInserting) {
      context.missing(_lifeScoreMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {monthStart};
  @override
  LegacyMonthlySummaryData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LegacyMonthlySummaryData(
      monthStart: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}month_start'])!,
      healthScore: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}health_score'])!,
      educationScore: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}education_score'])!,
      financeScore: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}finance_score'])!,
      lifeScore: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}life_score'])!,
    );
  }

  @override
  $LegacyMonthlySummariesTable createAlias(String alias) {
    return $LegacyMonthlySummariesTable(attachedDatabase, alias);
  }
}

class LegacyMonthlySummaryData extends DataClass
    implements Insertable<LegacyMonthlySummaryData> {
  final String monthStart;
  final double healthScore;
  final double educationScore;
  final double financeScore;
  final double lifeScore;
  const LegacyMonthlySummaryData(
      {required this.monthStart,
      required this.healthScore,
      required this.educationScore,
      required this.financeScore,
      required this.lifeScore});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['month_start'] = Variable<String>(monthStart);
    map['health_score'] = Variable<double>(healthScore);
    map['education_score'] = Variable<double>(educationScore);
    map['finance_score'] = Variable<double>(financeScore);
    map['life_score'] = Variable<double>(lifeScore);
    return map;
  }

  LegacyMonthlySummariesCompanion toCompanion(bool nullToAbsent) {
    return LegacyMonthlySummariesCompanion(
      monthStart: Value(monthStart),
      healthScore: Value(healthScore),
      educationScore: Value(educationScore),
      financeScore: Value(financeScore),
      lifeScore: Value(lifeScore),
    );
  }

  factory LegacyMonthlySummaryData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LegacyMonthlySummaryData(
      monthStart: serializer.fromJson<String>(json['monthStart']),
      healthScore: serializer.fromJson<double>(json['healthScore']),
      educationScore: serializer.fromJson<double>(json['educationScore']),
      financeScore: serializer.fromJson<double>(json['financeScore']),
      lifeScore: serializer.fromJson<double>(json['lifeScore']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'monthStart': serializer.toJson<String>(monthStart),
      'healthScore': serializer.toJson<double>(healthScore),
      'educationScore': serializer.toJson<double>(educationScore),
      'financeScore': serializer.toJson<double>(financeScore),
      'lifeScore': serializer.toJson<double>(lifeScore),
    };
  }

  LegacyMonthlySummaryData copyWith(
          {String? monthStart,
          double? healthScore,
          double? educationScore,
          double? financeScore,
          double? lifeScore}) =>
      LegacyMonthlySummaryData(
        monthStart: monthStart ?? this.monthStart,
        healthScore: healthScore ?? this.healthScore,
        educationScore: educationScore ?? this.educationScore,
        financeScore: financeScore ?? this.financeScore,
        lifeScore: lifeScore ?? this.lifeScore,
      );
  LegacyMonthlySummaryData copyWithCompanion(
      LegacyMonthlySummariesCompanion data) {
    return LegacyMonthlySummaryData(
      monthStart:
          data.monthStart.present ? data.monthStart.value : this.monthStart,
      healthScore:
          data.healthScore.present ? data.healthScore.value : this.healthScore,
      educationScore: data.educationScore.present
          ? data.educationScore.value
          : this.educationScore,
      financeScore: data.financeScore.present
          ? data.financeScore.value
          : this.financeScore,
      lifeScore: data.lifeScore.present ? data.lifeScore.value : this.lifeScore,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LegacyMonthlySummaryData(')
          ..write('monthStart: $monthStart, ')
          ..write('healthScore: $healthScore, ')
          ..write('educationScore: $educationScore, ')
          ..write('financeScore: $financeScore, ')
          ..write('lifeScore: $lifeScore')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      monthStart, healthScore, educationScore, financeScore, lifeScore);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LegacyMonthlySummaryData &&
          other.monthStart == this.monthStart &&
          other.healthScore == this.healthScore &&
          other.educationScore == this.educationScore &&
          other.financeScore == this.financeScore &&
          other.lifeScore == this.lifeScore);
}

class LegacyMonthlySummariesCompanion
    extends UpdateCompanion<LegacyMonthlySummaryData> {
  final Value<String> monthStart;
  final Value<double> healthScore;
  final Value<double> educationScore;
  final Value<double> financeScore;
  final Value<double> lifeScore;
  final Value<int> rowid;
  const LegacyMonthlySummariesCompanion({
    this.monthStart = const Value.absent(),
    this.healthScore = const Value.absent(),
    this.educationScore = const Value.absent(),
    this.financeScore = const Value.absent(),
    this.lifeScore = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LegacyMonthlySummariesCompanion.insert({
    required String monthStart,
    required double healthScore,
    required double educationScore,
    required double financeScore,
    required double lifeScore,
    this.rowid = const Value.absent(),
  })  : monthStart = Value(monthStart),
        healthScore = Value(healthScore),
        educationScore = Value(educationScore),
        financeScore = Value(financeScore),
        lifeScore = Value(lifeScore);
  static Insertable<LegacyMonthlySummaryData> custom({
    Expression<String>? monthStart,
    Expression<double>? healthScore,
    Expression<double>? educationScore,
    Expression<double>? financeScore,
    Expression<double>? lifeScore,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (monthStart != null) 'month_start': monthStart,
      if (healthScore != null) 'health_score': healthScore,
      if (educationScore != null) 'education_score': educationScore,
      if (financeScore != null) 'finance_score': financeScore,
      if (lifeScore != null) 'life_score': lifeScore,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LegacyMonthlySummariesCompanion copyWith(
      {Value<String>? monthStart,
      Value<double>? healthScore,
      Value<double>? educationScore,
      Value<double>? financeScore,
      Value<double>? lifeScore,
      Value<int>? rowid}) {
    return LegacyMonthlySummariesCompanion(
      monthStart: monthStart ?? this.monthStart,
      healthScore: healthScore ?? this.healthScore,
      educationScore: educationScore ?? this.educationScore,
      financeScore: financeScore ?? this.financeScore,
      lifeScore: lifeScore ?? this.lifeScore,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (monthStart.present) {
      map['month_start'] = Variable<String>(monthStart.value);
    }
    if (healthScore.present) {
      map['health_score'] = Variable<double>(healthScore.value);
    }
    if (educationScore.present) {
      map['education_score'] = Variable<double>(educationScore.value);
    }
    if (financeScore.present) {
      map['finance_score'] = Variable<double>(financeScore.value);
    }
    if (lifeScore.present) {
      map['life_score'] = Variable<double>(lifeScore.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LegacyMonthlySummariesCompanion(')
          ..write('monthStart: $monthStart, ')
          ..write('healthScore: $healthScore, ')
          ..write('educationScore: $educationScore, ')
          ..write('financeScore: $financeScore, ')
          ..write('lifeScore: $lifeScore, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyStatusTable extends DailyStatus
    with TableInfo<$DailyStatusTable, DailyStatusEntryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyStatusTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _healthScoreMeta =
      const VerificationMeta('healthScore');
  @override
  late final GeneratedColumn<double> healthScore = GeneratedColumn<double>(
      'health_score', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _educationScoreMeta =
      const VerificationMeta('educationScore');
  @override
  late final GeneratedColumn<double> educationScore = GeneratedColumn<double>(
      'education_score', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _financeScoreMeta =
      const VerificationMeta('financeScore');
  @override
  late final GeneratedColumn<double> financeScore = GeneratedColumn<double>(
      'finance_score', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _lifeScoreMeta =
      const VerificationMeta('lifeScore');
  @override
  late final GeneratedColumn<double> lifeScore = GeneratedColumn<double>(
      'life_score', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _dayAlignedMeta =
      const VerificationMeta('dayAligned');
  @override
  late final GeneratedColumn<bool> dayAligned = GeneratedColumn<bool>(
      'day_aligned', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("day_aligned" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _closedMeta = const VerificationMeta('closed');
  @override
  late final GeneratedColumn<bool> closed = GeneratedColumn<bool>(
      'closed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("closed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        date,
        healthScore,
        educationScore,
        financeScore,
        lifeScore,
        dayAligned,
        closed,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_status';
  @override
  VerificationContext validateIntegrity(
      Insertable<DailyStatusEntryData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('health_score')) {
      context.handle(
          _healthScoreMeta,
          healthScore.isAcceptableOrUnknown(
              data['health_score']!, _healthScoreMeta));
    }
    if (data.containsKey('education_score')) {
      context.handle(
          _educationScoreMeta,
          educationScore.isAcceptableOrUnknown(
              data['education_score']!, _educationScoreMeta));
    }
    if (data.containsKey('finance_score')) {
      context.handle(
          _financeScoreMeta,
          financeScore.isAcceptableOrUnknown(
              data['finance_score']!, _financeScoreMeta));
    }
    if (data.containsKey('life_score')) {
      context.handle(_lifeScoreMeta,
          lifeScore.isAcceptableOrUnknown(data['life_score']!, _lifeScoreMeta));
    }
    if (data.containsKey('day_aligned')) {
      context.handle(
          _dayAlignedMeta,
          dayAligned.isAcceptableOrUnknown(
              data['day_aligned']!, _dayAlignedMeta));
    }
    if (data.containsKey('closed')) {
      context.handle(_closedMeta,
          closed.isAcceptableOrUnknown(data['closed']!, _closedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyStatusEntryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyStatusEntryData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      healthScore: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}health_score'])!,
      educationScore: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}education_score'])!,
      financeScore: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}finance_score'])!,
      lifeScore: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}life_score'])!,
      dayAligned: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}day_aligned'])!,
      closed: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}closed'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $DailyStatusTable createAlias(String alias) {
    return $DailyStatusTable(attachedDatabase, alias);
  }
}

class DailyStatusEntryData extends DataClass
    implements Insertable<DailyStatusEntryData> {
  final String id;
  final String date;
  final double healthScore;
  final double educationScore;
  final double financeScore;
  final double lifeScore;
  final bool dayAligned;
  final bool closed;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const DailyStatusEntryData(
      {required this.id,
      required this.date,
      required this.healthScore,
      required this.educationScore,
      required this.financeScore,
      required this.lifeScore,
      required this.dayAligned,
      required this.closed,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['health_score'] = Variable<double>(healthScore);
    map['education_score'] = Variable<double>(educationScore);
    map['finance_score'] = Variable<double>(financeScore);
    map['life_score'] = Variable<double>(lifeScore);
    map['day_aligned'] = Variable<bool>(dayAligned);
    map['closed'] = Variable<bool>(closed);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  DailyStatusCompanion toCompanion(bool nullToAbsent) {
    return DailyStatusCompanion(
      id: Value(id),
      date: Value(date),
      healthScore: Value(healthScore),
      educationScore: Value(educationScore),
      financeScore: Value(financeScore),
      lifeScore: Value(lifeScore),
      dayAligned: Value(dayAligned),
      closed: Value(closed),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory DailyStatusEntryData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyStatusEntryData(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      healthScore: serializer.fromJson<double>(json['healthScore']),
      educationScore: serializer.fromJson<double>(json['educationScore']),
      financeScore: serializer.fromJson<double>(json['financeScore']),
      lifeScore: serializer.fromJson<double>(json['lifeScore']),
      dayAligned: serializer.fromJson<bool>(json['dayAligned']),
      closed: serializer.fromJson<bool>(json['closed']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'healthScore': serializer.toJson<double>(healthScore),
      'educationScore': serializer.toJson<double>(educationScore),
      'financeScore': serializer.toJson<double>(financeScore),
      'lifeScore': serializer.toJson<double>(lifeScore),
      'dayAligned': serializer.toJson<bool>(dayAligned),
      'closed': serializer.toJson<bool>(closed),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  DailyStatusEntryData copyWith(
          {String? id,
          String? date,
          double? healthScore,
          double? educationScore,
          double? financeScore,
          double? lifeScore,
          bool? dayAligned,
          bool? closed,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      DailyStatusEntryData(
        id: id ?? this.id,
        date: date ?? this.date,
        healthScore: healthScore ?? this.healthScore,
        educationScore: educationScore ?? this.educationScore,
        financeScore: financeScore ?? this.financeScore,
        lifeScore: lifeScore ?? this.lifeScore,
        dayAligned: dayAligned ?? this.dayAligned,
        closed: closed ?? this.closed,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  DailyStatusEntryData copyWithCompanion(DailyStatusCompanion data) {
    return DailyStatusEntryData(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      healthScore:
          data.healthScore.present ? data.healthScore.value : this.healthScore,
      educationScore: data.educationScore.present
          ? data.educationScore.value
          : this.educationScore,
      financeScore: data.financeScore.present
          ? data.financeScore.value
          : this.financeScore,
      lifeScore: data.lifeScore.present ? data.lifeScore.value : this.lifeScore,
      dayAligned:
          data.dayAligned.present ? data.dayAligned.value : this.dayAligned,
      closed: data.closed.present ? data.closed.value : this.closed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyStatusEntryData(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('healthScore: $healthScore, ')
          ..write('educationScore: $educationScore, ')
          ..write('financeScore: $financeScore, ')
          ..write('lifeScore: $lifeScore, ')
          ..write('dayAligned: $dayAligned, ')
          ..write('closed: $closed, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      date,
      healthScore,
      educationScore,
      financeScore,
      lifeScore,
      dayAligned,
      closed,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyStatusEntryData &&
          other.id == this.id &&
          other.date == this.date &&
          other.healthScore == this.healthScore &&
          other.educationScore == this.educationScore &&
          other.financeScore == this.financeScore &&
          other.lifeScore == this.lifeScore &&
          other.dayAligned == this.dayAligned &&
          other.closed == this.closed &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class DailyStatusCompanion extends UpdateCompanion<DailyStatusEntryData> {
  final Value<String> id;
  final Value<String> date;
  final Value<double> healthScore;
  final Value<double> educationScore;
  final Value<double> financeScore;
  final Value<double> lifeScore;
  final Value<bool> dayAligned;
  final Value<bool> closed;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const DailyStatusCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.healthScore = const Value.absent(),
    this.educationScore = const Value.absent(),
    this.financeScore = const Value.absent(),
    this.lifeScore = const Value.absent(),
    this.dayAligned = const Value.absent(),
    this.closed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyStatusCompanion.insert({
    required String id,
    required String date,
    this.healthScore = const Value.absent(),
    this.educationScore = const Value.absent(),
    this.financeScore = const Value.absent(),
    this.lifeScore = const Value.absent(),
    this.dayAligned = const Value.absent(),
    this.closed = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        date = Value(date),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<DailyStatusEntryData> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<double>? healthScore,
    Expression<double>? educationScore,
    Expression<double>? financeScore,
    Expression<double>? lifeScore,
    Expression<bool>? dayAligned,
    Expression<bool>? closed,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (healthScore != null) 'health_score': healthScore,
      if (educationScore != null) 'education_score': educationScore,
      if (financeScore != null) 'finance_score': financeScore,
      if (lifeScore != null) 'life_score': lifeScore,
      if (dayAligned != null) 'day_aligned': dayAligned,
      if (closed != null) 'closed': closed,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyStatusCompanion copyWith(
      {Value<String>? id,
      Value<String>? date,
      Value<double>? healthScore,
      Value<double>? educationScore,
      Value<double>? financeScore,
      Value<double>? lifeScore,
      Value<bool>? dayAligned,
      Value<bool>? closed,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return DailyStatusCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      healthScore: healthScore ?? this.healthScore,
      educationScore: educationScore ?? this.educationScore,
      financeScore: financeScore ?? this.financeScore,
      lifeScore: lifeScore ?? this.lifeScore,
      dayAligned: dayAligned ?? this.dayAligned,
      closed: closed ?? this.closed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (healthScore.present) {
      map['health_score'] = Variable<double>(healthScore.value);
    }
    if (educationScore.present) {
      map['education_score'] = Variable<double>(educationScore.value);
    }
    if (financeScore.present) {
      map['finance_score'] = Variable<double>(financeScore.value);
    }
    if (lifeScore.present) {
      map['life_score'] = Variable<double>(lifeScore.value);
    }
    if (dayAligned.present) {
      map['day_aligned'] = Variable<bool>(dayAligned.value);
    }
    if (closed.present) {
      map['closed'] = Variable<bool>(closed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyStatusCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('healthScore: $healthScore, ')
          ..write('educationScore: $educationScore, ')
          ..write('financeScore: $financeScore, ')
          ..write('lifeScore: $lifeScore, ')
          ..write('dayAligned: $dayAligned, ')
          ..write('closed: $closed, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OnboardingStatesTable extends OnboardingStates
    with TableInfo<$OnboardingStatesTable, OnboardingStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OnboardingStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _versionCompletedMeta =
      const VerificationMeta('versionCompleted');
  @override
  late final GeneratedColumn<int> versionCompleted = GeneratedColumn<int>(
      'version_completed', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _completedAtMeta =
      const VerificationMeta('completedAt');
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
      'completed_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _exitModeMeta =
      const VerificationMeta('exitMode');
  @override
  late final GeneratedColumn<String> exitMode = GeneratedColumn<String>(
      'exit_mode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('none'));
  static const VerificationMeta _lastStepMeta =
      const VerificationMeta('lastStep');
  @override
  late final GeneratedColumn<String> lastStep = GeneratedColumn<String>(
      'last_step', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _moduleStatusesMeta =
      const VerificationMeta('moduleStatuses');
  @override
  late final GeneratedColumn<String> moduleStatuses = GeneratedColumn<String>(
      'module_statuses', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  @override
  List<GeneratedColumn> get $columns =>
      [id, versionCompleted, completedAt, exitMode, lastStep, moduleStatuses];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'onboarding_states';
  @override
  VerificationContext validateIntegrity(Insertable<OnboardingStateRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('version_completed')) {
      context.handle(
          _versionCompletedMeta,
          versionCompleted.isAcceptableOrUnknown(
              data['version_completed']!, _versionCompletedMeta));
    }
    if (data.containsKey('completed_at')) {
      context.handle(
          _completedAtMeta,
          completedAt.isAcceptableOrUnknown(
              data['completed_at']!, _completedAtMeta));
    }
    if (data.containsKey('exit_mode')) {
      context.handle(_exitModeMeta,
          exitMode.isAcceptableOrUnknown(data['exit_mode']!, _exitModeMeta));
    }
    if (data.containsKey('last_step')) {
      context.handle(_lastStepMeta,
          lastStep.isAcceptableOrUnknown(data['last_step']!, _lastStepMeta));
    }
    if (data.containsKey('module_statuses')) {
      context.handle(
          _moduleStatusesMeta,
          moduleStatuses.isAcceptableOrUnknown(
              data['module_statuses']!, _moduleStatusesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OnboardingStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OnboardingStateRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      versionCompleted: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version_completed'])!,
      completedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}completed_at']),
      exitMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}exit_mode'])!,
      lastStep: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_step']),
      moduleStatuses: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}module_statuses'])!,
    );
  }

  @override
  $OnboardingStatesTable createAlias(String alias) {
    return $OnboardingStatesTable(attachedDatabase, alias);
  }
}

class OnboardingStateRow extends DataClass
    implements Insertable<OnboardingStateRow> {
  final int id;

  /// Onboarding schema version completed (0 = never completed).
  final int versionCompleted;

  /// When onboarding was completed.
  final DateTime? completedAt;

  /// Exit mode: 'none' | 'completed' | 'finish_later'
  final String exitMode;

  /// Last step checkpoint for resume (null = not started).
  final String? lastStep;

  /// Per-module config status as JSON map.
  /// Example: {"health":"configured","finance":"skipped","education":"disabled","life":"pending"}
  final String moduleStatuses;
  const OnboardingStateRow(
      {required this.id,
      required this.versionCompleted,
      this.completedAt,
      required this.exitMode,
      this.lastStep,
      required this.moduleStatuses});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['version_completed'] = Variable<int>(versionCompleted);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['exit_mode'] = Variable<String>(exitMode);
    if (!nullToAbsent || lastStep != null) {
      map['last_step'] = Variable<String>(lastStep);
    }
    map['module_statuses'] = Variable<String>(moduleStatuses);
    return map;
  }

  OnboardingStatesCompanion toCompanion(bool nullToAbsent) {
    return OnboardingStatesCompanion(
      id: Value(id),
      versionCompleted: Value(versionCompleted),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      exitMode: Value(exitMode),
      lastStep: lastStep == null && nullToAbsent
          ? const Value.absent()
          : Value(lastStep),
      moduleStatuses: Value(moduleStatuses),
    );
  }

  factory OnboardingStateRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OnboardingStateRow(
      id: serializer.fromJson<int>(json['id']),
      versionCompleted: serializer.fromJson<int>(json['versionCompleted']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      exitMode: serializer.fromJson<String>(json['exitMode']),
      lastStep: serializer.fromJson<String?>(json['lastStep']),
      moduleStatuses: serializer.fromJson<String>(json['moduleStatuses']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'versionCompleted': serializer.toJson<int>(versionCompleted),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'exitMode': serializer.toJson<String>(exitMode),
      'lastStep': serializer.toJson<String?>(lastStep),
      'moduleStatuses': serializer.toJson<String>(moduleStatuses),
    };
  }

  OnboardingStateRow copyWith(
          {int? id,
          int? versionCompleted,
          Value<DateTime?> completedAt = const Value.absent(),
          String? exitMode,
          Value<String?> lastStep = const Value.absent(),
          String? moduleStatuses}) =>
      OnboardingStateRow(
        id: id ?? this.id,
        versionCompleted: versionCompleted ?? this.versionCompleted,
        completedAt: completedAt.present ? completedAt.value : this.completedAt,
        exitMode: exitMode ?? this.exitMode,
        lastStep: lastStep.present ? lastStep.value : this.lastStep,
        moduleStatuses: moduleStatuses ?? this.moduleStatuses,
      );
  OnboardingStateRow copyWithCompanion(OnboardingStatesCompanion data) {
    return OnboardingStateRow(
      id: data.id.present ? data.id.value : this.id,
      versionCompleted: data.versionCompleted.present
          ? data.versionCompleted.value
          : this.versionCompleted,
      completedAt:
          data.completedAt.present ? data.completedAt.value : this.completedAt,
      exitMode: data.exitMode.present ? data.exitMode.value : this.exitMode,
      lastStep: data.lastStep.present ? data.lastStep.value : this.lastStep,
      moduleStatuses: data.moduleStatuses.present
          ? data.moduleStatuses.value
          : this.moduleStatuses,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OnboardingStateRow(')
          ..write('id: $id, ')
          ..write('versionCompleted: $versionCompleted, ')
          ..write('completedAt: $completedAt, ')
          ..write('exitMode: $exitMode, ')
          ..write('lastStep: $lastStep, ')
          ..write('moduleStatuses: $moduleStatuses')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, versionCompleted, completedAt, exitMode, lastStep, moduleStatuses);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OnboardingStateRow &&
          other.id == this.id &&
          other.versionCompleted == this.versionCompleted &&
          other.completedAt == this.completedAt &&
          other.exitMode == this.exitMode &&
          other.lastStep == this.lastStep &&
          other.moduleStatuses == this.moduleStatuses);
}

class OnboardingStatesCompanion extends UpdateCompanion<OnboardingStateRow> {
  final Value<int> id;
  final Value<int> versionCompleted;
  final Value<DateTime?> completedAt;
  final Value<String> exitMode;
  final Value<String?> lastStep;
  final Value<String> moduleStatuses;
  const OnboardingStatesCompanion({
    this.id = const Value.absent(),
    this.versionCompleted = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.exitMode = const Value.absent(),
    this.lastStep = const Value.absent(),
    this.moduleStatuses = const Value.absent(),
  });
  OnboardingStatesCompanion.insert({
    this.id = const Value.absent(),
    this.versionCompleted = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.exitMode = const Value.absent(),
    this.lastStep = const Value.absent(),
    this.moduleStatuses = const Value.absent(),
  });
  static Insertable<OnboardingStateRow> custom({
    Expression<int>? id,
    Expression<int>? versionCompleted,
    Expression<DateTime>? completedAt,
    Expression<String>? exitMode,
    Expression<String>? lastStep,
    Expression<String>? moduleStatuses,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (versionCompleted != null) 'version_completed': versionCompleted,
      if (completedAt != null) 'completed_at': completedAt,
      if (exitMode != null) 'exit_mode': exitMode,
      if (lastStep != null) 'last_step': lastStep,
      if (moduleStatuses != null) 'module_statuses': moduleStatuses,
    });
  }

  OnboardingStatesCompanion copyWith(
      {Value<int>? id,
      Value<int>? versionCompleted,
      Value<DateTime?>? completedAt,
      Value<String>? exitMode,
      Value<String?>? lastStep,
      Value<String>? moduleStatuses}) {
    return OnboardingStatesCompanion(
      id: id ?? this.id,
      versionCompleted: versionCompleted ?? this.versionCompleted,
      completedAt: completedAt ?? this.completedAt,
      exitMode: exitMode ?? this.exitMode,
      lastStep: lastStep ?? this.lastStep,
      moduleStatuses: moduleStatuses ?? this.moduleStatuses,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (versionCompleted.present) {
      map['version_completed'] = Variable<int>(versionCompleted.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (exitMode.present) {
      map['exit_mode'] = Variable<String>(exitMode.value);
    }
    if (lastStep.present) {
      map['last_step'] = Variable<String>(lastStep.value);
    }
    if (moduleStatuses.present) {
      map['module_statuses'] = Variable<String>(moduleStatuses.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OnboardingStatesCompanion(')
          ..write('id: $id, ')
          ..write('versionCompleted: $versionCompleted, ')
          ..write('completedAt: $completedAt, ')
          ..write('exitMode: $exitMode, ')
          ..write('lastStep: $lastStep, ')
          ..write('moduleStatuses: $moduleStatuses')
          ..write(')'))
        .toString();
  }
}

class $TodayCardConfigsTable extends TodayCardConfigs
    with TableInfo<$TodayCardConfigsTable, TodayCardConfigRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TodayCardConfigsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cardTypeMeta =
      const VerificationMeta('cardType');
  @override
  late final GeneratedColumn<String> cardType = GeneratedColumn<String>(
      'card_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _moduleMeta = const VerificationMeta('module');
  @override
  late final GeneratedColumn<String> module = GeneratedColumn<String>(
      'module', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
      'position', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _isEnabledMeta =
      const VerificationMeta('isEnabled');
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
      'is_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _isRequiredMeta =
      const VerificationMeta('isRequired');
  @override
  late final GeneratedColumn<bool> isRequired = GeneratedColumn<bool>(
      'is_required', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_required" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _gatingTierMeta =
      const VerificationMeta('gatingTier');
  @override
  late final GeneratedColumn<String> gatingTier = GeneratedColumn<String>(
      'gating_tier', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('free'));
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  static const VerificationMeta _disableReasonMeta =
      const VerificationMeta('disableReason');
  @override
  late final GeneratedColumn<String> disableReason = GeneratedColumn<String>(
      'disable_reason', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        cardType,
        module,
        position,
        isEnabled,
        isRequired,
        gatingTier,
        payloadJson,
        disableReason,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'today_card_configs';
  @override
  VerificationContext validateIntegrity(Insertable<TodayCardConfigRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('card_type')) {
      context.handle(_cardTypeMeta,
          cardType.isAcceptableOrUnknown(data['card_type']!, _cardTypeMeta));
    } else if (isInserting) {
      context.missing(_cardTypeMeta);
    }
    if (data.containsKey('module')) {
      context.handle(_moduleMeta,
          module.isAcceptableOrUnknown(data['module']!, _moduleMeta));
    } else if (isInserting) {
      context.missing(_moduleMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('is_enabled')) {
      context.handle(_isEnabledMeta,
          isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta));
    }
    if (data.containsKey('is_required')) {
      context.handle(
          _isRequiredMeta,
          isRequired.isAcceptableOrUnknown(
              data['is_required']!, _isRequiredMeta));
    }
    if (data.containsKey('gating_tier')) {
      context.handle(
          _gatingTierMeta,
          gatingTier.isAcceptableOrUnknown(
              data['gating_tier']!, _gatingTierMeta));
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    }
    if (data.containsKey('disable_reason')) {
      context.handle(
          _disableReasonMeta,
          disableReason.isAcceptableOrUnknown(
              data['disable_reason']!, _disableReasonMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TodayCardConfigRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TodayCardConfigRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      cardType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}card_type'])!,
      module: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}module'])!,
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position'])!,
      isEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_enabled'])!,
      isRequired: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_required'])!,
      gatingTier: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}gating_tier'])!,
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      disableReason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}disable_reason']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $TodayCardConfigsTable createAlias(String alias) {
    return $TodayCardConfigsTable(attachedDatabase, alias);
  }
}

class TodayCardConfigRow extends DataClass
    implements Insertable<TodayCardConfigRow> {
  final String id;
  final String cardType;
  final String module;
  final int position;
  final bool isEnabled;
  final bool isRequired;
  final String gatingTier;
  final String payloadJson;
  final String? disableReason;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const TodayCardConfigRow(
      {required this.id,
      required this.cardType,
      required this.module,
      required this.position,
      required this.isEnabled,
      required this.isRequired,
      required this.gatingTier,
      required this.payloadJson,
      this.disableReason,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['card_type'] = Variable<String>(cardType);
    map['module'] = Variable<String>(module);
    map['position'] = Variable<int>(position);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['is_required'] = Variable<bool>(isRequired);
    map['gating_tier'] = Variable<String>(gatingTier);
    map['payload_json'] = Variable<String>(payloadJson);
    if (!nullToAbsent || disableReason != null) {
      map['disable_reason'] = Variable<String>(disableReason);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  TodayCardConfigsCompanion toCompanion(bool nullToAbsent) {
    return TodayCardConfigsCompanion(
      id: Value(id),
      cardType: Value(cardType),
      module: Value(module),
      position: Value(position),
      isEnabled: Value(isEnabled),
      isRequired: Value(isRequired),
      gatingTier: Value(gatingTier),
      payloadJson: Value(payloadJson),
      disableReason: disableReason == null && nullToAbsent
          ? const Value.absent()
          : Value(disableReason),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory TodayCardConfigRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TodayCardConfigRow(
      id: serializer.fromJson<String>(json['id']),
      cardType: serializer.fromJson<String>(json['cardType']),
      module: serializer.fromJson<String>(json['module']),
      position: serializer.fromJson<int>(json['position']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      isRequired: serializer.fromJson<bool>(json['isRequired']),
      gatingTier: serializer.fromJson<String>(json['gatingTier']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      disableReason: serializer.fromJson<String?>(json['disableReason']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'cardType': serializer.toJson<String>(cardType),
      'module': serializer.toJson<String>(module),
      'position': serializer.toJson<int>(position),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'isRequired': serializer.toJson<bool>(isRequired),
      'gatingTier': serializer.toJson<String>(gatingTier),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'disableReason': serializer.toJson<String?>(disableReason),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  TodayCardConfigRow copyWith(
          {String? id,
          String? cardType,
          String? module,
          int? position,
          bool? isEnabled,
          bool? isRequired,
          String? gatingTier,
          String? payloadJson,
          Value<String?> disableReason = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      TodayCardConfigRow(
        id: id ?? this.id,
        cardType: cardType ?? this.cardType,
        module: module ?? this.module,
        position: position ?? this.position,
        isEnabled: isEnabled ?? this.isEnabled,
        isRequired: isRequired ?? this.isRequired,
        gatingTier: gatingTier ?? this.gatingTier,
        payloadJson: payloadJson ?? this.payloadJson,
        disableReason:
            disableReason.present ? disableReason.value : this.disableReason,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  TodayCardConfigRow copyWithCompanion(TodayCardConfigsCompanion data) {
    return TodayCardConfigRow(
      id: data.id.present ? data.id.value : this.id,
      cardType: data.cardType.present ? data.cardType.value : this.cardType,
      module: data.module.present ? data.module.value : this.module,
      position: data.position.present ? data.position.value : this.position,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      isRequired:
          data.isRequired.present ? data.isRequired.value : this.isRequired,
      gatingTier:
          data.gatingTier.present ? data.gatingTier.value : this.gatingTier,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      disableReason: data.disableReason.present
          ? data.disableReason.value
          : this.disableReason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TodayCardConfigRow(')
          ..write('id: $id, ')
          ..write('cardType: $cardType, ')
          ..write('module: $module, ')
          ..write('position: $position, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('isRequired: $isRequired, ')
          ..write('gatingTier: $gatingTier, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('disableReason: $disableReason, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      cardType,
      module,
      position,
      isEnabled,
      isRequired,
      gatingTier,
      payloadJson,
      disableReason,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TodayCardConfigRow &&
          other.id == this.id &&
          other.cardType == this.cardType &&
          other.module == this.module &&
          other.position == this.position &&
          other.isEnabled == this.isEnabled &&
          other.isRequired == this.isRequired &&
          other.gatingTier == this.gatingTier &&
          other.payloadJson == this.payloadJson &&
          other.disableReason == this.disableReason &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class TodayCardConfigsCompanion extends UpdateCompanion<TodayCardConfigRow> {
  final Value<String> id;
  final Value<String> cardType;
  final Value<String> module;
  final Value<int> position;
  final Value<bool> isEnabled;
  final Value<bool> isRequired;
  final Value<String> gatingTier;
  final Value<String> payloadJson;
  final Value<String?> disableReason;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const TodayCardConfigsCompanion({
    this.id = const Value.absent(),
    this.cardType = const Value.absent(),
    this.module = const Value.absent(),
    this.position = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.isRequired = const Value.absent(),
    this.gatingTier = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.disableReason = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TodayCardConfigsCompanion.insert({
    required String id,
    required String cardType,
    required String module,
    required int position,
    this.isEnabled = const Value.absent(),
    this.isRequired = const Value.absent(),
    this.gatingTier = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.disableReason = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        cardType = Value(cardType),
        module = Value(module),
        position = Value(position),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<TodayCardConfigRow> custom({
    Expression<String>? id,
    Expression<String>? cardType,
    Expression<String>? module,
    Expression<int>? position,
    Expression<bool>? isEnabled,
    Expression<bool>? isRequired,
    Expression<String>? gatingTier,
    Expression<String>? payloadJson,
    Expression<String>? disableReason,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardType != null) 'card_type': cardType,
      if (module != null) 'module': module,
      if (position != null) 'position': position,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (isRequired != null) 'is_required': isRequired,
      if (gatingTier != null) 'gating_tier': gatingTier,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (disableReason != null) 'disable_reason': disableReason,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TodayCardConfigsCompanion copyWith(
      {Value<String>? id,
      Value<String>? cardType,
      Value<String>? module,
      Value<int>? position,
      Value<bool>? isEnabled,
      Value<bool>? isRequired,
      Value<String>? gatingTier,
      Value<String>? payloadJson,
      Value<String?>? disableReason,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return TodayCardConfigsCompanion(
      id: id ?? this.id,
      cardType: cardType ?? this.cardType,
      module: module ?? this.module,
      position: position ?? this.position,
      isEnabled: isEnabled ?? this.isEnabled,
      isRequired: isRequired ?? this.isRequired,
      gatingTier: gatingTier ?? this.gatingTier,
      payloadJson: payloadJson ?? this.payloadJson,
      disableReason: disableReason ?? this.disableReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (cardType.present) {
      map['card_type'] = Variable<String>(cardType.value);
    }
    if (module.present) {
      map['module'] = Variable<String>(module.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
    }
    if (isRequired.present) {
      map['is_required'] = Variable<bool>(isRequired.value);
    }
    if (gatingTier.present) {
      map['gating_tier'] = Variable<String>(gatingTier.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (disableReason.present) {
      map['disable_reason'] = Variable<String>(disableReason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TodayCardConfigsCompanion(')
          ..write('id: $id, ')
          ..write('cardType: $cardType, ')
          ..write('module: $module, ')
          ..write('position: $position, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('isRequired: $isRequired, ')
          ..write('gatingTier: $gatingTier, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('disableReason: $disableReason, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WeeklySummariesTable extends WeeklySummaries
    with TableInfo<$WeeklySummariesTable, WeeklySummary> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeeklySummariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _weekStartDateMeta =
      const VerificationMeta('weekStartDate');
  @override
  late final GeneratedColumn<String> weekStartDate = GeneratedColumn<String>(
      'week_start_date', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _weekEndDateMeta =
      const VerificationMeta('weekEndDate');
  @override
  late final GeneratedColumn<String> weekEndDate = GeneratedColumn<String>(
      'week_end_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _aggregatedMetricsJsonMeta =
      const VerificationMeta('aggregatedMetricsJson');
  @override
  late final GeneratedColumn<String> aggregatedMetricsJson =
      GeneratedColumn<String>('aggregated_metrics_json', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sourceVersionHashMeta =
      const VerificationMeta('sourceVersionHash');
  @override
  late final GeneratedColumn<String> sourceVersionHash =
      GeneratedColumn<String>('source_version_hash', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        weekStartDate,
        weekEndDate,
        aggregatedMetricsJson,
        sourceVersionHash,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weekly_summaries';
  @override
  VerificationContext validateIntegrity(Insertable<WeeklySummary> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('week_start_date')) {
      context.handle(
          _weekStartDateMeta,
          weekStartDate.isAcceptableOrUnknown(
              data['week_start_date']!, _weekStartDateMeta));
    } else if (isInserting) {
      context.missing(_weekStartDateMeta);
    }
    if (data.containsKey('week_end_date')) {
      context.handle(
          _weekEndDateMeta,
          weekEndDate.isAcceptableOrUnknown(
              data['week_end_date']!, _weekEndDateMeta));
    } else if (isInserting) {
      context.missing(_weekEndDateMeta);
    }
    if (data.containsKey('aggregated_metrics_json')) {
      context.handle(
          _aggregatedMetricsJsonMeta,
          aggregatedMetricsJson.isAcceptableOrUnknown(
              data['aggregated_metrics_json']!, _aggregatedMetricsJsonMeta));
    } else if (isInserting) {
      context.missing(_aggregatedMetricsJsonMeta);
    }
    if (data.containsKey('source_version_hash')) {
      context.handle(
          _sourceVersionHashMeta,
          sourceVersionHash.isAcceptableOrUnknown(
              data['source_version_hash']!, _sourceVersionHashMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeeklySummary map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeeklySummary(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      weekStartDate: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}week_start_date'])!,
      weekEndDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}week_end_date'])!,
      aggregatedMetricsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}aggregated_metrics_json'])!,
      sourceVersionHash: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}source_version_hash']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $WeeklySummariesTable createAlias(String alias) {
    return $WeeklySummariesTable(attachedDatabase, alias);
  }
}

class WeeklySummary extends DataClass implements Insertable<WeeklySummary> {
  final String id;

  /// ISO 8601 YYYY-MM-DD. Always a Monday.
  final String weekStartDate;

  /// ISO 8601 YYYY-MM-DD. Always a Sunday.
  final String weekEndDate;

  /// JSON encoded Map<String, dynamic> of aggregated metrics.
  final String aggregatedMetricsJson;

  /// Hash of the input logs used to generate this summary.
  /// (Used later for performance optimizations).
  final String? sourceVersionHash;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const WeeklySummary(
      {required this.id,
      required this.weekStartDate,
      required this.weekEndDate,
      required this.aggregatedMetricsJson,
      this.sourceVersionHash,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['week_start_date'] = Variable<String>(weekStartDate);
    map['week_end_date'] = Variable<String>(weekEndDate);
    map['aggregated_metrics_json'] = Variable<String>(aggregatedMetricsJson);
    if (!nullToAbsent || sourceVersionHash != null) {
      map['source_version_hash'] = Variable<String>(sourceVersionHash);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  WeeklySummariesCompanion toCompanion(bool nullToAbsent) {
    return WeeklySummariesCompanion(
      id: Value(id),
      weekStartDate: Value(weekStartDate),
      weekEndDate: Value(weekEndDate),
      aggregatedMetricsJson: Value(aggregatedMetricsJson),
      sourceVersionHash: sourceVersionHash == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceVersionHash),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory WeeklySummary.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeeklySummary(
      id: serializer.fromJson<String>(json['id']),
      weekStartDate: serializer.fromJson<String>(json['weekStartDate']),
      weekEndDate: serializer.fromJson<String>(json['weekEndDate']),
      aggregatedMetricsJson:
          serializer.fromJson<String>(json['aggregatedMetricsJson']),
      sourceVersionHash:
          serializer.fromJson<String?>(json['sourceVersionHash']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'weekStartDate': serializer.toJson<String>(weekStartDate),
      'weekEndDate': serializer.toJson<String>(weekEndDate),
      'aggregatedMetricsJson': serializer.toJson<String>(aggregatedMetricsJson),
      'sourceVersionHash': serializer.toJson<String?>(sourceVersionHash),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  WeeklySummary copyWith(
          {String? id,
          String? weekStartDate,
          String? weekEndDate,
          String? aggregatedMetricsJson,
          Value<String?> sourceVersionHash = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      WeeklySummary(
        id: id ?? this.id,
        weekStartDate: weekStartDate ?? this.weekStartDate,
        weekEndDate: weekEndDate ?? this.weekEndDate,
        aggregatedMetricsJson:
            aggregatedMetricsJson ?? this.aggregatedMetricsJson,
        sourceVersionHash: sourceVersionHash.present
            ? sourceVersionHash.value
            : this.sourceVersionHash,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  WeeklySummary copyWithCompanion(WeeklySummariesCompanion data) {
    return WeeklySummary(
      id: data.id.present ? data.id.value : this.id,
      weekStartDate: data.weekStartDate.present
          ? data.weekStartDate.value
          : this.weekStartDate,
      weekEndDate:
          data.weekEndDate.present ? data.weekEndDate.value : this.weekEndDate,
      aggregatedMetricsJson: data.aggregatedMetricsJson.present
          ? data.aggregatedMetricsJson.value
          : this.aggregatedMetricsJson,
      sourceVersionHash: data.sourceVersionHash.present
          ? data.sourceVersionHash.value
          : this.sourceVersionHash,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeeklySummary(')
          ..write('id: $id, ')
          ..write('weekStartDate: $weekStartDate, ')
          ..write('weekEndDate: $weekEndDate, ')
          ..write('aggregatedMetricsJson: $aggregatedMetricsJson, ')
          ..write('sourceVersionHash: $sourceVersionHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      weekStartDate,
      weekEndDate,
      aggregatedMetricsJson,
      sourceVersionHash,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeeklySummary &&
          other.id == this.id &&
          other.weekStartDate == this.weekStartDate &&
          other.weekEndDate == this.weekEndDate &&
          other.aggregatedMetricsJson == this.aggregatedMetricsJson &&
          other.sourceVersionHash == this.sourceVersionHash &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class WeeklySummariesCompanion extends UpdateCompanion<WeeklySummary> {
  final Value<String> id;
  final Value<String> weekStartDate;
  final Value<String> weekEndDate;
  final Value<String> aggregatedMetricsJson;
  final Value<String?> sourceVersionHash;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const WeeklySummariesCompanion({
    this.id = const Value.absent(),
    this.weekStartDate = const Value.absent(),
    this.weekEndDate = const Value.absent(),
    this.aggregatedMetricsJson = const Value.absent(),
    this.sourceVersionHash = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeeklySummariesCompanion.insert({
    required String id,
    required String weekStartDate,
    required String weekEndDate,
    required String aggregatedMetricsJson,
    this.sourceVersionHash = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        weekStartDate = Value(weekStartDate),
        weekEndDate = Value(weekEndDate),
        aggregatedMetricsJson = Value(aggregatedMetricsJson),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<WeeklySummary> custom({
    Expression<String>? id,
    Expression<String>? weekStartDate,
    Expression<String>? weekEndDate,
    Expression<String>? aggregatedMetricsJson,
    Expression<String>? sourceVersionHash,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (weekStartDate != null) 'week_start_date': weekStartDate,
      if (weekEndDate != null) 'week_end_date': weekEndDate,
      if (aggregatedMetricsJson != null)
        'aggregated_metrics_json': aggregatedMetricsJson,
      if (sourceVersionHash != null) 'source_version_hash': sourceVersionHash,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeeklySummariesCompanion copyWith(
      {Value<String>? id,
      Value<String>? weekStartDate,
      Value<String>? weekEndDate,
      Value<String>? aggregatedMetricsJson,
      Value<String?>? sourceVersionHash,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return WeeklySummariesCompanion(
      id: id ?? this.id,
      weekStartDate: weekStartDate ?? this.weekStartDate,
      weekEndDate: weekEndDate ?? this.weekEndDate,
      aggregatedMetricsJson:
          aggregatedMetricsJson ?? this.aggregatedMetricsJson,
      sourceVersionHash: sourceVersionHash ?? this.sourceVersionHash,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (weekStartDate.present) {
      map['week_start_date'] = Variable<String>(weekStartDate.value);
    }
    if (weekEndDate.present) {
      map['week_end_date'] = Variable<String>(weekEndDate.value);
    }
    if (aggregatedMetricsJson.present) {
      map['aggregated_metrics_json'] =
          Variable<String>(aggregatedMetricsJson.value);
    }
    if (sourceVersionHash.present) {
      map['source_version_hash'] = Variable<String>(sourceVersionHash.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeeklySummariesCompanion(')
          ..write('id: $id, ')
          ..write('weekStartDate: $weekStartDate, ')
          ..write('weekEndDate: $weekEndDate, ')
          ..write('aggregatedMetricsJson: $aggregatedMetricsJson, ')
          ..write('sourceVersionHash: $sourceVersionHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MonthlySummariesTable extends MonthlySummaries
    with TableInfo<$MonthlySummariesTable, MonthlySummary> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthlySummariesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<String> month = GeneratedColumn<String>(
      'month', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _aggregatedMetricsJsonMeta =
      const VerificationMeta('aggregatedMetricsJson');
  @override
  late final GeneratedColumn<String> aggregatedMetricsJson =
      GeneratedColumn<String>('aggregated_metrics_json', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sourceWeekHashMeta =
      const VerificationMeta('sourceWeekHash');
  @override
  late final GeneratedColumn<String> sourceWeekHash = GeneratedColumn<String>(
      'source_week_hash', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        month,
        aggregatedMetricsJson,
        sourceWeekHash,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'monthly_summaries';
  @override
  VerificationContext validateIntegrity(Insertable<MonthlySummary> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('month')) {
      context.handle(
          _monthMeta, month.isAcceptableOrUnknown(data['month']!, _monthMeta));
    } else if (isInserting) {
      context.missing(_monthMeta);
    }
    if (data.containsKey('aggregated_metrics_json')) {
      context.handle(
          _aggregatedMetricsJsonMeta,
          aggregatedMetricsJson.isAcceptableOrUnknown(
              data['aggregated_metrics_json']!, _aggregatedMetricsJsonMeta));
    } else if (isInserting) {
      context.missing(_aggregatedMetricsJsonMeta);
    }
    if (data.containsKey('source_week_hash')) {
      context.handle(
          _sourceWeekHashMeta,
          sourceWeekHash.isAcceptableOrUnknown(
              data['source_week_hash']!, _sourceWeekHashMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MonthlySummary map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthlySummary(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      month: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}month'])!,
      aggregatedMetricsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}aggregated_metrics_json'])!,
      sourceWeekHash: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}source_week_hash']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $MonthlySummariesTable createAlias(String alias) {
    return $MonthlySummariesTable(attachedDatabase, alias);
  }
}

class MonthlySummary extends DataClass implements Insertable<MonthlySummary> {
  final String id;

  /// Format: YYYY-MM.
  final String month;

  /// JSON encoded Map<String, dynamic> of aggregated metrics.
  final String aggregatedMetricsJson;

  /// Hash of the input weekly summaries used to generate this summary.
  /// (Used later for performance optimizations).
  final String? sourceWeekHash;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const MonthlySummary(
      {required this.id,
      required this.month,
      required this.aggregatedMetricsJson,
      this.sourceWeekHash,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['month'] = Variable<String>(month);
    map['aggregated_metrics_json'] = Variable<String>(aggregatedMetricsJson);
    if (!nullToAbsent || sourceWeekHash != null) {
      map['source_week_hash'] = Variable<String>(sourceWeekHash);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  MonthlySummariesCompanion toCompanion(bool nullToAbsent) {
    return MonthlySummariesCompanion(
      id: Value(id),
      month: Value(month),
      aggregatedMetricsJson: Value(aggregatedMetricsJson),
      sourceWeekHash: sourceWeekHash == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceWeekHash),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory MonthlySummary.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthlySummary(
      id: serializer.fromJson<String>(json['id']),
      month: serializer.fromJson<String>(json['month']),
      aggregatedMetricsJson:
          serializer.fromJson<String>(json['aggregatedMetricsJson']),
      sourceWeekHash: serializer.fromJson<String?>(json['sourceWeekHash']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'month': serializer.toJson<String>(month),
      'aggregatedMetricsJson': serializer.toJson<String>(aggregatedMetricsJson),
      'sourceWeekHash': serializer.toJson<String?>(sourceWeekHash),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  MonthlySummary copyWith(
          {String? id,
          String? month,
          String? aggregatedMetricsJson,
          Value<String?> sourceWeekHash = const Value.absent(),
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      MonthlySummary(
        id: id ?? this.id,
        month: month ?? this.month,
        aggregatedMetricsJson:
            aggregatedMetricsJson ?? this.aggregatedMetricsJson,
        sourceWeekHash:
            sourceWeekHash.present ? sourceWeekHash.value : this.sourceWeekHash,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  MonthlySummary copyWithCompanion(MonthlySummariesCompanion data) {
    return MonthlySummary(
      id: data.id.present ? data.id.value : this.id,
      month: data.month.present ? data.month.value : this.month,
      aggregatedMetricsJson: data.aggregatedMetricsJson.present
          ? data.aggregatedMetricsJson.value
          : this.aggregatedMetricsJson,
      sourceWeekHash: data.sourceWeekHash.present
          ? data.sourceWeekHash.value
          : this.sourceWeekHash,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthlySummary(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('aggregatedMetricsJson: $aggregatedMetricsJson, ')
          ..write('sourceWeekHash: $sourceWeekHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, month, aggregatedMetricsJson,
      sourceWeekHash, createdAt, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthlySummary &&
          other.id == this.id &&
          other.month == this.month &&
          other.aggregatedMetricsJson == this.aggregatedMetricsJson &&
          other.sourceWeekHash == this.sourceWeekHash &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class MonthlySummariesCompanion extends UpdateCompanion<MonthlySummary> {
  final Value<String> id;
  final Value<String> month;
  final Value<String> aggregatedMetricsJson;
  final Value<String?> sourceWeekHash;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const MonthlySummariesCompanion({
    this.id = const Value.absent(),
    this.month = const Value.absent(),
    this.aggregatedMetricsJson = const Value.absent(),
    this.sourceWeekHash = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MonthlySummariesCompanion.insert({
    required String id,
    required String month,
    required String aggregatedMetricsJson,
    this.sourceWeekHash = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        month = Value(month),
        aggregatedMetricsJson = Value(aggregatedMetricsJson),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<MonthlySummary> custom({
    Expression<String>? id,
    Expression<String>? month,
    Expression<String>? aggregatedMetricsJson,
    Expression<String>? sourceWeekHash,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (month != null) 'month': month,
      if (aggregatedMetricsJson != null)
        'aggregated_metrics_json': aggregatedMetricsJson,
      if (sourceWeekHash != null) 'source_week_hash': sourceWeekHash,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MonthlySummariesCompanion copyWith(
      {Value<String>? id,
      Value<String>? month,
      Value<String>? aggregatedMetricsJson,
      Value<String?>? sourceWeekHash,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return MonthlySummariesCompanion(
      id: id ?? this.id,
      month: month ?? this.month,
      aggregatedMetricsJson:
          aggregatedMetricsJson ?? this.aggregatedMetricsJson,
      sourceWeekHash: sourceWeekHash ?? this.sourceWeekHash,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (month.present) {
      map['month'] = Variable<String>(month.value);
    }
    if (aggregatedMetricsJson.present) {
      map['aggregated_metrics_json'] =
          Variable<String>(aggregatedMetricsJson.value);
    }
    if (sourceWeekHash.present) {
      map['source_week_hash'] = Variable<String>(sourceWeekHash.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthlySummariesCompanion(')
          ..write('id: $id, ')
          ..write('month: $month, ')
          ..write('aggregatedMetricsJson: $aggregatedMetricsJson, ')
          ..write('sourceWeekHash: $sourceWeekHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlignmentDaysTable extends AlignmentDays
    with TableInfo<$AlignmentDaysTable, AlignmentDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlignmentDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
      'date', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _overallScoreMeta =
      const VerificationMeta('overallScore');
  @override
  late final GeneratedColumn<int> overallScore = GeneratedColumn<int>(
      'overall_score', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _routineScoreMeta =
      const VerificationMeta('routineScore');
  @override
  late final GeneratedColumn<int> routineScore = GeneratedColumn<int>(
      'routine_score', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _selfScoreMeta =
      const VerificationMeta('selfScore');
  @override
  late final GeneratedColumn<int> selfScore = GeneratedColumn<int>(
      'self_score', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _completenessRatioMeta =
      const VerificationMeta('completenessRatio');
  @override
  late final GeneratedColumn<double> completenessRatio =
      GeneratedColumn<double>('completeness_ratio', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _reasonsJsonMeta =
      const VerificationMeta('reasonsJson');
  @override
  late final GeneratedColumn<String> reasonsJson = GeneratedColumn<String>(
      'reasons_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sourceHashMeta =
      const VerificationMeta('sourceHash');
  @override
  late final GeneratedColumn<String> sourceHash = GeneratedColumn<String>(
      'source_hash', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _deletedAtMeta =
      const VerificationMeta('deletedAt');
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
      'deleted_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        date,
        overallScore,
        routineScore,
        selfScore,
        completenessRatio,
        reasonsJson,
        sourceHash,
        createdAt,
        updatedAt,
        deletedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alignment_days';
  @override
  VerificationContext validateIntegrity(Insertable<AlignmentDay> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('overall_score')) {
      context.handle(
          _overallScoreMeta,
          overallScore.isAcceptableOrUnknown(
              data['overall_score']!, _overallScoreMeta));
    } else if (isInserting) {
      context.missing(_overallScoreMeta);
    }
    if (data.containsKey('routine_score')) {
      context.handle(
          _routineScoreMeta,
          routineScore.isAcceptableOrUnknown(
              data['routine_score']!, _routineScoreMeta));
    } else if (isInserting) {
      context.missing(_routineScoreMeta);
    }
    if (data.containsKey('self_score')) {
      context.handle(_selfScoreMeta,
          selfScore.isAcceptableOrUnknown(data['self_score']!, _selfScoreMeta));
    }
    if (data.containsKey('completeness_ratio')) {
      context.handle(
          _completenessRatioMeta,
          completenessRatio.isAcceptableOrUnknown(
              data['completeness_ratio']!, _completenessRatioMeta));
    } else if (isInserting) {
      context.missing(_completenessRatioMeta);
    }
    if (data.containsKey('reasons_json')) {
      context.handle(
          _reasonsJsonMeta,
          reasonsJson.isAcceptableOrUnknown(
              data['reasons_json']!, _reasonsJsonMeta));
    } else if (isInserting) {
      context.missing(_reasonsJsonMeta);
    }
    if (data.containsKey('source_hash')) {
      context.handle(
          _sourceHashMeta,
          sourceHash.isAcceptableOrUnknown(
              data['source_hash']!, _sourceHashMeta));
    } else if (isInserting) {
      context.missing(_sourceHashMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(_deletedAtMeta,
          deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlignmentDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlignmentDay(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      overallScore: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}overall_score'])!,
      routineScore: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}routine_score'])!,
      selfScore: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}self_score']),
      completenessRatio: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}completeness_ratio'])!,
      reasonsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reasons_json'])!,
      sourceHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source_hash'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      deletedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}deleted_at']),
    );
  }

  @override
  $AlignmentDaysTable createAlias(String alias) {
    return $AlignmentDaysTable(attachedDatabase, alias);
  }
}

class AlignmentDay extends DataClass implements Insertable<AlignmentDay> {
  final String id;
  final String date;
  final int overallScore;
  final int routineScore;
  final int? selfScore;
  final double completenessRatio;
  final String reasonsJson;
  final String sourceHash;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const AlignmentDay(
      {required this.id,
      required this.date,
      required this.overallScore,
      required this.routineScore,
      this.selfScore,
      required this.completenessRatio,
      required this.reasonsJson,
      required this.sourceHash,
      required this.createdAt,
      required this.updatedAt,
      this.deletedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['overall_score'] = Variable<int>(overallScore);
    map['routine_score'] = Variable<int>(routineScore);
    if (!nullToAbsent || selfScore != null) {
      map['self_score'] = Variable<int>(selfScore);
    }
    map['completeness_ratio'] = Variable<double>(completenessRatio);
    map['reasons_json'] = Variable<String>(reasonsJson);
    map['source_hash'] = Variable<String>(sourceHash);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  AlignmentDaysCompanion toCompanion(bool nullToAbsent) {
    return AlignmentDaysCompanion(
      id: Value(id),
      date: Value(date),
      overallScore: Value(overallScore),
      routineScore: Value(routineScore),
      selfScore: selfScore == null && nullToAbsent
          ? const Value.absent()
          : Value(selfScore),
      completenessRatio: Value(completenessRatio),
      reasonsJson: Value(reasonsJson),
      sourceHash: Value(sourceHash),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory AlignmentDay.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlignmentDay(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      overallScore: serializer.fromJson<int>(json['overallScore']),
      routineScore: serializer.fromJson<int>(json['routineScore']),
      selfScore: serializer.fromJson<int?>(json['selfScore']),
      completenessRatio: serializer.fromJson<double>(json['completenessRatio']),
      reasonsJson: serializer.fromJson<String>(json['reasonsJson']),
      sourceHash: serializer.fromJson<String>(json['sourceHash']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'overallScore': serializer.toJson<int>(overallScore),
      'routineScore': serializer.toJson<int>(routineScore),
      'selfScore': serializer.toJson<int?>(selfScore),
      'completenessRatio': serializer.toJson<double>(completenessRatio),
      'reasonsJson': serializer.toJson<String>(reasonsJson),
      'sourceHash': serializer.toJson<String>(sourceHash),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  AlignmentDay copyWith(
          {String? id,
          String? date,
          int? overallScore,
          int? routineScore,
          Value<int?> selfScore = const Value.absent(),
          double? completenessRatio,
          String? reasonsJson,
          String? sourceHash,
          DateTime? createdAt,
          DateTime? updatedAt,
          Value<DateTime?> deletedAt = const Value.absent()}) =>
      AlignmentDay(
        id: id ?? this.id,
        date: date ?? this.date,
        overallScore: overallScore ?? this.overallScore,
        routineScore: routineScore ?? this.routineScore,
        selfScore: selfScore.present ? selfScore.value : this.selfScore,
        completenessRatio: completenessRatio ?? this.completenessRatio,
        reasonsJson: reasonsJson ?? this.reasonsJson,
        sourceHash: sourceHash ?? this.sourceHash,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
      );
  AlignmentDay copyWithCompanion(AlignmentDaysCompanion data) {
    return AlignmentDay(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      overallScore: data.overallScore.present
          ? data.overallScore.value
          : this.overallScore,
      routineScore: data.routineScore.present
          ? data.routineScore.value
          : this.routineScore,
      selfScore: data.selfScore.present ? data.selfScore.value : this.selfScore,
      completenessRatio: data.completenessRatio.present
          ? data.completenessRatio.value
          : this.completenessRatio,
      reasonsJson:
          data.reasonsJson.present ? data.reasonsJson.value : this.reasonsJson,
      sourceHash:
          data.sourceHash.present ? data.sourceHash.value : this.sourceHash,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlignmentDay(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('overallScore: $overallScore, ')
          ..write('routineScore: $routineScore, ')
          ..write('selfScore: $selfScore, ')
          ..write('completenessRatio: $completenessRatio, ')
          ..write('reasonsJson: $reasonsJson, ')
          ..write('sourceHash: $sourceHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      date,
      overallScore,
      routineScore,
      selfScore,
      completenessRatio,
      reasonsJson,
      sourceHash,
      createdAt,
      updatedAt,
      deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlignmentDay &&
          other.id == this.id &&
          other.date == this.date &&
          other.overallScore == this.overallScore &&
          other.routineScore == this.routineScore &&
          other.selfScore == this.selfScore &&
          other.completenessRatio == this.completenessRatio &&
          other.reasonsJson == this.reasonsJson &&
          other.sourceHash == this.sourceHash &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class AlignmentDaysCompanion extends UpdateCompanion<AlignmentDay> {
  final Value<String> id;
  final Value<String> date;
  final Value<int> overallScore;
  final Value<int> routineScore;
  final Value<int?> selfScore;
  final Value<double> completenessRatio;
  final Value<String> reasonsJson;
  final Value<String> sourceHash;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const AlignmentDaysCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.overallScore = const Value.absent(),
    this.routineScore = const Value.absent(),
    this.selfScore = const Value.absent(),
    this.completenessRatio = const Value.absent(),
    this.reasonsJson = const Value.absent(),
    this.sourceHash = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlignmentDaysCompanion.insert({
    required String id,
    required String date,
    required int overallScore,
    required int routineScore,
    this.selfScore = const Value.absent(),
    required double completenessRatio,
    required String reasonsJson,
    required String sourceHash,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        date = Value(date),
        overallScore = Value(overallScore),
        routineScore = Value(routineScore),
        completenessRatio = Value(completenessRatio),
        reasonsJson = Value(reasonsJson),
        sourceHash = Value(sourceHash),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<AlignmentDay> custom({
    Expression<String>? id,
    Expression<String>? date,
    Expression<int>? overallScore,
    Expression<int>? routineScore,
    Expression<int>? selfScore,
    Expression<double>? completenessRatio,
    Expression<String>? reasonsJson,
    Expression<String>? sourceHash,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (overallScore != null) 'overall_score': overallScore,
      if (routineScore != null) 'routine_score': routineScore,
      if (selfScore != null) 'self_score': selfScore,
      if (completenessRatio != null) 'completeness_ratio': completenessRatio,
      if (reasonsJson != null) 'reasons_json': reasonsJson,
      if (sourceHash != null) 'source_hash': sourceHash,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlignmentDaysCompanion copyWith(
      {Value<String>? id,
      Value<String>? date,
      Value<int>? overallScore,
      Value<int>? routineScore,
      Value<int?>? selfScore,
      Value<double>? completenessRatio,
      Value<String>? reasonsJson,
      Value<String>? sourceHash,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt,
      Value<DateTime?>? deletedAt,
      Value<int>? rowid}) {
    return AlignmentDaysCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      overallScore: overallScore ?? this.overallScore,
      routineScore: routineScore ?? this.routineScore,
      selfScore: selfScore ?? this.selfScore,
      completenessRatio: completenessRatio ?? this.completenessRatio,
      reasonsJson: reasonsJson ?? this.reasonsJson,
      sourceHash: sourceHash ?? this.sourceHash,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (overallScore.present) {
      map['overall_score'] = Variable<int>(overallScore.value);
    }
    if (routineScore.present) {
      map['routine_score'] = Variable<int>(routineScore.value);
    }
    if (selfScore.present) {
      map['self_score'] = Variable<int>(selfScore.value);
    }
    if (completenessRatio.present) {
      map['completeness_ratio'] = Variable<double>(completenessRatio.value);
    }
    if (reasonsJson.present) {
      map['reasons_json'] = Variable<String>(reasonsJson.value);
    }
    if (sourceHash.present) {
      map['source_hash'] = Variable<String>(sourceHash.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlignmentDaysCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('overallScore: $overallScore, ')
          ..write('routineScore: $routineScore, ')
          ..write('selfScore: $selfScore, ')
          ..write('completenessRatio: $completenessRatio, ')
          ..write('reasonsJson: $reasonsJson, ')
          ..write('sourceHash: $sourceHash, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $HealthProfilesTable healthProfiles = $HealthProfilesTable(this);
  late final $WorkoutProgramsTable workoutPrograms =
      $WorkoutProgramsTable(this);
  late final $WorkoutExercisesTable workoutExercises =
      $WorkoutExercisesTable(this);
  late final $DietTargetsTable dietTargets = $DietTargetsTable(this);
  late final $HydrationTargetsTable hydrationTargets =
      $HydrationTargetsTable(this);
  late final $SleepTargetsTable sleepTargets = $SleepTargetsTable(this);
  late final $SupplementListsTable supplementLists =
      $SupplementListsTable(this);
  late final $HealthDailyLogsTable healthDailyLogs =
      $HealthDailyLogsTable(this);
  late final $EducationProfilesTable educationProfiles =
      $EducationProfilesTable(this);
  late final $CoursesTable courses = $CoursesTable(this);
  late final $StudyProgramsTable studyPrograms = $StudyProgramsTable(this);
  late final $StudyDailyLogsTable studyDailyLogs = $StudyDailyLogsTable(this);
  late final $FinanceProfilesTable financeProfiles =
      $FinanceProfilesTable(this);
  late final $AssetsTable assets = $AssetsTable(this);
  late final $FinanceTransactionsTable financeTransactions =
      $FinanceTransactionsTable(this);
  late final $PortfolioSnapshotsTable portfolioSnapshots =
      $PortfolioSnapshotsTable(this);
  late final $LifeProfilesTable lifeProfiles = $LifeProfilesTable(this);
  late final $LongTermGoalsTable longTermGoals = $LongTermGoalsTable(this);
  late final $GoalProgressLogsTable goalProgressLogs =
      $GoalProgressLogsTable(this);
  late final $DailyAlignmentLogsTable dailyAlignmentLogs =
      $DailyAlignmentLogsTable(this);
  late final $RoutinesTable routines = $RoutinesTable(this);
  late final $RoutineLogsTable routineLogs = $RoutineLogsTable(this);
  late final $DailyEntriesTable dailyEntries = $DailyEntriesTable(this);
  late final $LegacyWeeklySummariesTable legacyWeeklySummaries =
      $LegacyWeeklySummariesTable(this);
  late final $LegacyMonthlySummariesTable legacyMonthlySummaries =
      $LegacyMonthlySummariesTable(this);
  late final $DailyStatusTable dailyStatus = $DailyStatusTable(this);
  late final $OnboardingStatesTable onboardingStates =
      $OnboardingStatesTable(this);
  late final $TodayCardConfigsTable todayCardConfigs =
      $TodayCardConfigsTable(this);
  late final $WeeklySummariesTable weeklySummaries =
      $WeeklySummariesTable(this);
  late final $MonthlySummariesTable monthlySummaries =
      $MonthlySummariesTable(this);
  late final $AlignmentDaysTable alignmentDays = $AlignmentDaysTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        userProfiles,
        appSettings,
        healthProfiles,
        workoutPrograms,
        workoutExercises,
        dietTargets,
        hydrationTargets,
        sleepTargets,
        supplementLists,
        healthDailyLogs,
        educationProfiles,
        courses,
        studyPrograms,
        studyDailyLogs,
        financeProfiles,
        assets,
        financeTransactions,
        portfolioSnapshots,
        lifeProfiles,
        longTermGoals,
        goalProgressLogs,
        dailyAlignmentLogs,
        routines,
        routineLogs,
        dailyEntries,
        legacyWeeklySummaries,
        legacyMonthlySummaries,
        dailyStatus,
        onboardingStates,
        todayCardConfigs,
        weeklySummaries,
        monthlySummaries,
        alignmentDays
      ];
}

typedef $$UserProfilesTableCreateCompanionBuilder = UserProfilesCompanion
    Function({
  required String id,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  required String name,
  required int age,
  required String gender,
  required double heightCm,
  required double weightKg,
  Value<int> rowid,
});
typedef $$UserProfilesTableUpdateCompanionBuilder = UserProfilesCompanion
    Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> name,
  Value<int> age,
  Value<String> gender,
  Value<double> heightCm,
  Value<double> weightKg,
  Value<int> rowid,
});

final class $$UserProfilesTableReferences
    extends BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfileData> {
  $$UserProfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$HealthProfilesTable, List<HealthProfileData>>
      _healthProfilesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.healthProfiles,
              aliasName: $_aliasNameGenerator(
                  db.userProfiles.id, db.healthProfiles.userId));

  $$HealthProfilesTableProcessedTableManager get healthProfilesRefs {
    final manager = $$HealthProfilesTableTableManager($_db, $_db.healthProfiles)
        .filter((f) => f.userId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_healthProfilesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$WorkoutProgramsTable, List<WorkoutProgramData>>
      _workoutProgramsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.workoutPrograms,
              aliasName: $_aliasNameGenerator(
                  db.userProfiles.id, db.workoutPrograms.userId));

  $$WorkoutProgramsTableProcessedTableManager get workoutProgramsRefs {
    final manager =
        $$WorkoutProgramsTableTableManager($_db, $_db.workoutPrograms)
            .filter((f) => f.userId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_workoutProgramsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$EducationProfilesTable,
      List<EducationProfileData>> _educationProfilesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.educationProfiles,
          aliasName: $_aliasNameGenerator(
              db.userProfiles.id, db.educationProfiles.userId));

  $$EducationProfilesTableProcessedTableManager get educationProfilesRefs {
    final manager =
        $$EducationProfilesTableTableManager($_db, $_db.educationProfiles)
            .filter((f) => f.userId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_educationProfilesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$FinanceProfilesTable, List<FinanceProfileData>>
      _financeProfilesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.financeProfiles,
              aliasName: $_aliasNameGenerator(
                  db.userProfiles.id, db.financeProfiles.userId));

  $$FinanceProfilesTableProcessedTableManager get financeProfilesRefs {
    final manager =
        $$FinanceProfilesTableTableManager($_db, $_db.financeProfiles)
            .filter((f) => f.userId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_financeProfilesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$LifeProfilesTable, List<LifeProfileData>>
      _lifeProfilesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.lifeProfiles,
          aliasName:
              $_aliasNameGenerator(db.userProfiles.id, db.lifeProfiles.userId));

  $$LifeProfilesTableProcessedTableManager get lifeProfilesRefs {
    final manager = $$LifeProfilesTableTableManager($_db, $_db.lifeProfiles)
        .filter((f) => f.userId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_lifeProfilesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$UserProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get age => $composableBuilder(
      column: $table.age, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gender => $composableBuilder(
      column: $table.gender, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get heightCm => $composableBuilder(
      column: $table.heightCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get weightKg => $composableBuilder(
      column: $table.weightKg, builder: (column) => ColumnFilters(column));

  Expression<bool> healthProfilesRefs(
      Expression<bool> Function($$HealthProfilesTableFilterComposer f) f) {
    final $$HealthProfilesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.healthProfiles,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$HealthProfilesTableFilterComposer(
              $db: $db,
              $table: $db.healthProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> workoutProgramsRefs(
      Expression<bool> Function($$WorkoutProgramsTableFilterComposer f) f) {
    final $$WorkoutProgramsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.workoutPrograms,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WorkoutProgramsTableFilterComposer(
              $db: $db,
              $table: $db.workoutPrograms,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> educationProfilesRefs(
      Expression<bool> Function($$EducationProfilesTableFilterComposer f) f) {
    final $$EducationProfilesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.educationProfiles,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$EducationProfilesTableFilterComposer(
              $db: $db,
              $table: $db.educationProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> financeProfilesRefs(
      Expression<bool> Function($$FinanceProfilesTableFilterComposer f) f) {
    final $$FinanceProfilesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.financeProfiles,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FinanceProfilesTableFilterComposer(
              $db: $db,
              $table: $db.financeProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> lifeProfilesRefs(
      Expression<bool> Function($$LifeProfilesTableFilterComposer f) f) {
    final $$LifeProfilesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.lifeProfiles,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LifeProfilesTableFilterComposer(
              $db: $db,
              $table: $db.lifeProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$UserProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get age => $composableBuilder(
      column: $table.age, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gender => $composableBuilder(
      column: $table.gender, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get heightCm => $composableBuilder(
      column: $table.heightCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get weightKg => $composableBuilder(
      column: $table.weightKg, builder: (column) => ColumnOrderings(column));
}

class $$UserProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumn<double> get heightCm =>
      $composableBuilder(column: $table.heightCm, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  Expression<T> healthProfilesRefs<T extends Object>(
      Expression<T> Function($$HealthProfilesTableAnnotationComposer a) f) {
    final $$HealthProfilesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.healthProfiles,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$HealthProfilesTableAnnotationComposer(
              $db: $db,
              $table: $db.healthProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> workoutProgramsRefs<T extends Object>(
      Expression<T> Function($$WorkoutProgramsTableAnnotationComposer a) f) {
    final $$WorkoutProgramsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.workoutPrograms,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WorkoutProgramsTableAnnotationComposer(
              $db: $db,
              $table: $db.workoutPrograms,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> educationProfilesRefs<T extends Object>(
      Expression<T> Function($$EducationProfilesTableAnnotationComposer a) f) {
    final $$EducationProfilesTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.educationProfiles,
            getReferencedColumn: (t) => t.userId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$EducationProfilesTableAnnotationComposer(
                  $db: $db,
                  $table: $db.educationProfiles,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> financeProfilesRefs<T extends Object>(
      Expression<T> Function($$FinanceProfilesTableAnnotationComposer a) f) {
    final $$FinanceProfilesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.financeProfiles,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FinanceProfilesTableAnnotationComposer(
              $db: $db,
              $table: $db.financeProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> lifeProfilesRefs<T extends Object>(
      Expression<T> Function($$LifeProfilesTableAnnotationComposer a) f) {
    final $$LifeProfilesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.lifeProfiles,
        getReferencedColumn: (t) => t.userId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LifeProfilesTableAnnotationComposer(
              $db: $db,
              $table: $db.lifeProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$UserProfilesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserProfilesTable,
    UserProfileData,
    $$UserProfilesTableFilterComposer,
    $$UserProfilesTableOrderingComposer,
    $$UserProfilesTableAnnotationComposer,
    $$UserProfilesTableCreateCompanionBuilder,
    $$UserProfilesTableUpdateCompanionBuilder,
    (UserProfileData, $$UserProfilesTableReferences),
    UserProfileData,
    PrefetchHooks Function(
        {bool healthProfilesRefs,
        bool workoutProgramsRefs,
        bool educationProfilesRefs,
        bool financeProfilesRefs,
        bool lifeProfilesRefs})> {
  $$UserProfilesTableTableManager(_$AppDatabase db, $UserProfilesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> age = const Value.absent(),
            Value<String> gender = const Value.absent(),
            Value<double> heightCm = const Value.absent(),
            Value<double> weightKg = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserProfilesCompanion(
            id: id,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            name: name,
            age: age,
            gender: gender,
            heightCm: heightCm,
            weightKg: weightKg,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            required String name,
            required int age,
            required String gender,
            required double heightCm,
            required double weightKg,
            Value<int> rowid = const Value.absent(),
          }) =>
              UserProfilesCompanion.insert(
            id: id,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            name: name,
            age: age,
            gender: gender,
            heightCm: heightCm,
            weightKg: weightKg,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$UserProfilesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {healthProfilesRefs = false,
              workoutProgramsRefs = false,
              educationProfilesRefs = false,
              financeProfilesRefs = false,
              lifeProfilesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (healthProfilesRefs) db.healthProfiles,
                if (workoutProgramsRefs) db.workoutPrograms,
                if (educationProfilesRefs) db.educationProfiles,
                if (financeProfilesRefs) db.financeProfiles,
                if (lifeProfilesRefs) db.lifeProfiles
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (healthProfilesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$UserProfilesTableReferences
                            ._healthProfilesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UserProfilesTableReferences(db, table, p0)
                                .healthProfilesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.userId == item.id),
                        typedResults: items),
                  if (workoutProgramsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$UserProfilesTableReferences
                            ._workoutProgramsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UserProfilesTableReferences(db, table, p0)
                                .workoutProgramsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.userId == item.id),
                        typedResults: items),
                  if (educationProfilesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$UserProfilesTableReferences
                            ._educationProfilesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UserProfilesTableReferences(db, table, p0)
                                .educationProfilesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.userId == item.id),
                        typedResults: items),
                  if (financeProfilesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$UserProfilesTableReferences
                            ._financeProfilesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UserProfilesTableReferences(db, table, p0)
                                .financeProfilesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.userId == item.id),
                        typedResults: items),
                  if (lifeProfilesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$UserProfilesTableReferences
                            ._lifeProfilesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$UserProfilesTableReferences(db, table, p0)
                                .lifeProfilesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.userId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$UserProfilesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UserProfilesTable,
    UserProfileData,
    $$UserProfilesTableFilterComposer,
    $$UserProfilesTableOrderingComposer,
    $$UserProfilesTableAnnotationComposer,
    $$UserProfilesTableCreateCompanionBuilder,
    $$UserProfilesTableUpdateCompanionBuilder,
    (UserProfileData, $$UserProfilesTableReferences),
    UserProfileData,
    PrefetchHooks Function(
        {bool healthProfilesRefs,
        bool workoutProgramsRefs,
        bool educationProfilesRefs,
        bool financeProfilesRefs,
        bool lifeProfilesRefs})>;
typedef $$AppSettingsTableCreateCompanionBuilder = AppSettingsCompanion
    Function({
  Value<String> themeMode,
  Value<bool> reduceMotion,
  Value<bool> onboardingCompleted,
  Value<int> id,
});
typedef $$AppSettingsTableUpdateCompanionBuilder = AppSettingsCompanion
    Function({
  Value<String> themeMode,
  Value<bool> reduceMotion,
  Value<bool> onboardingCompleted,
  Value<int> id,
});

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get themeMode => $composableBuilder(
      column: $table.themeMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get reduceMotion => $composableBuilder(
      column: $table.reduceMotion, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
      column: $table.onboardingCompleted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get themeMode => $composableBuilder(
      column: $table.themeMode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get reduceMotion => $composableBuilder(
      column: $table.reduceMotion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
      column: $table.onboardingCompleted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<bool> get reduceMotion => $composableBuilder(
      column: $table.reduceMotion, builder: (column) => column);

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
      column: $table.onboardingCompleted, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);
}

class $$AppSettingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AppSettingsTable,
    AppSettingData,
    $$AppSettingsTableFilterComposer,
    $$AppSettingsTableOrderingComposer,
    $$AppSettingsTableAnnotationComposer,
    $$AppSettingsTableCreateCompanionBuilder,
    $$AppSettingsTableUpdateCompanionBuilder,
    (
      AppSettingData,
      BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingData>
    ),
    AppSettingData,
    PrefetchHooks Function()> {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> themeMode = const Value.absent(),
            Value<bool> reduceMotion = const Value.absent(),
            Value<bool> onboardingCompleted = const Value.absent(),
            Value<int> id = const Value.absent(),
          }) =>
              AppSettingsCompanion(
            themeMode: themeMode,
            reduceMotion: reduceMotion,
            onboardingCompleted: onboardingCompleted,
            id: id,
          ),
          createCompanionCallback: ({
            Value<String> themeMode = const Value.absent(),
            Value<bool> reduceMotion = const Value.absent(),
            Value<bool> onboardingCompleted = const Value.absent(),
            Value<int> id = const Value.absent(),
          }) =>
              AppSettingsCompanion.insert(
            themeMode: themeMode,
            reduceMotion: reduceMotion,
            onboardingCompleted: onboardingCompleted,
            id: id,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AppSettingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AppSettingsTable,
    AppSettingData,
    $$AppSettingsTableFilterComposer,
    $$AppSettingsTableOrderingComposer,
    $$AppSettingsTableAnnotationComposer,
    $$AppSettingsTableCreateCompanionBuilder,
    $$AppSettingsTableUpdateCompanionBuilder,
    (
      AppSettingData,
      BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingData>
    ),
    AppSettingData,
    PrefetchHooks Function()>;
typedef $$HealthProfilesTableCreateCompanionBuilder = HealthProfilesCompanion
    Function({
  required String userId,
  required double bmr,
  required double tdee,
  required String goalType,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$HealthProfilesTableUpdateCompanionBuilder = HealthProfilesCompanion
    Function({
  Value<String> userId,
  Value<double> bmr,
  Value<double> tdee,
  Value<String> goalType,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$HealthProfilesTableReferences extends BaseReferences<
    _$AppDatabase, $HealthProfilesTable, HealthProfileData> {
  $$HealthProfilesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $UserProfilesTable _userIdTable(_$AppDatabase db) =>
      db.userProfiles.createAlias(
          $_aliasNameGenerator(db.healthProfiles.userId, db.userProfiles.id));

  $$UserProfilesTableProcessedTableManager? get userId {
    if ($_item.userId == null) return null;
    final manager = $$UserProfilesTableTableManager($_db, $_db.userProfiles)
        .filter((f) => f.id($_item.userId!));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$HealthProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $HealthProfilesTable> {
  $$HealthProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get bmr => $composableBuilder(
      column: $table.bmr, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get tdee => $composableBuilder(
      column: $table.tdee, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get goalType => $composableBuilder(
      column: $table.goalType, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  $$UserProfilesTableFilterComposer get userId {
    final $$UserProfilesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.userProfiles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserProfilesTableFilterComposer(
              $db: $db,
              $table: $db.userProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$HealthProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthProfilesTable> {
  $$HealthProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get bmr => $composableBuilder(
      column: $table.bmr, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get tdee => $composableBuilder(
      column: $table.tdee, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get goalType => $composableBuilder(
      column: $table.goalType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  $$UserProfilesTableOrderingComposer get userId {
    final $$UserProfilesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.userProfiles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserProfilesTableOrderingComposer(
              $db: $db,
              $table: $db.userProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$HealthProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthProfilesTable> {
  $$HealthProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get bmr =>
      $composableBuilder(column: $table.bmr, builder: (column) => column);

  GeneratedColumn<double> get tdee =>
      $composableBuilder(column: $table.tdee, builder: (column) => column);

  GeneratedColumn<String> get goalType =>
      $composableBuilder(column: $table.goalType, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$UserProfilesTableAnnotationComposer get userId {
    final $$UserProfilesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.userProfiles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserProfilesTableAnnotationComposer(
              $db: $db,
              $table: $db.userProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$HealthProfilesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HealthProfilesTable,
    HealthProfileData,
    $$HealthProfilesTableFilterComposer,
    $$HealthProfilesTableOrderingComposer,
    $$HealthProfilesTableAnnotationComposer,
    $$HealthProfilesTableCreateCompanionBuilder,
    $$HealthProfilesTableUpdateCompanionBuilder,
    (HealthProfileData, $$HealthProfilesTableReferences),
    HealthProfileData,
    PrefetchHooks Function({bool userId})> {
  $$HealthProfilesTableTableManager(
      _$AppDatabase db, $HealthProfilesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userId = const Value.absent(),
            Value<double> bmr = const Value.absent(),
            Value<double> tdee = const Value.absent(),
            Value<String> goalType = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HealthProfilesCompanion(
            userId: userId,
            bmr: bmr,
            tdee: tdee,
            goalType: goalType,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String userId,
            required double bmr,
            required double tdee,
            required String goalType,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HealthProfilesCompanion.insert(
            userId: userId,
            bmr: bmr,
            tdee: tdee,
            goalType: goalType,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$HealthProfilesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (userId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.userId,
                    referencedTable:
                        $$HealthProfilesTableReferences._userIdTable(db),
                    referencedColumn:
                        $$HealthProfilesTableReferences._userIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$HealthProfilesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $HealthProfilesTable,
    HealthProfileData,
    $$HealthProfilesTableFilterComposer,
    $$HealthProfilesTableOrderingComposer,
    $$HealthProfilesTableAnnotationComposer,
    $$HealthProfilesTableCreateCompanionBuilder,
    $$HealthProfilesTableUpdateCompanionBuilder,
    (HealthProfileData, $$HealthProfilesTableReferences),
    HealthProfileData,
    PrefetchHooks Function({bool userId})>;
typedef $$WorkoutProgramsTableCreateCompanionBuilder = WorkoutProgramsCompanion
    Function({
  required String id,
  required String userId,
  required String splitType,
  required int weeklyFrequency,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$WorkoutProgramsTableUpdateCompanionBuilder = WorkoutProgramsCompanion
    Function({
  Value<String> id,
  Value<String> userId,
  Value<String> splitType,
  Value<int> weeklyFrequency,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$WorkoutProgramsTableReferences extends BaseReferences<
    _$AppDatabase, $WorkoutProgramsTable, WorkoutProgramData> {
  $$WorkoutProgramsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $UserProfilesTable _userIdTable(_$AppDatabase db) =>
      db.userProfiles.createAlias(
          $_aliasNameGenerator(db.workoutPrograms.userId, db.userProfiles.id));

  $$UserProfilesTableProcessedTableManager? get userId {
    if ($_item.userId == null) return null;
    final manager = $$UserProfilesTableTableManager($_db, $_db.userProfiles)
        .filter((f) => f.id($_item.userId!));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$WorkoutExercisesTable, List<WorkoutExerciseData>>
      _workoutExercisesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.workoutExercises,
              aliasName: $_aliasNameGenerator(
                  db.workoutPrograms.id, db.workoutExercises.programId));

  $$WorkoutExercisesTableProcessedTableManager get workoutExercisesRefs {
    final manager =
        $$WorkoutExercisesTableTableManager($_db, $_db.workoutExercises)
            .filter((f) => f.programId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_workoutExercisesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$WorkoutProgramsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutProgramsTable> {
  $$WorkoutProgramsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get splitType => $composableBuilder(
      column: $table.splitType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get weeklyFrequency => $composableBuilder(
      column: $table.weeklyFrequency,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  $$UserProfilesTableFilterComposer get userId {
    final $$UserProfilesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.userProfiles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserProfilesTableFilterComposer(
              $db: $db,
              $table: $db.userProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> workoutExercisesRefs(
      Expression<bool> Function($$WorkoutExercisesTableFilterComposer f) f) {
    final $$WorkoutExercisesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.workoutExercises,
        getReferencedColumn: (t) => t.programId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WorkoutExercisesTableFilterComposer(
              $db: $db,
              $table: $db.workoutExercises,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$WorkoutProgramsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutProgramsTable> {
  $$WorkoutProgramsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get splitType => $composableBuilder(
      column: $table.splitType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get weeklyFrequency => $composableBuilder(
      column: $table.weeklyFrequency,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  $$UserProfilesTableOrderingComposer get userId {
    final $$UserProfilesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.userProfiles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserProfilesTableOrderingComposer(
              $db: $db,
              $table: $db.userProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$WorkoutProgramsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutProgramsTable> {
  $$WorkoutProgramsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get splitType =>
      $composableBuilder(column: $table.splitType, builder: (column) => column);

  GeneratedColumn<int> get weeklyFrequency => $composableBuilder(
      column: $table.weeklyFrequency, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$UserProfilesTableAnnotationComposer get userId {
    final $$UserProfilesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.userProfiles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserProfilesTableAnnotationComposer(
              $db: $db,
              $table: $db.userProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> workoutExercisesRefs<T extends Object>(
      Expression<T> Function($$WorkoutExercisesTableAnnotationComposer a) f) {
    final $$WorkoutExercisesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.workoutExercises,
        getReferencedColumn: (t) => t.programId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WorkoutExercisesTableAnnotationComposer(
              $db: $db,
              $table: $db.workoutExercises,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$WorkoutProgramsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WorkoutProgramsTable,
    WorkoutProgramData,
    $$WorkoutProgramsTableFilterComposer,
    $$WorkoutProgramsTableOrderingComposer,
    $$WorkoutProgramsTableAnnotationComposer,
    $$WorkoutProgramsTableCreateCompanionBuilder,
    $$WorkoutProgramsTableUpdateCompanionBuilder,
    (WorkoutProgramData, $$WorkoutProgramsTableReferences),
    WorkoutProgramData,
    PrefetchHooks Function({bool userId, bool workoutExercisesRefs})> {
  $$WorkoutProgramsTableTableManager(
      _$AppDatabase db, $WorkoutProgramsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutProgramsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutProgramsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutProgramsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> splitType = const Value.absent(),
            Value<int> weeklyFrequency = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WorkoutProgramsCompanion(
            id: id,
            userId: userId,
            splitType: splitType,
            weeklyFrequency: weeklyFrequency,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String splitType,
            required int weeklyFrequency,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WorkoutProgramsCompanion.insert(
            id: id,
            userId: userId,
            splitType: splitType,
            weeklyFrequency: weeklyFrequency,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$WorkoutProgramsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {userId = false, workoutExercisesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (workoutExercisesRefs) db.workoutExercises
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (userId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.userId,
                    referencedTable:
                        $$WorkoutProgramsTableReferences._userIdTable(db),
                    referencedColumn:
                        $$WorkoutProgramsTableReferences._userIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (workoutExercisesRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$WorkoutProgramsTableReferences
                            ._workoutExercisesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$WorkoutProgramsTableReferences(db, table, p0)
                                .workoutExercisesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.programId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$WorkoutProgramsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WorkoutProgramsTable,
    WorkoutProgramData,
    $$WorkoutProgramsTableFilterComposer,
    $$WorkoutProgramsTableOrderingComposer,
    $$WorkoutProgramsTableAnnotationComposer,
    $$WorkoutProgramsTableCreateCompanionBuilder,
    $$WorkoutProgramsTableUpdateCompanionBuilder,
    (WorkoutProgramData, $$WorkoutProgramsTableReferences),
    WorkoutProgramData,
    PrefetchHooks Function({bool userId, bool workoutExercisesRefs})>;
typedef $$WorkoutExercisesTableCreateCompanionBuilder
    = WorkoutExercisesCompanion Function({
  required String id,
  required String programId,
  required String dayName,
  required String muscleGroup,
  required String exerciseName,
  required int sets,
  required String reps,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$WorkoutExercisesTableUpdateCompanionBuilder
    = WorkoutExercisesCompanion Function({
  Value<String> id,
  Value<String> programId,
  Value<String> dayName,
  Value<String> muscleGroup,
  Value<String> exerciseName,
  Value<int> sets,
  Value<String> reps,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$WorkoutExercisesTableReferences extends BaseReferences<
    _$AppDatabase, $WorkoutExercisesTable, WorkoutExerciseData> {
  $$WorkoutExercisesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $WorkoutProgramsTable _programIdTable(_$AppDatabase db) =>
      db.workoutPrograms.createAlias($_aliasNameGenerator(
          db.workoutExercises.programId, db.workoutPrograms.id));

  $$WorkoutProgramsTableProcessedTableManager? get programId {
    if ($_item.programId == null) return null;
    final manager =
        $$WorkoutProgramsTableTableManager($_db, $_db.workoutPrograms)
            .filter((f) => f.id($_item.programId!));
    final item = $_typedResult.readTableOrNull(_programIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$WorkoutExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutExercisesTable> {
  $$WorkoutExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dayName => $composableBuilder(
      column: $table.dayName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get exerciseName => $composableBuilder(
      column: $table.exerciseName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sets => $composableBuilder(
      column: $table.sets, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reps => $composableBuilder(
      column: $table.reps, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  $$WorkoutProgramsTableFilterComposer get programId {
    final $$WorkoutProgramsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.programId,
        referencedTable: $db.workoutPrograms,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WorkoutProgramsTableFilterComposer(
              $db: $db,
              $table: $db.workoutPrograms,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$WorkoutExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutExercisesTable> {
  $$WorkoutExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dayName => $composableBuilder(
      column: $table.dayName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get exerciseName => $composableBuilder(
      column: $table.exerciseName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sets => $composableBuilder(
      column: $table.sets, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reps => $composableBuilder(
      column: $table.reps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  $$WorkoutProgramsTableOrderingComposer get programId {
    final $$WorkoutProgramsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.programId,
        referencedTable: $db.workoutPrograms,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WorkoutProgramsTableOrderingComposer(
              $db: $db,
              $table: $db.workoutPrograms,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$WorkoutExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutExercisesTable> {
  $$WorkoutExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dayName =>
      $composableBuilder(column: $table.dayName, builder: (column) => column);

  GeneratedColumn<String> get muscleGroup => $composableBuilder(
      column: $table.muscleGroup, builder: (column) => column);

  GeneratedColumn<String> get exerciseName => $composableBuilder(
      column: $table.exerciseName, builder: (column) => column);

  GeneratedColumn<int> get sets =>
      $composableBuilder(column: $table.sets, builder: (column) => column);

  GeneratedColumn<String> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$WorkoutProgramsTableAnnotationComposer get programId {
    final $$WorkoutProgramsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.programId,
        referencedTable: $db.workoutPrograms,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$WorkoutProgramsTableAnnotationComposer(
              $db: $db,
              $table: $db.workoutPrograms,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$WorkoutExercisesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WorkoutExercisesTable,
    WorkoutExerciseData,
    $$WorkoutExercisesTableFilterComposer,
    $$WorkoutExercisesTableOrderingComposer,
    $$WorkoutExercisesTableAnnotationComposer,
    $$WorkoutExercisesTableCreateCompanionBuilder,
    $$WorkoutExercisesTableUpdateCompanionBuilder,
    (WorkoutExerciseData, $$WorkoutExercisesTableReferences),
    WorkoutExerciseData,
    PrefetchHooks Function({bool programId})> {
  $$WorkoutExercisesTableTableManager(
      _$AppDatabase db, $WorkoutExercisesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> programId = const Value.absent(),
            Value<String> dayName = const Value.absent(),
            Value<String> muscleGroup = const Value.absent(),
            Value<String> exerciseName = const Value.absent(),
            Value<int> sets = const Value.absent(),
            Value<String> reps = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WorkoutExercisesCompanion(
            id: id,
            programId: programId,
            dayName: dayName,
            muscleGroup: muscleGroup,
            exerciseName: exerciseName,
            sets: sets,
            reps: reps,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String programId,
            required String dayName,
            required String muscleGroup,
            required String exerciseName,
            required int sets,
            required String reps,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WorkoutExercisesCompanion.insert(
            id: id,
            programId: programId,
            dayName: dayName,
            muscleGroup: muscleGroup,
            exerciseName: exerciseName,
            sets: sets,
            reps: reps,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$WorkoutExercisesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({programId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (programId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.programId,
                    referencedTable:
                        $$WorkoutExercisesTableReferences._programIdTable(db),
                    referencedColumn: $$WorkoutExercisesTableReferences
                        ._programIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$WorkoutExercisesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WorkoutExercisesTable,
    WorkoutExerciseData,
    $$WorkoutExercisesTableFilterComposer,
    $$WorkoutExercisesTableOrderingComposer,
    $$WorkoutExercisesTableAnnotationComposer,
    $$WorkoutExercisesTableCreateCompanionBuilder,
    $$WorkoutExercisesTableUpdateCompanionBuilder,
    (WorkoutExerciseData, $$WorkoutExercisesTableReferences),
    WorkoutExerciseData,
    PrefetchHooks Function({bool programId})>;
typedef $$DietTargetsTableCreateCompanionBuilder = DietTargetsCompanion
    Function({
  required String id,
  required int calories,
  required int proteinG,
  required int carbsG,
  required int fatsG,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$DietTargetsTableUpdateCompanionBuilder = DietTargetsCompanion
    Function({
  Value<String> id,
  Value<int> calories,
  Value<int> proteinG,
  Value<int> carbsG,
  Value<int> fatsG,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$DietTargetsTableFilterComposer
    extends Composer<_$AppDatabase, $DietTargetsTable> {
  $$DietTargetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get calories => $composableBuilder(
      column: $table.calories, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get proteinG => $composableBuilder(
      column: $table.proteinG, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get carbsG => $composableBuilder(
      column: $table.carbsG, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fatsG => $composableBuilder(
      column: $table.fatsG, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$DietTargetsTableOrderingComposer
    extends Composer<_$AppDatabase, $DietTargetsTable> {
  $$DietTargetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get calories => $composableBuilder(
      column: $table.calories, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get proteinG => $composableBuilder(
      column: $table.proteinG, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get carbsG => $composableBuilder(
      column: $table.carbsG, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fatsG => $composableBuilder(
      column: $table.fatsG, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$DietTargetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DietTargetsTable> {
  $$DietTargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get calories =>
      $composableBuilder(column: $table.calories, builder: (column) => column);

  GeneratedColumn<int> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<int> get carbsG =>
      $composableBuilder(column: $table.carbsG, builder: (column) => column);

  GeneratedColumn<int> get fatsG =>
      $composableBuilder(column: $table.fatsG, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$DietTargetsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DietTargetsTable,
    DietTargetData,
    $$DietTargetsTableFilterComposer,
    $$DietTargetsTableOrderingComposer,
    $$DietTargetsTableAnnotationComposer,
    $$DietTargetsTableCreateCompanionBuilder,
    $$DietTargetsTableUpdateCompanionBuilder,
    (
      DietTargetData,
      BaseReferences<_$AppDatabase, $DietTargetsTable, DietTargetData>
    ),
    DietTargetData,
    PrefetchHooks Function()> {
  $$DietTargetsTableTableManager(_$AppDatabase db, $DietTargetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DietTargetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DietTargetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DietTargetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<int> calories = const Value.absent(),
            Value<int> proteinG = const Value.absent(),
            Value<int> carbsG = const Value.absent(),
            Value<int> fatsG = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DietTargetsCompanion(
            id: id,
            calories: calories,
            proteinG: proteinG,
            carbsG: carbsG,
            fatsG: fatsG,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required int calories,
            required int proteinG,
            required int carbsG,
            required int fatsG,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DietTargetsCompanion.insert(
            id: id,
            calories: calories,
            proteinG: proteinG,
            carbsG: carbsG,
            fatsG: fatsG,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DietTargetsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DietTargetsTable,
    DietTargetData,
    $$DietTargetsTableFilterComposer,
    $$DietTargetsTableOrderingComposer,
    $$DietTargetsTableAnnotationComposer,
    $$DietTargetsTableCreateCompanionBuilder,
    $$DietTargetsTableUpdateCompanionBuilder,
    (
      DietTargetData,
      BaseReferences<_$AppDatabase, $DietTargetsTable, DietTargetData>
    ),
    DietTargetData,
    PrefetchHooks Function()>;
typedef $$HydrationTargetsTableCreateCompanionBuilder
    = HydrationTargetsCompanion Function({
  required String id,
  required int dailyMl,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$HydrationTargetsTableUpdateCompanionBuilder
    = HydrationTargetsCompanion Function({
  Value<String> id,
  Value<int> dailyMl,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$HydrationTargetsTableFilterComposer
    extends Composer<_$AppDatabase, $HydrationTargetsTable> {
  $$HydrationTargetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dailyMl => $composableBuilder(
      column: $table.dailyMl, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$HydrationTargetsTableOrderingComposer
    extends Composer<_$AppDatabase, $HydrationTargetsTable> {
  $$HydrationTargetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dailyMl => $composableBuilder(
      column: $table.dailyMl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$HydrationTargetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HydrationTargetsTable> {
  $$HydrationTargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dailyMl =>
      $composableBuilder(column: $table.dailyMl, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$HydrationTargetsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HydrationTargetsTable,
    HydrationTargetData,
    $$HydrationTargetsTableFilterComposer,
    $$HydrationTargetsTableOrderingComposer,
    $$HydrationTargetsTableAnnotationComposer,
    $$HydrationTargetsTableCreateCompanionBuilder,
    $$HydrationTargetsTableUpdateCompanionBuilder,
    (
      HydrationTargetData,
      BaseReferences<_$AppDatabase, $HydrationTargetsTable, HydrationTargetData>
    ),
    HydrationTargetData,
    PrefetchHooks Function()> {
  $$HydrationTargetsTableTableManager(
      _$AppDatabase db, $HydrationTargetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HydrationTargetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HydrationTargetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HydrationTargetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<int> dailyMl = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HydrationTargetsCompanion(
            id: id,
            dailyMl: dailyMl,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required int dailyMl,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HydrationTargetsCompanion.insert(
            id: id,
            dailyMl: dailyMl,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$HydrationTargetsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $HydrationTargetsTable,
    HydrationTargetData,
    $$HydrationTargetsTableFilterComposer,
    $$HydrationTargetsTableOrderingComposer,
    $$HydrationTargetsTableAnnotationComposer,
    $$HydrationTargetsTableCreateCompanionBuilder,
    $$HydrationTargetsTableUpdateCompanionBuilder,
    (
      HydrationTargetData,
      BaseReferences<_$AppDatabase, $HydrationTargetsTable, HydrationTargetData>
    ),
    HydrationTargetData,
    PrefetchHooks Function()>;
typedef $$SleepTargetsTableCreateCompanionBuilder = SleepTargetsCompanion
    Function({
  required String id,
  required double targetHours,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$SleepTargetsTableUpdateCompanionBuilder = SleepTargetsCompanion
    Function({
  Value<String> id,
  Value<double> targetHours,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$SleepTargetsTableFilterComposer
    extends Composer<_$AppDatabase, $SleepTargetsTable> {
  $$SleepTargetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get targetHours => $composableBuilder(
      column: $table.targetHours, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$SleepTargetsTableOrderingComposer
    extends Composer<_$AppDatabase, $SleepTargetsTable> {
  $$SleepTargetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get targetHours => $composableBuilder(
      column: $table.targetHours, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$SleepTargetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SleepTargetsTable> {
  $$SleepTargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get targetHours => $composableBuilder(
      column: $table.targetHours, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$SleepTargetsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SleepTargetsTable,
    SleepTargetData,
    $$SleepTargetsTableFilterComposer,
    $$SleepTargetsTableOrderingComposer,
    $$SleepTargetsTableAnnotationComposer,
    $$SleepTargetsTableCreateCompanionBuilder,
    $$SleepTargetsTableUpdateCompanionBuilder,
    (
      SleepTargetData,
      BaseReferences<_$AppDatabase, $SleepTargetsTable, SleepTargetData>
    ),
    SleepTargetData,
    PrefetchHooks Function()> {
  $$SleepTargetsTableTableManager(_$AppDatabase db, $SleepTargetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SleepTargetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SleepTargetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SleepTargetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<double> targetHours = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SleepTargetsCompanion(
            id: id,
            targetHours: targetHours,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required double targetHours,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SleepTargetsCompanion.insert(
            id: id,
            targetHours: targetHours,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SleepTargetsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SleepTargetsTable,
    SleepTargetData,
    $$SleepTargetsTableFilterComposer,
    $$SleepTargetsTableOrderingComposer,
    $$SleepTargetsTableAnnotationComposer,
    $$SleepTargetsTableCreateCompanionBuilder,
    $$SleepTargetsTableUpdateCompanionBuilder,
    (
      SleepTargetData,
      BaseReferences<_$AppDatabase, $SleepTargetsTable, SleepTargetData>
    ),
    SleepTargetData,
    PrefetchHooks Function()>;
typedef $$SupplementListsTableCreateCompanionBuilder = SupplementListsCompanion
    Function({
  required String id,
  required String name,
  required String dosage,
  required String frequency,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$SupplementListsTableUpdateCompanionBuilder = SupplementListsCompanion
    Function({
  Value<String> id,
  Value<String> name,
  Value<String> dosage,
  Value<String> frequency,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$SupplementListsTableFilterComposer
    extends Composer<_$AppDatabase, $SupplementListsTable> {
  $$SupplementListsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dosage => $composableBuilder(
      column: $table.dosage, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get frequency => $composableBuilder(
      column: $table.frequency, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$SupplementListsTableOrderingComposer
    extends Composer<_$AppDatabase, $SupplementListsTable> {
  $$SupplementListsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dosage => $composableBuilder(
      column: $table.dosage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get frequency => $composableBuilder(
      column: $table.frequency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$SupplementListsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SupplementListsTable> {
  $$SupplementListsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get dosage =>
      $composableBuilder(column: $table.dosage, builder: (column) => column);

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$SupplementListsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SupplementListsTable,
    SupplementData,
    $$SupplementListsTableFilterComposer,
    $$SupplementListsTableOrderingComposer,
    $$SupplementListsTableAnnotationComposer,
    $$SupplementListsTableCreateCompanionBuilder,
    $$SupplementListsTableUpdateCompanionBuilder,
    (
      SupplementData,
      BaseReferences<_$AppDatabase, $SupplementListsTable, SupplementData>
    ),
    SupplementData,
    PrefetchHooks Function()> {
  $$SupplementListsTableTableManager(
      _$AppDatabase db, $SupplementListsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SupplementListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SupplementListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SupplementListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> dosage = const Value.absent(),
            Value<String> frequency = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SupplementListsCompanion(
            id: id,
            name: name,
            dosage: dosage,
            frequency: frequency,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String dosage,
            required String frequency,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SupplementListsCompanion.insert(
            id: id,
            name: name,
            dosage: dosage,
            frequency: frequency,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SupplementListsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SupplementListsTable,
    SupplementData,
    $$SupplementListsTableFilterComposer,
    $$SupplementListsTableOrderingComposer,
    $$SupplementListsTableAnnotationComposer,
    $$SupplementListsTableCreateCompanionBuilder,
    $$SupplementListsTableUpdateCompanionBuilder,
    (
      SupplementData,
      BaseReferences<_$AppDatabase, $SupplementListsTable, SupplementData>
    ),
    SupplementData,
    PrefetchHooks Function()>;
typedef $$HealthDailyLogsTableCreateCompanionBuilder = HealthDailyLogsCompanion
    Function({
  required String id,
  required String date,
  required int caloriesConsumed,
  required int protein,
  required int carbs,
  required int fats,
  required int waterMl,
  required double sleepHours,
  required bool workoutCompleted,
  required int cardioMinutes,
  required bool stretchCompleted,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$HealthDailyLogsTableUpdateCompanionBuilder = HealthDailyLogsCompanion
    Function({
  Value<String> id,
  Value<String> date,
  Value<int> caloriesConsumed,
  Value<int> protein,
  Value<int> carbs,
  Value<int> fats,
  Value<int> waterMl,
  Value<double> sleepHours,
  Value<bool> workoutCompleted,
  Value<int> cardioMinutes,
  Value<bool> stretchCompleted,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$HealthDailyLogsTableFilterComposer
    extends Composer<_$AppDatabase, $HealthDailyLogsTable> {
  $$HealthDailyLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get caloriesConsumed => $composableBuilder(
      column: $table.caloriesConsumed,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get protein => $composableBuilder(
      column: $table.protein, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get carbs => $composableBuilder(
      column: $table.carbs, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fats => $composableBuilder(
      column: $table.fats, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get waterMl => $composableBuilder(
      column: $table.waterMl, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get sleepHours => $composableBuilder(
      column: $table.sleepHours, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get workoutCompleted => $composableBuilder(
      column: $table.workoutCompleted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cardioMinutes => $composableBuilder(
      column: $table.cardioMinutes, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get stretchCompleted => $composableBuilder(
      column: $table.stretchCompleted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$HealthDailyLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthDailyLogsTable> {
  $$HealthDailyLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get caloriesConsumed => $composableBuilder(
      column: $table.caloriesConsumed,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get protein => $composableBuilder(
      column: $table.protein, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get carbs => $composableBuilder(
      column: $table.carbs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fats => $composableBuilder(
      column: $table.fats, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get waterMl => $composableBuilder(
      column: $table.waterMl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sleepHours => $composableBuilder(
      column: $table.sleepHours, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get workoutCompleted => $composableBuilder(
      column: $table.workoutCompleted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cardioMinutes => $composableBuilder(
      column: $table.cardioMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get stretchCompleted => $composableBuilder(
      column: $table.stretchCompleted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$HealthDailyLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthDailyLogsTable> {
  $$HealthDailyLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get caloriesConsumed => $composableBuilder(
      column: $table.caloriesConsumed, builder: (column) => column);

  GeneratedColumn<int> get protein =>
      $composableBuilder(column: $table.protein, builder: (column) => column);

  GeneratedColumn<int> get carbs =>
      $composableBuilder(column: $table.carbs, builder: (column) => column);

  GeneratedColumn<int> get fats =>
      $composableBuilder(column: $table.fats, builder: (column) => column);

  GeneratedColumn<int> get waterMl =>
      $composableBuilder(column: $table.waterMl, builder: (column) => column);

  GeneratedColumn<double> get sleepHours => $composableBuilder(
      column: $table.sleepHours, builder: (column) => column);

  GeneratedColumn<bool> get workoutCompleted => $composableBuilder(
      column: $table.workoutCompleted, builder: (column) => column);

  GeneratedColumn<int> get cardioMinutes => $composableBuilder(
      column: $table.cardioMinutes, builder: (column) => column);

  GeneratedColumn<bool> get stretchCompleted => $composableBuilder(
      column: $table.stretchCompleted, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$HealthDailyLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HealthDailyLogsTable,
    HealthDailyLogData,
    $$HealthDailyLogsTableFilterComposer,
    $$HealthDailyLogsTableOrderingComposer,
    $$HealthDailyLogsTableAnnotationComposer,
    $$HealthDailyLogsTableCreateCompanionBuilder,
    $$HealthDailyLogsTableUpdateCompanionBuilder,
    (
      HealthDailyLogData,
      BaseReferences<_$AppDatabase, $HealthDailyLogsTable, HealthDailyLogData>
    ),
    HealthDailyLogData,
    PrefetchHooks Function()> {
  $$HealthDailyLogsTableTableManager(
      _$AppDatabase db, $HealthDailyLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthDailyLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthDailyLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthDailyLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<int> caloriesConsumed = const Value.absent(),
            Value<int> protein = const Value.absent(),
            Value<int> carbs = const Value.absent(),
            Value<int> fats = const Value.absent(),
            Value<int> waterMl = const Value.absent(),
            Value<double> sleepHours = const Value.absent(),
            Value<bool> workoutCompleted = const Value.absent(),
            Value<int> cardioMinutes = const Value.absent(),
            Value<bool> stretchCompleted = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HealthDailyLogsCompanion(
            id: id,
            date: date,
            caloriesConsumed: caloriesConsumed,
            protein: protein,
            carbs: carbs,
            fats: fats,
            waterMl: waterMl,
            sleepHours: sleepHours,
            workoutCompleted: workoutCompleted,
            cardioMinutes: cardioMinutes,
            stretchCompleted: stretchCompleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String date,
            required int caloriesConsumed,
            required int protein,
            required int carbs,
            required int fats,
            required int waterMl,
            required double sleepHours,
            required bool workoutCompleted,
            required int cardioMinutes,
            required bool stretchCompleted,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              HealthDailyLogsCompanion.insert(
            id: id,
            date: date,
            caloriesConsumed: caloriesConsumed,
            protein: protein,
            carbs: carbs,
            fats: fats,
            waterMl: waterMl,
            sleepHours: sleepHours,
            workoutCompleted: workoutCompleted,
            cardioMinutes: cardioMinutes,
            stretchCompleted: stretchCompleted,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$HealthDailyLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $HealthDailyLogsTable,
    HealthDailyLogData,
    $$HealthDailyLogsTableFilterComposer,
    $$HealthDailyLogsTableOrderingComposer,
    $$HealthDailyLogsTableAnnotationComposer,
    $$HealthDailyLogsTableCreateCompanionBuilder,
    $$HealthDailyLogsTableUpdateCompanionBuilder,
    (
      HealthDailyLogData,
      BaseReferences<_$AppDatabase, $HealthDailyLogsTable, HealthDailyLogData>
    ),
    HealthDailyLogData,
    PrefetchHooks Function()>;
typedef $$EducationProfilesTableCreateCompanionBuilder
    = EducationProfilesCompanion Function({
  required String userId,
  required String primaryFocus,
  Value<String?> interestTags,
  required double weeklyTargetHours,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$EducationProfilesTableUpdateCompanionBuilder
    = EducationProfilesCompanion Function({
  Value<String> userId,
  Value<String> primaryFocus,
  Value<String?> interestTags,
  Value<double> weeklyTargetHours,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$EducationProfilesTableReferences extends BaseReferences<
    _$AppDatabase, $EducationProfilesTable, EducationProfileData> {
  $$EducationProfilesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $UserProfilesTable _userIdTable(_$AppDatabase db) =>
      db.userProfiles.createAlias($_aliasNameGenerator(
          db.educationProfiles.userId, db.userProfiles.id));

  $$UserProfilesTableProcessedTableManager? get userId {
    if ($_item.userId == null) return null;
    final manager = $$UserProfilesTableTableManager($_db, $_db.userProfiles)
        .filter((f) => f.id($_item.userId!));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$EducationProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $EducationProfilesTable> {
  $$EducationProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get primaryFocus => $composableBuilder(
      column: $table.primaryFocus, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get interestTags => $composableBuilder(
      column: $table.interestTags, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get weeklyTargetHours => $composableBuilder(
      column: $table.weeklyTargetHours,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  $$UserProfilesTableFilterComposer get userId {
    final $$UserProfilesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.userProfiles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserProfilesTableFilterComposer(
              $db: $db,
              $table: $db.userProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$EducationProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $EducationProfilesTable> {
  $$EducationProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get primaryFocus => $composableBuilder(
      column: $table.primaryFocus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get interestTags => $composableBuilder(
      column: $table.interestTags,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get weeklyTargetHours => $composableBuilder(
      column: $table.weeklyTargetHours,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  $$UserProfilesTableOrderingComposer get userId {
    final $$UserProfilesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.userProfiles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserProfilesTableOrderingComposer(
              $db: $db,
              $table: $db.userProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$EducationProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EducationProfilesTable> {
  $$EducationProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get primaryFocus => $composableBuilder(
      column: $table.primaryFocus, builder: (column) => column);

  GeneratedColumn<String> get interestTags => $composableBuilder(
      column: $table.interestTags, builder: (column) => column);

  GeneratedColumn<double> get weeklyTargetHours => $composableBuilder(
      column: $table.weeklyTargetHours, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$UserProfilesTableAnnotationComposer get userId {
    final $$UserProfilesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.userProfiles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserProfilesTableAnnotationComposer(
              $db: $db,
              $table: $db.userProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$EducationProfilesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $EducationProfilesTable,
    EducationProfileData,
    $$EducationProfilesTableFilterComposer,
    $$EducationProfilesTableOrderingComposer,
    $$EducationProfilesTableAnnotationComposer,
    $$EducationProfilesTableCreateCompanionBuilder,
    $$EducationProfilesTableUpdateCompanionBuilder,
    (EducationProfileData, $$EducationProfilesTableReferences),
    EducationProfileData,
    PrefetchHooks Function({bool userId})> {
  $$EducationProfilesTableTableManager(
      _$AppDatabase db, $EducationProfilesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EducationProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EducationProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EducationProfilesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userId = const Value.absent(),
            Value<String> primaryFocus = const Value.absent(),
            Value<String?> interestTags = const Value.absent(),
            Value<double> weeklyTargetHours = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EducationProfilesCompanion(
            userId: userId,
            primaryFocus: primaryFocus,
            interestTags: interestTags,
            weeklyTargetHours: weeklyTargetHours,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String userId,
            required String primaryFocus,
            Value<String?> interestTags = const Value.absent(),
            required double weeklyTargetHours,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EducationProfilesCompanion.insert(
            userId: userId,
            primaryFocus: primaryFocus,
            interestTags: interestTags,
            weeklyTargetHours: weeklyTargetHours,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$EducationProfilesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (userId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.userId,
                    referencedTable:
                        $$EducationProfilesTableReferences._userIdTable(db),
                    referencedColumn:
                        $$EducationProfilesTableReferences._userIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$EducationProfilesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $EducationProfilesTable,
    EducationProfileData,
    $$EducationProfilesTableFilterComposer,
    $$EducationProfilesTableOrderingComposer,
    $$EducationProfilesTableAnnotationComposer,
    $$EducationProfilesTableCreateCompanionBuilder,
    $$EducationProfilesTableUpdateCompanionBuilder,
    (EducationProfileData, $$EducationProfilesTableReferences),
    EducationProfileData,
    PrefetchHooks Function({bool userId})>;
typedef $$CoursesTableCreateCompanionBuilder = CoursesCompanion Function({
  required String id,
  required String name,
  required String type,
  required String startDate,
  Value<String?> endDate,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$CoursesTableUpdateCompanionBuilder = CoursesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> type,
  Value<String> startDate,
  Value<String?> endDate,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$CoursesTableReferences
    extends BaseReferences<_$AppDatabase, $CoursesTable, CourseData> {
  $$CoursesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StudyProgramsTable, List<StudyProgramData>>
      _studyProgramsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.studyPrograms,
              aliasName: $_aliasNameGenerator(
                  db.courses.id, db.studyPrograms.courseId));

  $$StudyProgramsTableProcessedTableManager get studyProgramsRefs {
    final manager = $$StudyProgramsTableTableManager($_db, $_db.studyPrograms)
        .filter((f) => f.courseId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_studyProgramsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$StudyDailyLogsTable, List<StudyDailyLogData>>
      _studyDailyLogsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.studyDailyLogs,
              aliasName: $_aliasNameGenerator(
                  db.courses.id, db.studyDailyLogs.courseId));

  $$StudyDailyLogsTableProcessedTableManager get studyDailyLogsRefs {
    final manager = $$StudyDailyLogsTableTableManager($_db, $_db.studyDailyLogs)
        .filter((f) => f.courseId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_studyDailyLogsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CoursesTableFilterComposer
    extends Composer<_$AppDatabase, $CoursesTable> {
  $$CoursesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> studyProgramsRefs(
      Expression<bool> Function($$StudyProgramsTableFilterComposer f) f) {
    final $$StudyProgramsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.studyPrograms,
        getReferencedColumn: (t) => t.courseId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StudyProgramsTableFilterComposer(
              $db: $db,
              $table: $db.studyPrograms,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> studyDailyLogsRefs(
      Expression<bool> Function($$StudyDailyLogsTableFilterComposer f) f) {
    final $$StudyDailyLogsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.studyDailyLogs,
        getReferencedColumn: (t) => t.courseId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StudyDailyLogsTableFilterComposer(
              $db: $db,
              $table: $db.studyDailyLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CoursesTableOrderingComposer
    extends Composer<_$AppDatabase, $CoursesTable> {
  $$CoursesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get startDate => $composableBuilder(
      column: $table.startDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get endDate => $composableBuilder(
      column: $table.endDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$CoursesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CoursesTable> {
  $$CoursesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> studyProgramsRefs<T extends Object>(
      Expression<T> Function($$StudyProgramsTableAnnotationComposer a) f) {
    final $$StudyProgramsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.studyPrograms,
        getReferencedColumn: (t) => t.courseId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StudyProgramsTableAnnotationComposer(
              $db: $db,
              $table: $db.studyPrograms,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> studyDailyLogsRefs<T extends Object>(
      Expression<T> Function($$StudyDailyLogsTableAnnotationComposer a) f) {
    final $$StudyDailyLogsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.studyDailyLogs,
        getReferencedColumn: (t) => t.courseId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$StudyDailyLogsTableAnnotationComposer(
              $db: $db,
              $table: $db.studyDailyLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CoursesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CoursesTable,
    CourseData,
    $$CoursesTableFilterComposer,
    $$CoursesTableOrderingComposer,
    $$CoursesTableAnnotationComposer,
    $$CoursesTableCreateCompanionBuilder,
    $$CoursesTableUpdateCompanionBuilder,
    (CourseData, $$CoursesTableReferences),
    CourseData,
    PrefetchHooks Function({bool studyProgramsRefs, bool studyDailyLogsRefs})> {
  $$CoursesTableTableManager(_$AppDatabase db, $CoursesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CoursesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CoursesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CoursesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> startDate = const Value.absent(),
            Value<String?> endDate = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CoursesCompanion(
            id: id,
            name: name,
            type: type,
            startDate: startDate,
            endDate: endDate,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            required String type,
            required String startDate,
            Value<String?> endDate = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CoursesCompanion.insert(
            id: id,
            name: name,
            type: type,
            startDate: startDate,
            endDate: endDate,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$CoursesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {studyProgramsRefs = false, studyDailyLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (studyProgramsRefs) db.studyPrograms,
                if (studyDailyLogsRefs) db.studyDailyLogs
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (studyProgramsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$CoursesTableReferences
                            ._studyProgramsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CoursesTableReferences(db, table, p0)
                                .studyProgramsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.courseId == item.id),
                        typedResults: items),
                  if (studyDailyLogsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$CoursesTableReferences
                            ._studyDailyLogsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CoursesTableReferences(db, table, p0)
                                .studyDailyLogsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.courseId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$CoursesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CoursesTable,
    CourseData,
    $$CoursesTableFilterComposer,
    $$CoursesTableOrderingComposer,
    $$CoursesTableAnnotationComposer,
    $$CoursesTableCreateCompanionBuilder,
    $$CoursesTableUpdateCompanionBuilder,
    (CourseData, $$CoursesTableReferences),
    CourseData,
    PrefetchHooks Function({bool studyProgramsRefs, bool studyDailyLogsRefs})>;
typedef $$StudyProgramsTableCreateCompanionBuilder = StudyProgramsCompanion
    Function({
  required String id,
  required String courseId,
  required String scheduledDay,
  required int plannedMinutes,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$StudyProgramsTableUpdateCompanionBuilder = StudyProgramsCompanion
    Function({
  Value<String> id,
  Value<String> courseId,
  Value<String> scheduledDay,
  Value<int> plannedMinutes,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$StudyProgramsTableReferences extends BaseReferences<_$AppDatabase,
    $StudyProgramsTable, StudyProgramData> {
  $$StudyProgramsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CoursesTable _courseIdTable(_$AppDatabase db) =>
      db.courses.createAlias(
          $_aliasNameGenerator(db.studyPrograms.courseId, db.courses.id));

  $$CoursesTableProcessedTableManager? get courseId {
    if ($_item.courseId == null) return null;
    final manager = $$CoursesTableTableManager($_db, $_db.courses)
        .filter((f) => f.id($_item.courseId!));
    final item = $_typedResult.readTableOrNull(_courseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$StudyProgramsTableFilterComposer
    extends Composer<_$AppDatabase, $StudyProgramsTable> {
  $$StudyProgramsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get scheduledDay => $composableBuilder(
      column: $table.scheduledDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get plannedMinutes => $composableBuilder(
      column: $table.plannedMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  $$CoursesTableFilterComposer get courseId {
    final $$CoursesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.courseId,
        referencedTable: $db.courses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CoursesTableFilterComposer(
              $db: $db,
              $table: $db.courses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StudyProgramsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudyProgramsTable> {
  $$StudyProgramsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get scheduledDay => $composableBuilder(
      column: $table.scheduledDay,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get plannedMinutes => $composableBuilder(
      column: $table.plannedMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  $$CoursesTableOrderingComposer get courseId {
    final $$CoursesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.courseId,
        referencedTable: $db.courses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CoursesTableOrderingComposer(
              $db: $db,
              $table: $db.courses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StudyProgramsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudyProgramsTable> {
  $$StudyProgramsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get scheduledDay => $composableBuilder(
      column: $table.scheduledDay, builder: (column) => column);

  GeneratedColumn<int> get plannedMinutes => $composableBuilder(
      column: $table.plannedMinutes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$CoursesTableAnnotationComposer get courseId {
    final $$CoursesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.courseId,
        referencedTable: $db.courses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CoursesTableAnnotationComposer(
              $db: $db,
              $table: $db.courses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StudyProgramsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StudyProgramsTable,
    StudyProgramData,
    $$StudyProgramsTableFilterComposer,
    $$StudyProgramsTableOrderingComposer,
    $$StudyProgramsTableAnnotationComposer,
    $$StudyProgramsTableCreateCompanionBuilder,
    $$StudyProgramsTableUpdateCompanionBuilder,
    (StudyProgramData, $$StudyProgramsTableReferences),
    StudyProgramData,
    PrefetchHooks Function({bool courseId})> {
  $$StudyProgramsTableTableManager(_$AppDatabase db, $StudyProgramsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudyProgramsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudyProgramsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudyProgramsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> courseId = const Value.absent(),
            Value<String> scheduledDay = const Value.absent(),
            Value<int> plannedMinutes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StudyProgramsCompanion(
            id: id,
            courseId: courseId,
            scheduledDay: scheduledDay,
            plannedMinutes: plannedMinutes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String courseId,
            required String scheduledDay,
            required int plannedMinutes,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StudyProgramsCompanion.insert(
            id: id,
            courseId: courseId,
            scheduledDay: scheduledDay,
            plannedMinutes: plannedMinutes,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$StudyProgramsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({courseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (courseId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.courseId,
                    referencedTable:
                        $$StudyProgramsTableReferences._courseIdTable(db),
                    referencedColumn:
                        $$StudyProgramsTableReferences._courseIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$StudyProgramsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StudyProgramsTable,
    StudyProgramData,
    $$StudyProgramsTableFilterComposer,
    $$StudyProgramsTableOrderingComposer,
    $$StudyProgramsTableAnnotationComposer,
    $$StudyProgramsTableCreateCompanionBuilder,
    $$StudyProgramsTableUpdateCompanionBuilder,
    (StudyProgramData, $$StudyProgramsTableReferences),
    StudyProgramData,
    PrefetchHooks Function({bool courseId})>;
typedef $$StudyDailyLogsTableCreateCompanionBuilder = StudyDailyLogsCompanion
    Function({
  required String id,
  required String date,
  required String courseId,
  required int minutesStudied,
  required bool completed,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$StudyDailyLogsTableUpdateCompanionBuilder = StudyDailyLogsCompanion
    Function({
  Value<String> id,
  Value<String> date,
  Value<String> courseId,
  Value<int> minutesStudied,
  Value<bool> completed,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$StudyDailyLogsTableReferences extends BaseReferences<
    _$AppDatabase, $StudyDailyLogsTable, StudyDailyLogData> {
  $$StudyDailyLogsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CoursesTable _courseIdTable(_$AppDatabase db) =>
      db.courses.createAlias(
          $_aliasNameGenerator(db.studyDailyLogs.courseId, db.courses.id));

  $$CoursesTableProcessedTableManager? get courseId {
    if ($_item.courseId == null) return null;
    final manager = $$CoursesTableTableManager($_db, $_db.courses)
        .filter((f) => f.id($_item.courseId!));
    final item = $_typedResult.readTableOrNull(_courseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$StudyDailyLogsTableFilterComposer
    extends Composer<_$AppDatabase, $StudyDailyLogsTable> {
  $$StudyDailyLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get minutesStudied => $composableBuilder(
      column: $table.minutesStudied,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get completed => $composableBuilder(
      column: $table.completed, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  $$CoursesTableFilterComposer get courseId {
    final $$CoursesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.courseId,
        referencedTable: $db.courses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CoursesTableFilterComposer(
              $db: $db,
              $table: $db.courses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StudyDailyLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $StudyDailyLogsTable> {
  $$StudyDailyLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get minutesStudied => $composableBuilder(
      column: $table.minutesStudied,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get completed => $composableBuilder(
      column: $table.completed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  $$CoursesTableOrderingComposer get courseId {
    final $$CoursesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.courseId,
        referencedTable: $db.courses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CoursesTableOrderingComposer(
              $db: $db,
              $table: $db.courses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StudyDailyLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudyDailyLogsTable> {
  $$StudyDailyLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get minutesStudied => $composableBuilder(
      column: $table.minutesStudied, builder: (column) => column);

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$CoursesTableAnnotationComposer get courseId {
    final $$CoursesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.courseId,
        referencedTable: $db.courses,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CoursesTableAnnotationComposer(
              $db: $db,
              $table: $db.courses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$StudyDailyLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StudyDailyLogsTable,
    StudyDailyLogData,
    $$StudyDailyLogsTableFilterComposer,
    $$StudyDailyLogsTableOrderingComposer,
    $$StudyDailyLogsTableAnnotationComposer,
    $$StudyDailyLogsTableCreateCompanionBuilder,
    $$StudyDailyLogsTableUpdateCompanionBuilder,
    (StudyDailyLogData, $$StudyDailyLogsTableReferences),
    StudyDailyLogData,
    PrefetchHooks Function({bool courseId})> {
  $$StudyDailyLogsTableTableManager(
      _$AppDatabase db, $StudyDailyLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudyDailyLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudyDailyLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudyDailyLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<String> courseId = const Value.absent(),
            Value<int> minutesStudied = const Value.absent(),
            Value<bool> completed = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StudyDailyLogsCompanion(
            id: id,
            date: date,
            courseId: courseId,
            minutesStudied: minutesStudied,
            completed: completed,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String date,
            required String courseId,
            required int minutesStudied,
            required bool completed,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StudyDailyLogsCompanion.insert(
            id: id,
            date: date,
            courseId: courseId,
            minutesStudied: minutesStudied,
            completed: completed,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$StudyDailyLogsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({courseId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (courseId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.courseId,
                    referencedTable:
                        $$StudyDailyLogsTableReferences._courseIdTable(db),
                    referencedColumn:
                        $$StudyDailyLogsTableReferences._courseIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$StudyDailyLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StudyDailyLogsTable,
    StudyDailyLogData,
    $$StudyDailyLogsTableFilterComposer,
    $$StudyDailyLogsTableOrderingComposer,
    $$StudyDailyLogsTableAnnotationComposer,
    $$StudyDailyLogsTableCreateCompanionBuilder,
    $$StudyDailyLogsTableUpdateCompanionBuilder,
    (StudyDailyLogData, $$StudyDailyLogsTableReferences),
    StudyDailyLogData,
    PrefetchHooks Function({bool courseId})>;
typedef $$FinanceProfilesTableCreateCompanionBuilder = FinanceProfilesCompanion
    Function({
  required String userId,
  required double monthlyIncome,
  required double monthlyFixedExpense,
  required String riskProfile,
  Value<String> incomeType,
  Value<String> payFrequency,
  Value<String> currency,
  Value<String> investmentHorizon,
  Value<double> targetSavingsRatePercent,
  Value<int> emergencyFundMonths,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$FinanceProfilesTableUpdateCompanionBuilder = FinanceProfilesCompanion
    Function({
  Value<String> userId,
  Value<double> monthlyIncome,
  Value<double> monthlyFixedExpense,
  Value<String> riskProfile,
  Value<String> incomeType,
  Value<String> payFrequency,
  Value<String> currency,
  Value<String> investmentHorizon,
  Value<double> targetSavingsRatePercent,
  Value<int> emergencyFundMonths,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$FinanceProfilesTableReferences extends BaseReferences<
    _$AppDatabase, $FinanceProfilesTable, FinanceProfileData> {
  $$FinanceProfilesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $UserProfilesTable _userIdTable(_$AppDatabase db) =>
      db.userProfiles.createAlias(
          $_aliasNameGenerator(db.financeProfiles.userId, db.userProfiles.id));

  $$UserProfilesTableProcessedTableManager? get userId {
    if ($_item.userId == null) return null;
    final manager = $$UserProfilesTableTableManager($_db, $_db.userProfiles)
        .filter((f) => f.id($_item.userId!));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$FinanceProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $FinanceProfilesTable> {
  $$FinanceProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get monthlyIncome => $composableBuilder(
      column: $table.monthlyIncome, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get monthlyFixedExpense => $composableBuilder(
      column: $table.monthlyFixedExpense,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get riskProfile => $composableBuilder(
      column: $table.riskProfile, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get incomeType => $composableBuilder(
      column: $table.incomeType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payFrequency => $composableBuilder(
      column: $table.payFrequency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get investmentHorizon => $composableBuilder(
      column: $table.investmentHorizon,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get targetSavingsRatePercent => $composableBuilder(
      column: $table.targetSavingsRatePercent,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get emergencyFundMonths => $composableBuilder(
      column: $table.emergencyFundMonths,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  $$UserProfilesTableFilterComposer get userId {
    final $$UserProfilesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.userProfiles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserProfilesTableFilterComposer(
              $db: $db,
              $table: $db.userProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FinanceProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $FinanceProfilesTable> {
  $$FinanceProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get monthlyIncome => $composableBuilder(
      column: $table.monthlyIncome,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get monthlyFixedExpense => $composableBuilder(
      column: $table.monthlyFixedExpense,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get riskProfile => $composableBuilder(
      column: $table.riskProfile, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get incomeType => $composableBuilder(
      column: $table.incomeType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payFrequency => $composableBuilder(
      column: $table.payFrequency,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get investmentHorizon => $composableBuilder(
      column: $table.investmentHorizon,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get targetSavingsRatePercent => $composableBuilder(
      column: $table.targetSavingsRatePercent,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get emergencyFundMonths => $composableBuilder(
      column: $table.emergencyFundMonths,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  $$UserProfilesTableOrderingComposer get userId {
    final $$UserProfilesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.userProfiles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserProfilesTableOrderingComposer(
              $db: $db,
              $table: $db.userProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FinanceProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FinanceProfilesTable> {
  $$FinanceProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get monthlyIncome => $composableBuilder(
      column: $table.monthlyIncome, builder: (column) => column);

  GeneratedColumn<double> get monthlyFixedExpense => $composableBuilder(
      column: $table.monthlyFixedExpense, builder: (column) => column);

  GeneratedColumn<String> get riskProfile => $composableBuilder(
      column: $table.riskProfile, builder: (column) => column);

  GeneratedColumn<String> get incomeType => $composableBuilder(
      column: $table.incomeType, builder: (column) => column);

  GeneratedColumn<String> get payFrequency => $composableBuilder(
      column: $table.payFrequency, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get investmentHorizon => $composableBuilder(
      column: $table.investmentHorizon, builder: (column) => column);

  GeneratedColumn<double> get targetSavingsRatePercent => $composableBuilder(
      column: $table.targetSavingsRatePercent, builder: (column) => column);

  GeneratedColumn<int> get emergencyFundMonths => $composableBuilder(
      column: $table.emergencyFundMonths, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$UserProfilesTableAnnotationComposer get userId {
    final $$UserProfilesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.userProfiles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserProfilesTableAnnotationComposer(
              $db: $db,
              $table: $db.userProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FinanceProfilesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FinanceProfilesTable,
    FinanceProfileData,
    $$FinanceProfilesTableFilterComposer,
    $$FinanceProfilesTableOrderingComposer,
    $$FinanceProfilesTableAnnotationComposer,
    $$FinanceProfilesTableCreateCompanionBuilder,
    $$FinanceProfilesTableUpdateCompanionBuilder,
    (FinanceProfileData, $$FinanceProfilesTableReferences),
    FinanceProfileData,
    PrefetchHooks Function({bool userId})> {
  $$FinanceProfilesTableTableManager(
      _$AppDatabase db, $FinanceProfilesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FinanceProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FinanceProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FinanceProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userId = const Value.absent(),
            Value<double> monthlyIncome = const Value.absent(),
            Value<double> monthlyFixedExpense = const Value.absent(),
            Value<String> riskProfile = const Value.absent(),
            Value<String> incomeType = const Value.absent(),
            Value<String> payFrequency = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String> investmentHorizon = const Value.absent(),
            Value<double> targetSavingsRatePercent = const Value.absent(),
            Value<int> emergencyFundMonths = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FinanceProfilesCompanion(
            userId: userId,
            monthlyIncome: monthlyIncome,
            monthlyFixedExpense: monthlyFixedExpense,
            riskProfile: riskProfile,
            incomeType: incomeType,
            payFrequency: payFrequency,
            currency: currency,
            investmentHorizon: investmentHorizon,
            targetSavingsRatePercent: targetSavingsRatePercent,
            emergencyFundMonths: emergencyFundMonths,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String userId,
            required double monthlyIncome,
            required double monthlyFixedExpense,
            required String riskProfile,
            Value<String> incomeType = const Value.absent(),
            Value<String> payFrequency = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String> investmentHorizon = const Value.absent(),
            Value<double> targetSavingsRatePercent = const Value.absent(),
            Value<int> emergencyFundMonths = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FinanceProfilesCompanion.insert(
            userId: userId,
            monthlyIncome: monthlyIncome,
            monthlyFixedExpense: monthlyFixedExpense,
            riskProfile: riskProfile,
            incomeType: incomeType,
            payFrequency: payFrequency,
            currency: currency,
            investmentHorizon: investmentHorizon,
            targetSavingsRatePercent: targetSavingsRatePercent,
            emergencyFundMonths: emergencyFundMonths,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$FinanceProfilesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (userId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.userId,
                    referencedTable:
                        $$FinanceProfilesTableReferences._userIdTable(db),
                    referencedColumn:
                        $$FinanceProfilesTableReferences._userIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$FinanceProfilesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FinanceProfilesTable,
    FinanceProfileData,
    $$FinanceProfilesTableFilterComposer,
    $$FinanceProfilesTableOrderingComposer,
    $$FinanceProfilesTableAnnotationComposer,
    $$FinanceProfilesTableCreateCompanionBuilder,
    $$FinanceProfilesTableUpdateCompanionBuilder,
    (FinanceProfileData, $$FinanceProfilesTableReferences),
    FinanceProfileData,
    PrefetchHooks Function({bool userId})>;
typedef $$AssetsTableCreateCompanionBuilder = AssetsCompanion Function({
  required String id,
  required String assetName,
  required String assetType,
  Value<double> quantity,
  Value<double> avgPrice,
  Value<double?> currentValueOverride,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$AssetsTableUpdateCompanionBuilder = AssetsCompanion Function({
  Value<String> id,
  Value<String> assetName,
  Value<String> assetType,
  Value<double> quantity,
  Value<double> avgPrice,
  Value<double?> currentValueOverride,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$AssetsTableFilterComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get assetName => $composableBuilder(
      column: $table.assetName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get assetType => $composableBuilder(
      column: $table.assetType, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get avgPrice => $composableBuilder(
      column: $table.avgPrice, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get currentValueOverride => $composableBuilder(
      column: $table.currentValueOverride,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$AssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get assetName => $composableBuilder(
      column: $table.assetName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get assetType => $composableBuilder(
      column: $table.assetType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get avgPrice => $composableBuilder(
      column: $table.avgPrice, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get currentValueOverride => $composableBuilder(
      column: $table.currentValueOverride,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$AssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get assetName =>
      $composableBuilder(column: $table.assetName, builder: (column) => column);

  GeneratedColumn<String> get assetType =>
      $composableBuilder(column: $table.assetType, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get avgPrice =>
      $composableBuilder(column: $table.avgPrice, builder: (column) => column);

  GeneratedColumn<double> get currentValueOverride => $composableBuilder(
      column: $table.currentValueOverride, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$AssetsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AssetsTable,
    AssetData,
    $$AssetsTableFilterComposer,
    $$AssetsTableOrderingComposer,
    $$AssetsTableAnnotationComposer,
    $$AssetsTableCreateCompanionBuilder,
    $$AssetsTableUpdateCompanionBuilder,
    (AssetData, BaseReferences<_$AppDatabase, $AssetsTable, AssetData>),
    AssetData,
    PrefetchHooks Function()> {
  $$AssetsTableTableManager(_$AppDatabase db, $AssetsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> assetName = const Value.absent(),
            Value<String> assetType = const Value.absent(),
            Value<double> quantity = const Value.absent(),
            Value<double> avgPrice = const Value.absent(),
            Value<double?> currentValueOverride = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AssetsCompanion(
            id: id,
            assetName: assetName,
            assetType: assetType,
            quantity: quantity,
            avgPrice: avgPrice,
            currentValueOverride: currentValueOverride,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String assetName,
            required String assetType,
            Value<double> quantity = const Value.absent(),
            Value<double> avgPrice = const Value.absent(),
            Value<double?> currentValueOverride = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AssetsCompanion.insert(
            id: id,
            assetName: assetName,
            assetType: assetType,
            quantity: quantity,
            avgPrice: avgPrice,
            currentValueOverride: currentValueOverride,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AssetsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AssetsTable,
    AssetData,
    $$AssetsTableFilterComposer,
    $$AssetsTableOrderingComposer,
    $$AssetsTableAnnotationComposer,
    $$AssetsTableCreateCompanionBuilder,
    $$AssetsTableUpdateCompanionBuilder,
    (AssetData, BaseReferences<_$AppDatabase, $AssetsTable, AssetData>),
    AssetData,
    PrefetchHooks Function()>;
typedef $$FinanceTransactionsTableCreateCompanionBuilder
    = FinanceTransactionsCompanion Function({
  required String id,
  required String date,
  required String type,
  required double amount,
  required String category,
  Value<String> note,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$FinanceTransactionsTableUpdateCompanionBuilder
    = FinanceTransactionsCompanion Function({
  Value<String> id,
  Value<String> date,
  Value<String> type,
  Value<double> amount,
  Value<String> category,
  Value<String> note,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$FinanceTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $FinanceTransactionsTable> {
  $$FinanceTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$FinanceTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $FinanceTransactionsTable> {
  $$FinanceTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$FinanceTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FinanceTransactionsTable> {
  $$FinanceTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$FinanceTransactionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FinanceTransactionsTable,
    FinanceTransactionData,
    $$FinanceTransactionsTableFilterComposer,
    $$FinanceTransactionsTableOrderingComposer,
    $$FinanceTransactionsTableAnnotationComposer,
    $$FinanceTransactionsTableCreateCompanionBuilder,
    $$FinanceTransactionsTableUpdateCompanionBuilder,
    (
      FinanceTransactionData,
      BaseReferences<_$AppDatabase, $FinanceTransactionsTable,
          FinanceTransactionData>
    ),
    FinanceTransactionData,
    PrefetchHooks Function()> {
  $$FinanceTransactionsTableTableManager(
      _$AppDatabase db, $FinanceTransactionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FinanceTransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FinanceTransactionsTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FinanceTransactionsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FinanceTransactionsCompanion(
            id: id,
            date: date,
            type: type,
            amount: amount,
            category: category,
            note: note,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String date,
            required String type,
            required double amount,
            required String category,
            Value<String> note = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FinanceTransactionsCompanion.insert(
            id: id,
            date: date,
            type: type,
            amount: amount,
            category: category,
            note: note,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$FinanceTransactionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FinanceTransactionsTable,
    FinanceTransactionData,
    $$FinanceTransactionsTableFilterComposer,
    $$FinanceTransactionsTableOrderingComposer,
    $$FinanceTransactionsTableAnnotationComposer,
    $$FinanceTransactionsTableCreateCompanionBuilder,
    $$FinanceTransactionsTableUpdateCompanionBuilder,
    (
      FinanceTransactionData,
      BaseReferences<_$AppDatabase, $FinanceTransactionsTable,
          FinanceTransactionData>
    ),
    FinanceTransactionData,
    PrefetchHooks Function()>;
typedef $$PortfolioSnapshotsTableCreateCompanionBuilder
    = PortfolioSnapshotsCompanion Function({
  required String id,
  required String date,
  required double totalValue,
  required double dailyChange,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$PortfolioSnapshotsTableUpdateCompanionBuilder
    = PortfolioSnapshotsCompanion Function({
  Value<String> id,
  Value<String> date,
  Value<double> totalValue,
  Value<double> dailyChange,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$PortfolioSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $PortfolioSnapshotsTable> {
  $$PortfolioSnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalValue => $composableBuilder(
      column: $table.totalValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get dailyChange => $composableBuilder(
      column: $table.dailyChange, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$PortfolioSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $PortfolioSnapshotsTable> {
  $$PortfolioSnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalValue => $composableBuilder(
      column: $table.totalValue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get dailyChange => $composableBuilder(
      column: $table.dailyChange, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$PortfolioSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PortfolioSnapshotsTable> {
  $$PortfolioSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get totalValue => $composableBuilder(
      column: $table.totalValue, builder: (column) => column);

  GeneratedColumn<double> get dailyChange => $composableBuilder(
      column: $table.dailyChange, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$PortfolioSnapshotsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PortfolioSnapshotsTable,
    PortfolioSnapshotData,
    $$PortfolioSnapshotsTableFilterComposer,
    $$PortfolioSnapshotsTableOrderingComposer,
    $$PortfolioSnapshotsTableAnnotationComposer,
    $$PortfolioSnapshotsTableCreateCompanionBuilder,
    $$PortfolioSnapshotsTableUpdateCompanionBuilder,
    (
      PortfolioSnapshotData,
      BaseReferences<_$AppDatabase, $PortfolioSnapshotsTable,
          PortfolioSnapshotData>
    ),
    PortfolioSnapshotData,
    PrefetchHooks Function()> {
  $$PortfolioSnapshotsTableTableManager(
      _$AppDatabase db, $PortfolioSnapshotsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PortfolioSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PortfolioSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PortfolioSnapshotsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<double> totalValue = const Value.absent(),
            Value<double> dailyChange = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PortfolioSnapshotsCompanion(
            id: id,
            date: date,
            totalValue: totalValue,
            dailyChange: dailyChange,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String date,
            required double totalValue,
            required double dailyChange,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PortfolioSnapshotsCompanion.insert(
            id: id,
            date: date,
            totalValue: totalValue,
            dailyChange: dailyChange,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PortfolioSnapshotsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PortfolioSnapshotsTable,
    PortfolioSnapshotData,
    $$PortfolioSnapshotsTableFilterComposer,
    $$PortfolioSnapshotsTableOrderingComposer,
    $$PortfolioSnapshotsTableAnnotationComposer,
    $$PortfolioSnapshotsTableCreateCompanionBuilder,
    $$PortfolioSnapshotsTableUpdateCompanionBuilder,
    (
      PortfolioSnapshotData,
      BaseReferences<_$AppDatabase, $PortfolioSnapshotsTable,
          PortfolioSnapshotData>
    ),
    PortfolioSnapshotData,
    PrefetchHooks Function()>;
typedef $$LifeProfilesTableCreateCompanionBuilder = LifeProfilesCompanion
    Function({
  required String userId,
  required double lifeScore,
  Value<String?> identityStatement,
  Value<String?> identityTags,
  Value<String?> primaryFocusThisYear,
  Value<String?> whatMustChange,
  Value<String?> alignmentRule,
  Value<String?> domainWeights,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$LifeProfilesTableUpdateCompanionBuilder = LifeProfilesCompanion
    Function({
  Value<String> userId,
  Value<double> lifeScore,
  Value<String?> identityStatement,
  Value<String?> identityTags,
  Value<String?> primaryFocusThisYear,
  Value<String?> whatMustChange,
  Value<String?> alignmentRule,
  Value<String?> domainWeights,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$LifeProfilesTableReferences
    extends BaseReferences<_$AppDatabase, $LifeProfilesTable, LifeProfileData> {
  $$LifeProfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UserProfilesTable _userIdTable(_$AppDatabase db) =>
      db.userProfiles.createAlias(
          $_aliasNameGenerator(db.lifeProfiles.userId, db.userProfiles.id));

  $$UserProfilesTableProcessedTableManager? get userId {
    if ($_item.userId == null) return null;
    final manager = $$UserProfilesTableTableManager($_db, $_db.userProfiles)
        .filter((f) => f.id($_item.userId!));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$LifeProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $LifeProfilesTable> {
  $$LifeProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get lifeScore => $composableBuilder(
      column: $table.lifeScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get identityStatement => $composableBuilder(
      column: $table.identityStatement,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get identityTags => $composableBuilder(
      column: $table.identityTags, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get primaryFocusThisYear => $composableBuilder(
      column: $table.primaryFocusThisYear,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get whatMustChange => $composableBuilder(
      column: $table.whatMustChange,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get alignmentRule => $composableBuilder(
      column: $table.alignmentRule, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get domainWeights => $composableBuilder(
      column: $table.domainWeights, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  $$UserProfilesTableFilterComposer get userId {
    final $$UserProfilesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.userProfiles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserProfilesTableFilterComposer(
              $db: $db,
              $table: $db.userProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LifeProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $LifeProfilesTable> {
  $$LifeProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get lifeScore => $composableBuilder(
      column: $table.lifeScore, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get identityStatement => $composableBuilder(
      column: $table.identityStatement,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get identityTags => $composableBuilder(
      column: $table.identityTags,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get primaryFocusThisYear => $composableBuilder(
      column: $table.primaryFocusThisYear,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get whatMustChange => $composableBuilder(
      column: $table.whatMustChange,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get alignmentRule => $composableBuilder(
      column: $table.alignmentRule,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get domainWeights => $composableBuilder(
      column: $table.domainWeights,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  $$UserProfilesTableOrderingComposer get userId {
    final $$UserProfilesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.userProfiles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserProfilesTableOrderingComposer(
              $db: $db,
              $table: $db.userProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LifeProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LifeProfilesTable> {
  $$LifeProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get lifeScore =>
      $composableBuilder(column: $table.lifeScore, builder: (column) => column);

  GeneratedColumn<String> get identityStatement => $composableBuilder(
      column: $table.identityStatement, builder: (column) => column);

  GeneratedColumn<String> get identityTags => $composableBuilder(
      column: $table.identityTags, builder: (column) => column);

  GeneratedColumn<String> get primaryFocusThisYear => $composableBuilder(
      column: $table.primaryFocusThisYear, builder: (column) => column);

  GeneratedColumn<String> get whatMustChange => $composableBuilder(
      column: $table.whatMustChange, builder: (column) => column);

  GeneratedColumn<String> get alignmentRule => $composableBuilder(
      column: $table.alignmentRule, builder: (column) => column);

  GeneratedColumn<String> get domainWeights => $composableBuilder(
      column: $table.domainWeights, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$UserProfilesTableAnnotationComposer get userId {
    final $$UserProfilesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.userId,
        referencedTable: $db.userProfiles,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$UserProfilesTableAnnotationComposer(
              $db: $db,
              $table: $db.userProfiles,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$LifeProfilesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LifeProfilesTable,
    LifeProfileData,
    $$LifeProfilesTableFilterComposer,
    $$LifeProfilesTableOrderingComposer,
    $$LifeProfilesTableAnnotationComposer,
    $$LifeProfilesTableCreateCompanionBuilder,
    $$LifeProfilesTableUpdateCompanionBuilder,
    (LifeProfileData, $$LifeProfilesTableReferences),
    LifeProfileData,
    PrefetchHooks Function({bool userId})> {
  $$LifeProfilesTableTableManager(_$AppDatabase db, $LifeProfilesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LifeProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LifeProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LifeProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> userId = const Value.absent(),
            Value<double> lifeScore = const Value.absent(),
            Value<String?> identityStatement = const Value.absent(),
            Value<String?> identityTags = const Value.absent(),
            Value<String?> primaryFocusThisYear = const Value.absent(),
            Value<String?> whatMustChange = const Value.absent(),
            Value<String?> alignmentRule = const Value.absent(),
            Value<String?> domainWeights = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LifeProfilesCompanion(
            userId: userId,
            lifeScore: lifeScore,
            identityStatement: identityStatement,
            identityTags: identityTags,
            primaryFocusThisYear: primaryFocusThisYear,
            whatMustChange: whatMustChange,
            alignmentRule: alignmentRule,
            domainWeights: domainWeights,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String userId,
            required double lifeScore,
            Value<String?> identityStatement = const Value.absent(),
            Value<String?> identityTags = const Value.absent(),
            Value<String?> primaryFocusThisYear = const Value.absent(),
            Value<String?> whatMustChange = const Value.absent(),
            Value<String?> alignmentRule = const Value.absent(),
            Value<String?> domainWeights = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LifeProfilesCompanion.insert(
            userId: userId,
            lifeScore: lifeScore,
            identityStatement: identityStatement,
            identityTags: identityTags,
            primaryFocusThisYear: primaryFocusThisYear,
            whatMustChange: whatMustChange,
            alignmentRule: alignmentRule,
            domainWeights: domainWeights,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$LifeProfilesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (userId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.userId,
                    referencedTable:
                        $$LifeProfilesTableReferences._userIdTable(db),
                    referencedColumn:
                        $$LifeProfilesTableReferences._userIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$LifeProfilesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LifeProfilesTable,
    LifeProfileData,
    $$LifeProfilesTableFilterComposer,
    $$LifeProfilesTableOrderingComposer,
    $$LifeProfilesTableAnnotationComposer,
    $$LifeProfilesTableCreateCompanionBuilder,
    $$LifeProfilesTableUpdateCompanionBuilder,
    (LifeProfileData, $$LifeProfilesTableReferences),
    LifeProfileData,
    PrefetchHooks Function({bool userId})>;
typedef $$LongTermGoalsTableCreateCompanionBuilder = LongTermGoalsCompanion
    Function({
  required String id,
  required String horizon,
  Value<String> title,
  required String description,
  required String targetDate,
  Value<String?> linkedModule,
  Value<String?> measurableTarget,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$LongTermGoalsTableUpdateCompanionBuilder = LongTermGoalsCompanion
    Function({
  Value<String> id,
  Value<String> horizon,
  Value<String> title,
  Value<String> description,
  Value<String> targetDate,
  Value<String?> linkedModule,
  Value<String?> measurableTarget,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$LongTermGoalsTableReferences extends BaseReferences<_$AppDatabase,
    $LongTermGoalsTable, LongTermGoalData> {
  $$LongTermGoalsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$GoalProgressLogsTable, List<GoalProgressLogData>>
      _goalProgressLogsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.goalProgressLogs,
              aliasName: $_aliasNameGenerator(
                  db.longTermGoals.id, db.goalProgressLogs.goalId));

  $$GoalProgressLogsTableProcessedTableManager get goalProgressLogsRefs {
    final manager =
        $$GoalProgressLogsTableTableManager($_db, $_db.goalProgressLogs)
            .filter((f) => f.goalId.id($_item.id));

    final cache =
        $_typedResult.readTableOrNull(_goalProgressLogsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$LongTermGoalsTableFilterComposer
    extends Composer<_$AppDatabase, $LongTermGoalsTable> {
  $$LongTermGoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get horizon => $composableBuilder(
      column: $table.horizon, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get targetDate => $composableBuilder(
      column: $table.targetDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get linkedModule => $composableBuilder(
      column: $table.linkedModule, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get measurableTarget => $composableBuilder(
      column: $table.measurableTarget,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> goalProgressLogsRefs(
      Expression<bool> Function($$GoalProgressLogsTableFilterComposer f) f) {
    final $$GoalProgressLogsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.goalProgressLogs,
        getReferencedColumn: (t) => t.goalId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GoalProgressLogsTableFilterComposer(
              $db: $db,
              $table: $db.goalProgressLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$LongTermGoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $LongTermGoalsTable> {
  $$LongTermGoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get horizon => $composableBuilder(
      column: $table.horizon, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get targetDate => $composableBuilder(
      column: $table.targetDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get linkedModule => $composableBuilder(
      column: $table.linkedModule,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get measurableTarget => $composableBuilder(
      column: $table.measurableTarget,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$LongTermGoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LongTermGoalsTable> {
  $$LongTermGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get horizon =>
      $composableBuilder(column: $table.horizon, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
      column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get targetDate => $composableBuilder(
      column: $table.targetDate, builder: (column) => column);

  GeneratedColumn<String> get linkedModule => $composableBuilder(
      column: $table.linkedModule, builder: (column) => column);

  GeneratedColumn<String> get measurableTarget => $composableBuilder(
      column: $table.measurableTarget, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> goalProgressLogsRefs<T extends Object>(
      Expression<T> Function($$GoalProgressLogsTableAnnotationComposer a) f) {
    final $$GoalProgressLogsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.goalProgressLogs,
        getReferencedColumn: (t) => t.goalId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GoalProgressLogsTableAnnotationComposer(
              $db: $db,
              $table: $db.goalProgressLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$LongTermGoalsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LongTermGoalsTable,
    LongTermGoalData,
    $$LongTermGoalsTableFilterComposer,
    $$LongTermGoalsTableOrderingComposer,
    $$LongTermGoalsTableAnnotationComposer,
    $$LongTermGoalsTableCreateCompanionBuilder,
    $$LongTermGoalsTableUpdateCompanionBuilder,
    (LongTermGoalData, $$LongTermGoalsTableReferences),
    LongTermGoalData,
    PrefetchHooks Function({bool goalProgressLogsRefs})> {
  $$LongTermGoalsTableTableManager(_$AppDatabase db, $LongTermGoalsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LongTermGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LongTermGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LongTermGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> horizon = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<String> targetDate = const Value.absent(),
            Value<String?> linkedModule = const Value.absent(),
            Value<String?> measurableTarget = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LongTermGoalsCompanion(
            id: id,
            horizon: horizon,
            title: title,
            description: description,
            targetDate: targetDate,
            linkedModule: linkedModule,
            measurableTarget: measurableTarget,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String horizon,
            Value<String> title = const Value.absent(),
            required String description,
            required String targetDate,
            Value<String?> linkedModule = const Value.absent(),
            Value<String?> measurableTarget = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LongTermGoalsCompanion.insert(
            id: id,
            horizon: horizon,
            title: title,
            description: description,
            targetDate: targetDate,
            linkedModule: linkedModule,
            measurableTarget: measurableTarget,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$LongTermGoalsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({goalProgressLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (goalProgressLogsRefs) db.goalProgressLogs
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (goalProgressLogsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable: $$LongTermGoalsTableReferences
                            ._goalProgressLogsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$LongTermGoalsTableReferences(db, table, p0)
                                .goalProgressLogsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.goalId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$LongTermGoalsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LongTermGoalsTable,
    LongTermGoalData,
    $$LongTermGoalsTableFilterComposer,
    $$LongTermGoalsTableOrderingComposer,
    $$LongTermGoalsTableAnnotationComposer,
    $$LongTermGoalsTableCreateCompanionBuilder,
    $$LongTermGoalsTableUpdateCompanionBuilder,
    (LongTermGoalData, $$LongTermGoalsTableReferences),
    LongTermGoalData,
    PrefetchHooks Function({bool goalProgressLogsRefs})>;
typedef $$GoalProgressLogsTableCreateCompanionBuilder
    = GoalProgressLogsCompanion Function({
  required String id,
  required String goalId,
  required String date,
  required double progressPercent,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$GoalProgressLogsTableUpdateCompanionBuilder
    = GoalProgressLogsCompanion Function({
  Value<String> id,
  Value<String> goalId,
  Value<String> date,
  Value<double> progressPercent,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$GoalProgressLogsTableReferences extends BaseReferences<
    _$AppDatabase, $GoalProgressLogsTable, GoalProgressLogData> {
  $$GoalProgressLogsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $LongTermGoalsTable _goalIdTable(_$AppDatabase db) =>
      db.longTermGoals.createAlias($_aliasNameGenerator(
          db.goalProgressLogs.goalId, db.longTermGoals.id));

  $$LongTermGoalsTableProcessedTableManager? get goalId {
    if ($_item.goalId == null) return null;
    final manager = $$LongTermGoalsTableTableManager($_db, $_db.longTermGoals)
        .filter((f) => f.id($_item.goalId!));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$GoalProgressLogsTableFilterComposer
    extends Composer<_$AppDatabase, $GoalProgressLogsTable> {
  $$GoalProgressLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get progressPercent => $composableBuilder(
      column: $table.progressPercent,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  $$LongTermGoalsTableFilterComposer get goalId {
    final $$LongTermGoalsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.longTermGoals,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LongTermGoalsTableFilterComposer(
              $db: $db,
              $table: $db.longTermGoals,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$GoalProgressLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalProgressLogsTable> {
  $$GoalProgressLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get progressPercent => $composableBuilder(
      column: $table.progressPercent,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  $$LongTermGoalsTableOrderingComposer get goalId {
    final $$LongTermGoalsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.longTermGoals,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LongTermGoalsTableOrderingComposer(
              $db: $db,
              $table: $db.longTermGoals,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$GoalProgressLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalProgressLogsTable> {
  $$GoalProgressLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get progressPercent => $composableBuilder(
      column: $table.progressPercent, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$LongTermGoalsTableAnnotationComposer get goalId {
    final $$LongTermGoalsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.goalId,
        referencedTable: $db.longTermGoals,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$LongTermGoalsTableAnnotationComposer(
              $db: $db,
              $table: $db.longTermGoals,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$GoalProgressLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $GoalProgressLogsTable,
    GoalProgressLogData,
    $$GoalProgressLogsTableFilterComposer,
    $$GoalProgressLogsTableOrderingComposer,
    $$GoalProgressLogsTableAnnotationComposer,
    $$GoalProgressLogsTableCreateCompanionBuilder,
    $$GoalProgressLogsTableUpdateCompanionBuilder,
    (GoalProgressLogData, $$GoalProgressLogsTableReferences),
    GoalProgressLogData,
    PrefetchHooks Function({bool goalId})> {
  $$GoalProgressLogsTableTableManager(
      _$AppDatabase db, $GoalProgressLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalProgressLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalProgressLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalProgressLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> goalId = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<double> progressPercent = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GoalProgressLogsCompanion(
            id: id,
            goalId: goalId,
            date: date,
            progressPercent: progressPercent,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String goalId,
            required String date,
            required double progressPercent,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GoalProgressLogsCompanion.insert(
            id: id,
            goalId: goalId,
            date: date,
            progressPercent: progressPercent,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$GoalProgressLogsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({goalId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (goalId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.goalId,
                    referencedTable:
                        $$GoalProgressLogsTableReferences._goalIdTable(db),
                    referencedColumn:
                        $$GoalProgressLogsTableReferences._goalIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$GoalProgressLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $GoalProgressLogsTable,
    GoalProgressLogData,
    $$GoalProgressLogsTableFilterComposer,
    $$GoalProgressLogsTableOrderingComposer,
    $$GoalProgressLogsTableAnnotationComposer,
    $$GoalProgressLogsTableCreateCompanionBuilder,
    $$GoalProgressLogsTableUpdateCompanionBuilder,
    (GoalProgressLogData, $$GoalProgressLogsTableReferences),
    GoalProgressLogData,
    PrefetchHooks Function({bool goalId})>;
typedef $$DailyAlignmentLogsTableCreateCompanionBuilder
    = DailyAlignmentLogsCompanion Function({
  required String id,
  required String date,
  required double alignmentScore,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$DailyAlignmentLogsTableUpdateCompanionBuilder
    = DailyAlignmentLogsCompanion Function({
  Value<String> id,
  Value<String> date,
  Value<double> alignmentScore,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$DailyAlignmentLogsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyAlignmentLogsTable> {
  $$DailyAlignmentLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get alignmentScore => $composableBuilder(
      column: $table.alignmentScore,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$DailyAlignmentLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyAlignmentLogsTable> {
  $$DailyAlignmentLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get alignmentScore => $composableBuilder(
      column: $table.alignmentScore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$DailyAlignmentLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyAlignmentLogsTable> {
  $$DailyAlignmentLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get alignmentScore => $composableBuilder(
      column: $table.alignmentScore, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$DailyAlignmentLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DailyAlignmentLogsTable,
    DailyAlignmentLogData,
    $$DailyAlignmentLogsTableFilterComposer,
    $$DailyAlignmentLogsTableOrderingComposer,
    $$DailyAlignmentLogsTableAnnotationComposer,
    $$DailyAlignmentLogsTableCreateCompanionBuilder,
    $$DailyAlignmentLogsTableUpdateCompanionBuilder,
    (
      DailyAlignmentLogData,
      BaseReferences<_$AppDatabase, $DailyAlignmentLogsTable,
          DailyAlignmentLogData>
    ),
    DailyAlignmentLogData,
    PrefetchHooks Function()> {
  $$DailyAlignmentLogsTableTableManager(
      _$AppDatabase db, $DailyAlignmentLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyAlignmentLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyAlignmentLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyAlignmentLogsTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<double> alignmentScore = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DailyAlignmentLogsCompanion(
            id: id,
            date: date,
            alignmentScore: alignmentScore,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String date,
            required double alignmentScore,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DailyAlignmentLogsCompanion.insert(
            id: id,
            date: date,
            alignmentScore: alignmentScore,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DailyAlignmentLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DailyAlignmentLogsTable,
    DailyAlignmentLogData,
    $$DailyAlignmentLogsTableFilterComposer,
    $$DailyAlignmentLogsTableOrderingComposer,
    $$DailyAlignmentLogsTableAnnotationComposer,
    $$DailyAlignmentLogsTableCreateCompanionBuilder,
    $$DailyAlignmentLogsTableUpdateCompanionBuilder,
    (
      DailyAlignmentLogData,
      BaseReferences<_$AppDatabase, $DailyAlignmentLogsTable,
          DailyAlignmentLogData>
    ),
    DailyAlignmentLogData,
    PrefetchHooks Function()>;
typedef $$RoutinesTableCreateCompanionBuilder = RoutinesCompanion Function({
  required String id,
  required String moduleType,
  required String name,
  required String frequency,
  Value<String> frequencyType,
  Value<String> specificDays,
  Value<bool> critical,
  Value<String> streakType,
  Value<String> metadataJson,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$RoutinesTableUpdateCompanionBuilder = RoutinesCompanion Function({
  Value<String> id,
  Value<String> moduleType,
  Value<String> name,
  Value<String> frequency,
  Value<String> frequencyType,
  Value<String> specificDays,
  Value<bool> critical,
  Value<String> streakType,
  Value<String> metadataJson,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$RoutinesTableReferences
    extends BaseReferences<_$AppDatabase, $RoutinesTable, RoutineData> {
  $$RoutinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RoutineLogsTable, List<RoutineLogData>>
      _routineLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.routineLogs,
          aliasName:
              $_aliasNameGenerator(db.routines.id, db.routineLogs.routineId));

  $$RoutineLogsTableProcessedTableManager get routineLogsRefs {
    final manager = $$RoutineLogsTableTableManager($_db, $_db.routineLogs)
        .filter((f) => f.routineId.id($_item.id));

    final cache = $_typedResult.readTableOrNull(_routineLogsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$RoutinesTableFilterComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get moduleType => $composableBuilder(
      column: $table.moduleType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get frequency => $composableBuilder(
      column: $table.frequency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get frequencyType => $composableBuilder(
      column: $table.frequencyType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get specificDays => $composableBuilder(
      column: $table.specificDays, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get critical => $composableBuilder(
      column: $table.critical, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get streakType => $composableBuilder(
      column: $table.streakType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get metadataJson => $composableBuilder(
      column: $table.metadataJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> routineLogsRefs(
      Expression<bool> Function($$RoutineLogsTableFilterComposer f) f) {
    final $$RoutineLogsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.routineLogs,
        getReferencedColumn: (t) => t.routineId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RoutineLogsTableFilterComposer(
              $db: $db,
              $table: $db.routineLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$RoutinesTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get moduleType => $composableBuilder(
      column: $table.moduleType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get frequency => $composableBuilder(
      column: $table.frequency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get frequencyType => $composableBuilder(
      column: $table.frequencyType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get specificDays => $composableBuilder(
      column: $table.specificDays,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get critical => $composableBuilder(
      column: $table.critical, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get streakType => $composableBuilder(
      column: $table.streakType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get metadataJson => $composableBuilder(
      column: $table.metadataJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$RoutinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutinesTable> {
  $$RoutinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get moduleType => $composableBuilder(
      column: $table.moduleType, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<String> get frequencyType => $composableBuilder(
      column: $table.frequencyType, builder: (column) => column);

  GeneratedColumn<String> get specificDays => $composableBuilder(
      column: $table.specificDays, builder: (column) => column);

  GeneratedColumn<bool> get critical =>
      $composableBuilder(column: $table.critical, builder: (column) => column);

  GeneratedColumn<String> get streakType => $composableBuilder(
      column: $table.streakType, builder: (column) => column);

  GeneratedColumn<String> get metadataJson => $composableBuilder(
      column: $table.metadataJson, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> routineLogsRefs<T extends Object>(
      Expression<T> Function($$RoutineLogsTableAnnotationComposer a) f) {
    final $$RoutineLogsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.routineLogs,
        getReferencedColumn: (t) => t.routineId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RoutineLogsTableAnnotationComposer(
              $db: $db,
              $table: $db.routineLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$RoutinesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RoutinesTable,
    RoutineData,
    $$RoutinesTableFilterComposer,
    $$RoutinesTableOrderingComposer,
    $$RoutinesTableAnnotationComposer,
    $$RoutinesTableCreateCompanionBuilder,
    $$RoutinesTableUpdateCompanionBuilder,
    (RoutineData, $$RoutinesTableReferences),
    RoutineData,
    PrefetchHooks Function({bool routineLogsRefs})> {
  $$RoutinesTableTableManager(_$AppDatabase db, $RoutinesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> moduleType = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> frequency = const Value.absent(),
            Value<String> frequencyType = const Value.absent(),
            Value<String> specificDays = const Value.absent(),
            Value<bool> critical = const Value.absent(),
            Value<String> streakType = const Value.absent(),
            Value<String> metadataJson = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RoutinesCompanion(
            id: id,
            moduleType: moduleType,
            name: name,
            frequency: frequency,
            frequencyType: frequencyType,
            specificDays: specificDays,
            critical: critical,
            streakType: streakType,
            metadataJson: metadataJson,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String moduleType,
            required String name,
            required String frequency,
            Value<String> frequencyType = const Value.absent(),
            Value<String> specificDays = const Value.absent(),
            Value<bool> critical = const Value.absent(),
            Value<String> streakType = const Value.absent(),
            Value<String> metadataJson = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RoutinesCompanion.insert(
            id: id,
            moduleType: moduleType,
            name: name,
            frequency: frequency,
            frequencyType: frequencyType,
            specificDays: specificDays,
            critical: critical,
            streakType: streakType,
            metadataJson: metadataJson,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$RoutinesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({routineLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (routineLogsRefs) db.routineLogs],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (routineLogsRefs)
                    await $_getPrefetchedData(
                        currentTable: table,
                        referencedTable:
                            $$RoutinesTableReferences._routineLogsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$RoutinesTableReferences(db, table, p0)
                                .routineLogsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.routineId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$RoutinesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RoutinesTable,
    RoutineData,
    $$RoutinesTableFilterComposer,
    $$RoutinesTableOrderingComposer,
    $$RoutinesTableAnnotationComposer,
    $$RoutinesTableCreateCompanionBuilder,
    $$RoutinesTableUpdateCompanionBuilder,
    (RoutineData, $$RoutinesTableReferences),
    RoutineData,
    PrefetchHooks Function({bool routineLogsRefs})>;
typedef $$RoutineLogsTableCreateCompanionBuilder = RoutineLogsCompanion
    Function({
  required String id,
  required String routineId,
  required String date,
  required bool completed,
  Value<double?> value,
  Value<String?> note,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$RoutineLogsTableUpdateCompanionBuilder = RoutineLogsCompanion
    Function({
  Value<String> id,
  Value<String> routineId,
  Value<String> date,
  Value<bool> completed,
  Value<double?> value,
  Value<String?> note,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$RoutineLogsTableReferences
    extends BaseReferences<_$AppDatabase, $RoutineLogsTable, RoutineLogData> {
  $$RoutineLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RoutinesTable _routineIdTable(_$AppDatabase db) =>
      db.routines.createAlias(
          $_aliasNameGenerator(db.routineLogs.routineId, db.routines.id));

  $$RoutinesTableProcessedTableManager? get routineId {
    if ($_item.routineId == null) return null;
    final manager = $$RoutinesTableTableManager($_db, $_db.routines)
        .filter((f) => f.id($_item.routineId!));
    final item = $_typedResult.readTableOrNull(_routineIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$RoutineLogsTableFilterComposer
    extends Composer<_$AppDatabase, $RoutineLogsTable> {
  $$RoutineLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get completed => $composableBuilder(
      column: $table.completed, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));

  $$RoutinesTableFilterComposer get routineId {
    final $$RoutinesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.routineId,
        referencedTable: $db.routines,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RoutinesTableFilterComposer(
              $db: $db,
              $table: $db.routines,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RoutineLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $RoutineLogsTable> {
  $$RoutineLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get completed => $composableBuilder(
      column: $table.completed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));

  $$RoutinesTableOrderingComposer get routineId {
    final $$RoutinesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.routineId,
        referencedTable: $db.routines,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RoutinesTableOrderingComposer(
              $db: $db,
              $table: $db.routines,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RoutineLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoutineLogsTable> {
  $$RoutineLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$RoutinesTableAnnotationComposer get routineId {
    final $$RoutinesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.routineId,
        referencedTable: $db.routines,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RoutinesTableAnnotationComposer(
              $db: $db,
              $table: $db.routines,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RoutineLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RoutineLogsTable,
    RoutineLogData,
    $$RoutineLogsTableFilterComposer,
    $$RoutineLogsTableOrderingComposer,
    $$RoutineLogsTableAnnotationComposer,
    $$RoutineLogsTableCreateCompanionBuilder,
    $$RoutineLogsTableUpdateCompanionBuilder,
    (RoutineLogData, $$RoutineLogsTableReferences),
    RoutineLogData,
    PrefetchHooks Function({bool routineId})> {
  $$RoutineLogsTableTableManager(_$AppDatabase db, $RoutineLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoutineLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoutineLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoutineLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> routineId = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<bool> completed = const Value.absent(),
            Value<double?> value = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RoutineLogsCompanion(
            id: id,
            routineId: routineId,
            date: date,
            completed: completed,
            value: value,
            note: note,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String routineId,
            required String date,
            required bool completed,
            Value<double?> value = const Value.absent(),
            Value<String?> note = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              RoutineLogsCompanion.insert(
            id: id,
            routineId: routineId,
            date: date,
            completed: completed,
            value: value,
            note: note,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$RoutineLogsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({routineId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (routineId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.routineId,
                    referencedTable:
                        $$RoutineLogsTableReferences._routineIdTable(db),
                    referencedColumn:
                        $$RoutineLogsTableReferences._routineIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$RoutineLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RoutineLogsTable,
    RoutineLogData,
    $$RoutineLogsTableFilterComposer,
    $$RoutineLogsTableOrderingComposer,
    $$RoutineLogsTableAnnotationComposer,
    $$RoutineLogsTableCreateCompanionBuilder,
    $$RoutineLogsTableUpdateCompanionBuilder,
    (RoutineLogData, $$RoutineLogsTableReferences),
    RoutineLogData,
    PrefetchHooks Function({bool routineId})>;
typedef $$DailyEntriesTableCreateCompanionBuilder = DailyEntriesCompanion
    Function({
  required String id,
  required String date,
  required bool hasHealthEntry,
  required bool hasEducationEntry,
  required bool hasFinanceEntry,
  required bool hasLifeEntry,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$DailyEntriesTableUpdateCompanionBuilder = DailyEntriesCompanion
    Function({
  Value<String> id,
  Value<String> date,
  Value<bool> hasHealthEntry,
  Value<bool> hasEducationEntry,
  Value<bool> hasFinanceEntry,
  Value<bool> hasLifeEntry,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$DailyEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $DailyEntriesTable> {
  $$DailyEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hasHealthEntry => $composableBuilder(
      column: $table.hasHealthEntry,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hasEducationEntry => $composableBuilder(
      column: $table.hasEducationEntry,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hasFinanceEntry => $composableBuilder(
      column: $table.hasFinanceEntry,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hasLifeEntry => $composableBuilder(
      column: $table.hasLifeEntry, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$DailyEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyEntriesTable> {
  $$DailyEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hasHealthEntry => $composableBuilder(
      column: $table.hasHealthEntry,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hasEducationEntry => $composableBuilder(
      column: $table.hasEducationEntry,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hasFinanceEntry => $composableBuilder(
      column: $table.hasFinanceEntry,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hasLifeEntry => $composableBuilder(
      column: $table.hasLifeEntry,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$DailyEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyEntriesTable> {
  $$DailyEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<bool> get hasHealthEntry => $composableBuilder(
      column: $table.hasHealthEntry, builder: (column) => column);

  GeneratedColumn<bool> get hasEducationEntry => $composableBuilder(
      column: $table.hasEducationEntry, builder: (column) => column);

  GeneratedColumn<bool> get hasFinanceEntry => $composableBuilder(
      column: $table.hasFinanceEntry, builder: (column) => column);

  GeneratedColumn<bool> get hasLifeEntry => $composableBuilder(
      column: $table.hasLifeEntry, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$DailyEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DailyEntriesTable,
    DailyEntryData,
    $$DailyEntriesTableFilterComposer,
    $$DailyEntriesTableOrderingComposer,
    $$DailyEntriesTableAnnotationComposer,
    $$DailyEntriesTableCreateCompanionBuilder,
    $$DailyEntriesTableUpdateCompanionBuilder,
    (
      DailyEntryData,
      BaseReferences<_$AppDatabase, $DailyEntriesTable, DailyEntryData>
    ),
    DailyEntryData,
    PrefetchHooks Function()> {
  $$DailyEntriesTableTableManager(_$AppDatabase db, $DailyEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<bool> hasHealthEntry = const Value.absent(),
            Value<bool> hasEducationEntry = const Value.absent(),
            Value<bool> hasFinanceEntry = const Value.absent(),
            Value<bool> hasLifeEntry = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DailyEntriesCompanion(
            id: id,
            date: date,
            hasHealthEntry: hasHealthEntry,
            hasEducationEntry: hasEducationEntry,
            hasFinanceEntry: hasFinanceEntry,
            hasLifeEntry: hasLifeEntry,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String date,
            required bool hasHealthEntry,
            required bool hasEducationEntry,
            required bool hasFinanceEntry,
            required bool hasLifeEntry,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DailyEntriesCompanion.insert(
            id: id,
            date: date,
            hasHealthEntry: hasHealthEntry,
            hasEducationEntry: hasEducationEntry,
            hasFinanceEntry: hasFinanceEntry,
            hasLifeEntry: hasLifeEntry,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DailyEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DailyEntriesTable,
    DailyEntryData,
    $$DailyEntriesTableFilterComposer,
    $$DailyEntriesTableOrderingComposer,
    $$DailyEntriesTableAnnotationComposer,
    $$DailyEntriesTableCreateCompanionBuilder,
    $$DailyEntriesTableUpdateCompanionBuilder,
    (
      DailyEntryData,
      BaseReferences<_$AppDatabase, $DailyEntriesTable, DailyEntryData>
    ),
    DailyEntryData,
    PrefetchHooks Function()>;
typedef $$LegacyWeeklySummariesTableCreateCompanionBuilder
    = LegacyWeeklySummariesCompanion Function({
  required String weekStart,
  required double healthScore,
  required double educationScore,
  required double financeScore,
  required double lifeScore,
  Value<int> rowid,
});
typedef $$LegacyWeeklySummariesTableUpdateCompanionBuilder
    = LegacyWeeklySummariesCompanion Function({
  Value<String> weekStart,
  Value<double> healthScore,
  Value<double> educationScore,
  Value<double> financeScore,
  Value<double> lifeScore,
  Value<int> rowid,
});

class $$LegacyWeeklySummariesTableFilterComposer
    extends Composer<_$AppDatabase, $LegacyWeeklySummariesTable> {
  $$LegacyWeeklySummariesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get weekStart => $composableBuilder(
      column: $table.weekStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get healthScore => $composableBuilder(
      column: $table.healthScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get educationScore => $composableBuilder(
      column: $table.educationScore,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get financeScore => $composableBuilder(
      column: $table.financeScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lifeScore => $composableBuilder(
      column: $table.lifeScore, builder: (column) => ColumnFilters(column));
}

class $$LegacyWeeklySummariesTableOrderingComposer
    extends Composer<_$AppDatabase, $LegacyWeeklySummariesTable> {
  $$LegacyWeeklySummariesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get weekStart => $composableBuilder(
      column: $table.weekStart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get healthScore => $composableBuilder(
      column: $table.healthScore, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get educationScore => $composableBuilder(
      column: $table.educationScore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get financeScore => $composableBuilder(
      column: $table.financeScore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lifeScore => $composableBuilder(
      column: $table.lifeScore, builder: (column) => ColumnOrderings(column));
}

class $$LegacyWeeklySummariesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LegacyWeeklySummariesTable> {
  $$LegacyWeeklySummariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get weekStart =>
      $composableBuilder(column: $table.weekStart, builder: (column) => column);

  GeneratedColumn<double> get healthScore => $composableBuilder(
      column: $table.healthScore, builder: (column) => column);

  GeneratedColumn<double> get educationScore => $composableBuilder(
      column: $table.educationScore, builder: (column) => column);

  GeneratedColumn<double> get financeScore => $composableBuilder(
      column: $table.financeScore, builder: (column) => column);

  GeneratedColumn<double> get lifeScore =>
      $composableBuilder(column: $table.lifeScore, builder: (column) => column);
}

class $$LegacyWeeklySummariesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LegacyWeeklySummariesTable,
    LegacyWeeklySummaryData,
    $$LegacyWeeklySummariesTableFilterComposer,
    $$LegacyWeeklySummariesTableOrderingComposer,
    $$LegacyWeeklySummariesTableAnnotationComposer,
    $$LegacyWeeklySummariesTableCreateCompanionBuilder,
    $$LegacyWeeklySummariesTableUpdateCompanionBuilder,
    (
      LegacyWeeklySummaryData,
      BaseReferences<_$AppDatabase, $LegacyWeeklySummariesTable,
          LegacyWeeklySummaryData>
    ),
    LegacyWeeklySummaryData,
    PrefetchHooks Function()> {
  $$LegacyWeeklySummariesTableTableManager(
      _$AppDatabase db, $LegacyWeeklySummariesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LegacyWeeklySummariesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$LegacyWeeklySummariesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LegacyWeeklySummariesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> weekStart = const Value.absent(),
            Value<double> healthScore = const Value.absent(),
            Value<double> educationScore = const Value.absent(),
            Value<double> financeScore = const Value.absent(),
            Value<double> lifeScore = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LegacyWeeklySummariesCompanion(
            weekStart: weekStart,
            healthScore: healthScore,
            educationScore: educationScore,
            financeScore: financeScore,
            lifeScore: lifeScore,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String weekStart,
            required double healthScore,
            required double educationScore,
            required double financeScore,
            required double lifeScore,
            Value<int> rowid = const Value.absent(),
          }) =>
              LegacyWeeklySummariesCompanion.insert(
            weekStart: weekStart,
            healthScore: healthScore,
            educationScore: educationScore,
            financeScore: financeScore,
            lifeScore: lifeScore,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LegacyWeeklySummariesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $LegacyWeeklySummariesTable,
        LegacyWeeklySummaryData,
        $$LegacyWeeklySummariesTableFilterComposer,
        $$LegacyWeeklySummariesTableOrderingComposer,
        $$LegacyWeeklySummariesTableAnnotationComposer,
        $$LegacyWeeklySummariesTableCreateCompanionBuilder,
        $$LegacyWeeklySummariesTableUpdateCompanionBuilder,
        (
          LegacyWeeklySummaryData,
          BaseReferences<_$AppDatabase, $LegacyWeeklySummariesTable,
              LegacyWeeklySummaryData>
        ),
        LegacyWeeklySummaryData,
        PrefetchHooks Function()>;
typedef $$LegacyMonthlySummariesTableCreateCompanionBuilder
    = LegacyMonthlySummariesCompanion Function({
  required String monthStart,
  required double healthScore,
  required double educationScore,
  required double financeScore,
  required double lifeScore,
  Value<int> rowid,
});
typedef $$LegacyMonthlySummariesTableUpdateCompanionBuilder
    = LegacyMonthlySummariesCompanion Function({
  Value<String> monthStart,
  Value<double> healthScore,
  Value<double> educationScore,
  Value<double> financeScore,
  Value<double> lifeScore,
  Value<int> rowid,
});

class $$LegacyMonthlySummariesTableFilterComposer
    extends Composer<_$AppDatabase, $LegacyMonthlySummariesTable> {
  $$LegacyMonthlySummariesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get monthStart => $composableBuilder(
      column: $table.monthStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get healthScore => $composableBuilder(
      column: $table.healthScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get educationScore => $composableBuilder(
      column: $table.educationScore,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get financeScore => $composableBuilder(
      column: $table.financeScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lifeScore => $composableBuilder(
      column: $table.lifeScore, builder: (column) => ColumnFilters(column));
}

class $$LegacyMonthlySummariesTableOrderingComposer
    extends Composer<_$AppDatabase, $LegacyMonthlySummariesTable> {
  $$LegacyMonthlySummariesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get monthStart => $composableBuilder(
      column: $table.monthStart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get healthScore => $composableBuilder(
      column: $table.healthScore, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get educationScore => $composableBuilder(
      column: $table.educationScore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get financeScore => $composableBuilder(
      column: $table.financeScore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lifeScore => $composableBuilder(
      column: $table.lifeScore, builder: (column) => ColumnOrderings(column));
}

class $$LegacyMonthlySummariesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LegacyMonthlySummariesTable> {
  $$LegacyMonthlySummariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get monthStart => $composableBuilder(
      column: $table.monthStart, builder: (column) => column);

  GeneratedColumn<double> get healthScore => $composableBuilder(
      column: $table.healthScore, builder: (column) => column);

  GeneratedColumn<double> get educationScore => $composableBuilder(
      column: $table.educationScore, builder: (column) => column);

  GeneratedColumn<double> get financeScore => $composableBuilder(
      column: $table.financeScore, builder: (column) => column);

  GeneratedColumn<double> get lifeScore =>
      $composableBuilder(column: $table.lifeScore, builder: (column) => column);
}

class $$LegacyMonthlySummariesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LegacyMonthlySummariesTable,
    LegacyMonthlySummaryData,
    $$LegacyMonthlySummariesTableFilterComposer,
    $$LegacyMonthlySummariesTableOrderingComposer,
    $$LegacyMonthlySummariesTableAnnotationComposer,
    $$LegacyMonthlySummariesTableCreateCompanionBuilder,
    $$LegacyMonthlySummariesTableUpdateCompanionBuilder,
    (
      LegacyMonthlySummaryData,
      BaseReferences<_$AppDatabase, $LegacyMonthlySummariesTable,
          LegacyMonthlySummaryData>
    ),
    LegacyMonthlySummaryData,
    PrefetchHooks Function()> {
  $$LegacyMonthlySummariesTableTableManager(
      _$AppDatabase db, $LegacyMonthlySummariesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LegacyMonthlySummariesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$LegacyMonthlySummariesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LegacyMonthlySummariesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> monthStart = const Value.absent(),
            Value<double> healthScore = const Value.absent(),
            Value<double> educationScore = const Value.absent(),
            Value<double> financeScore = const Value.absent(),
            Value<double> lifeScore = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LegacyMonthlySummariesCompanion(
            monthStart: monthStart,
            healthScore: healthScore,
            educationScore: educationScore,
            financeScore: financeScore,
            lifeScore: lifeScore,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String monthStart,
            required double healthScore,
            required double educationScore,
            required double financeScore,
            required double lifeScore,
            Value<int> rowid = const Value.absent(),
          }) =>
              LegacyMonthlySummariesCompanion.insert(
            monthStart: monthStart,
            healthScore: healthScore,
            educationScore: educationScore,
            financeScore: financeScore,
            lifeScore: lifeScore,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LegacyMonthlySummariesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $LegacyMonthlySummariesTable,
        LegacyMonthlySummaryData,
        $$LegacyMonthlySummariesTableFilterComposer,
        $$LegacyMonthlySummariesTableOrderingComposer,
        $$LegacyMonthlySummariesTableAnnotationComposer,
        $$LegacyMonthlySummariesTableCreateCompanionBuilder,
        $$LegacyMonthlySummariesTableUpdateCompanionBuilder,
        (
          LegacyMonthlySummaryData,
          BaseReferences<_$AppDatabase, $LegacyMonthlySummariesTable,
              LegacyMonthlySummaryData>
        ),
        LegacyMonthlySummaryData,
        PrefetchHooks Function()>;
typedef $$DailyStatusTableCreateCompanionBuilder = DailyStatusCompanion
    Function({
  required String id,
  required String date,
  Value<double> healthScore,
  Value<double> educationScore,
  Value<double> financeScore,
  Value<double> lifeScore,
  Value<bool> dayAligned,
  Value<bool> closed,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$DailyStatusTableUpdateCompanionBuilder = DailyStatusCompanion
    Function({
  Value<String> id,
  Value<String> date,
  Value<double> healthScore,
  Value<double> educationScore,
  Value<double> financeScore,
  Value<double> lifeScore,
  Value<bool> dayAligned,
  Value<bool> closed,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$DailyStatusTableFilterComposer
    extends Composer<_$AppDatabase, $DailyStatusTable> {
  $$DailyStatusTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get healthScore => $composableBuilder(
      column: $table.healthScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get educationScore => $composableBuilder(
      column: $table.educationScore,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get financeScore => $composableBuilder(
      column: $table.financeScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get lifeScore => $composableBuilder(
      column: $table.lifeScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dayAligned => $composableBuilder(
      column: $table.dayAligned, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get closed => $composableBuilder(
      column: $table.closed, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$DailyStatusTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyStatusTable> {
  $$DailyStatusTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get healthScore => $composableBuilder(
      column: $table.healthScore, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get educationScore => $composableBuilder(
      column: $table.educationScore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get financeScore => $composableBuilder(
      column: $table.financeScore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get lifeScore => $composableBuilder(
      column: $table.lifeScore, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dayAligned => $composableBuilder(
      column: $table.dayAligned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get closed => $composableBuilder(
      column: $table.closed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$DailyStatusTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyStatusTable> {
  $$DailyStatusTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get healthScore => $composableBuilder(
      column: $table.healthScore, builder: (column) => column);

  GeneratedColumn<double> get educationScore => $composableBuilder(
      column: $table.educationScore, builder: (column) => column);

  GeneratedColumn<double> get financeScore => $composableBuilder(
      column: $table.financeScore, builder: (column) => column);

  GeneratedColumn<double> get lifeScore =>
      $composableBuilder(column: $table.lifeScore, builder: (column) => column);

  GeneratedColumn<bool> get dayAligned => $composableBuilder(
      column: $table.dayAligned, builder: (column) => column);

  GeneratedColumn<bool> get closed =>
      $composableBuilder(column: $table.closed, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$DailyStatusTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DailyStatusTable,
    DailyStatusEntryData,
    $$DailyStatusTableFilterComposer,
    $$DailyStatusTableOrderingComposer,
    $$DailyStatusTableAnnotationComposer,
    $$DailyStatusTableCreateCompanionBuilder,
    $$DailyStatusTableUpdateCompanionBuilder,
    (
      DailyStatusEntryData,
      BaseReferences<_$AppDatabase, $DailyStatusTable, DailyStatusEntryData>
    ),
    DailyStatusEntryData,
    PrefetchHooks Function()> {
  $$DailyStatusTableTableManager(_$AppDatabase db, $DailyStatusTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyStatusTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyStatusTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyStatusTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<double> healthScore = const Value.absent(),
            Value<double> educationScore = const Value.absent(),
            Value<double> financeScore = const Value.absent(),
            Value<double> lifeScore = const Value.absent(),
            Value<bool> dayAligned = const Value.absent(),
            Value<bool> closed = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DailyStatusCompanion(
            id: id,
            date: date,
            healthScore: healthScore,
            educationScore: educationScore,
            financeScore: financeScore,
            lifeScore: lifeScore,
            dayAligned: dayAligned,
            closed: closed,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String date,
            Value<double> healthScore = const Value.absent(),
            Value<double> educationScore = const Value.absent(),
            Value<double> financeScore = const Value.absent(),
            Value<double> lifeScore = const Value.absent(),
            Value<bool> dayAligned = const Value.absent(),
            Value<bool> closed = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DailyStatusCompanion.insert(
            id: id,
            date: date,
            healthScore: healthScore,
            educationScore: educationScore,
            financeScore: financeScore,
            lifeScore: lifeScore,
            dayAligned: dayAligned,
            closed: closed,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DailyStatusTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DailyStatusTable,
    DailyStatusEntryData,
    $$DailyStatusTableFilterComposer,
    $$DailyStatusTableOrderingComposer,
    $$DailyStatusTableAnnotationComposer,
    $$DailyStatusTableCreateCompanionBuilder,
    $$DailyStatusTableUpdateCompanionBuilder,
    (
      DailyStatusEntryData,
      BaseReferences<_$AppDatabase, $DailyStatusTable, DailyStatusEntryData>
    ),
    DailyStatusEntryData,
    PrefetchHooks Function()>;
typedef $$OnboardingStatesTableCreateCompanionBuilder
    = OnboardingStatesCompanion Function({
  Value<int> id,
  Value<int> versionCompleted,
  Value<DateTime?> completedAt,
  Value<String> exitMode,
  Value<String?> lastStep,
  Value<String> moduleStatuses,
});
typedef $$OnboardingStatesTableUpdateCompanionBuilder
    = OnboardingStatesCompanion Function({
  Value<int> id,
  Value<int> versionCompleted,
  Value<DateTime?> completedAt,
  Value<String> exitMode,
  Value<String?> lastStep,
  Value<String> moduleStatuses,
});

class $$OnboardingStatesTableFilterComposer
    extends Composer<_$AppDatabase, $OnboardingStatesTable> {
  $$OnboardingStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get versionCompleted => $composableBuilder(
      column: $table.versionCompleted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get exitMode => $composableBuilder(
      column: $table.exitMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastStep => $composableBuilder(
      column: $table.lastStep, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get moduleStatuses => $composableBuilder(
      column: $table.moduleStatuses,
      builder: (column) => ColumnFilters(column));
}

class $$OnboardingStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $OnboardingStatesTable> {
  $$OnboardingStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get versionCompleted => $composableBuilder(
      column: $table.versionCompleted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get exitMode => $composableBuilder(
      column: $table.exitMode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastStep => $composableBuilder(
      column: $table.lastStep, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get moduleStatuses => $composableBuilder(
      column: $table.moduleStatuses,
      builder: (column) => ColumnOrderings(column));
}

class $$OnboardingStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OnboardingStatesTable> {
  $$OnboardingStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get versionCompleted => $composableBuilder(
      column: $table.versionCompleted, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
      column: $table.completedAt, builder: (column) => column);

  GeneratedColumn<String> get exitMode =>
      $composableBuilder(column: $table.exitMode, builder: (column) => column);

  GeneratedColumn<String> get lastStep =>
      $composableBuilder(column: $table.lastStep, builder: (column) => column);

  GeneratedColumn<String> get moduleStatuses => $composableBuilder(
      column: $table.moduleStatuses, builder: (column) => column);
}

class $$OnboardingStatesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $OnboardingStatesTable,
    OnboardingStateRow,
    $$OnboardingStatesTableFilterComposer,
    $$OnboardingStatesTableOrderingComposer,
    $$OnboardingStatesTableAnnotationComposer,
    $$OnboardingStatesTableCreateCompanionBuilder,
    $$OnboardingStatesTableUpdateCompanionBuilder,
    (
      OnboardingStateRow,
      BaseReferences<_$AppDatabase, $OnboardingStatesTable, OnboardingStateRow>
    ),
    OnboardingStateRow,
    PrefetchHooks Function()> {
  $$OnboardingStatesTableTableManager(
      _$AppDatabase db, $OnboardingStatesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OnboardingStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OnboardingStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OnboardingStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> versionCompleted = const Value.absent(),
            Value<DateTime?> completedAt = const Value.absent(),
            Value<String> exitMode = const Value.absent(),
            Value<String?> lastStep = const Value.absent(),
            Value<String> moduleStatuses = const Value.absent(),
          }) =>
              OnboardingStatesCompanion(
            id: id,
            versionCompleted: versionCompleted,
            completedAt: completedAt,
            exitMode: exitMode,
            lastStep: lastStep,
            moduleStatuses: moduleStatuses,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> versionCompleted = const Value.absent(),
            Value<DateTime?> completedAt = const Value.absent(),
            Value<String> exitMode = const Value.absent(),
            Value<String?> lastStep = const Value.absent(),
            Value<String> moduleStatuses = const Value.absent(),
          }) =>
              OnboardingStatesCompanion.insert(
            id: id,
            versionCompleted: versionCompleted,
            completedAt: completedAt,
            exitMode: exitMode,
            lastStep: lastStep,
            moduleStatuses: moduleStatuses,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$OnboardingStatesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $OnboardingStatesTable,
    OnboardingStateRow,
    $$OnboardingStatesTableFilterComposer,
    $$OnboardingStatesTableOrderingComposer,
    $$OnboardingStatesTableAnnotationComposer,
    $$OnboardingStatesTableCreateCompanionBuilder,
    $$OnboardingStatesTableUpdateCompanionBuilder,
    (
      OnboardingStateRow,
      BaseReferences<_$AppDatabase, $OnboardingStatesTable, OnboardingStateRow>
    ),
    OnboardingStateRow,
    PrefetchHooks Function()>;
typedef $$TodayCardConfigsTableCreateCompanionBuilder
    = TodayCardConfigsCompanion Function({
  required String id,
  required String cardType,
  required String module,
  required int position,
  Value<bool> isEnabled,
  Value<bool> isRequired,
  Value<String> gatingTier,
  Value<String> payloadJson,
  Value<String?> disableReason,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$TodayCardConfigsTableUpdateCompanionBuilder
    = TodayCardConfigsCompanion Function({
  Value<String> id,
  Value<String> cardType,
  Value<String> module,
  Value<int> position,
  Value<bool> isEnabled,
  Value<bool> isRequired,
  Value<String> gatingTier,
  Value<String> payloadJson,
  Value<String?> disableReason,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$TodayCardConfigsTableFilterComposer
    extends Composer<_$AppDatabase, $TodayCardConfigsTable> {
  $$TodayCardConfigsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cardType => $composableBuilder(
      column: $table.cardType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get module => $composableBuilder(
      column: $table.module, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isEnabled => $composableBuilder(
      column: $table.isEnabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isRequired => $composableBuilder(
      column: $table.isRequired, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gatingTier => $composableBuilder(
      column: $table.gatingTier, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get disableReason => $composableBuilder(
      column: $table.disableReason, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$TodayCardConfigsTableOrderingComposer
    extends Composer<_$AppDatabase, $TodayCardConfigsTable> {
  $$TodayCardConfigsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cardType => $composableBuilder(
      column: $table.cardType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get module => $composableBuilder(
      column: $table.module, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get position => $composableBuilder(
      column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
      column: $table.isEnabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isRequired => $composableBuilder(
      column: $table.isRequired, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gatingTier => $composableBuilder(
      column: $table.gatingTier, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get disableReason => $composableBuilder(
      column: $table.disableReason,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$TodayCardConfigsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TodayCardConfigsTable> {
  $$TodayCardConfigsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cardType =>
      $composableBuilder(column: $table.cardType, builder: (column) => column);

  GeneratedColumn<String> get module =>
      $composableBuilder(column: $table.module, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<bool> get isRequired => $composableBuilder(
      column: $table.isRequired, builder: (column) => column);

  GeneratedColumn<String> get gatingTier => $composableBuilder(
      column: $table.gatingTier, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<String> get disableReason => $composableBuilder(
      column: $table.disableReason, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$TodayCardConfigsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TodayCardConfigsTable,
    TodayCardConfigRow,
    $$TodayCardConfigsTableFilterComposer,
    $$TodayCardConfigsTableOrderingComposer,
    $$TodayCardConfigsTableAnnotationComposer,
    $$TodayCardConfigsTableCreateCompanionBuilder,
    $$TodayCardConfigsTableUpdateCompanionBuilder,
    (
      TodayCardConfigRow,
      BaseReferences<_$AppDatabase, $TodayCardConfigsTable, TodayCardConfigRow>
    ),
    TodayCardConfigRow,
    PrefetchHooks Function()> {
  $$TodayCardConfigsTableTableManager(
      _$AppDatabase db, $TodayCardConfigsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TodayCardConfigsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TodayCardConfigsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TodayCardConfigsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> cardType = const Value.absent(),
            Value<String> module = const Value.absent(),
            Value<int> position = const Value.absent(),
            Value<bool> isEnabled = const Value.absent(),
            Value<bool> isRequired = const Value.absent(),
            Value<String> gatingTier = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<String?> disableReason = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TodayCardConfigsCompanion(
            id: id,
            cardType: cardType,
            module: module,
            position: position,
            isEnabled: isEnabled,
            isRequired: isRequired,
            gatingTier: gatingTier,
            payloadJson: payloadJson,
            disableReason: disableReason,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String cardType,
            required String module,
            required int position,
            Value<bool> isEnabled = const Value.absent(),
            Value<bool> isRequired = const Value.absent(),
            Value<String> gatingTier = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<String?> disableReason = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TodayCardConfigsCompanion.insert(
            id: id,
            cardType: cardType,
            module: module,
            position: position,
            isEnabled: isEnabled,
            isRequired: isRequired,
            gatingTier: gatingTier,
            payloadJson: payloadJson,
            disableReason: disableReason,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TodayCardConfigsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TodayCardConfigsTable,
    TodayCardConfigRow,
    $$TodayCardConfigsTableFilterComposer,
    $$TodayCardConfigsTableOrderingComposer,
    $$TodayCardConfigsTableAnnotationComposer,
    $$TodayCardConfigsTableCreateCompanionBuilder,
    $$TodayCardConfigsTableUpdateCompanionBuilder,
    (
      TodayCardConfigRow,
      BaseReferences<_$AppDatabase, $TodayCardConfigsTable, TodayCardConfigRow>
    ),
    TodayCardConfigRow,
    PrefetchHooks Function()>;
typedef $$WeeklySummariesTableCreateCompanionBuilder = WeeklySummariesCompanion
    Function({
  required String id,
  required String weekStartDate,
  required String weekEndDate,
  required String aggregatedMetricsJson,
  Value<String?> sourceVersionHash,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$WeeklySummariesTableUpdateCompanionBuilder = WeeklySummariesCompanion
    Function({
  Value<String> id,
  Value<String> weekStartDate,
  Value<String> weekEndDate,
  Value<String> aggregatedMetricsJson,
  Value<String?> sourceVersionHash,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$WeeklySummariesTableFilterComposer
    extends Composer<_$AppDatabase, $WeeklySummariesTable> {
  $$WeeklySummariesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get weekStartDate => $composableBuilder(
      column: $table.weekStartDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get weekEndDate => $composableBuilder(
      column: $table.weekEndDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get aggregatedMetricsJson => $composableBuilder(
      column: $table.aggregatedMetricsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceVersionHash => $composableBuilder(
      column: $table.sourceVersionHash,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$WeeklySummariesTableOrderingComposer
    extends Composer<_$AppDatabase, $WeeklySummariesTable> {
  $$WeeklySummariesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get weekStartDate => $composableBuilder(
      column: $table.weekStartDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get weekEndDate => $composableBuilder(
      column: $table.weekEndDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get aggregatedMetricsJson => $composableBuilder(
      column: $table.aggregatedMetricsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceVersionHash => $composableBuilder(
      column: $table.sourceVersionHash,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$WeeklySummariesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeeklySummariesTable> {
  $$WeeklySummariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get weekStartDate => $composableBuilder(
      column: $table.weekStartDate, builder: (column) => column);

  GeneratedColumn<String> get weekEndDate => $composableBuilder(
      column: $table.weekEndDate, builder: (column) => column);

  GeneratedColumn<String> get aggregatedMetricsJson => $composableBuilder(
      column: $table.aggregatedMetricsJson, builder: (column) => column);

  GeneratedColumn<String> get sourceVersionHash => $composableBuilder(
      column: $table.sourceVersionHash, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$WeeklySummariesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WeeklySummariesTable,
    WeeklySummary,
    $$WeeklySummariesTableFilterComposer,
    $$WeeklySummariesTableOrderingComposer,
    $$WeeklySummariesTableAnnotationComposer,
    $$WeeklySummariesTableCreateCompanionBuilder,
    $$WeeklySummariesTableUpdateCompanionBuilder,
    (
      WeeklySummary,
      BaseReferences<_$AppDatabase, $WeeklySummariesTable, WeeklySummary>
    ),
    WeeklySummary,
    PrefetchHooks Function()> {
  $$WeeklySummariesTableTableManager(
      _$AppDatabase db, $WeeklySummariesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeeklySummariesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeeklySummariesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeeklySummariesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> weekStartDate = const Value.absent(),
            Value<String> weekEndDate = const Value.absent(),
            Value<String> aggregatedMetricsJson = const Value.absent(),
            Value<String?> sourceVersionHash = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WeeklySummariesCompanion(
            id: id,
            weekStartDate: weekStartDate,
            weekEndDate: weekEndDate,
            aggregatedMetricsJson: aggregatedMetricsJson,
            sourceVersionHash: sourceVersionHash,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String weekStartDate,
            required String weekEndDate,
            required String aggregatedMetricsJson,
            Value<String?> sourceVersionHash = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              WeeklySummariesCompanion.insert(
            id: id,
            weekStartDate: weekStartDate,
            weekEndDate: weekEndDate,
            aggregatedMetricsJson: aggregatedMetricsJson,
            sourceVersionHash: sourceVersionHash,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$WeeklySummariesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WeeklySummariesTable,
    WeeklySummary,
    $$WeeklySummariesTableFilterComposer,
    $$WeeklySummariesTableOrderingComposer,
    $$WeeklySummariesTableAnnotationComposer,
    $$WeeklySummariesTableCreateCompanionBuilder,
    $$WeeklySummariesTableUpdateCompanionBuilder,
    (
      WeeklySummary,
      BaseReferences<_$AppDatabase, $WeeklySummariesTable, WeeklySummary>
    ),
    WeeklySummary,
    PrefetchHooks Function()>;
typedef $$MonthlySummariesTableCreateCompanionBuilder
    = MonthlySummariesCompanion Function({
  required String id,
  required String month,
  required String aggregatedMetricsJson,
  Value<String?> sourceWeekHash,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$MonthlySummariesTableUpdateCompanionBuilder
    = MonthlySummariesCompanion Function({
  Value<String> id,
  Value<String> month,
  Value<String> aggregatedMetricsJson,
  Value<String?> sourceWeekHash,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$MonthlySummariesTableFilterComposer
    extends Composer<_$AppDatabase, $MonthlySummariesTable> {
  $$MonthlySummariesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get month => $composableBuilder(
      column: $table.month, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get aggregatedMetricsJson => $composableBuilder(
      column: $table.aggregatedMetricsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceWeekHash => $composableBuilder(
      column: $table.sourceWeekHash,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$MonthlySummariesTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthlySummariesTable> {
  $$MonthlySummariesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get month => $composableBuilder(
      column: $table.month, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get aggregatedMetricsJson => $composableBuilder(
      column: $table.aggregatedMetricsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceWeekHash => $composableBuilder(
      column: $table.sourceWeekHash,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$MonthlySummariesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthlySummariesTable> {
  $$MonthlySummariesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<String> get aggregatedMetricsJson => $composableBuilder(
      column: $table.aggregatedMetricsJson, builder: (column) => column);

  GeneratedColumn<String> get sourceWeekHash => $composableBuilder(
      column: $table.sourceWeekHash, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$MonthlySummariesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MonthlySummariesTable,
    MonthlySummary,
    $$MonthlySummariesTableFilterComposer,
    $$MonthlySummariesTableOrderingComposer,
    $$MonthlySummariesTableAnnotationComposer,
    $$MonthlySummariesTableCreateCompanionBuilder,
    $$MonthlySummariesTableUpdateCompanionBuilder,
    (
      MonthlySummary,
      BaseReferences<_$AppDatabase, $MonthlySummariesTable, MonthlySummary>
    ),
    MonthlySummary,
    PrefetchHooks Function()> {
  $$MonthlySummariesTableTableManager(
      _$AppDatabase db, $MonthlySummariesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthlySummariesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MonthlySummariesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MonthlySummariesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> month = const Value.absent(),
            Value<String> aggregatedMetricsJson = const Value.absent(),
            Value<String?> sourceWeekHash = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MonthlySummariesCompanion(
            id: id,
            month: month,
            aggregatedMetricsJson: aggregatedMetricsJson,
            sourceWeekHash: sourceWeekHash,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String month,
            required String aggregatedMetricsJson,
            Value<String?> sourceWeekHash = const Value.absent(),
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MonthlySummariesCompanion.insert(
            id: id,
            month: month,
            aggregatedMetricsJson: aggregatedMetricsJson,
            sourceWeekHash: sourceWeekHash,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MonthlySummariesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MonthlySummariesTable,
    MonthlySummary,
    $$MonthlySummariesTableFilterComposer,
    $$MonthlySummariesTableOrderingComposer,
    $$MonthlySummariesTableAnnotationComposer,
    $$MonthlySummariesTableCreateCompanionBuilder,
    $$MonthlySummariesTableUpdateCompanionBuilder,
    (
      MonthlySummary,
      BaseReferences<_$AppDatabase, $MonthlySummariesTable, MonthlySummary>
    ),
    MonthlySummary,
    PrefetchHooks Function()>;
typedef $$AlignmentDaysTableCreateCompanionBuilder = AlignmentDaysCompanion
    Function({
  required String id,
  required String date,
  required int overallScore,
  required int routineScore,
  Value<int?> selfScore,
  required double completenessRatio,
  required String reasonsJson,
  required String sourceHash,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$AlignmentDaysTableUpdateCompanionBuilder = AlignmentDaysCompanion
    Function({
  Value<String> id,
  Value<String> date,
  Value<int> overallScore,
  Value<int> routineScore,
  Value<int?> selfScore,
  Value<double> completenessRatio,
  Value<String> reasonsJson,
  Value<String> sourceHash,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$AlignmentDaysTableFilterComposer
    extends Composer<_$AppDatabase, $AlignmentDaysTable> {
  $$AlignmentDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get overallScore => $composableBuilder(
      column: $table.overallScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get routineScore => $composableBuilder(
      column: $table.routineScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get selfScore => $composableBuilder(
      column: $table.selfScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get completenessRatio => $composableBuilder(
      column: $table.completenessRatio,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reasonsJson => $composableBuilder(
      column: $table.reasonsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceHash => $composableBuilder(
      column: $table.sourceHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnFilters(column));
}

class $$AlignmentDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $AlignmentDaysTable> {
  $$AlignmentDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get overallScore => $composableBuilder(
      column: $table.overallScore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get routineScore => $composableBuilder(
      column: $table.routineScore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get selfScore => $composableBuilder(
      column: $table.selfScore, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get completenessRatio => $composableBuilder(
      column: $table.completenessRatio,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reasonsJson => $composableBuilder(
      column: $table.reasonsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceHash => $composableBuilder(
      column: $table.sourceHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
      column: $table.deletedAt, builder: (column) => ColumnOrderings(column));
}

class $$AlignmentDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlignmentDaysTable> {
  $$AlignmentDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get overallScore => $composableBuilder(
      column: $table.overallScore, builder: (column) => column);

  GeneratedColumn<int> get routineScore => $composableBuilder(
      column: $table.routineScore, builder: (column) => column);

  GeneratedColumn<int> get selfScore =>
      $composableBuilder(column: $table.selfScore, builder: (column) => column);

  GeneratedColumn<double> get completenessRatio => $composableBuilder(
      column: $table.completenessRatio, builder: (column) => column);

  GeneratedColumn<String> get reasonsJson => $composableBuilder(
      column: $table.reasonsJson, builder: (column) => column);

  GeneratedColumn<String> get sourceHash => $composableBuilder(
      column: $table.sourceHash, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$AlignmentDaysTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AlignmentDaysTable,
    AlignmentDay,
    $$AlignmentDaysTableFilterComposer,
    $$AlignmentDaysTableOrderingComposer,
    $$AlignmentDaysTableAnnotationComposer,
    $$AlignmentDaysTableCreateCompanionBuilder,
    $$AlignmentDaysTableUpdateCompanionBuilder,
    (
      AlignmentDay,
      BaseReferences<_$AppDatabase, $AlignmentDaysTable, AlignmentDay>
    ),
    AlignmentDay,
    PrefetchHooks Function()> {
  $$AlignmentDaysTableTableManager(_$AppDatabase db, $AlignmentDaysTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlignmentDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlignmentDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlignmentDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<int> overallScore = const Value.absent(),
            Value<int> routineScore = const Value.absent(),
            Value<int?> selfScore = const Value.absent(),
            Value<double> completenessRatio = const Value.absent(),
            Value<String> reasonsJson = const Value.absent(),
            Value<String> sourceHash = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AlignmentDaysCompanion(
            id: id,
            date: date,
            overallScore: overallScore,
            routineScore: routineScore,
            selfScore: selfScore,
            completenessRatio: completenessRatio,
            reasonsJson: reasonsJson,
            sourceHash: sourceHash,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String date,
            required int overallScore,
            required int routineScore,
            Value<int?> selfScore = const Value.absent(),
            required double completenessRatio,
            required String reasonsJson,
            required String sourceHash,
            required DateTime createdAt,
            required DateTime updatedAt,
            Value<DateTime?> deletedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AlignmentDaysCompanion.insert(
            id: id,
            date: date,
            overallScore: overallScore,
            routineScore: routineScore,
            selfScore: selfScore,
            completenessRatio: completenessRatio,
            reasonsJson: reasonsJson,
            sourceHash: sourceHash,
            createdAt: createdAt,
            updatedAt: updatedAt,
            deletedAt: deletedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AlignmentDaysTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AlignmentDaysTable,
    AlignmentDay,
    $$AlignmentDaysTableFilterComposer,
    $$AlignmentDaysTableOrderingComposer,
    $$AlignmentDaysTableAnnotationComposer,
    $$AlignmentDaysTableCreateCompanionBuilder,
    $$AlignmentDaysTableUpdateCompanionBuilder,
    (
      AlignmentDay,
      BaseReferences<_$AppDatabase, $AlignmentDaysTable, AlignmentDay>
    ),
    AlignmentDay,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserProfilesTableTableManager get userProfiles =>
      $$UserProfilesTableTableManager(_db, _db.userProfiles);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$HealthProfilesTableTableManager get healthProfiles =>
      $$HealthProfilesTableTableManager(_db, _db.healthProfiles);
  $$WorkoutProgramsTableTableManager get workoutPrograms =>
      $$WorkoutProgramsTableTableManager(_db, _db.workoutPrograms);
  $$WorkoutExercisesTableTableManager get workoutExercises =>
      $$WorkoutExercisesTableTableManager(_db, _db.workoutExercises);
  $$DietTargetsTableTableManager get dietTargets =>
      $$DietTargetsTableTableManager(_db, _db.dietTargets);
  $$HydrationTargetsTableTableManager get hydrationTargets =>
      $$HydrationTargetsTableTableManager(_db, _db.hydrationTargets);
  $$SleepTargetsTableTableManager get sleepTargets =>
      $$SleepTargetsTableTableManager(_db, _db.sleepTargets);
  $$SupplementListsTableTableManager get supplementLists =>
      $$SupplementListsTableTableManager(_db, _db.supplementLists);
  $$HealthDailyLogsTableTableManager get healthDailyLogs =>
      $$HealthDailyLogsTableTableManager(_db, _db.healthDailyLogs);
  $$EducationProfilesTableTableManager get educationProfiles =>
      $$EducationProfilesTableTableManager(_db, _db.educationProfiles);
  $$CoursesTableTableManager get courses =>
      $$CoursesTableTableManager(_db, _db.courses);
  $$StudyProgramsTableTableManager get studyPrograms =>
      $$StudyProgramsTableTableManager(_db, _db.studyPrograms);
  $$StudyDailyLogsTableTableManager get studyDailyLogs =>
      $$StudyDailyLogsTableTableManager(_db, _db.studyDailyLogs);
  $$FinanceProfilesTableTableManager get financeProfiles =>
      $$FinanceProfilesTableTableManager(_db, _db.financeProfiles);
  $$AssetsTableTableManager get assets =>
      $$AssetsTableTableManager(_db, _db.assets);
  $$FinanceTransactionsTableTableManager get financeTransactions =>
      $$FinanceTransactionsTableTableManager(_db, _db.financeTransactions);
  $$PortfolioSnapshotsTableTableManager get portfolioSnapshots =>
      $$PortfolioSnapshotsTableTableManager(_db, _db.portfolioSnapshots);
  $$LifeProfilesTableTableManager get lifeProfiles =>
      $$LifeProfilesTableTableManager(_db, _db.lifeProfiles);
  $$LongTermGoalsTableTableManager get longTermGoals =>
      $$LongTermGoalsTableTableManager(_db, _db.longTermGoals);
  $$GoalProgressLogsTableTableManager get goalProgressLogs =>
      $$GoalProgressLogsTableTableManager(_db, _db.goalProgressLogs);
  $$DailyAlignmentLogsTableTableManager get dailyAlignmentLogs =>
      $$DailyAlignmentLogsTableTableManager(_db, _db.dailyAlignmentLogs);
  $$RoutinesTableTableManager get routines =>
      $$RoutinesTableTableManager(_db, _db.routines);
  $$RoutineLogsTableTableManager get routineLogs =>
      $$RoutineLogsTableTableManager(_db, _db.routineLogs);
  $$DailyEntriesTableTableManager get dailyEntries =>
      $$DailyEntriesTableTableManager(_db, _db.dailyEntries);
  $$LegacyWeeklySummariesTableTableManager get legacyWeeklySummaries =>
      $$LegacyWeeklySummariesTableTableManager(_db, _db.legacyWeeklySummaries);
  $$LegacyMonthlySummariesTableTableManager get legacyMonthlySummaries =>
      $$LegacyMonthlySummariesTableTableManager(
          _db, _db.legacyMonthlySummaries);
  $$DailyStatusTableTableManager get dailyStatus =>
      $$DailyStatusTableTableManager(_db, _db.dailyStatus);
  $$OnboardingStatesTableTableManager get onboardingStates =>
      $$OnboardingStatesTableTableManager(_db, _db.onboardingStates);
  $$TodayCardConfigsTableTableManager get todayCardConfigs =>
      $$TodayCardConfigsTableTableManager(_db, _db.todayCardConfigs);
  $$WeeklySummariesTableTableManager get weeklySummaries =>
      $$WeeklySummariesTableTableManager(_db, _db.weeklySummaries);
  $$MonthlySummariesTableTableManager get monthlySummaries =>
      $$MonthlySummariesTableTableManager(_db, _db.monthlySummaries);
  $$AlignmentDaysTableTableManager get alignmentDays =>
      $$AlignmentDaysTableTableManager(_db, _db.alignmentDays);
}
