// L2-045: start of the copy of the old store into the protected area
// (`requests/L2-045.md` section 3). Switched off by default: with the switch
// off nothing is read and no row is written, the app behaves as before.
import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `LIFEOS_LEGACY_COPY` (tool/policy/build_settings.json): off in the store
/// build until L2-047 has proved the double read.
const bool kLegacyCopyEnabled = bool.fromEnvironment('LIFEOS_LEGACY_COPY');

/// Runs the copy once when [enabled]; null when switched off. Never throws:
/// a failed run leaves its cursor and is continued at the next start.
Future<LegacyCopyResult?> startLegacyCopyRuntime(
  AppDatabase db, {
  bool enabled = kLegacyCopyEnabled,
  List<LegacyCopySource>? sources,
}) async {
  if (!enabled) return null;
  try {
    legacyAdapterFor = _registeredAdapter;
    return await LegacyCopier(
      db,
      moneyOf: legacyCopyMoney,
    ).run(sources ?? await legacyCopySources(db));
  } catch (e) {
    if (kDebugMode) debugPrint('[LegacyCopy] stopped, continues later: $e');
    return null;
  }
}

/// Money of the money sources the reconcile sums.
final Map<String, LegacyMoneyOf> legacyCopyMoney = {
  // The table names no currency: one sum under ''.
  'drift/finance_transactions': (v) {
    final amount = v is Map ? v['amount'] : null;
    return amount is num ? {'': amount} : const {};
  },
};

/// Every old store this build can read: the open Hive boxes the map names,
/// every table of the main database, and the preferences. Not here (named
/// in the receipt): secure storage (no way to list keys without reading
/// values), brain cells (L2-046), capture sources (L2-040).
Future<List<LegacyCopySource>> legacyCopySources(AppDatabase db) async {
  final out = <LegacyCopySource>[];
  final boxes = {
    for (final e in kLegacyKindMap)
      if (e.store == LegacyStore.box && !e.name.contains('#')) e.name,
  }.toList()..sort();
  for (final name in boxes) {
    if (Hive.isBoxOpen(name)) out.add(HiveBoxCopySource(Hive.box(name)));
  }
  for (final t in db.allTables) {
    final entry = legacyDriftEntry(t.actualTableName);
    if (entry == null || entry.outcome == LegacyOutcome.exempt) continue;
    out.add(DriftTableCopySource(db, t.actualTableName, entry));
  }
  final prefs = await SharedPreferences.getInstance();
  out.add(
    SettingsCopySource(
      LegacySettingsArea.preferences,
      'preferences',
      () async => prefs.getKeys().toList(),
      (k) async => prefs.get(k),
    ),
  );
  return out;
}

TypeAdapter<dynamic>? _registeredAdapter(Object value) {
  try {
    // ignore: avoid_dynamic_calls
    final resolved = (Hive as dynamic).findAdapterForValue(value);
    // ignore: avoid_dynamic_calls
    return resolved?.adapter as TypeAdapter<dynamic>?;
  } catch (_) {
    return null;
  }
}
