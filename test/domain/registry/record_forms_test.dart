// L2-229: the forms of the record store. A form belongs to one kind and at
// most one table; the natural key says when two phones mean the same thing.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/sources/old_entries_search_source.dart'
    show oldDriftSourceRef;
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/migration/legacy_record_convert.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/record_forms.dart';

void main() {
  test('one form per name and per table; every mapped table has one, of the '
      'kind and version the map gives', () {
    expect({
      for (final f in kRecordForms) f.form,
    }, hasLength(kRecordForms.length));
    final mapped = {
      for (final e in kLegacyKindMap)
        if (e.outcome == LegacyOutcome.mapped && e.store == LegacyStore.drift)
          legacyColumnOf(e.name): e,
    };
    expect({
      for (final f in kRecordForms)
        if (f.table != null) f.table,
    }, mapped.keys.toSet());
    for (final MapEntry(key: table, value: e) in mapped.entries) {
      final f = recordFormOfTable(table)!;
      expect((f.kind, f.kindVersion), (e.kind, e.kindVersion), reason: table);
      expect(recordFormNamed(f.form), same(f));
      // Its key is made of fields the record carries.
      for (final k in f.naturalKey) {
        expect(e.carries.values, contains(k), reason: '$table $k');
      }
      if (table != 'task') {
        expect(lookupKind(f.kind, f.kindVersion), isNotNull, reason: table);
      }
    }
    expect(recordFormOfTable('courses'), isNull);
    expect(recordFormNamed('courses'), isNull);
  });

  test('the natural key: the same words give the same key, another day, '
      'currency or missing part does not', () {
    final budget = recordFormNamed('finance_budget')!;
    String? of(Map<String, Object?> p, [String day = '2026-12-21']) =>
        naturalKeyOf(budget, localDay: day, payload: p);
    final k = of({'category': 'food', 'currency': 'TRY'});
    expect(k, isNotNull);
    expect(of({'category': 'food', 'currency': 'TRY'}, '2026-12-22'), k);
    expect(of({'category': 'food', 'currency': 'USD'}), isNot(k));
    expect(of({'category': 'food'}), isNull);
    expect(of({'category': '', 'currency': 'TRY'}), isNull);
    // The parts cannot run into each other.
    expect(
      of({'category': 'a;1:b', 'currency': 'c'}),
      isNot(of({'category': 'a', 'currency': 'b;1:c'})),
    );
    final day = recordFormNamed('health_day')!;
    expect(
      naturalKeyOf(day, localDay: '2026-12-21', payload: const {}),
      isNot(naturalKeyOf(day, localDay: '2026-12-22', payload: const {})),
    );
    expect(
      naturalKeyOf(
        recordFormNamed('finance_goal')!,
        localDay: '2026-12-21',
        payload: const {'name': 'x'},
      ),
      isNull,
    );
  });

  test('a family names tables that have a form, none twice', () {
    final all = [for (final f in SingleStoreFamily.values) ...f.tables];
    expect(all.toSet(), hasLength(all.length));
    for (final f in SingleStoreFamily.values) {
      for (final t in f.tables) {
        expect(SingleStoreFamily.ofTable(t), f);
        expect(f.forms, contains(recordFormOfTable(t)!.form));
      }
    }
    expect(SingleStoreFamily.ofTable('finance_transactions'), isNull);
  });

  test('the source ref of a row is the one the search reads', () {
    for (final id in ['g1', 'finance_goal:story:1', 'a"b', 'ş/ğ']) {
      expect(
        legacyDriftSourceRef('finance_goals', id),
        oldDriftSourceRef('finance_goals', id),
      );
    }
  });
}
