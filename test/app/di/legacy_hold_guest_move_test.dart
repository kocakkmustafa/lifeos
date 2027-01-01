// A guest's record that moved to the first account and was erased there leaves
// the guest's earlier copy too (L2-045). Written by the reader of the change;
// invented data only.
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/repositories/journal_gate_writer.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  Future<void> copy() async => LegacyCopier(
    h.db,
    moneyOf: legacyCopyMoney,
  ).run(await legacyCopySources(h.db));
  Future<Map<String, String>> held() async => {
    for (final r
        in await h.db
            .customSelect(
              'SELECT owner_ref, source_ref, payload FROM legacy_holds',
            )
            .get())
      '${r.read<String>('owner_ref')} ${r.read<String>('source_ref')}': r
          .read<String>('payload'),
  };
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await h.setUp();
  });
  tearDown(h.tearDown);

  for (final again in [false, true]) {
    test(
      'guest journal, moved to the account, erased there (copy again: $again)',
      () async {
        ScopeService.setCurrentUserId(null);
        await putJournalListInScope('guest', [
          {'id': 'j1', 'text': 'First words'},
          {'id': 'j2', 'text': 'Second words'},
        ]);
        await copy();
        ScopeService.setCurrentUserId('acct-a');
        await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
        final box = Hive.box<dynamic>('lifeos');
        expect(box.keys.where((k) => '$k'.contains('journal_entries')), [
          'acct-a::journal_entries',
        ]);
        if (again) await copy();
        await JournalGateWriter.erase('acct-a', (e) => e['id'] == 'j1');
        final left = (await held()).entries
            .where((e) => e.value.contains('First words'))
            .map((e) => e.key)
            .toList();
        expect(left, isEmpty);
      },
    );
  }

  test('guest health entry, moved, erased by the account', () async {
    ScopeService.setCurrentUserId(null);
    final box = Hive.box<Map>('health_daily_entries');
    await box.put('guest::u-1', {'id': 'u-1', 'note': 'Told water'});
    await copy();
    ScopeService.setCurrentUserId('acct-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(box.keys, ['acct-a::u-1']);
    await box.delete('acct-a::u-1');
    await RecordErasureHook.erased('u-1');
    expect('${await held()}', isNot(contains('Told water')));
  });
  test('memory fact of the guest, moved, its time over', () async {
    ScopeService.setCurrentUserId(null);
    final facts = MemoryFactsService();
    final f = await facts.add(content: 'Remembered words');
    await copy();
    ScopeService.setCurrentUserId('acct-a');
    final box = HiveService.aiMemoryFactsBox()!;
    // What the move leaves: the same row under the account's key.
    final key = box.keys.singleWhere((k) => '$k'.contains(f.id));
    final row = box.get(key)!;
    await box.put('acct-a::${f.id}', {
      ...row,
      'deleted': true,
      'deletedAt': DateTime.now()
          .subtract(const Duration(days: 60))
          .toIso8601String(),
    });
    await box.delete(key);
    expect(await facts.purgeExpiredDeletions(), 1);
    expect('${await held()}', isNot(contains('Remembered words')));
  });
}
