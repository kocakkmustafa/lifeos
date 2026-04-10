/// Screen time data service.
/// Actual platform integration requires MANUAL setup (V2-026).
/// This provides a stub interface for the correlation module.
class ScreenTimeService {
  ScreenTimeService._();
  static final instance = ScreenTimeService._();

  bool _available = false;

  bool get isAvailable => _available;

  /// Initialize platform-specific screen time APIs.
  /// Returns false if not available or permission denied.
  Future<bool> init() async {
    // Platform integration happens in V2-026 MANUAL task.
    // Stub returns false until manually configured.
    _available = false;
    return _available;
  }

  /// Returns today's screen time in minutes, or null if unavailable.
  Future<int?> getTodayScreenTimeMinutes() async {
    if (!_available) return null;
    return null;
  }

  /// Returns today's social media time in minutes, or null.
  Future<int?> getTodaySocialMediaMinutes() async {
    if (!_available) return null;
    return null;
  }
}
