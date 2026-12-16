import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/domain/insights/smart_question.dart';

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
    return box.keys
        .whereType<String>()
        .where((k) => !k.startsWith(_smartAskedPrefix))
        .toSet();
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

/// LIFE-118c: asked/dismissed smart questions live in the same encrypted box,
/// under their own key prefix (`smartq|<kind>|<metric>` -> UTC ISO moment), so
/// no new box or export/backup registration is needed. A pattern key is
/// `a__b`, so the two never collide; [loadHiddenInsightKeys] skips the prefix.
const String _smartAskedPrefix = 'smartq|';

/// Loads the asked-question ledger of one account [scope] (key layout
/// `smartq|<scope>|<kind>|<metric>`). Best-effort: empty on failure.
Future<List<AskedQuestion>> loadSmartQuestionAsked(String scope) async {
  try {
    final box = await _box();
    final head = '$_smartAskedPrefix$scope|';
    final out = <AskedQuestion>[];
    for (final k in box.keys.whereType<String>()) {
      if (!k.startsWith(head)) continue;
      final rest = k.substring(head.length);
      final cut = rest.indexOf('|');
      if (cut < 0) continue;
      final kind = SmartQuestionKind.values
          .where((e) => e.name == rest.substring(0, cut))
          .firstOrNull;
      final at = DateTime.tryParse('${box.get(k)}');
      if (kind == null || at == null) continue;
      out.add(AskedQuestion(rest.substring(cut + 1), kind, at));
    }
    return out;
  } catch (_) {
    return const <AskedQuestion>[];
  }
}

/// Records that [q] was asked/dismissed (latest moment wins). Best-effort.
Future<void> persistSmartQuestionAsked(String scope, AskedQuestion q) async {
  try {
    final box = await _box();
    await box.put(
      '$_smartAskedPrefix$scope|${q.kind.name}|${q.metricKey}',
      q.askedAt.toUtc().toIso8601String(),
    );
  } catch (_) {
    // Non-critical; the in-session hide still applies.
  }
}
