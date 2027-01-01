/// L2-229 — what the guest of a phone without an account wrote as records.
///
/// Such records are what rows without a named owner were before: once the
/// phone has a first account they are that account's and no guest's any more.
/// `LegacyHandover.takeGuestRecords` names the account in them, but that step
/// may have to wait, perhaps for good. So nobody goes by whether it ran: the
/// guest's mark says that the phone had no account yet, `app_meta` says
/// whether it has one now, and the two together say whose the records are,
/// from the moment there is an account. Every condition over an owner's
/// records is built from [rows] ([OwnedRows.condition]).
library;

import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/registry/record_forms.dart';

abstract final class EarlierGuest {
  /// `run_id` and `store` of the marks in `legacy_copy_runs`.
  static const runId = 'handover';
  static String storeOf(SingleStoreFamily? family) =>
      family == null ? runId : '$runId/${family.name}';

  /// Begins the reason of a guest's mark made while the phone had no account.
  static const mark = 'no account yet; ';

  /// Begins the source of a row of [table] that an import kept in the
  /// protected area because no record can hold it.
  static String keptPrefix(String table) => 'import/$table/';

  /// Tables of the record store in which the earlier guest can have rows.
  static const tables = {'records', 'legacy_holds', 'legacy_copy_runs'};

  /// Whether the phone has a first account; null: cannot be read now.
  static bool? get phoneHasAccount {
    final meta = HiveService.readAppMeta();
    if (meta == null) return null;
    final first = GuestDataClaim.ownerOf(meta);
    return first != null && first != ScopeService.guestScope;
  }

  /// SQL: is the row of [table] the earlier guest's?
  static String rows(String table) {
    String of(SingleStoreFamily f) => switch (table) {
      'records' => '"form" IN (${f.forms.map((x) => "'$x'").join(', ')})',
      'legacy_holds' => [
        for (final t in f.tables)
          'substr("source_ref", 1, ${keptPrefix(t).length}) = '
              "'${keptPrefix(t)}'",
      ].join(' OR '),
      _ => "\"run_id\" = '$runId' AND \"store\" = '${storeOf(f)}'",
    };
    final families = [
      for (final f in SingleStoreFamily.values)
        if (f.showsUnnamed) '((${of(f)}) AND ${_stands(f)})',
    ];
    return '("owner_ref" = \'${FinanceOwnerRefs.guest}\' AND '
        '(${families.join(' OR ')}))';
  }

  /// SQL: does the guest's newest mark of [f] begin with [mark]?
  static String _stands(SingleStoreFamily f) =>
      "COALESCE((SELECT m.name = 'on' AND "
      "substr(m.last_key, 1, ${mark.length}) = '$mark' "
      "FROM legacy_copy_runs m WHERE m.run_id = '$runId' "
      "AND m.store = '${storeOf(f)}' "
      "AND m.owner_ref = '${FinanceOwnerRefs.guest}' "
      'ORDER BY m.rowid DESC LIMIT 1), 0)';
}
