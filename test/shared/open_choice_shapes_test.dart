/// What a choice can look like, one group for each line of the list.
library;

import 'dart:math';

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

final _l = lookupAppLocalizations(const Locale('en'));

String _said(Map<String, Object?> values) => recordValuesText(
  values,
  locale: 'en',
  name: (f) => recordFieldName(_l, f),
  word: (v) => recordValueWord(_l, v),
);

OpenChoiceTexts _texts(AppLocalizations l) => OpenChoiceTexts(
  title: 'waiting',
  lastCommon: (v) => 'last $v',
  noCommon: 'no shared value',
  field: (f) => recordFieldName(l, f),
  word: (v) => recordValueWord(l, v),
);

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

RecordVersion _open(
  String form,
  List<Map<String, Object?>> sides, {
  Map<String, Object?>? base,
}) => version(
  form,
  sides.first,
  open: {
    kWholeRecord: OpenChoice(
      base: base,
      sides: [for (final (i, p) in sides.indexed) _side(p, i + 1)],
    ),
  },
);

/// Equal for two values that a person need not tell apart.
Object? _meant(Object? v) => switch (v) {
  null || '' => null,
  final num n => n.toDouble(),
  final List l => () {
    final items = [for (final x in l) ?_meant(x)];
    return items.isEmpty ? null : items;
  }(),
  final Map m => () {
    final entries = {
      for (final k in [...m.keys]..sort())
        if (m[k] != null) k: _meant(m[k]),
    };
    return entries.isEmpty ? null : entries;
  }(),
  _ => v,
};

/// An invented value: numbers, words, lists and maps, also empty and nested.
Object? _any(Random r, int depth) => switch (r.nextInt(depth > 1 ? 5 : 7)) {
  0 => null,
  1 => '',
  2 => r.nextInt(3),
  3 => r.nextInt(3) / 100000,
  4 => ['a', 'b'][r.nextInt(2)],
  5 => [for (var i = r.nextInt(3); i > 0; i--) _any(r, depth + 1)],
  _ => {
    for (var i = r.nextInt(3); i > 0; i--)
      '${r.nextInt(3)}': _any(r, depth + 1),
  },
};

