import 'package:lifeos/features/health/integrations/health_platform_service.dart';

/// Manages health data permissions across platforms.
class HealthPermissionManager {
  final HealthPlatformService _service;

  HealthPermissionManager(this._service);

  /// Default data types that LifeOS wants to access.
  static const defaultTypes = [
    HealthDataType.steps,
    HealthDataType.heartRate,
    HealthDataType.heartRateVariability,
    HealthDataType.restingHeartRate,
    HealthDataType.sleepAnalysis,
    HealthDataType.sleepStages,
    HealthDataType.workout,
    HealthDataType.bloodOxygen,
    HealthDataType.weight,
    HealthDataType.bodyFat,
    HealthDataType.activeEnergyBurned,
    HealthDataType.activeMinutes,
  ];

  /// Check if health platform is available on this device.
  Future<bool> isHealthAvailable() => _service.isAvailable();

  /// Request all default permissions.
  Future<Map<HealthDataType, HealthPermissionStatus>> requestAllPermissions() {
    return _service.requestPermissions(defaultTypes);
  }

  /// Check which permissions are granted.
  Future<Map<HealthDataType, HealthPermissionStatus>> getPermissionStatus() {
    return _service.checkPermissions(defaultTypes);
  }

  /// Check if a specific data type is authorized.
  Future<bool> isAuthorized(HealthDataType type) async {
    final status = await _service.checkPermissions([type]);
    return status[type] == HealthPermissionStatus.authorized;
  }
}
