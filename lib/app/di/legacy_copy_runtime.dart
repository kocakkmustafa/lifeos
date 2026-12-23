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
import 'package:lifeos/features/today/domain/models/daily_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `LIFEOS_LEGACY_COPY` (tool/policy/build_settings.json): off in the store
/// build until L2-047 has proved the double read.
const bool kLegacyCopyEnabled = bool.fromEnvironment('LIFEOS_LEGACY_COPY');

/// Runs the copy once when [enabled]; null when switched off or when an
/// equal run ended less than a day ago. Never throws: a failed run leaves its
/// cursor and is continued at the next start.
Future<LegacyCopyResult?> startLegacyCopyRuntime(
  AppDatabase db, {
  bool enabled = kLegacyCopyEnabled,
  List<LegacyCopySource>? sources,
}) async {
  if (!enabled) return null;
  try {
    legacyAdapterFor = _registeredAdapter;
    final copier = LegacyCopier(db, moneyOf: legacyCopyMoney);
    // An equal run of the last day is not repeated at every start.
    if (await copier.recentEqualRun(const Duration(hours: 24))) return null;
    return await copier.run(sources ?? await legacyCopySources(db));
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

/// Every old store this build can read: the open Hive boxes the map names
/// (a named box on disk that is not open is reported, never skipped),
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
    if (Hive.isBoxOpen(name)) {
      out.add(HiveBoxCopySource(_boxOfAnyType(name)));
    } else if (await Hive.boxExists(name) ||
        // A half-done encryption move may leave the data in the twin only.
        await Hive.boxExists('${name}__enc')) {
      out.add(
        LegacyUnreadableSource(
          'hive',
          name,
          'box on disk, not open at the copy',
        ),
      );
    }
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

/// The open box whatever value type it was opened with (`Box<Map>`,
/// `Box<String>`, `Box<DailySummary>`): `Hive.box` refuses a box asked for
/// with another type. A box none fits stops the run (it continues at the next
/// start); it is never skipped in silence.
Box<dynamic> _boxOfAnyType(String name) {
  final tries = <Box<dynamic> Function()>[
    () => Hive.box<dynamic>(name),
    () => Hive.box<Map>(name),
    () => Hive.box<String>(name),
    () => Hive.box<DailySummary>(name),
  ];
  for (final get in tries) {
    try {
      return get();
    } on HiveError catch (_) {}
  }
  throw StateError('legacy copy: open box $name has an unknown value type');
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
