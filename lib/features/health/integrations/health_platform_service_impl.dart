import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:health/health.dart' as health_pkg;
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';

// ─── Reading Models ──────────────────────────────────────────────────────────

class HeartRateReading {
  final DateTime timestamp;
  final double bpm;

  HeartRateReading({required this.timestamp, required this.bpm});

  Map<String, dynamic> toJson() => {
    'timestamp': timestamp.toIso8601String(),
    'bpm': bpm,
  };

  factory HeartRateReading.fromJson(Map<String, dynamic> json) =>
      HeartRateReading(
        timestamp: DateTime.parse(json['timestamp'] as String),
        bpm: (json['bpm'] as num).toDouble(),
      );
}

class HRVReading {
  final DateTime timestamp;
  final double sdnn;

  HRVReading({required this.timestamp, required this.sdnn});

  Map<String, dynamic> toJson() => {
    'timestamp': timestamp.toIso8601String(),
    'sdnn': sdnn,
  };

  factory HRVReading.fromJson(Map<String, dynamic> json) => HRVReading(
    timestamp: DateTime.parse(json['timestamp'] as String),
    sdnn: (json['sdnn'] as num).toDouble(),
  );
}

class SleepSummary {
  final double totalHours;
  final double deepSleepHours;
  final double remSleepHours;
  final double lightSleepHours;
  final double awakeMinutes;
  final double efficiency;

  SleepSummary({
    required this.totalHours,
    required this.deepSleepHours,
    required this.remSleepHours,
    required this.lightSleepHours,
    required this.awakeMinutes,
    required this.efficiency,
  });

  Map<String, dynamic> toJson() => {
    'totalHours': totalHours,
    'deepSleepHours': deepSleepHours,
    'remSleepHours': remSleepHours,
    'lightSleepHours': lightSleepHours,
    'awakeMinutes': awakeMinutes,
    'efficiency': efficiency,
  };

  factory SleepSummary.fromJson(Map<String, dynamic> json) => SleepSummary(
    totalHours: (json['totalHours'] as num).toDouble(),
    deepSleepHours: (json['deepSleepHours'] as num).toDouble(),
    remSleepHours: (json['remSleepHours'] as num).toDouble(),
    lightSleepHours: (json['lightSleepHours'] as num).toDouble(),
    awakeMinutes: (json['awakeMinutes'] as num).toDouble(),
    efficiency: (json['efficiency'] as num).toDouble(),
  );
}

class WorkoutReading {
  final DateTime start;
  final DateTime end;
  final String type;
  final double calories;
  final double? distance;
  final double? avgHeartRate;

  WorkoutReading({
    required this.start,
    required this.end,
    required this.type,
    required this.calories,
    this.distance,
    this.avgHeartRate,
  });

  Map<String, dynamic> toJson() => {
    'start': start.toIso8601String(),
    'end': end.toIso8601String(),
    'type': type,
    'calories': calories,
    'distance': distance,
    'avgHeartRate': avgHeartRate,
  };

  factory WorkoutReading.fromJson(Map<String, dynamic> json) => WorkoutReading(
    start: DateTime.parse(json['start'] as String),
    end: DateTime.parse(json['end'] as String),
    type: json['type'] as String,
    calories: (json['calories'] as num).toDouble(),
    distance: (json['distance'] as num?)?.toDouble(),
    avgHeartRate: (json['avgHeartRate'] as num?)?.toDouble(),
  );
}

class WeightReading {
  final DateTime timestamp;
  final double kg;

  WeightReading({required this.timestamp, required this.kg});

  Map<String, dynamic> toJson() => {
    'timestamp': timestamp.toIso8601String(),
    'kg': kg,
  };

  factory WeightReading.fromJson(Map<String, dynamic> json) => WeightReading(
    timestamp: DateTime.parse(json['timestamp'] as String),
    kg: (json['kg'] as num).toDouble(),
  );
}

class DailyHealthSync {
  final DateTime date;
  final int steps;
  final List<HeartRateReading> heartRates;
  final List<HRVReading> hrvReadings;
  final SleepSummary? sleep;
  final List<WorkoutReading> workouts;
  final double? weight;
  final double? bodyFat;
  final double? bloodOxygen;
  final double activeCalories;
  final double basalCalories;

  /// LIFE-248: toplama başlarken yakalanan hesap kapsamı; yazım buna gider.
  final String? accountScope;

  /// Ends with an erasure of local data: values collected before are dropped.
  final PrivateDataLifetime lifetime;

