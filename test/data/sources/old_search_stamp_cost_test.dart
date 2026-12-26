// L2-093 (d): every search asks the old stores for their stamp. With 20,000
// money movements and 5,000 day entries the stamp must not read the rows
// (it did: the whole history was read and hashed at every search). The cost
// is printed; the test proves that a changed old row is still found after
// the stamp became cheap, through the real index over the real sources.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/sources/old_entries_search_source.dart';
import 'package:lifeos/data/sources/old_tables_search_source.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';

import '../../app/di/story_binding_harness.dart';

const _a = storyBindingOwnerA;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late Box<Map> health;

  setUp(() async {
    await h.setUp();
    health = await HealthEntryStore.open();
  });
  tearDown(h.tearDown);

  Future<void> fill({int movements = 20000, int entries = 5000}) async {
    final at = DateTime(2026, 1, 1, 9);
    await h.db.batch((b) {
      for (var i = 0; i < movements; i++) {
        b.insert(
          h.db.financeTransactions,
          FinanceTransactionsCompanion.insert(
            ownerRef: const Value(_a),
            id: 'tx-${i.toString().padLeft(5, '0')}',
            date: '2026-${(1 + i % 12).toString().padLeft(2, '0')}-10',
            type: 'expense',
            amount: 10.0 + i,
            category: 'Market',
            note: Value('note $i'),
            createdAt: at,
            updatedAt: at,
          ),
        );
      }
    });
    await health.putAll({
      for (var i = 0; i < entries; i++)
        HealthEntryStore.key('user-a', 'e-$i'): DailyEntry(
          id: 'e-$i',
          date: DateTime(2026, 1, 1).add(Duration(days: i % 365)),
          module: 'health',
          trackerType: TrackerTypes.hydrationMl,
          value: 100.0 + i,
          unit: 'ml',
          createdAt: at,
        ).toJson(),
    });
  }

  Future<int> ms(Future<Object?> Function() run, {int times = 5}) async {
    final all = <int>[];
    for (var i = 0; i < times; i++) {
      final w = Stopwatch()..start();
      await run();
      all.add(w.elapsedMilliseconds);
    }
    all.sort();
    return all[all.length ~/ 2];
  }

  test('the stamp of 20,000 movements and 5,000 day entries is timed; a '
      'changed old row is still found', () async {
    await fill();
    final old = OldSourcesTogether([
      OldEntriesSearchSource(h.db),
      OldTablesSearchSource(h.db),
    ]);
    final records = DatabaseSearchRecordSource(h.db);
    addTearDown(records.close);
    final stamp = await ms(() => old.stampOf(_a));
    final rows = await ms(() => old.recordsOf(_a), times: 3);
    final none = await ms(() => records.stampOf(_a));
    // The measured numbers are the output of this test.
    // ignore: avoid_print
    print(
      'L2-093 stamp cost: old stamp $stamp ms, record stamp alone $none ms, '
      'full read of the old rows $rows ms',
    );
    // The times are printed, not judged: a loaded machine makes any limit
    // flaky. What is judged is that a changed row is found below.

    final index = SearchIndex(WithOldRecords(records, old: () => old));
    addTearDown(index.dispose);
    Future<List<String>> find(String text) => index.search(
      SearchQuery(text: text),
      owner: _a,
      enabledMask: SearchSensitive.all,
    );
    expect(await find('note 17'), contains('money:tx-00017'));
    expect(await find('zeppelin'), isEmpty);

    // An old row changed in place (its change time moves): found by its new
    // words at the next search, not by the old ones.
    await h.db.customUpdate(
      "UPDATE finance_transactions SET note = 'zeppelin ride', "
      'updated_at = updated_at + 60 WHERE id = ?',
      variables: [Variable.withString('tx-00017')],
      updates: {h.db.financeTransactions},
    );
    expect(await find('zeppelin'), ['money:tx-00017']);

    // Changed in place by a writer that leaves the change time as it was:
    // the write drift reports still moves the stamp.
    await h.db.customUpdate(
      "UPDATE finance_transactions SET note = 'quokka' WHERE id = ?",
      variables: [Variable.withString('tx-00018')],
      updates: {h.db.financeTransactions},
    );
    expect(await find('quokka'), ['money:tx-00018']);

    // A day entry changed in place in its box.
    final key = HealthEntryStore.key('user-a', 'e-3');
    await health.put(key, {...health.get(key)!, 'value': 987654.0});
    expect(await find('987654'), ['health:e-3']);
  }, timeout: const Timeout(Duration(minutes: 5)));
}
