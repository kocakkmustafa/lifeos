// L2-105: a question about what was done reads the older stores too. Every
// list the search names for it must give a record of its own kind through the
// reader the app uses, or naming it means nothing.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_deeds.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/owned_archive_stores.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/sources/old_archive_search_source.dart';
import 'package:lifeos/data/sources/old_boxes_search_source.dart';

import '../../app/di/story_binding_harness.dart';

/// Per list: the question and the one record that must answer it.
const Map<String, (String, String)> _cases = {
  'box:habitLog:': ('how many minutes did I meditate', 'box:habitLog:h1_day'),
  'box:lifestyle:': ('how many pages did I read', 'box:lifestyle:l1'),
  'box:nutrition:': ('what did I eat yesterday', 'box:nutrition:n1'),
  'box:cardio:': ('when did I last run', 'box:cardio:c1'),
  'archive:meal:': ('what did I eat', 'archive:meal:m1'),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();

  setUp(h.setUp);
  tearDown(h.tearDown);

  test('every list a deed reads has a case here', () {
    final listed = {
      ...kLoggedLists,
      for (final deeds in kDeeds.values)
        for (final deed in deeds) ...[...deed.lists, ?deed.namedIn],
    };
    expect(listed, _cases.keys.toSet());
  });

  for (final MapEntry(key: list, value: (question, ref)) in _cases.entries) {
    test('$list gives its record', () async {
      for (final store in [
        HealthRecordsStore.store,
        OwnedRecordStores.habits,
        OwnedRecordStores.habitLogs,
        OwnedArchiveStores.meals,
      ]) {
        await store.open();
      }
      final scope = ScopeService.currentScope();
      // One list at a time: no other record can give the answer.
      switch (list) {
        case 'box:habitLog:':
          await OwnedRecordStores.habits.put(scope, 'h1', {
            'id': 'h1',
            'name': 'Meditation',
          });
          await OwnedRecordStores.habitLogs.put(scope, 'h1_day', {
            'habitId': 'h1',
            'date': '2026-12-29',
            // A day of a habit is searched only when a note was written.
            'notes': 'quiet morning',
          });
        case 'box:nutrition:':
          await HealthRecordsStore.store.put(scope, 'nutrition_list', {
            'list': [
              {'id': 'n1', 'mealName': 'Lentil soup', 'date': '2026-12-29'},
            ],
          });
        case 'box:cardio:':
          await HealthRecordsStore.store.put(scope, 'cardio_list', {
            'list': [
              {'id': 'c1', 'activityName': 'Run', 'date': '2026-12-29'},
            ],
          });
        case 'archive:meal:':
          await OwnedArchiveStores.meals.put(scope, 'm1', {
            'title': 'Lentil soup',
            'date': '2026-12-29',
          });
      }
      final index = SearchIndex(
        OldSourcesTogether([
          OldBoxesSearchSource(
            lifestyle: (_) => [
              if (list == 'box:lifestyle:')
                {
                  'id': 'l1',
                  'title': 'Read',
                  'createdAtEpochMs': DateTime(
                    2026,
                    12,
                    29,
                  ).millisecondsSinceEpoch,
                },
            ],
          ),
          OldArchiveSearchSource(),
        ]),
      );
      addTearDown(index.dispose);
      final hits = await searchRecords(
        index,
        raw: question,
        now: DateTime(2026, 12, 30, 12),
        owner: RecordErasureHook.currentOwnerRef(),
        enabledMask: SearchSensitive.all,
        language: 'en',
      );
      expect([for (final hit in hits) hit.ref], [ref]);
    });
  }
}
