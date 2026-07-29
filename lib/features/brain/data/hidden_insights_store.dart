import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';

/// Hive box holding correlation-insight keys ("metricA__metricB") the user
/// marked "wrong · hide". Persisted so a dismissed pattern STAYS dismissed
/// across sessions — the previous behavior was session-only widget state, so
/// a pattern the user rejected came back on every screen visit. On-device
/// only; nothing leaves the device.
const String hiddenInsightsBoxName = 'brain_hidden_insights';

Future<Box<dynamic>> _box() async => Hive.isBoxOpen(hiddenInsightsBoxName)
    ? Hive.box(hiddenInsightsBoxName)
    : await EncryptedBoxOpener.open(hiddenInsightsBoxName);

/// Loads all hidden insight keys. Best-effort: returns empty on failure.
Future<Set<String>> loadHiddenInsightKeys() async {
  try {
    final box = await _box();
    return box.keys.whereType<String>().toSet();
  } catch (_) {
    return <String>{};
  }
}

/// Persists one hidden insight key (idempotent). Best-effort — never throws.
Future<void> persistHiddenInsightKey(String key) async {
  try {
    final box = await _box();
    await box.put(key, true);
  } catch (_) {
    // Hiding is non-critical; the in-memory hide still applies this session.
  }
}
