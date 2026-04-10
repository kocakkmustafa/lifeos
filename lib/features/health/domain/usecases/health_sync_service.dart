/// Health platform sync service (Apple Health / Google Fit).
/// Actual platform integration requires MANUAL setup (V2-029).
/// This provides a stub interface.
class HealthSyncService {
  HealthSyncService._();
  static final instance = HealthSyncService._();

  bool _available = false;

  bool get isAvailable => _available;

  Future<bool> init() async {
    // Requires health package + platform permissions (MANUAL V2-029)
    _available = false;
    return _available;
  }

  /// Import step count for a date range. Returns null if unavailable.
  Future<int?> getSteps(DateTime start, DateTime end) async {
    if (!_available) return null;
    return null;
  }

  /// Import heart rate data.
  Future<List<(DateTime, int)>?> getHeartRate(
      DateTime start, DateTime end) async {
    if (!_available) return null;
    return null;
  }

  /// Import sleep data from platform.
  Future<(DateTime, DateTime)?> getSleep(DateTime date) async {
    if (!_available) return null;
    return null;
  }
}
