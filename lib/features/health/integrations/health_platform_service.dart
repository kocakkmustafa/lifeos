import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';

/// Supported health data types for platform integration.
enum HealthDataType {
  steps,
  heartRate,
  heartRateVariability,
  restingHeartRate,
  sleepAnalysis,
  sleepStages,
  workout,
  bloodOxygen,
  weight,
  bodyFat,
  activeEnergyBurned,
  activeMinutes,
  bloodPressureSystolic,
  bloodPressureDiastolic,
}

/// Permission status for health data access.
enum HealthPermissionStatus { authorized, denied, notDetermined, unavailable }

/// Abstract bridge for Apple HealthKit and Google Health Connect.
/// Implementation requires the `health` package.
abstract class HealthPlatformService {
  /// Check if the platform health service is available.
  Future<bool> isAvailable();

  /// Request permission for specified data types.
  Future<Map<HealthDataType, HealthPermissionStatus>> requestPermissions(
    List<HealthDataType> types,
  );

  /// Check current permission status.
  Future<Map<HealthDataType, HealthPermissionStatus>> checkPermissions(
    List<HealthDataType> types,
  );

  /// Fetch biometric readings for a given metric and date range.
  Future<List<BiometricReading>> fetchBiometrics({
    required HealthDataType type,
    required DateTime from,
    required DateTime to,
  });

  /// Fetch step count for a date range.
  Future<int> fetchSteps(DateTime from, DateTime to);

  /// Fetch sleep stages for last night.
  Future<Map<String, int>> fetchSleepStages(DateTime date);

  /// Fetch workout sessions from the platform.
  Future<List<WorkoutRecord>> fetchWorkouts(DateTime from, DateTime to);

  /// Menstruation-flow log günlerini (gün başına, akış şiddeti olmadan) verilen
  /// aralıkta getirir. Çağırmadan önce [requestMenstruationPermission] ile
  /// izin alınmış olmalı — bu tür genel [requestPermissions] akışının PARÇASI
  /// DEĞİLDİR (K18(a)/R18: hassas veri, yalnız kullanıcı döngü-senkronunu
  /// açıkça başlattığında istenir).
  Future<List<DateTime>> fetchMenstruationDays(DateTime from, DateTime to);

  /// Menstruation-flow verisine salt-okunur erişim izni ister. Genel sağlık
  /// bağlantısından AYRI tutulur — yalnız kullanıcı döngü senkronunu açıkça
  /// başlattığında çağrılmalı (bkz. [fetchMenstruationDays]).
  Future<bool> requestMenstruationPermission();
}

/// Stub implementation when no health package is available.
/// Replace with real implementation when `health` package is added.
class HealthPlatformServiceStub implements HealthPlatformService {
  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> requestPermissions(
    List<HealthDataType> types,
  ) async {
    return {for (final t in types) t: HealthPermissionStatus.unavailable};
  }

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> checkPermissions(
    List<HealthDataType> types,
  ) async {
    return {for (final t in types) t: HealthPermissionStatus.unavailable};
  }

  @override
  Future<List<BiometricReading>> fetchBiometrics({
    required HealthDataType type,
    required DateTime from,
    required DateTime to,
  }) async =>
      [];

  @override
  Future<int> fetchSteps(DateTime from, DateTime to) async => 0;

  @override
  Future<Map<String, int>> fetchSleepStages(DateTime date) async => {};

  @override
  Future<List<WorkoutRecord>> fetchWorkouts(DateTime from, DateTime to) async =>
      [];

  @override
  Future<List<DateTime>> fetchMenstruationDays(
    DateTime from,
    DateTime to,
  ) async =>
      [];

  @override
  Future<bool> requestMenstruationPermission() async => false;
}
