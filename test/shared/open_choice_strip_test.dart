import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/write_gate/record_choices.dart';
import 'package:lifeos/shared/widgets/open_choice_strip.dart';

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
    field: (_) => water,
    word: (_, _) => null,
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
    expect(find.text('Bir seçim bekliyor · Su'), findsOneWidget);
    expect(find.text('1.200,5'), findsOneWidget);
    expect(
      t.getSemantics(find.byKey(const Key('openChoice_r_waterMl_0'))),
      isSemantics(label: '1.200,5', isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });
}
