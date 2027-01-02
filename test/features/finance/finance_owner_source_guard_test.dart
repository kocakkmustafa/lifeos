// Source guard for A/1: the 7 finance tables and the 3+2 finance Hive boxes
// are reached only through files that bind the finance owner. A new direct
// consumer must be made owner-aware and added here deliberately.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _storeAccess = RegExp(
  r"\.(financeProfiles|financeTransactions|portfolioSnapshots|financeBudgets|"
  r"financeGoals|subscriptions)\b|_?db\.assets\b|"
  r"'finance_(daily_entries|portfolio_assets|portfolio_snapshots|rules|prefs|"
  r"bridge_journal)'|"
  // L2-229: the money entries, in whichever store counts for the owner named.
  r'financeRulesBox\(|financePrefsBoxName|\bMoneyEntryRows(?:\.over)?\(',
);

/// Every file allowed to touch a finance store, and the owner marker it must
/// use. hive_service only opens/wipes the boxes plus one owner-filtered helper.
const _ownerAware = {
  // Çekirdek features'a bağlanamaz: süzgeç ExportFinanceOwnerScope ile enjekte
  // edilir (gerçeklemesi FinanceOwnerEnvelope kullanır; varsayılan: sahip yok).
  'lib/core/export/full_export_service.dart': 'scope.ownsRow(',
  'lib/core/services/finance_rules_service.dart': 'FinanceOwnerEnvelope',
  'lib/core/services/routine_notification_service.dart': 'ownerRef',
  'lib/core/storage/hive_service.dart': 'FinanceOwnerEnvelope',
  'lib/data/repositories/read/finance_read_repository_impl.dart': 'ownerRef',
  'lib/data/repositories/write/finance_write_repository_impl.dart': 'ownerRef',
  'lib/features/finance/data/finance_prefs_store.dart': 'qualifiedKey',
  'lib/features/finance/data/repositories/finance_repository.dart':
      'FinanceOwnerEnvelope',
  'lib/features/finance/providers/finance_planning_providers.dart': 'ownerRef',
  'lib/features/import/domain/import_providers.dart': 'ownerRef',
  'lib/features/finance/data/finance_owner_purge.dart': 'FinanceOwnerEnvelope',
  'lib/features/finance/data/finance_bridge_journal.dart':
      'FinanceOwnerEnvelope',
  'lib/features/today/domain/ai_entry_apply_service.dart': 'ownerRef',
  // L2-021: yalnız okur; sorgunun kendisi geçerli finans sahibine bağlıdır.
  'lib/features/today/domain/quick_capture_providers.dart':
      'MoneyEntryRows(db).movement(owner, id)',
  // L2-037: pure inventory, opens no store; names the finance boxes only to
  // hold their values with the owner read from the key and stamp.
  'lib/domain/migration/legacy_kind_map.dart': 'readQualifiedKeyOwner(',
  // L2-045: opens no store; takes one erased record out of the protected copy,
  // only from the rows of its owner and those that name nobody.
  'lib/data/repositories/legacy_hold_erasure.dart':
      "WHERE owner_ref IN (?, '') AND ",
  // L2-043: the finance families of the write gate read and restore one
  // record; each read names the owner, so the gate refuses another's.
  'lib/data/write_families/families_043.dart': 'kTxOwnerField',
  // L2-043: the expense of a story; every write and read binds its owner.
  'lib/data/repositories/write/finance_story_expense_store.dart':
      '_money.taken(ownerRef, tx.id)',
  // L2-080: one saved movement corrected or deleted by its id; the read and
  // the write name the owner.
  // L2-080: reads which captured movements of ONE owner are deleted.
  'lib/data/repositories/capture_sentence_rows.dart':
      "movementIds(owner, idPrefix: 'cap-', deleted: true)",
  'lib/data/repositories/write/finance_saved_movement_store.dart':
      '_money.change(ownerRef, id, row)',
  // L2-043: the keyed import run; writes and lookups bind the owner.
  'lib/data/repositories/write/finance_import_run_store.dart':
      '_money.taken(owner.ref, id)',
  // L2-044: one new money row; the caller names the owner, the row is written
  // with it and the gate checks it.
  'lib/data/repositories/write/day_writes.dart': '.insert(ownerRef, build(id)',
  // L2-229: every question and write names the owner; the handover reads the
  // two old stores of one owner.
  'lib/data/repositories/money_entry_rows.dart': 't.ownerRef.equals(owner)',
  'lib/data/repositories/money_entry_handover.dart':
      'if (v.ownerRef != owner) continue;',
  // L2-229: the day list asks for the owner it captures; the days of the
  // series are those of the active owner.
  'lib/features/finance/domain/providers/finance_today_providers.dart':
      'FinanceRepository(',
  'lib/app/di/expense_port_binding.dart':
      'FinanceRepository(money: MoneyEntryRows(db))',
  'lib/features/finance/domain/providers/money_days_provider.dart':
      'money.entryDays(owner)',
  // L2-062: opens no store; asks the port for the subscriptions of one owner.
  'lib/application/story/kinds/subscription_kind.dart':
      'Future<List<SubscriptionRecord>> subscriptions(String ownerRef)',
  // L2-104: reads no row; it is only told that a table changed, whoever's row
  // it was, and then plans anew through readers that name the owner.
  'lib/app/notices_follow.dart': 'TableUpdateQuery.onAllTables(',
  // L2-080: opens no store; asks the port for the subscriptions of one owner.
  'lib/data/story/finance_record_readers.dart':
      'FinanceSubscriptionPorts.current?.subscriptions(\n      ownerRef,',
  // L2-160: only reads; the query itself is bound to the owner, as the
  // screens read the rows.
  'lib/data/sources/saved_movements.dart':
      "OwnedRows.condition('finance_transactions', scope)",
  // L2-067: only reads the movements told of a thing; the query names the
  // owner and leaves deleted rows out.
  'lib/data/sources/thing_costs_source.dart': 't.ownerRef.equals(owner)',
  // L2-093: only reads, for the search; the query names the owner and leaves
  // deleted rows out.
  'lib/data/sources/old_entries_search_source.dart':
      'FROM finance_transactions WHERE owner_ref = ? ',
  // L2-093 r6: only reads, for the search; a money table's query names the
  // owner itself and leaves deleted rows out.
  'lib/data/sources/old_tables_search_source.dart':
      "return ('owner_ref = ?', [Variable.withString(owner)]);",
  // L2-070 to L2-079: the ports of the story. The owner is taken once from
  // the active scope, another one is refused; every query names it.
  'lib/data/story/finance_rule_store.dart': 'raw[financeRuleOwnerKey] == owner',
  'lib/data/story/finance_budget_store.dart': 't.ownerRef.equals(o.ownerRef)',
  'lib/data/story/finance_goal_store.dart': 't.ownerRef.equals(o.ownerRef)',
  'lib/data/story/finance_portfolio_store.dart':
      't.ownerRef.equals(o.ownerRef)',
  'lib/data/story/finance_subscription_store.dart':
      't.ownerRef.equals(o.ownerRef)',
  // L2-049: opens no store; only names the group of each kind for the PDF,
  // which reads the full export (one owner's rows, see above).
  'lib/core/export/records_pdf_kinds.dart':
      'Every table and box that [FullExportService] writes',
  // L2-230: opens no store; names the key of two settings to say that their
  // values are asked about when two phones differ.
  'lib/domain/write_gate/record_rules.dart':
      'Choices that hold amounts; every other choice follows',
};

void main() {
  test('only owner-aware files reach the finance stores', () {
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File ||
          !file.path.endsWith('.dart') ||
          file.path.endsWith('.g.dart')) {
        continue;
      }
      final path = file.path.replaceAll(r'\', '/');
      final text = file.readAsStringSync();
      if (!_storeAccess.hasMatch(text)) continue;
      final marker = _ownerAware[path];
      if (marker == null || !text.contains(marker)) offenders.add(path);
    }
    expect(offenders, isEmpty);
  });

  test('no finance SQL write uses REPLACE except the owner-keyed profile', () {
    for (final path in _ownerAware.keys) {
      final text = File(path).readAsStringSync();
      final replaces = RegExp(
        r'InsertMode\.(replace|insertOrReplace)',
      ).allMatches(text).length;
      final expected = path.endsWith('finance_write_repository_impl.dart')
          ? 1
          : 0;
      expect(replaces, expected, reason: path);
    }
  });
}
