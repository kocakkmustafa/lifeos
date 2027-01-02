// L2-047: an old Drift row ↔ its record of kinds version 2 (contract
// L2-045 section 6.1). Invented data only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/migration/legacy_record_convert.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';

const _now = 1800000000000;
const _owner = 'acct:acct-a';
const _uuid = '11111111-1111-4111-8111-111111111111';

List<LegacyKindEntry> get _mapped => [
  for (final e in kLegacyKindMap)
    if (e.outcome == LegacyOutcome.mapped) e,
];

LegacyKindEntry _entry(String name) =>
    _mapped.singleWhere((e) => e.name == name);

/// A full old row of [e] as the database gives it: every carried column,
/// booleans 0/1, times in seconds.
Map<String, Object?> _row(LegacyKindEntry e) {
  final spec = lookupKind(e.kind!, e.kindVersion)!;
  return {
    for (final MapEntry(key: old, value: target) in e.carries.entries)
      legacyColumnOf(old): switch (target) {
        'id' => _uuid,
        'ownerRef' => _owner,
        'localDay' => '2026-03-05',
        'recordedAt' => 1700000000,
        'updatedAt' => 1700000500,
        'deletedAt' => null,
        _ => switch (spec.field(target)!.type) {
          PayloadFieldType.integer => 7,
          PayloadFieldType.number => 1.25,
          PayloadFieldType.boolean => 1,
          _ => 'text of $old',
        },
      },
  };
}

LegacyConversion _conv(
  LegacyKindEntry e,
  Map<String, Object?> row, [
  String owner = _owner,
]) => legacyRecordOf(e, owner, row, nowMs: _now);

