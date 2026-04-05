import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_platform_service_impl.dart';

/// Health Connect (Android) / HealthKit (iOS) integration service.
/// Provides automatic import of steps, heart rate, sleep, and activity data.
class HealthConnectService {
  late final HealthPlatformServiceImpl _healthService;
  bool _isAvailable = false;
  bool _hasPermissions = false;

  HealthConnectService() {
    _healthService = HealthPlatformServiceImpl();
  }

  bool get isAvailable => _isAvailable;
  bool get hasPermissions => _hasPermissions;

  /// Check if health platform is available on this device.
  Future<bool> checkAvailability() async {
    if (kIsWeb) {
      _isAvailable = false;
      return false;
    }

    // Check via health package
    _isAvailable = await _healthService.isAvailable();
    debugPrint('[HealthConnect] Availability: $_isAvailable');
    return _isAvailable;
  }

  /// Request permissions from the health platform.
  Future<bool> requestPermissions() async {
    if (!_isAvailable) return false;

    try {
      final permissions = await _healthService.requestPermissions([
        HealthDataType.steps,
        HealthDataType.heartRate,
        HealthDataType.sleepAnalysis,
        HealthDataType.activeEnergyBurned,
        HealthDataType.weight,
      ]);

      _hasPermissions = permissions.values.isNotEmpty;

      if (_hasPermissions) {
        final meta = HiveService.readAppMeta() ?? {};
        await HiveService.writeAppMeta({
          ...meta,
          'healthConnectPermitted': true,
        });
      }

      debugPrint('[HealthConnect] Permissions granted: $_hasPermissions');
      return _hasPermissions;
    } catch (e) {
      debugPrint('[HealthConnect] Permission request error: $e');
      return false;
    }
  }

  /// Sync health data from the platform for a given date range.
  Future<HealthPlatformData?> syncData({
    required DateTime start,
    required DateTime end,
  }) async {
    if (!_isAvailable || !_hasPermissions) return null;

    try {
      debugPrint('[HealthConnect] Syncing ${start.toIso8601String()} to ${end.toIso8601String()}');

      // Fetch aggregated data from health platform
      final startOfDay = DateTime(start.year, start.month, start.day);
      final endOfDay = DateTime(end.year, end.month, end.day).add(const Duration(days: 1));

      final steps = await _healthService.fetchSteps(startOfDay, endOfDay);
      final weights = await _healthService.fetchWeight(startOfDay, endOfDay);
      final heartRates = await _healthService.fetchHeartRate(startOfDay, endOfDay);
      final sleepData = await _healthService.fetchSleepData(startOfDay, endOfDay);
      final workouts = await _healthService.fetchWorkoutsSessions(startOfDay, endOfDay);

      // Aggregate heart rate (average)
      double? avgHeartRate;
      if (heartRates.isNotEmpty) {
        final sum = heartRates.fold<double>(0, (a, b) => a + b.bpm);
        avgHeartRate = sum / heartRates.length;
      }

      // Get latest weight
      double? weight;
      if (weights.isNotEmpty) {
        weight = weights.last.kg;
      }

      // Calculate active calories
      int activeCalories = 0;
      for (final workout in workouts) {
        activeCalories += workout.calories.toInt();
      }

      return HealthPlatformData(
        date: DateTime.now(),
        steps: steps,
        heartRateAvg: avgHeartRate,
        sleepHours: sleepData?.totalHours,
        activeCalories: activeCalories,
        weight: weight,
      );
    } catch (e) {
      debugPrint('[HealthConnect] Sync error: $e');
      return null;
    }
  }

  /// Import synced data into LifeOS Hive storage.
  Future<void> importToHive(HealthPlatformData data) async {
    final dateKey = data.date.toIso8601String().split('T')[0];
    final existing = HiveService.readHealthEntry(dateKey) ?? {};

    // Merge platform data with existing entries (platform takes priority for auto-tracked metrics)
    final merged = {
      ...existing,
      'dateKey': dateKey,
      if (data.steps != null) 'steps': data.steps,
      if (data.heartRateAvg != null) 'heartRateAvg': data.heartRateAvg,
      if (data.sleepHours != null) 'sleepHours': data.sleepHours,
      if (data.activeCalories != null) 'activeCalories': data.activeCalories,
      if (data.distanceKm != null) 'distanceKm': data.distanceKm,
      'lastHealthSync': DateTime.now().toIso8601String(),
    };

    await HiveService.writeHealthEntry(dateKey, merged);
  }

  /// Get the last sync timestamp.
  DateTime? get lastSyncTime {
    final meta = HiveService.readAppMeta() ?? {};
    final ts = meta['lastHealthSyncTime'] as String?;
    return ts != null ? DateTime.tryParse(ts) : null;
  }

  /// Enable/disable auto-sync.
  Future<void> setAutoSync(bool enabled) async {
    final meta = HiveService.readAppMeta() ?? {};
    await HiveService.writeAppMeta({
      ...meta,
      'healthAutoSync': enabled,
    });
  }

  bool get isAutoSyncEnabled {
    final meta = HiveService.readAppMeta() ?? {};
    return meta['healthAutoSync'] as bool? ?? false;
  }

  /// Supported data types for each platform.
  List<HealthDataType> get supportedTypes {
    if (Platform.isAndroid || Platform.isIOS) {
      return [
        HealthDataType.steps,
        HealthDataType.heartRate,
        HealthDataType.sleepAnalysis,
        HealthDataType.activeEnergyBurned,
        HealthDataType.weight,
      ];
    }
    return [];
  }
}

class HealthPlatformData {
  final DateTime date;
  final int? steps;
  final double? heartRateAvg;
  final double? sleepHours;
  final int? activeCalories;
  final double? distanceKm;
  final double? weight;

  const HealthPlatformData({
    required this.date,
    this.steps,
    this.heartRateAvg,
    this.sleepHours,
    this.activeCalories,
    this.distanceKm,
    this.weight,
  });
}

// Uses HealthDataType from health_platform_service.dart
