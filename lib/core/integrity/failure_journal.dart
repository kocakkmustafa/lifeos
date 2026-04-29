import 'package:shared_preferences/shared_preferences.dart';

class FailureJournal {
  static const _keyRetryCount = 'integrity_retry_count';
  static const _keyLastFailureType = 'integrity_last_failure_type';
  static const _keyLastFailureTime = 'integrity_last_failure_time';
  static const _keyWipeState = 'integrity_wipe_state';

  static Future<void> recordFailure(String type) async {
    final prefs = await SharedPreferences.getInstance();
    final count = prefs.getInt(_keyRetryCount) ?? 0;
    await prefs.setInt(_keyRetryCount, count + 1);
    await prefs.setString(_keyLastFailureType, type);
    await prefs.setString(_keyLastFailureTime, DateTime.now().toIso8601String());
  }

  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyRetryCount);
    await prefs.remove(_keyLastFailureType);
    await prefs.remove(_keyLastFailureTime);
  }

  static Future<int> getRetryCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyRetryCount) ?? 0;
  }

  static Future<String?> getLastFailureType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLastFailureType);
  }

  static Future<void> setWipeState(String state) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyWipeState, state);
  }

  static Future<String?> getWipeState() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyWipeState);
  }
}
