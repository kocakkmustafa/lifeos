import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';

/// R2 (sağlık verisi rızası, LIFE-155) kapısı SERVİS düzeyinde: izin yokken
/// sağlık platformuna (HealthKit / Health Connect) HİÇBİR çağrı gitmez; sahte
/// "yok / boş" cevap döner. `healthPlatformServiceProvider` üzerinden okuyan
/// HER yol (bağlantı kartı, rutin eşitleme, döngü takibi) bu kapıdan geçer;
/// kapıyı tek tek tüketicilere eklemek yerine buradadır.
///
/// [consented] her çağrıda güncel kaydı okur: geri çekme bir sonraki çağrıyı
/// durdurur. Gerçek platform servisi yalnız `lib/app/di`de sarılır.
class ConsentGatedHealthPlatformService implements HealthPlatformService {
  const ConsentGatedHealthPlatformService(
    this._inner, {
    required this._consented,
  });

  final HealthPlatformService _inner;
  final bool Function() _consented;

  Map<HealthDataType, HealthPermissionStatus> _closed(
    List<HealthDataType> types,
  ) => {for (final t in types) t: HealthPermissionStatus.unavailable};

  @override
  Future<bool> isAvailable() async =>
      _consented() ? _inner.isAvailable() : false;

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> requestPermissions(
    List<HealthDataType> types,
  ) async => _consented() ? _inner.requestPermissions(types) : _closed(types);

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> checkPermissions(
    List<HealthDataType> types,
  ) async => _consented() ? _inner.checkPermissions(types) : _closed(types);

  @override
  Future<List<BiometricReading>> fetchBiometrics({
    required HealthDataType type,
    required DateTime from,
    required DateTime to,
  }) async => _consented()
      ? _inner.fetchBiometrics(type: type, from: from, to: to)
      : const [];

  @override
  Future<int> fetchSteps(DateTime from, DateTime to) async =>
      _consented() ? _inner.fetchSteps(from, to) : 0;

  @override
  Future<Map<String, int>> fetchSleepStages(DateTime date) async =>
      _consented() ? _inner.fetchSleepStages(date) : const {};

  @override
  Future<List<WorkoutRecord>> fetchWorkouts(DateTime from, DateTime to) async =>
      _consented() ? _inner.fetchWorkouts(from, to) : const [];

  @override
  Future<List<DateTime>> fetchMenstruationDays(
    DateTime from,
    DateTime to,
  ) async => _consented() ? _inner.fetchMenstruationDays(from, to) : const [];

  @override
  Future<bool> requestMenstruationPermission() async =>
      _consented() ? _inner.requestMenstruationPermission() : false;
}
