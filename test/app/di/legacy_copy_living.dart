// The one rule of the protected copy, asked of the stores themselves and not
// of a model (L2-045, LIFEOS-M18): once the undo time is over and every
// clean-up has run, the copy holds nothing that the living records do not
// hold, except what was lost without anybody deleting it. This names every
// held value that breaks it; the caller knows what was lost.
import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_entry_lists.dart';
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';

/// What the copy holds, by `<owner> <source ref>`.
Future<Map<String, String>> heldValues(AppDatabase db) async => {
  for (final r
      in await db
          .customSelect(
            'SELECT owner_ref, source_ref, payload FROM legacy_holds',
          )
          .get())
    '${r.read<String>('owner_ref')} ${r.read<String>('source_ref')}': r
        .read<String>('payload'),
};

/// What the old store has now, by `<owner> <source ref>`.
Future<Map<String, String>> livingValues(
  AppDatabase db,
  BrainPersistenceOwner brain,
) async {
  final living = <String, String>{};
  for (final s in await legacyCopySources(db, brain: () => brain)) {
    if (s is LegacyUnreadableSource) {
      throw StateError('${s.store}/${s.name} cannot be read');
    }
    String? after;
    while (true) {
      final page = await s.read(after: after, limit: 500);
      for (final v in page.values.where((v) => v.copied)) {
        final h = LegacyCopyPlan.holdOf(v);
        living['${h.ownerRef} ${h.sourceRef}'] = h.payload;
      }
      if (page.done || page.lastKey == null) break;
      after = page.lastKey;
    }
  }
  return living;
}

/// `<owner> <source ref>` of each held value that no living record has, with
/// the value; of a list each such entry on its own.
Future<Map<String, String>> strayCopies(
  AppDatabase db,
  BrainPersistenceOwner brain,
) async {
  final living = await livingValues(db, brain);
  final out = <String, String>{};
  for (final r
      in await db
          .customSelect(
            'SELECT owner_ref, source_ref, payload FROM legacy_holds',
          )
          .get()) {
    final ref = r.read<String>('source_ref');
    final at = '${r.read<String>('owner_ref')} $ref';
    final held = r.read<String>('payload');
    final now = living[at];
    if (now == held) continue;
    if (!LegacyEntryLists.has(ref)) {
      out[at] = held;
      continue;
    }
    final there = {for (final e in _entries(now)) legacyEncode(e)};
    for (final (i, e) in _entries(held).indexed) {
      if (!there.contains(legacyEncode(e))) out['$at #$i'] = legacyEncode(e);
    }
  }
  return out;
}

List<Object?> _entries(String? payload) =>
    switch (payload == null ? null : legacyDecode(payload)) {
      final List<Object?> l => l,
      {'list': final List<Object?> l} => l,
      _ => const [],
    };

/// Time goes by: everything that was noted is [by] older.
Future<void> pastBy(AppDatabase db, Duration by) async {
  final ms = by.inMilliseconds;
  final meta = {...HiveService.readAppMeta()!};
  if (meta[GuestDataClaim.claimedAtKey] case final Map<dynamic, dynamic> at) {
    meta[GuestDataClaim.claimedAtKey] = {
      for (final e in at.entries) '${e.key}': (e.value as int) - ms,
    };
    await HiveService.writeAppMeta(meta);
  }
  await db.customStatement('UPDATE write_journals SET ts = ts - $ms');
  await db.customStatement('UPDATE legacy_holds SET held_at = held_at - $ms');
  await db.customStatement(
    "UPDATE legacy_copy_runs SET last_key = last_key - $ms "
    "WHERE run_id = 'erasure' AND store IN ('seen', 'left')",
  );
  await db.customStatement(
    "UPDATE legacy_copy_runs SET finished_at = finished_at - $ms "
    "WHERE run_id = 'follow'",
  );
  await db.customStatement(
    "UPDATE legacy_copy_runs SET last_key = substr(last_key, 1, "
    "instr(last_key, '|')) || (substr(last_key, instr(last_key, '|') + 1) "
    "- $ms) WHERE run_id = 'erasure' AND store = 'cut'",
  );
  for (final t in db.allTables) {
    if (!t.columnsByName.containsKey('deleted_at')) continue;
    final table = t.actualTableName;
    await db.customStatement(
      'UPDATE "$table" SET deleted_at = deleted_at - ${by.inSeconds} '
      "WHERE typeof(deleted_at) = 'integer'",
    );
    for (final r
        in await db
            .customSelect(
              'SELECT rowid AS n, deleted_at FROM "$table" '
              "WHERE typeof(deleted_at) = 'text'",
            )
            .get()) {
      await db.customStatement(
        'UPDATE "$table" SET deleted_at = ? WHERE rowid = ?',
        [
          DateTime.parse(
            r.read<String>('deleted_at'),
          ).subtract(by).toIso8601String(),
          r.read<int>('n'),
        ],
      );
    }
  }
}
