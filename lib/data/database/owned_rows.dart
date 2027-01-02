import 'package:drift/drift.dart';

import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/data/database/earlier_guest.dart';

/// L2-018: rows of the main database that belong to a person.
///
/// A root table carries `owner_ref`; a child table belongs to the owner of
/// its parent row. The empty reference is the row's counterpart of a bare key
/// in an [OwnedBox]: it belongs to the first account of the device and, until
/// there is one, to the guest. [adopt] writes the account into such rows.
///
/// Read through [OwnedRowQueries.selectOwn] and [OwnedRowQueries.updateOwn];
/// an insert gets its owner from the column itself ([forWrite]).
abstract final class OwnedRows {
  static const column = 'owner_ref';

  /// Root table → column that is unique per owner (null: only the id is).
  static const roots = <String, String?>{
    'routines': null,
    'program_enrollments': null,
    'courses': null,
    'long_term_goals': null,
    'physical_assets': null,
    'health_daily_logs': 'date',
    'daily_entries': 'date',
    'daily_alignment_logs': 'date',
    'alignment_days': 'date',
    'weekly_summaries': 'week_start_date',
    'monthly_summaries': 'month',
    'records': 'source_ref',
    'record_outbox': null,
    'legacy_holds': 'source_ref',
    'legacy_copy_runs': null,
    'record_sync': null,
    'record_sync_names': null,
    'record_sync_places': null,
  };

  /// Roots of schema 27 (the outbox a root of its own since 30: a record id
  /// is unique per owner only) where `''` means unclaimed, not "bare": such a row
  /// is never adopted by the first account, never shown to an account, never
  /// part of an account's export or deletion. Writers name the owner.
  static const unclaimedStays = <String>{
    'records',
    'record_outbox',
    'legacy_holds',
    'legacy_copy_runs',
    'record_sync',
    'record_sync_names',
    'record_sync_places',
  };

  /// Child table → its parent's id column and the parent table.
  static const children = <String, ({String key, String parent})>{
    'routine_logs': (key: 'routine_id', parent: 'routines'),
    'study_daily_logs': (key: 'course_id', parent: 'courses'),
    'study_programs': (key: 'course_id', parent: 'courses'),
    'goal_progress_logs': (key: 'goal_id', parent: 'long_term_goals'),
    'asset_maintenance_records': (key: 'asset_id', parent: 'physical_assets'),
    'asset_reminders': (key: 'asset_id', parent: 'physical_assets'),
  };

  /// Tables without an owner column: no screen writes them. What is there
  /// belongs to whoever owns the bare records. Children before their parents.
  static const archive = <String>{
    'app_settings',
    'health_profiles',
    'workout_exercises',
    'workout_programs',
    'diet_targets',
    'hydration_targets',
    'sleep_targets',
    'supplement_lists',
    'education_profiles',
    'life_profiles',
    'legacy_weekly_summaries',
    'legacy_monthly_summaries',
    'daily_status',
    'today_card_configs',
    'user_profiles',
  };

  /// Owner of a row written now.
  static String forWrite() {
    final scope = ScopeService.currentScope();
    return scope == ScopeService.guestScope && OwnedBox.ownsBare(scope)
        ? FinanceOwnerRefs.unclaimed
        : FinanceOwnerRefs.forScope(scope);
  }