void main() {
  test('every mapped source: a full row becomes a valid record of its '
      'version and comes back equal', () {
    expect(_mapped, hasLength(16));
    for (final e in _mapped) {
      final c = _conv(e, _row(e));
      expect(c.held, isNull, reason: e.name);
      final r = c.record!;
      expect((r.kind, r.kindVersion), (e.kind, e.kindVersion), reason: e.name);
      expect(r.ownerRef, _owner);
      expect(r.recordedAt, 1700000000 * 1000, reason: e.name);
      expect(r.payload['updatedAt'], 1700000500 * 1000, reason: e.name);
      expect(r.source, RegistrySource.deterministic);
      expect(r.utcOffsetMinutes, 0);
      expect(
        legacyRowDifferences(e, _row(e), r, deleted: false),
        isEmpty,
        reason: e.name,
      );
      for (final MapEntry(:key, :value) in e.sets.entries) {
        expect(r.payload[key], value, reason: e.name);
      }
    }
  });

  test('a day row lands on its own day, a row without a day on its '
      'creation day', () {
    final ft = _conv(_entry('FinanceTransactions'), {
      ..._row(_entry('FinanceTransactions')),
      'date': '2026-03-05',
    }).record!;
    expect(ft.localDay, '2026-03-05');
    expect(ft.occurredAt, DateTime.utc(2026, 3, 5).millisecondsSinceEpoch);
    final goal = _conv(
      _entry('LongTermGoals'),
      _row(_entry('LongTermGoals')),
    ).record!;
    expect(goal.occurredAt, goal.recordedAt);
    expect(goal.localDay, '2023-11-14');
    // A target day stays a payload text, never the record's day.
    expect(goal.payload['targetDate'], 'text of targetDate');
  });

  test('values keep their type: bool from 0/1, empty text, null absent', () {
    final e = _entry('RoutineLogs');
    final row = {
      ..._row(e),
      'completed': 0,
      'skipped': 1,
      'value': null,
      'note': '',
    };
    final r = _conv(e, row).record!;
    expect(r.payload['completed'], isFalse);
    expect(r.payload['skipped'], isTrue);
    expect(r.payload.containsKey('value'), isFalse);
    expect(r.payload['note'], '');
    expect(legacyRowDifferences(e, row, r, deleted: false), isEmpty);
    // An integral real stays a number field as a double.
    final a = _entry('Assets');
    final ar = _conv(a, {..._row(a), 'quantity': 3}).record!;
    expect(ar.payload['quantity'], isA<double>());
  });

  test('a deleted row keeps its flag; the exact time stays in the hold', () {
    final e = _entry('Subscriptions');
    final row = {..._row(e), 'deleted_at': 1700000900};
    final r = _conv(e, row).record!;
    expect(r.deletedAt, 1700000900 * 1000);
    expect(legacyRowDifferences(e, row, r, deleted: true), isEmpty);
    expect(legacyRowDifferences(e, row, r, deleted: false), ['deleted_at']);
  });

  test('a row that does not fit stays held, with its reason', () {
    final e = _entry('FinanceTransactions');
    final base = _row(e);
    final cases = <String, (Map<String, Object?>, String)>{
      'id not a uuid': ({...base, 'id': 'tx-1'}, 'id is not a uuid'),
      'empty id': ({...base, 'id': ''}, 'id is not a uuid'),
      'another owner': ({...base, 'owner_ref': 'acct:acct-b'}, 'another owner'),
      'day not canonical': ({...base, 'date': '2026-3-5'}, 'not a day'),
      'day impossible': ({...base, 'date': '2026-02-30'}, 'not a day'),
      'future': ({...base, 'created_at': _now ~/ 1000 + 60}, 'future'),
      'time as text': (
        {...base, 'created_at': '2026-01-01'},
        'not a time in seconds',
      ),
      'no update time': ({...base, 'updated_at': null}, 'empty'),
      'NaN amount': ({...base, 'amount': double.nan}, 'does not fit'),
      'text in a real': ({...base, 'amount': '12'}, 'does not fit'),
      'unknown column': ({...base, 'currency': 'TRY'}, 'not in the map'),
    };
    for (final MapEntry(key: what, value: (row, why)) in cases.entries) {
      final c = _conv(e, row);
      expect(c.record, isNull, reason: what);
      expect(c.held, contains(why), reason: what);
    }
    expect(_conv(e, base, '').held, 'no claimed owner');
    final rl = _entry('RoutineLogs');
    expect(_conv(rl, {..._row(rl), 'completed': 2}).held, contains('fit'));
    final pa = _entry('PhysicalAssets');
    expect(
      _conv(pa, {..._row(pa), 'model_year': 1 << 60}).held,
      contains('fit'),
    );
    // Not a mapped entry: never converted.
    final held = kLegacyKindMap.firstWhere(
      (x) => x.outcome == LegacyOutcome.protectedArea,
    );
    expect(_conv(held, const {}).held, 'not mapped to a kind');
  });

  test('every changed value is named by its column, no value', () {
    for (final e in _mapped) {
      final row = _row(e);
      final r = _conv(e, row).record!;
      for (final MapEntry(:key, :value) in row.entries) {
        if (value == null) continue;
        final changed = {
          ...row,
          key: switch (value) {
            final int i => i + 1,
            final double d => d + 1,
            final String s => '$s!',
            _ => value,
          },
        };
        expect(legacyRowDifferences(e, changed, r, deleted: false), [
          key,
        ], reason: '${e.name}.$key');
      }
    }
  });

  test('an entry that carries no creation time keeps its rows held', () {
    final e = _entry('FinanceTransactions');
    final noCreated = LegacyKindEntry.mapsTo(
      e.store,
      e.name,
      e.kind!,
      kindVersion: e.kindVersion,
      carries: {...e.carries}..remove('createdAt'),
    );
    final row = {..._row(e)}..remove('created_at');
    final c = _conv(noCreated, row);
    expect(c.record, isNull);
    expect(c.held, 'no creation time');
  });

  test('column names follow the Drift default', () {
    expect(legacyColumnOf('caloriesConsumed'), 'calories_consumed');
    expect(legacyColumnOf('energyKwh'), 'energy_kwh');
    expect(legacyColumnOf('id'), 'id');
    expect(legacyColumnOf('FinanceTransactions'), 'finance_transactions');
  });
}
