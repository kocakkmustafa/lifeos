// L2-229: hands the money entries of an owner over to the record store with
// the real handover, over the real table and boxes, for tests that make the
// same demands of both stores.
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/registry/record_forms.dart';

class EmptyBrainSource implements LegacyCopySource {
  const EmptyBrainSource(this.name);
  @override
  String get store => 'brain';
  @override
  final String name;
  @override
  Future<LegacyCopyPage> read({String? after, required int limit}) async =>
      const LegacyCopyPage([], null, done: true);
}

/// The sources of the handover: every copied table and the two boxes of the
/// money entries.
List<LegacyCopySource> moneyEntrySources(AppDatabase db) => [
  for (final t in db.allTables)
    if (legacyDriftEntry(t.actualTableName) case final e?
        when e.outcome != LegacyOutcome.exempt)
      DriftTableCopySource(db, t.actualTableName, e),
  for (final box in const ['finance_daily_entries', 'finance_bridge_journal'])
    if (Hive.isBoxOpen(box)) HiveBoxCopySource(Hive.box<Map>(box)),
  const EmptyBrainSource('cells'),
  const EmptyBrainSource('edges'),
];

Future<LegacyHandoverOutcome> handOverMoneyEntries(
  AppDatabase db,
  String owner, {
  bool enabled = true,
}) => LegacyHandover(
  db,
  enabled: enabled,
).switchFamily(owner, SingleStoreFamily.moneyEntries, moneyEntrySources(db));

/// The same for every one of [owners], and it must succeed.
Future<void> moneyEntriesMoved(AppDatabase db, Iterable<String> owners) async {
  for (final owner in owners) {
    final o = await handOverMoneyEntries(db, owner);
    expect(o.step, LegacyHandoverStep.switched, reason: '$owner: ${o.reason}');
  }
}

/// That nothing was written to the two old stores since they were handed over
/// empty.
Future<void> oldMoneyStoresEmpty(AppDatabase db) async {
  expect(await db.select(db.financeTransactions).get(), isEmpty);
  expect(Hive.box<Map>('finance_daily_entries').keys, isEmpty);
}
