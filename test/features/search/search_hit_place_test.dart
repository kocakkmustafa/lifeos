// L2-093: "open where it is saved" is offered only for a record whose screen
// lists it at any age and lets the person change it there. Every other kind
// used to lead to an empty form, to today or to a sum: it has no place, its
// opened record (with its delete) is where it is shown.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/sources/old_boxes_search_source.dart';
import 'package:lifeos/data/sources/old_entries_search_source.dart';
import 'package:lifeos/data/sources/old_tables_search_source.dart';
import 'package:lifeos/features/search/records/search_hit_place.dart';

void main() {
  test('a memory fact and a person are listed where they can be changed', () {
    expect(searchHitPlace('memory:f-1'), '/settings/ai-memory');
    expect(searchHitPlace('people:pc-1'), '/settings/people');
  });

  test('no other kind of hit leads to a screen without the record', () {
    for (final ref in [
      'money:tx-1',
      '${kOldMoneyDayRefPrefix}fd-1',
      'health:h-1',
      'health:log:l-1:water_ml',
      'journal:j-1',
      '${kOldTrackerRefPrefix}e-1',
      '${kOldTrackerPlanRefPrefix}p-1',
      'gratitude:2026-12-02',
      'brain:mood:2026-12-02',
      'brain:onb:disease:0',
      'brainevent:ev-1',
      'reminder:rm-1',
      'stock:Magnezyum',
      'archive:day:2025-03-05',
      '8d1f6a3e-uuid-of-a-record',
      for (final part in kOldBoxParts) '$kOldBoxRefPrefix$part:x-1',
      for (final table in kOldSearchedTables) 'table:$table:x-1',
      'memory:',
      'people',
      '',
    ]) {
      expect(searchHitPlace(ref), isNull, reason: ref);
    }
  });
}
