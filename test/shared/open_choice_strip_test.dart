import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/write_gate/record_choices.dart';
import 'package:lifeos/domain/write_gate/record_rules.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/open_choice_strip.dart';
import 'package:lifeos/shared/widgets/record_value_words.dart';

import '../domain/write_gate/record_phones.dart';

/// Test words; the app gets its own with the language files.
const _words = {
  'tr': ('Bir seçim bekliyor', 'Son ortak değer:', 'Ortak değer yok', 'Su'),
  'en': (
    'A choice is waiting',
    'Last shared value:',
    'No shared value',
    'Water',
  ),
  'ar': ('خيار ينتظر', 'آخر قيمة مشتركة:', 'لا قيمة مشتركة', 'الماء'),
};

OpenChoiceTexts _texts(String code) {
  final (title, common, none, water) = _words[code]!;
  return OpenChoiceTexts(
    title: title,
    lastCommon: (v) => '$common $v',
    noCommon: none,
    field: (f) => f == 'waterMl' ? water : null,
    word: (_) => null,
  );
}

RecordChoice _choice(List<num> amounts, {num? common, String part = '*'}) {
  Map<String, Object?> values(num a) =>
      part == '*' ? {'amount': a, 'currency': 'TRY'} : {part: a};
  return RecordChoice(
    recordId: 'r',
    part: part,
    common: common == null ? null : values(common),
    values: [for (final a in amounts) values(a)],
    sides: [for (final a in amounts) values(a)],
  );
}

Widget _app(String code, Widget child) => MaterialApp(
  locale: Locale(code),
  supportedLocales: [Locale(code)],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: MediaQuery(
    data: const MediaQueryData(textScaler: TextScaler.linear(2.5)),
    child: Scaffold(
      body: Center(
        child: SizedBox(width: 320, child: SingleChildScrollView(child: child)),
      ),
    ),
  ),
);

const _waitingForAName = <String>{
  'dosage',
  'anxietyScore',
  'direction',
  'txType',
  'avgPrice',
  'odometerKm',
  'energyKwh',
  'sets',
  'avgHeartRate',
  'maxHeartRate',
  'hrZoneMinutes',
  'distanceKm',
  'zoneMinutes',
  'sodiumMg',
  'potassiumMg',
  'magnesiumMg',
  'omega3G',
  'ironMg',
  'vitB12Mcg',
  'vitDIu',
  'zincMg',
  'glycemicLoad',
  'portionGrams',
  'leftArmCm',
  'rightArmCm',
  'leftThighCm',
  'rightThighCm',
  'leftCalfCm',
  'rightCalfCm',
  'shouldersCm',
  'labName',
  'burnoutScore',
  'mentalClarity',
  'deepWorkHours',
  'breathworkMinutes',
  'intakeTiming',
  'scheduledTimes',
  'isCyclic',
  'cycleDaysOn',
  'cycleDaysOff',
  'scheduledTime',
  'isTaken',
  'completedDaysJson',
  'score',
};

RecordVersion _thing({int mileage = 95000}) {
  Map<String, Object?> side(String currency, int km, int at) => {
    'kindVersion': 2,
    'occurredAt': 0,
    'localDay': '2026-09-13',
    'utcOffsetMinutes': 0,
    'source': 'userStated',
    'updatedAt': at,
    'deviceId': 'd$at',
    'payload': {'purchaseCost': 1000, 'currency': currency, 'mileageKm': km},
  };
  final first = side('TRY', 90000, 1);
  return version(
    'thing',
    first['payload']! as Map<String, Object?>,
    open: {
      '*': OpenChoice(base: null, sides: [first, side('USD', mileage, 2)]),
    },
  );
}

OpenChoiceTexts _named() {
  final l = lookupAppLocalizations(const Locale('en'));
  return OpenChoiceTexts(
    title: 'A choice is waiting',
    lastCommon: (v) => v,
    noCommon: 'none',
    field: (f) => recordFieldName(l, f),
    word: (v) => recordValueWord(l, v),
  );
}

void main() {
  for (final code in _words.keys) {
    for (final (amounts, common) in [
      (<num>[120, 150], 100),
      (<num>[1200.5, 150, 170, 190, 210], null),
    ]) {
      testWidgets('$code, ${amounts.length} values, large text', (t) async {
        final picked = <int>[];
        await t.pumpWidget(
          _app(
            code,
            OpenChoiceStrip(
              choice: _choice(amounts, common: common),
              texts: _texts(code),
              onPick: picked.add,
            ),
          ),
        );
        expect(t.takeException(), isNull);
        expect(find.byType(OutlinedButton), findsNWidgets(amounts.length));
        expect(find.text(_words[code]!.$1), findsOneWidget);
        expect(
          find.textContaining(common == null ? _words[code]!.$3 : '100 TRY'),
          findsOneWidget,
        );
        final last = find.byKey(Key('openChoice_r_*_${amounts.length - 1}'));
        await t.ensureVisible(last);
        await t.tap(last);
        expect(picked, [amounts.length - 1]);
      });
    }
  }

  testWidgets('numbers follow the language, a part is named, a button says '
      'its value to a screen reader', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(
      _app(
        'tr',
        OpenChoiceStrip(
          choice: _choice([1200.5, 1500], common: 1000, part: 'waterMl'),
          texts: _texts('tr'),
          onPick: (_) {},
        ),
      ),
    );
    expect(find.text('Bir seçim bekliyor'), findsOneWidget);
    expect(find.text('Su: 1.200,5'), findsOneWidget);
    expect(
      t.getSemantics(find.byKey(const Key('openChoice_r_waterMl_0'))),
      isSemantics(label: 'Su: 1.200,5', isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('each value of a record with several says its field, an amount '
      'its currency', (t) async {
    await t.pumpWidget(
      _app(
        'en',
        OpenChoiceStrip(
          choice: choicesOf(_thing()).single,
          texts: _named(),
          onPick: (_) {},
        ),
      ),
    );
    expect(
      find.text('Purchase cost: 1,000 TRY · Mileage (km): 90,000'),
      findsOneWidget,
    );
    expect(
      find.text('Purchase cost: 1,000 USD · Mileage (km): 95,000'),
      findsOneWidget,
    );
  });

  test('a currency alone never stands for a value; lists are readable', () {
    final l = lookupAppLocalizations(const Locale('en'));
    String said(Map<String, Object?> values) => recordValuesText(
      values,
      locale: 'en',
      name: (f) => recordFieldName(l, f),
      word: (v) => recordValueWord(l, v),
    );
    expect(
      choicesOf(_thing(mileage: 90000)).single.values.first,
      containsPair('purchaseCost', 1000),
    );
    expect(
      said({
        'sets': [
          {'reps': 8, 'weight': 60},
        ],
      }),
      '(reps: 8, ${l.weight}: 60)',
    );
  });

  test('every value field has a name, or stands in the list of names that '
      'are not in the language files yet', () {
    final l = lookupAppLocalizations(const Locale('en'));
    final unnamed = {
      for (final form in kRecordSyncForms)
        for (final f in form.fields)
          if (recordFieldName(l, f) == null) f,
    };
    expect(unnamed, _waitingForAName);
  });
}