  /// SQL condition: is the row of [table] one of [scope]? With [shown] a row
  /// without a named owner steps back behind the owner's row of that day, and
  /// the first account's records of an [EarlierGuest] are left out until its
  /// screens read them too.
  static String condition(String table, String scope, {bool shown = false}) {
    if (archive.contains(table)) return OwnedBox.ownsBare(scope) ? '1' : '0';
    final child = children[table];
    if (child != null) {
      return '"${child.key}" IN (SELECT "id" FROM "${child.parent}" '
          'WHERE ${condition(child.parent, scope)})';
    }
    final ref = FinanceOwnerRefs.forScope(scope).replaceAll("'", "''");
    final own = '"$column" = \'$ref\'';
    if (EarlierGuest.tables.contains(table)) {
      final bare = OwnedBox.ownsBare(scope);
      if (scope == ScopeService.guestScope) {
        return bare ? '($own)' : '($own AND NOT ${EarlierGuest.rows(table)})';
      }
      return bare && !shown
          ? '($own OR ${EarlierGuest.rows(table)})'
          : '($own)';
    }
    if (!OwnedBox.ownsBare(scope) || unclaimedStays.contains(table)) {
      return '($own)';
    }
    final unique = shown ? roots[table] : null;
    final bare = unique == null
        ? '"$column" = \'\''
        : '"$column" = \'\' AND "$unique" NOT IN '
              '(SELECT "$unique" FROM "$table" WHERE $own)';
    return '($own OR ($bare))';
  }

  /// SQL condition: is the row of `records` one that [ownerRef] sees?
  static String recordsShownTo(String ownerRef) =>
      condition('records', scopeOf(ownerRef), shown: true);

  /// The scope of the named owner [ownerRef].
  static String scopeOf(String ownerRef) => ownerRef == FinanceOwnerRefs.guest
      ? ScopeService.guestScope
      : ownerRef.replaceFirst('acct:', '');

  static bool covers(String table) =>
      roots.containsKey(table) ||
      children.containsKey(table) ||
      archive.contains(table);

  /// Names the first account in the rows without a named owner. A row whose
  /// day the account already has stays as it is; nothing is overwritten.
  static Future<void> adopt(GeneratedDatabase db) async {
    final meta = HiveService.readAppMeta();
    final owner = meta == null ? null : GuestDataClaim.ownerOf(meta);
    if (owner == null || owner == ScopeService.guestScope) return;
    final named = await db.transaction(() async {
      var rows = 0;
      for (final table in roots.keys) {
        if (unclaimedStays.contains(table)) continue;
        rows += await db.customUpdate(
          'UPDATE OR IGNORE "$table" SET "$column" = ? WHERE "$column" = \'\'',
          variables: [Variable.withString(FinanceOwnerRefs.forScope(owner))],
          updates: {db.allTables.firstWhere((t) => t.actualTableName == table)},
          updateKind: UpdateKind.update,
        );
      }
      return rows;
    });
    if (named > 0) OwnedBox.moves.value++;
  }

  /// Deletes the rows of [scope], children first. Returns how many; throws
  /// when the ownership record cannot be read.
  static Future<int> deleteOf(GeneratedDatabase db, String scope) =>
      db.transaction(() async {
        HiveService.readAppMeta(orThrow: true);
        var deleted = 0;
        for (final table in [...children.keys, ...roots.keys, ...archive]) {
          // The parent of a finance profile that stays has to stay too.
          final only = table == 'user_profiles'
              ? ' AND "id" NOT IN (SELECT "user_id" FROM "finance_profiles")'
              : '';
          deleted += await db.customUpdate(
            'DELETE FROM "$table" WHERE ${condition(table, scope)}$only',
            updates: {
              db.allTables.firstWhere((t) => t.actualTableName == table),
            },
            updateKind: UpdateKind.delete,
          );
        }
        return deleted;
      });
}

extension OwnedRowQueries on GeneratedDatabase {
  Expression<bool> _own(String table) {
    final parent = OwnedRows.children[table]?.parent;
    return CustomExpression<bool>(
      OwnedRows.condition(table, ScopeService.currentScope(), shown: true),
      watchedTables: [
        if (parent != null)
          allTables.firstWhere((t) => t.actualTableName == parent),
      ],
    );
  }

  /// The rows of [table] that belong to the person using the app now.
  SimpleSelectStatement<T, D> selectOwn<T extends Table, D>(
    TableInfo<T, D> table,
  ) => select(table)..where((_) => _own(table.actualTableName));

  /// Like [selectOwn], for changes.
  UpdateStatement<T, D> updateOwn<T extends Table, D>(TableInfo<T, D> table) =>
      update(table)..where((_) => _own(table.actualTableName));
}