  DailyHealthSync({
    this.accountScope,
    PrivateDataLifetime? lifetime,
    required this.date,
    required this.steps,
    required this.heartRates,
    required this.hrvReadings,
    this.sleep,
    required this.workouts,
    this.weight,
    this.bodyFat,
    this.bloodOxygen,
    required this.activeCalories,
    required this.basalCalories,
  }) : lifetime = lifetime ?? PrivateDataLifetime();

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'steps': steps,
    'heartRates': heartRates.map((h) => h.toJson()).toList(),
    'hrvReadings': hrvReadings.map((h) => h.toJson()).toList(),
    'sleep': sleep?.toJson(),
    'workouts': workouts.map((w) => w.toJson()).toList(),
    'weight': weight,
    'bodyFat': bodyFat,
    'bloodOxygen': bloodOxygen,
    'activeCalories': activeCalories,
    'basalCalories': basalCalories,
  };

  factory DailyHealthSync.fromJson(
    Map<String, dynamic> json,
  ) => DailyHealthSync(
    date: DateTime.parse(json['date'] as String),
    steps: (json['steps'] as num).toInt(),
    heartRates:
        (json['heartRates'] as List?)
            ?.map(
              (h) => HeartRateReading.fromJson(
                Map<String, dynamic>.from(h as Map),
              ),
            )
            .toList() ??
        [],
    hrvReadings:
        (json['hrvReadings'] as List?)
            ?.map(
              (h) => HRVReading.fromJson(Map<String, dynamic>.from(h as Map)),
            )
            .toList() ??
        [],
    sleep: json['sleep'] != null
        ? SleepSummary.fromJson(Map<String, dynamic>.from(json['sleep'] as Map))
        : null,
    workouts:
        (json['workouts'] as List?)
            ?.map(
              (w) =>
                  WorkoutReading.fromJson(Map<String, dynamic>.from(w as Map)),
            )
            .toList() ??
        [],
    weight: (json['weight'] as num?)?.toDouble(),
    bodyFat: (json['bodyFat'] as num?)?.toDouble(),
    bloodOxygen: (json['bloodOxygen'] as num?)?.toDouble(),
    activeCalories: (json['activeCalories'] as num).toDouble(),
    basalCalories: (json['basalCalories'] as num).toDouble(),
  );
}

// ─── Helper: Safe HealthDataType Lookup ──────────────────────────────────────

/// Safely look up a HealthDataType by name at runtime.
/// Returns null if the constant doesn't exist in the current health package version.
health_pkg.HealthDataType? _safeHealthType(String name) {
  try {
    return health_pkg.HealthDataType.values.firstWhere((v) => v.name == name);
  } catch (_) {
    debugPrint(
      '[HealthPlatformService] HealthDataType.$name not available in this version',
    );
    return null;
  }
}

// ─── HealthPlatformServiceImpl ────────────────────────────────────────────────

/// Real implementation of HealthPlatformService using the `health` package.
/// Supports both iOS (HealthKit) and Android (Health Connect).
///
/// Designed to be resilient across health package versions — all enum lookups
/// are done safely at runtime so the app compiles even if specific data types
/// are unavailable.
class HealthPlatformServiceImpl implements HealthPlatformService {
  HealthPlatformServiceImpl({health_pkg.Health? health})
    : _health = health ?? health_pkg.Health();

  final health_pkg.Health _health;

  /// Enum presence alone is insufficient: HealthKit and Health Connect expose
  /// different subsets. Do not send unsupported types to the native plugin.
  List<health_pkg.HealthDataType> _resolveTypes(List<String> names) {
    return names
        .map(_safeHealthType)
        .whereType<health_pkg.HealthDataType>()
        .where(_health.isDataTypeAvailable)
        .toSet()
        .toList();
  }

  /// Resolve a single type with fallbacks. Returns the first match found.
  health_pkg.HealthDataType? _resolveFirst(List<String> names) {
    for (final name in names) {
      final t = _safeHealthType(name);
      if (t != null && _health.isDataTypeAvailable(t)) return t;
    }
    return null;
  }