Future<void> _pump(
  WidgetTester t,
  RecordChoice choice, {
  String code = 'en',
  double scale = 1,
}) => t.pumpWidget(
  MaterialApp(
    locale: Locale(code),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: Scaffold(
        body: Center(
          child: SizedBox(
            width: 320,
            child: SingleChildScrollView(
              child: OpenChoiceStrip(
                choice: choice,
                texts: _texts(lookupAppLocalizations(Locale(code))),
                onPick: (_) {},
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  setUpAll(() => initializeDateFormatting('en'));

  group('maps and lists', () {
    test('invented pairs: different values never read alike, nothing reads '
        'as an empty text', () {
      final r = Random(56);
      for (var i = 0; i < 20000; i++) {
        final a = _any(r, 0);
        final b = _any(r, 0);
        final one = _said({'markers': a});
        final two = _said({'markers': b});
        final why = '$a / $b';
        expect(one, matches(r'^Marker: .+'), reason: why);
        // A field holds one shape: a number or word, a list, or a map.
        final sameShape =
            (a is List) == (b is List) && (a is Map) == (b is Map);
        if (sameShape && '${_meant(a)}' != '${_meant(b)}') {
          expect(one, isNot(two), reason: why);
        }
      }
    });

    test('zones: a key without a name stays, an empty map reads as None', () {
      for (final field in ['zoneMinutes', 'hrZoneMinutes']) {
        final one = _said({
          field: {'1': 20},
        });
        final two = _said({
          field: {'2': 20},
        });
        expect(one, isNot(two));
        expect(
          _said({field: <String, Object?>{}}),
          '${recordFieldName(_l, field)}: None',
        );
      }
    });

    test('two real edits of the zones', () {
      for (final (base, a, b) in [
        (<String, Object?>{}, {'1': 20}, {'2': 20}),
        ({'1': 5}, <String, Object?>{}, {'1': 20}),
      ]) {
        final was = version('cardio', {'zoneMinutes': base}, at: kStartMs);
        RecordVersion edit(Map<String, Object?> zones, int at) => editedVersion(
          was,
          was.copyWith(payload: {'zoneMinutes': zones}),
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
        final c = choicesOf(d.result! as RecordVersion).single;
        final buttons = c.values.map(_said).toList();
        expect(buttons.toSet(), hasLength(2), reason: '$buttons');
        expect(buttons, everyElement(isNotEmpty));
        if (c.common case final common?) expect(_said(common), isNotEmpty);
      }
    });
  });

  test('numbers and times that differ a little read differently', () {
    for (final (field, a, b) in [
      ('quantity', 0.00012, 0.00013),
      ('value', 1.00001, 1.00002),
      ('timestamp', 1789288200000, 1789288201000),
    ]) {
      expect(_said({field: a}), isNot(_said({field: b})), reason: field);
    }
  });

  test('money in minor units without a currency is not read a hundredfold', () {
    expect(_said({'amountMinor': 12050}), 'Amount: 120.5');
  });

  test('no two fields of a form share a name', () {
    for (final form in kRecordSyncForms) {
      final names = [
        for (final f in form.fields)
          if (f != 'amountMinor') ?recordFieldName(_l, f),
      ];
      expect(names.toSet(), hasLength(names.length), reason: form.form);
    }
  });

  test('a record of a form this app does not know offers no button', () {
    final v = RecordVersion.fromMap({
      ..._open('finance_entry', [
        {'amount': 1},
        {'amount': 2},
      ]).toMap(),
      'form': 'of_a_newer_app',
    });
    expect(choicesOf(v), isEmpty);
  });

  test('deleted on one side: no choice is left to offer', () {
    final was = version('finance_entry', {'amount': 1}, at: kStartMs);
    final d = decideRecord(
      local: Lookup.found(
        deletionOf(was, nowMs: kStartMs + 1, deviceId: 'phone-0'),
      ),
      unsent: true,
      base: was,
      sent: const [],
      remote: Lookup.found(
        editedVersion(
          was,
          was.copyWith(payload: {'amount': 2}),
          const RecordStamp(nowMs: kStartMs + 2, deviceId: 'phone-1'),
        ),
      ),
      remoteMoved: true,
      stamp: const RecordStamp(nowMs: kStartMs + 3, deviceId: 'phone-0'),
    );
    expect(d.result, isA<DeletedRecord>());
  });

  test('a written text that is not a plain text is still shown', () {
    String shown(Object content) => syncVersionText({
      'form': 'journal_entry',
      'localDay': '2026-09-13',
      'payload': {'content': content},
    }, _l);
    expect(shown(['first']), contains('first'));
    expect(shown(['first']), isNot(shown(['second'])));
  });

  for (final count in [2, 3, 5]) {
    testWidgets('$count versions, each its own button', (t) async {
      final c = choicesOf(
        _open('finance_entry', [
          for (var i = 0; i < count; i++) {'amount': i + 1, 'currency': 'TRY'},
        ]),
      ).single;
      await _pump(t, c);
      expect(c.values.map(_said).toSet(), hasLength(count));
      expect(find.byType(OutlinedButton), findsNWidgets(count));
    });
  }

  for (final code in ['en', 'ar', 'de']) {
    testWidgets('$code: every form with long text and large letters on a '
        'small screen, each button said to a screen reader', (t) async {
      final handle = t.ensureSemantics();
      final long = 'uzun bir yazı مع نص طويل ' * 40;
      for (final form in kRecordSyncForms) {
        if (form.rule != RecordRule.value || form.fields.isEmpty) continue;
        final c = choicesOf(
          _open(form.form, [
            {for (final f in form.fields) f: long},
            {for (final f in form.fields) f: 123456789.5},
          ]),
        ).single;
        await _pump(t, c, code: code, scale: 3);
        expect(t.takeException(), isNull, reason: form.form);
        for (var i = 0; i < 2; i++) {
          final button = find.byKey(Key('openChoice_r-1_*_$i'));
          expect(t.getSemantics(button).label.trim(), isNotEmpty);
          expect(t.getSize(button).width, lessThanOrEqualTo(320));
        }
      }
      handle.dispose();
    });
  }
}
