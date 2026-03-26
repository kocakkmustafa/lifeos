import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:lifeos/core/storage/hive_service.dart';

/// Health Connect (Android) / HealthKit (iOS) integration service.
/// Provides automatic import of steps, heart rate, sleep, and activity data.
class HealthConnectService {
  bool _isAvailable = false;
  bool _hasPermissions = false;

  bool get isAvailable => _isAvailable;
  bool get hasPermissions => _hasPermissions;

  /// Check if health platform is available on this device.
  Future<bool> checkAvailability() async {
    if (kIsWeb) {
      _isAvailable = false;
      return false;
    }

    // Health Connect is Android 14+, HealthKit is iOS only
    _isAvailable = Platform.isAndroid || Platform.isIOS;
    return _isAvailable;
  }

  /// Request permissions from the health platform.
  Future<bool> requestPermissions() async {
    if (!_isAvailable) return false;

    // Permission request would go through platform channel
    // For now, check stored permission state
    final meta = HiveService.readAppMeta() ?? {};
    _hasPermissions = meta['healthConnectPermitted'] as bool? ?? false;
    return _hasPermissions;
  }

  /// Sync health data from the platform for a given date range.
  Future<HealthPlatformData?> syncData({
    required DateTime start,
    required DateTime end,
  }) async {
    if (!_isAvailable || !_hasPermissions) return null;

    try {
      // Platform-specific data fetching would happen here
      // Using method channels or health package
      debugPrint('[HealthConnect] Syncing ${start.toIso8601String()} to ${end.toIso8601String()}');

      // Return null until real platform integration is wired
      return null;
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
    if (Platform.isAndroid) {
      return [
        HealthDataType.steps,
        HealthDataType.heartRate,
        HealthDataType.sleep,
        HealthDataType.activeCalories,
        HealthDataType.distance,
        HealthDataType.weight,
      ];
    } else if (Platform.isIOS) {
      return [
        HealthDataType.steps,
        HealthDataType.heartRate,
        HealthDataType.sleep,
        HealthDataType.activeCalories,
        HealthDataType.distance,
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

enum HealthDataType {
  steps,
  heartRate,
  sleep,
  activeCalories,
  distance,
  weight,
}