  @override
  Future<bool> isAvailable() async {
    try {
      final available = await _health
          .getHealthDataFromTypes(
            types: const [],
            startTime: DateTime.now(),
            endTime: DateTime.now(),
          )
          .then((_) => true);
      debugPrint('[HealthPlatformService] Health data available: $available');
      return available;
    } catch (e) {
      debugPrint('[HealthPlatformService] isAvailable error: $e');
      return false;
    }
  }

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> requestPermissions(
    List<HealthDataType> types,
  ) async {
    final result = <HealthDataType, HealthPermissionStatus>{
      for (final type in types)
        type: _mapSingleType(type) == null
            ? HealthPermissionStatus.unavailable
            : HealthPermissionStatus.denied,
    };
    final nativeTypes = _mapToHealthDataTypes(types);
    if (nativeTypes.isEmpty) return result;
    final readAccess = List.filled(
      nativeTypes.length,
      health_pkg.HealthDataAccess.READ,
    );

    try {
      // The native plugin may not answer a redundant authorization request.
      // A READ check is non-mutating; iOS returns null, never a false grant.
      final alreadyGranted = await _health.hasPermissions(
        nativeTypes,
        permissions: readAccess,
      );
      if (alreadyGranted == true) return await checkPermissions(types);
      final requested = await _health.requestAuthorization(
        nativeTypes,
        permissions: readAccess,
      );
      if (!requested) return result;

      // Android returns true for any partial grant; iOS returns true when the
      // prompt completed, not when READ access was granted. Neither is an
      // all-types authorization receipt.
      return await checkPermissions(types);
    } catch (e) {
      debugPrint('[HealthPlatformService] requestPermissions error: $e');
      return result;
    }
  }

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> checkPermissions(
    List<HealthDataType> types,
  ) async {
    try {
      final result = <HealthDataType, HealthPermissionStatus>{};

      for (final type in types) {
        final healthType = _mapSingleType(type);
        if (healthType == null) {
          result[type] = HealthPermissionStatus.unavailable;
          continue;
        }

        // In health v13+, hasPermissions is the primary permission check
        try {
          final hasPermission = await _health.hasPermissions(
            [healthType],
            permissions: const [health_pkg.HealthDataAccess.READ],
          );
          if (hasPermission == true) {
            result[type] = HealthPermissionStatus.authorized;
          } else if (hasPermission == null &&
              _health.platformType ==
                  health_pkg.HealthPlatformType.appleHealth) {
            result[type] = HealthPermissionStatus.notDetermined;
          } else {
            result[type] = HealthPermissionStatus.denied;
          }
        } catch (_) {
          result[type] = HealthPermissionStatus.unavailable;
        }
      }

      return result;
    } catch (e) {
      debugPrint('[HealthPlatformService] checkPermissions error: $e');
      return {for (final t in types) t: HealthPermissionStatus.unavailable};
    }
  }

  @override
  Future<List<BiometricReading>> fetchBiometrics({
    required HealthDataType type,
    required DateTime from,
    required DateTime to,
  }) async {
    try {
      final healthType = _mapSingleType(type);
      if (healthType == null) return [];

      final readings = await _health.getHealthDataFromTypes(
        types: [healthType],
        startTime: from,
        endTime: to,
      );

      return readings
          .map(
            (r) => BiometricReading(
              timestamp: r.dateFrom,
              metricKey: type.toString(),
              value: _extractNumericValue(r),
              unit: r.unit.toString(),
            ),
          )
          .toList();
    } catch (e) {
      debugPrint('[HealthPlatformService] fetchBiometrics error: $e');
      return [];
    }
  }

  @override
  Future<int> fetchSteps(DateTime from, DateTime to) async {
    try {
      final stepsType = _resolveFirst(['STEPS']);
      if (stepsType == null) return 0;

      final readings = await _health.getHealthDataFromTypes(
        types: [stepsType],
        startTime: from,
        endTime: to,
      );

      int totalSteps = 0;
      for (final reading in readings) {
        totalSteps += _extractNumericValue(reading).toInt();
      }

      debugPrint('[HealthPlatformService] Steps: $totalSteps');
      return totalSteps;
    } catch (e) {
      debugPrint('[HealthPlatformService] fetchSteps error: $e');
      return 0;
    }
  }

  @override
  Future<Map<String, int>> fetchSleepStages(DateTime date) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      // Try multiple possible sleep type names across health package versions
      final sleepTypes = _resolveTypes([
        'SLEEP_SESSION',
        'SLEEP_ASLEEP',
        'SLEEP_IN_BED',
        'SLEEP_AWAKE',
        'SLEEP_DEEP',
        'SLEEP_LIGHT',
        'SLEEP_REM',
        'SLEEP_AWAKE_IN_BED',
      ]);

      if (sleepTypes.isEmpty) return {};

      final result = <String, int>{};

