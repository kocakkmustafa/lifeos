import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/domain/insights/smart_question.dart';

/// Hive box holding correlation-insight keys ("metricA__metricB") the user
/// marked "wrong · hide". Persisted so a dismissed pattern STAYS dismissed
/// across sessions — the previous behavior was session-only widget state, so
/// a pattern the user rejected came back on every screen visit. On-device
/// only; nothing leaves the device.
const String hiddenInsightsBoxName = OwnedRecordStores.hiddenInsightsBox;

const String _smartAskedPrefix = OwnedRecordStores.questionPrefix;

/// Loads the insight keys the current account has hidden. Best-effort:
/// returns empty on failure.
Future<Set<String>> loadHiddenInsightKeys() async {
  try {
    final view = OwnedRecordStores.hiddenInsights.view(
      ScopeService.currentScope(),
    );
    await view.open();
    return view.keys.where((k) => !k.startsWith(_smartAskedPrefix)).toSet();
  } catch (_) {
    return <String>{};
  }
}

/// Persists one hidden insight key (idempotent) for the current account.
/// Best-effort: never throws.
Future<void> persistHiddenInsightKey(String key) async {
  try {
    final view = OwnedRecordStores.hiddenInsights.view(
      ScopeService.currentScope(),
    );
    await view.open();
    await view.put(key, true);
  } catch (_) {
    // Hiding is non-critical; the in-memory hide still applies this session.
  }
}

/// LIFE-118c: asked/dismissed smart questions live in the same encrypted box,
/// under their own id prefix (`smartq|<kind>|<metric>` -> UTC ISO moment), so
/// no new box or export/backup registration is needed. A pattern key is
/// `a__b`, so the two never collide; [loadHiddenInsightKeys] skips the prefix.

/// Loads the asked-question ledger of one account [scope]; a record in the
/// layout of an earlier install counts too. Best-effort: empty on failure.
Future<List<AskedQuestion>> loadSmartQuestionAsked(String scope) async {
  try {
    final view = OwnedRecordStores.hiddenInsights.view(scope);
    await view.open();
    final out = <AskedQuestion>[];
    for (final MapEntry(key: id, value: moment) in view.records.entries) {
      if (!id.startsWith(_smartAskedPrefix)) continue;
      final rest = id.substring(_smartAskedPrefix.length);
      final cut = rest.indexOf('|');
      if (cut < 0) continue;
      final kind = SmartQuestionKind.values
          .where((e) => e.name == rest.substring(0, cut))
          .firstOrNull;
      final at = DateTime.tryParse('$moment');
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
    final view = OwnedRecordStores.hiddenInsights.view(scope);
    await view.open();
    await view.put(
      '$_smartAskedPrefix${q.kind.name}|${q.metricKey}',
      q.askedAt.toUtc().toIso8601String(),
    );
  } catch (_) {
    // Non-critical; the in-session hide still applies.
  }
}
