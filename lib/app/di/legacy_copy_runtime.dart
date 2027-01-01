// L2-045: start of the copy of the old store into the protected area
// (`requests/L2-045.md` section 3). Switched off by default: with the switch
// off nothing is read and no row is written, the app behaves as before.
import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/export/export_finance_scope.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_brain.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_legacy_claim.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/today/domain/models/daily_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `LIFEOS_LEGACY_COPY` (tool/policy/build_settings.json): off in the store
/// build until L2-047 has proved the double read.
const bool kLegacyCopyEnabled = bool.fromEnvironment('LIFEOS_LEGACY_COPY');

/// `LIFEOS_LEGACY_HANDOVER` (tool/policy/build_settings.json): the double
/// read and the handover mark of L2-047. Off in the store build: no owner is
/// handed over, nothing reads the new store.
const bool kLegacyHandoverEnabled = bool.fromEnvironment(
  'LIFEOS_LEGACY_HANDOVER',
);

/// The handover of the old store with this build's switch and money sums.
LegacyHandover legacyHandover(
  AppDatabase db, {
  bool enabled = kLegacyHandoverEnabled,
}) => LegacyHandover(db, enabled: enabled, moneyOf: legacyCopyMoney);

/// The caller of the handover at start (after the copy): when [enabled]
/// (`LIFEOS_LEGACY_HANDOVER`, off in every build that leaves this machine),
/// the signed-in owner ([owner]) is handed over to the new store, each
/// [SingleStoreFamily] once: a fresh full copy run of every source, the
/// brain included, then the double read of the family's tables and its mark
/// ([LegacyHandover.switchFamily]). Any difference refuses it and nothing
/// changes. From the mark on the family's screens read the records and its
/// writers write only them; a table of no family stays with the old store,
/// for screens and writers alike. Nothing of the old store is deleted, moved
/// or changed. The first refusal, else the last handover; null when switched
/// off, already handed over or failed (continued at the next start); never
/// throws.
Future<LegacyHandoverOutcome?> startLegacyHandoverRuntime(
  AppDatabase db, {
  bool enabled = kLegacyHandoverEnabled,
  String Function()? owner,
  BrainPersistenceOwner? Function()? brain,
  List<LegacyCopySource>? sources,
}) async {
  if (!enabled) return null;
  try {
    final handover = legacyHandover(db, enabled: enabled);
    final who = (owner ?? RecordErasureHook.currentOwnerRef)();
    LegacyHandoverOutcome? refused, last;
    for (final family in SingleStoreFamily.values) {
      if (await handover.isOn(who, family: family)) continue;
      legacyAdapterFor = _registeredAdapter;
      last = await handover.switchFamily(
        who,
        family,
        sources ?? await legacyCopySources(db, brain: brain),
      );
      if (last.step == LegacyHandoverStep.refused) refused ??= last;
    }
    return refused ?? last;
  } catch (e) {
    if (kDebugMode) debugPrint('[LegacyHandover] not now: ${e.runtimeType}');
    return null;
  }
}

