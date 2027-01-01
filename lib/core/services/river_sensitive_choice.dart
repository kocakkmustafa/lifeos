import 'package:shared_preferences/shared_preferences.dart';

/// Whether the Day River may show sensitive records, one answer per account
/// (and one for a guest). Off while nothing is stored.
abstract final class RiverSensitiveChoice {
  static String key(String scope) => 'nehir.sensitive::$scope';

  static bool read(SharedPreferences prefs, String scope) {
    final name = key(scope);
    return prefs.getBool(name) ?? false;
  }

  /// Whether the answer was stored.
  static Future<bool> write(String scope, bool on) async {
    final name = key(scope);
    final prefs = await SharedPreferences.getInstance();
    return prefs.setBool(name, on);
  }

  /// Removes the answer of [scope] and no other one.
  static Future<void> forget(String scope) async {
    final name = key(scope);
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.remove(name)) {
      throw StateError('Day River choice erasure was not confirmed');
    }
  }
}
