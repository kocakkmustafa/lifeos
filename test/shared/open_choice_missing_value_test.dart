import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifeos/domain/write_gate/record_choices.dart';
import 'package:lifeos/domain/write_gate/record_conflicts.dart';
import 'package:lifeos/domain/write_gate/record_rules.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';
import 'package:lifeos/domain/write_gate/write_rules.dart';
import 'package:lifeos/features/settings/sync_review_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/open_choice_strip.dart';
import 'package:lifeos/shared/widgets/record_value_words.dart';

import '../domain/write_gate/record_phones.dart';

/// What one side, or the version both knew, may hold of a field.
enum _Is { set, other, cleared, never, zero, empty }

/// These read as nothing.
const _nothing = {_Is.cleared, _Is.never, _Is.empty};

final _l = lookupAppLocalizations(const Locale('en'));

Object _of(String field, bool second) => switch (field) {
  'currency' => second ? 'USD' : 'TRY',
  'unit' => second ? 'l' : 'ml',
  'timestamp' => 1789288200000 + (second ? 86400000 : 0),
  _ => second ? 99 : 10,
};

Map<String, Object?> _payload(String field, _Is state) => {
  if (field != 'currency') 'currency': 'TRY',
  if (state != _Is.never)
    field: switch (state) {
      _Is.set => _of(field, false),
      _Is.other => _of(field, true),
      _Is.zero => 0,
      _Is.empty => '',
      _ => null,
    },
};

Map<String, Object?> _side(Map<String, Object?> payload, int at) => {
  'kindVersion': 2,
  'occurredAt': 0,
  'localDay': '2026-09-13',
  'utcOffsetMinutes': 0,
  'source': 'userStated',
  'updatedAt': at,
  'deviceId': 'd$at',
  'payload': payload,
};

RecordChoice _choice(String form, String field, _Is base, _Is a, _Is b) {
  final parts = recordSyncFormOf(form)!.rule == RecordRule.parts;
  final before = _payload(field, base);
  return choicesOf(
    version(
      form,
      _payload(field, a),
      open: {
        parts ? field : kWholeRecord: OpenChoice(
          base: parts ? before[field] : before,
          sides: parts
              ? [
                  for (final (i, s) in [a, b].indexed)
                    {
                      'value': _payload(field, s)[field],
                      'updatedAt': i,
                      'deviceId': 'd$i',
                    },
                ]
              : [_side(_payload(field, a), 1), _side(_payload(field, b), 2)],
        ),
      },
    ),
  ).single;
}

String _said(Map<String, Object?> values) => recordValuesText(
  values,
  locale: 'en',
  name: (f) => recordFieldName(_l, f),
  word: (v) => recordValueWord(_l, v),
);

/// Not empty, not a currency or unit alone, and named where there is a name.
void _says(String text, String field, _Is state, String reason) {
  expect(text.trim(), isNotEmpty, reason: reason);
  final name = recordFieldName(_l, field);
  if (name != null) expect(text, contains(name), reason: reason);
  if (_nothing.contains(state)) {
    expect(text, contains(_l.importColumnNone), reason: reason);
  }
}

bool _readsAlike(_Is a, _Is b) =>
    a == b || (_nothing.contains(a) && _nothing.contains(b));

Iterable<(RecordSyncForm, String)> get _fields sync* {
  for (final form in kRecordSyncForms) {
    for (final field in form.fields) {
      if (field != 'localDay') yield (form, field);
    }
  }
}

void main() {
  setUpAll(() => initializeDateFormatting('en'));
  for (final form in kRecordSyncForms) {
    if (form.fields.every((f) => f == 'localDay')) continue;
    test('strip and review list of ${form.form} say what each value is', () {
      for (final (_, field) in _fields.where((x) => x.$1 == form)) {
        for (final a in _Is.values) {
          for (final b in _Is.values) {
            if (_readsAlike(a, b)) continue;
            for (final base in _Is.values) {
              final why = '$field: $base, then $a and $b';
              final c = _choice(form.form, field, base, a, b);
              final buttons = c.values.map(_said).toList();
              _says(buttons[0], field, a, why);
              _says(buttons[1], field, b, why);
              expect(buttons[0], isNot(buttons[1]), reason: why);
              final common = c.common;
              if (_nothing.contains(base)) {
                expect(common, isNull, reason: why);
              } else {
                expect(common, isNotNull, reason: why);
                _says(_said(common!), field, base, why);
              }
            }
            Map<String, Object?> record(_Is s) => {
              'form': form.form,
              'localDay': '2026-09-13',
              'payload': _payload(field, s),
            };
            String shown(_Is s, _Is beside) => syncVersionText(
              record(s),
              _l,
              other: record(beside),
            ).split('\n').skip(1).join('\n');
            final why = '$field: $a beside $b';
            _says(shown(a, b), field, a, why);
            _says(shown(b, a), field, b, why);
            expect(shown(a, b), isNot(shown(b, a)), reason: why);
          }
        }
      }
    });
  }

  test(
    'two phones, one clears and one writes; or both write a first value',
    () {
      RecordVersion thing(Map<String, Object?> payload, int at) =>
          version('thing', payload, at: kStartMs + at, by: 'phone-$at');
      RecordChoice met(Map<String, Object?> base, num? a, num? b) {
        final was = thing(base, 0);
        RecordVersion edit(num? cost, int at) => editedVersion(
          was,
          was.copyWith(payload: {...base, 'purchaseCost': cost}),
          RecordStamp(nowMs: kStartMs + at, deviceId: 'phone-$at'),
        );
        final d = decideRecord(
          local: Lookup.found(edit(a, 1)),
          unsent: true,
          base: was,
          sent: const [],
          remote: Lookup.found(edit(b, 2)),
          remoteMoved: true,
          stamp: const RecordStamp(nowMs: kStartMs + 3, deviceId: 'phone-1'),
        );
        return choicesOf(d.result! as RecordVersion).single;
      }

      final cleared = met(
        {'purchaseCost': 1000, 'currency': 'TRY'},
        null,
        2000,
      );
      expect(
        cleared.values.map(_said),
        unorderedEquals(['Purchase cost: None', 'Purchase cost: 2,000 TRY']),
      );
      expect(_said(cleared.common!), 'Purchase cost: 1,000 TRY');
      final first = met({'currency': 'TRY'}, 10, 20);
      expect(first.common, isNull);
      expect(
        first.values.map(_said),
        unorderedEquals(['Purchase cost: 10 TRY', 'Purchase cost: 20 TRY']),
      );
    },
  );

  testWidgets('a screen reader hears the field also where its value is gone, '
      'for every field', (t) async {
    final handle = t.ensureSemantics();
    for (final (form, field) in _fields) {
      final choice = _choice(form.form, field, _Is.never, _Is.cleared, _Is.set);
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Scaffold(
            body: OpenChoiceStrip(
              choice: choice,
              texts: OpenChoiceTexts(
                title: 'waiting',
                lastCommon: (v) => 'last $v',
                noCommon: 'no shared value',
                field: (f) => recordFieldName(_l, f),
                word: (v) => recordValueWord(_l, v),
              ),
              onPick: (_) {},
            ),
          ),
        ),
      );
      final gone = find.byKey(Key('openChoice_r-1_${choice.part}_0'));
      final label = t.getSemantics(gone).label;
      expect(label, _said(choice.values[0]), reason: field);
      _says(label, field, _Is.cleared, '${form.form} $field');
      expect(find.text('no shared value'), findsOneWidget, reason: field);
    }
    handle.dispose();
  });
}