/// Runs the copy once when [enabled]; null when switched off or when an
/// equal run ended less than a day ago. Never throws: a failed run leaves its
/// cursor and is continued at the next start.
Future<LegacyCopyResult?> startLegacyCopyRuntime(
  AppDatabase db, {
  bool enabled = kLegacyCopyEnabled,
  List<LegacyCopySource>? sources,
  BrainPersistenceOwner? Function()? brain,
}) async {
  if (!enabled) return null;
  try {
    legacyAdapterFor = _registeredAdapter;
    final copier = LegacyCopier(db, moneyOf: legacyCopyMoney);
    // An equal run of the last day is not repeated at every start.
    if (await copier.recentEqualRun(const Duration(hours: 24))) return null;
    return await copier.run(
      sources ?? await legacyCopySources(db, brain: brain),
    );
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

/// Every old store this build can read: the Hive boxes the map names (open
/// ones as they are, closed ones read once with the export's read-only
/// open; one that cannot be read is reported, never skipped),
/// every table of the main database, and the preferences. Not here (named
/// in the receipt): secure storage (no way to list keys without reading
/// values) and capture sources (L2-040). The brain (L2-046) when [brain] is
/// given (the start screen gives it): its cells and relations when the app
/// holds the encrypted database; a brain that fell back to memory, is closed
/// or was never wired (null) cannot be read and is a difference of its own.
Future<List<LegacyCopySource>> legacyCopySources(
  AppDatabase db, {
  BrainPersistenceOwner? Function()? brain,
}) async {
  final out = <LegacyCopySource>[];
  final boxes = {
    for (final e in kLegacyKindMap)
      if (e.store == LegacyStore.box && !e.name.contains('#')) e.name,
  }.toList()..sort();
  final reader = closedBoxReader ?? _readClosedBox;
  for (final name in boxes) {
    try {
      final source = await _boxSource(name, reader);
      if (source != null) out.add(source);
    } catch (e) {
      // One box that cannot be listed or read is a difference of its own;
      // the other sources are still copied. The error type only.
      out.add(
        LegacyUnreadableSource(
          'hive',
          name,
          'box not readable at the copy (${e.runtimeType})',
        ),
      );
    }
  }
  for (final t in db.allTables) {
    final entry = legacyDriftEntry(t.actualTableName);
    if (entry == null || entry.outcome == LegacyOutcome.exempt) continue;
    out.add(
      DriftTableCopySource(db, t.actualTableName, entry, withoutOver: true),
    );
  }
  if (brain != null) out.addAll(legacyBrainSources(brain()));
  out.add(await legacyPreferencesSource());
  return out;
}

Future<SettingsCopySource> legacyPreferencesSource() async {
  final prefs = await SharedPreferences.getInstance();
  return SettingsCopySource(
    LegacySettingsArea.preferences,
    'preferences',
    () async => prefs.getKeys().toList(),
    (k) async => prefs.get(k),
  );
}

/// Cells and relations of the brain. An unreadable brain (memory fallback,
/// closed store) is a difference of its own for both tables.
List<LegacyCopySource> legacyBrainSources(BrainPersistenceOwner? brain) {
  const tables = ['cells', 'edges'];
  BrainDatabase? db;
  try {
    if (brain?.mode == BrainStorageMode.encrypted) db = brain!.database;
  } on StateError {
    db = null;
  }
  return [
    for (final t in tables)
      db != null
          ? BrainTableCopySource(db, t)
          : LegacyUnreadableSource(
              'brain',
              t,
              'brain storage not readable at the copy '
                  '(${brain == null ? 'not wired' : brain.mode.name})',
            ),
  ];
}

/// The device's legacy claimant of unstamped brain cells for the claim of a
/// hold (`LegacyHoldReader.brainLegacyClaimant`): only a decision that is
/// already kept or is final now. An open decision (a pure guest device,
/// whose first account still takes the guest area) names nobody, so no
/// claim moves an old cell before the device knows its owner.
String? legacyBrainFinalClaimant(String ownerRef) =>
    legacyBrainFinalClaimantFrom(HiveService.readAppMeta(), ownerRef);

@visibleForTesting
String? legacyBrainFinalClaimantFrom(
  Map<String, dynamic>? meta,
  String ownerRef,
) {
  if (meta == null || !isClaimedOwnerRef(ownerRef)) return null;
  final scope = ownerRef.startsWith('acct:')
      ? ownerRef.substring('acct:'.length)
      : ScopeService.guestScope;
  final kept = meta[BrainLegacyClaim.metaKey] is Map;
  final d = BrainLegacyClaim.decide(meta: meta, currentScope: scope);
  return kept || d.final_ ? d.claimant : null;
}

/// Before any value is encoded: the type adapters of the boxes.
void prepareLegacyCopy() => legacyAdapterFor = _registeredAdapter;

/// One box as the copy reads it; null when it is not there or not readable.
Future<LegacyCopySource?> legacyBoxSource(String name) async {
  try {
    return await _boxSource(name, closedBoxReader ?? _readClosedBox);
  } catch (_) {
    return null;
  }
}

/// The source of one named box; null when there is no box on disk.
Future<LegacyCopySource?> _boxSource(
  String name,
  Future<Map<dynamic, dynamic>?> Function(String name) reader,
) async {
  if (Hive.isBoxOpen(name)) return HiveBoxCopySource(_boxOfAnyType(name));
  if (!await Hive.boxExists(name) &&
      // A half-done encryption move may leave the data in the twin only.
      !await Hive.boxExists('${name}__enc')) {
    return null;
  }
  // A box the app opens late (its own store opens it on first use) is read
  // here with the export's read-only open.
  Map<dynamic, dynamic>? entries;
  String? why;
  try {
    entries = await reader(name);
  } catch (e) {
    // The type of the error only: a message may carry a value.
    why = e.runtimeType.toString();
  }
  if (entries == null) {
    return LegacyUnreadableSource(
      'hive',
      name,
      'box on disk, not open at the copy and not readable'
          '${why == null ? '' : ' ($why)'}',
    );
  }
  // An encrypted box stays open after the read: it is read live, so a write
  // during the copy reaches the reconcile. A plain box was closed again: its
  // snapshot is read.
  return Hive.isBoxOpen(name)
      ? HiveBoxCopySource(_boxOfAnyType(name))
      : HiveBoxCopySource.snapshot(name, entries);
}

/// Reads a closed box: keys and stored values, or null when there is no
/// box file to read (only a half-done encryption move). Test seam.
@visibleForTesting
Future<Map<dynamic, dynamic>?> Function(String name)? closedBoxReader;

Future<Map<dynamic, dynamic>?> _readClosedBox(String name) =>
    FullExportService(
      databases: const {},
      appVersion: '',
      // Only its box reader is used: no record is exported here, so no owner.
      financeScope: () => const NoFinanceOwnerScope(),
    ).readBoxReadOnly(
      name,
      (box) async =>
          box == null ? null : {for (final k in box.keys) k: box.get(k)},
    );

/// The open box whatever value type it was opened with (`Box<Map>`,
/// `Box<String>`, `Box<DailySummary>`): `Hive.box` refuses a box asked for
/// with another type. A box none fits is reported as not readable; it is
/// never skipped in silence.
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
    final resolved = (Hive as dynamic).findAdapterForValue(value);
    return resolved?.adapter as TypeAdapter<dynamic>?;
  } catch (_) {
    return null;
  }
}