      for (final type in sleepTypes) {
        try {
          final readings = await _health.getHealthDataFromTypes(
            types: [type],
            startTime: startOfDay,
            endTime: endOfDay,
          );

          int totalMinutes = 0;
          for (final reading in readings) {
            final duration = reading.dateTo
                .difference(reading.dateFrom)
                .inMinutes;
            totalMinutes += duration;
          }

          result[type.name] = totalMinutes;
        } catch (e) {
          debugPrint(
            '[HealthPlatformService] Error fetching sleep type $type: $e',
          );
        }
      }

      return result;
    } catch (e) {
      debugPrint('[HealthPlatformService] fetchSleepStages error: $e');
      return {};
    }
  }

  @override
  Future<List<WorkoutRecord>> fetchWorkouts(DateTime from, DateTime to) async {
    try {
      final workoutType = _resolveFirst(['WORKOUT', 'EXERCISE_SESSION']);
      if (workoutType == null) return [];

      final readings = await _health.getHealthDataFromTypes(
        types: [workoutType],
        startTime: from,
        endTime: to,
      );

      return readings
          .map(
            (r) => WorkoutRecord(
              date: r.dateFrom,
              type: WorkoutType.other,
              durationMinutes: r.dateTo.difference(r.dateFrom).inMinutes,
              caloriesBurned: _extractNumericValue(r).toInt(),
            ),
          )
          .toList();
    } catch (e) {
      debugPrint('[HealthPlatformService] fetchWorkouts error: $e');
      return [];
    }
  }

  /// Fetch heart rate readings for a date range.
  Future<List<HeartRateReading>> fetchHeartRate(
    DateTime from,
    DateTime to,
  ) async {
    try {
      final hrType = _resolveFirst(['HEART_RATE']);
      if (hrType == null) return [];

      final readings = await _health.getHealthDataFromTypes(
        types: [hrType],
        startTime: from,
        endTime: to,
      );

      return readings
          .map(
            (r) => HeartRateReading(
              timestamp: r.dateFrom,
              bpm: _extractNumericValue(r),
            ),
          )
          .toList();
    } catch (e) {
      debugPrint('[HealthPlatformService] fetchHeartRate error: $e');
      return [];
    }
  }

  /// Fetch legacy SDNN readings only. RMSSD must not be stored under the SDNN
  /// field: these are distinct measurements, even though both use milliseconds.
  Future<List<HRVReading>> fetchHRV(DateTime from, DateTime to) async {
    try {
      final hrvType = _resolveFirst(['HEART_RATE_VARIABILITY_SDNN']);
      if (hrvType == null) return [];

      final readings = await _health.getHealthDataFromTypes(
        types: [hrvType],
        startTime: from,
        endTime: to,
      );

      return readings
          .map(
            (r) => HRVReading(
              timestamp: r.dateFrom,
              sdnn: _extractNumericValue(r),
            ),
          )
          .toList();
    } catch (e) {
      debugPrint('[HealthPlatformService] fetchHRV error: $e');
      return [];
    }
  }

  /// Fetch sleep data for a specific date.
  Future<SleepSummary?> fetchSleepData(DateTime from, DateTime to) async {
    try {
      final sleepTypes = _resolveTypes([
        'SLEEP_SESSION',
        'SLEEP_ASLEEP',
        'SLEEP_IN_BED',
        'SLEEP_AWAKE',
        'SLEEP_DEEP',
        'SLEEP_LIGHT',
        'SLEEP_REM',
      ]);

      if (sleepTypes.isEmpty) return null;

      final sleepReadings = await _health.getHealthDataFromTypes(
        types: sleepTypes,
        startTime: from,
        endTime: to,
      );

      if (sleepReadings.isEmpty) return null;

      double totalMinutes = 0;
      double awakeMinutes = 0;

      for (final reading in sleepReadings) {
        final duration = reading.dateTo
            .difference(reading.dateFrom)
            .inMinutes
            .toDouble();
        final typeName = reading.type.name.toUpperCase();

        if (typeName.contains('AWAKE')) {
          awakeMinutes += duration;
        } else {
          totalMinutes += duration;
        }
      }

      if (totalMinutes == 0) return null;

      final totalHours = totalMinutes / 60.0;
      final efficiency = totalHours > 0
          ? (totalHours / (totalHours + awakeMinutes / 60.0)) * 100
          : 0.0;

      return SleepSummary(
        totalHours: totalHours,
        deepSleepHours: totalHours * 0.2, // Approximate distribution
        remSleepHours: totalHours * 0.25,
        lightSleepHours: totalHours * 0.55,
        awakeMinutes: awakeMinutes,
        efficiency: efficiency,
      );
    } catch (e) {
      debugPrint('[HealthPlatformService] fetchSleepData error: $e');
      return null;
    }
  }

  /// Fetch workout sessions with detail.
  Future<List<WorkoutReading>> fetchWorkoutsSessions(
    DateTime from,
    DateTime to,
  ) async {
    try {
      final workoutType = _resolveFirst(['WORKOUT', 'EXERCISE_SESSION']);
      if (workoutType == null) return [];

      final workoutReadings = await _health.getHealthDataFromTypes(
        types: [workoutType],
        startTime: from,
        endTime: to,
      );

      return workoutReadings
          .map(
            (r) => WorkoutReading(
              start: r.dateFrom,
              end: r.dateTo,
              type: r.type.name,
              calories: _extractNumericValue(r),
            ),
          )
          .toList();
    } catch (e) {
      debugPrint('[HealthPlatformService] fetchWorkoutsSessions error: $e');
      return [];
    }
  }

  /// Menstruation-flow log günlerini getirir (K18(a)). Genel [requestPermissions]
  /// akışına DAHİL değildir — çağırmadan önce [requestMenstruationPermission]
  /// ile ayrı, açık kullanıcı izni alınmış olmalı.
  @override
  Future<List<DateTime>> fetchMenstruationDays(
    DateTime from,
    DateTime to,
  ) async {
    try {
      final menstruationType = _resolveFirst(['MENSTRUATION_FLOW']);
      if (menstruationType == null) return [];

      final readings = await _health.getHealthDataFromTypes(
        types: [menstruationType],
        startTime: from,
        endTime: to,
      );

      // Saat bileşenini at, tekilleştir, artan sırala.
      final days = <DateTime>{
        for (final r in readings)
          DateTime(r.dateFrom.year, r.dateFrom.month, r.dateFrom.day),
      }.toList()..sort();

      return days;
    } catch (e) {
      debugPrint('[HealthPlatformService] fetchMenstruationDays error: $e');
      return [];
    }
  }

  /// Menstruation-flow verisine salt-okunur erişim ister — genel sağlık
  /// bağlantısından ayrı, yalnız döngü senkronu başlatıldığında çağrılır.
  @override
  Future<bool> requestMenstruationPermission() async {
    try {
      final menstruationType = _resolveFirst(['MENSTRUATION_FLOW']);
      if (menstruationType == null) return false;

      return await _health.requestAuthorization(
        [menstruationType],
        permissions: const [health_pkg.HealthDataAccess.READ],
      );
    } catch (e) {
      debugPrint(
        '[HealthPlatformService] requestMenstruationPermission error: $e',
      );
      return false;
    }
  }

  /// Fetch weight data.
  Future<List<WeightReading>> fetchWeight(DateTime from, DateTime to) async {
    try {
      final weightType = _resolveFirst(['WEIGHT']);
      if (weightType == null) return [];

      final readings = await _health.getHealthDataFromTypes(
        types: [weightType],
        startTime: from,
        endTime: to,
      );

      return readings
          .map(
            (r) => WeightReading(
              timestamp: r.dateFrom,
              kg: _extractNumericValue(r),
            ),
          )
          .toList();
    } catch (e) {
      debugPrint('[HealthPlatformService] fetchWeight error: $e');
      return [];
    }
  }

  /// Fetch blood oxygen readings.
  Future<List<double>> fetchBloodOxygen(DateTime from, DateTime to) async {
    try {
      final boType = _resolveFirst(['BLOOD_OXYGEN']);
      if (boType == null) return [];

      final readings = await _health.getHealthDataFromTypes(
        types: [boType],
        startTime: from,
        endTime: to,
      );

      return readings.map((r) => _extractNumericValue(r)).toList();
    } catch (e) {
      debugPrint('[HealthPlatformService] fetchBloodOxygen error: $e');
      return [];
    }
  }

  /// Fetch all daily health data and aggregate it.
  Future<DailyHealthSync> fetchAllDailyData(DateTime date) async {
    final accountScope = ScopeService.currentScope();
    final lifetime = PrivateDataLifetime();
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final steps = await fetchSteps(startOfDay, endOfDay);
    final heartRates = await fetchHeartRate(startOfDay, endOfDay);
    final hrvReadings = await fetchHRV(startOfDay, endOfDay);
    final sleepSummary = await fetchSleepData(startOfDay, endOfDay);
    final workouts = await fetchWorkoutsSessions(startOfDay, endOfDay);
    final weights = await fetchWeight(startOfDay, endOfDay);
    final bloodOxygens = await fetchBloodOxygen(startOfDay, endOfDay);

    double activeCalories = 0;
    for (final workout in workouts) {
      activeCalories += workout.calories;
    }

    return DailyHealthSync(
      accountScope: accountScope,
      lifetime: lifetime,
      date: date,
      steps: steps,
      heartRates: heartRates,
      hrvReadings: hrvReadings,
      sleep: sleepSummary,
      workouts: workouts,
      weight: weights.isNotEmpty ? weights.last.kg : null,
      bodyFat: null,
      bloodOxygen: bloodOxygens.isNotEmpty ? bloodOxygens.last : null,
      activeCalories: activeCalories,
      basalCalories: 0,
    );
  }

  /// Persist daily health sync data to Hive.
  Future<void> syncToHive(DailyHealthSync data) async {
    // LIFE-248: kapsam yakalanmadıysa yazılmaz; yoksa o anki (yeni) hesaba
    // yazılırdı.
    final accountScope = data.accountScope;
    if (accountScope == null) return;
    try {
      final dateKey = data.date.toIso8601String().split('T')[0];
      final jsonData = data.toJson();

      await data.lifetime.run(() async {
        await HiveService.writeHealthEntry(
          dateKey,
          jsonData,
          scope: accountScope,
        );

        if (ScopeService.currentScope() != accountScope) return;
        await PersonalMetaBox.write({
          'lastHealthSyncTime': DateTime.now().toIso8601String(),
        }, scope: accountScope);
      });

      debugPrint('[HealthPlatformService] Synced to Hive for $dateKey');
    } catch (e) {
      debugPrint('[HealthPlatformService] syncToHive error: $e');
    }
  }

  // ─── Private Helpers ─────────────────────────────────────────────────────

  /// Extract a numeric value from a HealthDataPoint safely.
  double _extractNumericValue(health_pkg.HealthDataPoint point) {
    try {
      final value = point.value;
      if (value is health_pkg.NumericHealthValue) {
        return value.numericValue.toDouble();
      }
      return 0.0;
    } catch (_) {
      return 0.0;
    }
  }

  /// Map internal HealthDataType list to health package types.
  List<health_pkg.HealthDataType> _mapToHealthDataTypes(
    List<HealthDataType> types,
  ) {
    return types
        .map((t) => _mapSingleType(t))
        .whereType<health_pkg.HealthDataType>()
        .toSet()
        .toList();
  }

  /// Map a single internal HealthDataType to health package type.
  health_pkg.HealthDataType? _mapSingleType(HealthDataType type) {
    switch (type) {
      case HealthDataType.steps:
        return _resolveFirst(['STEPS']);
      case HealthDataType.heartRate:
        return _resolveFirst(['HEART_RATE']);
      case HealthDataType.heartRateVariability:
        return _resolveFirst([
          'HEART_RATE_VARIABILITY_SDNN',
          'HEART_RATE_VARIABILITY_RMSSD',
        ]);
      case HealthDataType.restingHeartRate:
        return _resolveFirst(['RESTING_HEART_RATE']);
      case HealthDataType.sleepAnalysis:
        return _resolveFirst(['SLEEP_SESSION', 'SLEEP_IN_BED']);
      case HealthDataType.sleepStages:
        return _resolveFirst(['SLEEP_SESSION', 'SLEEP_ASLEEP']);
      case HealthDataType.workout:
        return _resolveFirst(['WORKOUT', 'EXERCISE_SESSION']);
      case HealthDataType.bloodOxygen:
        return _resolveFirst(['BLOOD_OXYGEN']);
      case HealthDataType.weight:
        return _resolveFirst(['WEIGHT']);
      case HealthDataType.bodyFat:
        return _resolveFirst(['BODY_FAT_PERCENTAGE']);
      case HealthDataType.activeEnergyBurned:
        return _resolveFirst(['ACTIVE_ENERGY_BURNED']);
      case HealthDataType.activeMinutes:
        return _resolveFirst(['ACTIVE_ENERGY_BURNED']);
      case HealthDataType.bloodPressureSystolic:
        return _resolveFirst(['BLOOD_PRESSURE_SYSTOLIC']);
      case HealthDataType.bloodPressureDiastolic:
        return _resolveFirst(['BLOOD_PRESSURE_DIASTOLIC']);
    }
  }
}
