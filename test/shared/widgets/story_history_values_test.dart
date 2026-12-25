// L2-080 — guard over every value a record reader can give the history
// card: each kind of field with each kind of value. Shown in the words of the
// app language, or a plain sentence; never an object's text, an option key
// or a rounded number. Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/story_history_values.dart';
import 'package:flutter/widgets.dart';

void main() {
  setUpAll(initializeDateFormatting);

  const specs = <String, FieldSpec>{
    'money': MoneySpec(),
    'quantity': QuantitySpec(['ml', 'h']),
    'day': DaySpec(),
    'time': TimeSpec(),
    'text': TextSpec(),
    'choice': ChoiceSpec(['storyTaskStateOpen', 'storyTaskStateDone']),
  };
  final entity = EntitySpec(const [
    EntityRef(kind: EntityKind.person, id: 'p1', label: 'Deniz'),
    EntityRef(kind: EntityKind.person, id: 'p2', label: 'Deniz'),
  ]);
  final values = <String, Object>{
    'money': const Money(12345, 'TRY'),
    'quantity-ml': const Quantity(1500, 'ml'),
    'quantity-h': const Quantity(7.25, 'h'),
    'quantity-other': const Quantity(30, 'furlong'),
    'quantity-nan': const Quantity(double.nan, 'ml'),
    'quantity-tiny': const Quantity(1e-7, 'h'),
    'quantity-negative': const Quantity(-1, 'h'),
    'quantity-minutes': const Quantity(400 / 60, 'h'),
    'day': '2026-12-23',
    'bad-day': '2026-13-45x',
    'time': '07:30',
    'bad-time': '25:99',
    'option': 'storyTaskStateOpen',
    'entity': const EntityRef(
      kind: EntityKind.person,
      id: 'p1',
      label: 'Deniz',
    ),
    'none': const NoEntity(),
    'int': 42,
    'double': 4.2,
    'bool': true,
    'date': DateTime(2026, 12, 23),
    'list': const ['a'],
    'object': Object(),
  };

  SourcedField field(FieldSpec spec, Object? v) =>
      SourcedField(key: 'k', spec: spec, value: v);

  for (final lang in ['tr', 'en', 'ar', 'ja']) {
    final s = lookupAppLocalizations(Locale(lang));
    String? show(FieldSpec spec, Object? v) =>
        historyValueText(field(spec, v), s: s, locale: lang);

    test('$lang: every kind of field with every kind of value', () {
      for (final spec in [...specs.values, entity]) {
        for (final e in values.entries) {
          final out = show(spec, e.value);
          if (out == null) continue;
          final where = '${spec.runtimeType} + ${e.key}: "$out"';
          for (final bad in [
            'Quantity(',
            'Money(',
            'EntityRef(',
            'NoEntity',
            'Instance of',
            'storyTaskState',
            'furlong',
            'NaN',
            'e-7',
            '666',
            '[a]',
            'true',
            '2026-13',
          ]) {
            expect(out.contains(bad), isFalse, reason: where);
          }
          // A value of another type than its field shows the plain sentence.
          if (e.value is! String &&
              e.value is! Money &&
              e.value is! Quantity &&
              e.value is! EntityRef &&
              e.value is! NoEntity) {
            expect(out, s.storyHistoryValueOther, reason: where);
          }
        }
      }
    });

    test('$lang: nothing asked, no free text and no "none" on the line', () {
      expect(show(const MoneySpec(), null), isNull);
      expect(show(const DaySpec(), ''), isNull);
      expect(show(const TextSpec(), 'kendi sözlerim'), isNull);
      expect(show(entity, const NoEntity()), isNull);
    });

    test('$lang: an option is never shown by its key', () {
      expect(
        show(specs['choice']!, 'storyTaskStateOpen'),
        s.storyHistoryValueOther,
      );
    });
  }

  test('without the date words of the language the kept day and time', () {
    final en = lookupAppLocalizations(const Locale('en'));
    expect(
      historyValueText(
        field(const DaySpec(), '2026-12-23'),
        s: en,
        locale: 'xx',
      ),
      '2026-12-23',
    );
  });

  test('known values in the words of the language, all digits kept', () {
    final tr = lookupAppLocalizations(const Locale('tr'));
    final en = lookupAppLocalizations(const Locale('en'));
    String? t(FieldSpec sp, Object v) =>
        historyValueText(field(sp, v), s: tr, locale: 'tr');
    String? e(FieldSpec sp, Object v) =>
        historyValueText(field(sp, v), s: en, locale: 'en');
    const q = QuantitySpec(['ml', 'h']);
    expect(t(q, const Quantity(1500, 'ml')), '1.500 ml su');
    expect(e(q, const Quantity(1500, 'ml')), '1,500 ml water');
    expect(t(q, const Quantity(7.125, 'h')), '7,125 sa');
    expect(e(q, const Quantity(0.005, 'h')), '0.005 h');
    expect(t(q, const Quantity(7.25, 'h')), '7 sa 15 dk');
    expect(e(q, const Quantity(400 / 60, 'h')), '6 h 40 min');
    expect(e(q, const Quantity(0.5, 'h')), '30 min');
    expect(e(q, const Quantity(8, 'h')), '8 h');
    expect(e(q, const Quantity(1e-7, 'h')), en.storyHistoryValueOther);
    expect(e(q, const Quantity(-1, 'h')), en.storyHistoryValueOther);
    expect(e(entity, 'entity:person:p2'), 'Deniz');
    expect(e(entity, noEntityOption), isNull);
    expect(e(entity, 'entity:person:zz'), en.storyHistoryValueOther);
    expect(
      e(const ChoiceSpec(['acc:1'], names: {'acc:1': 'Kumbara'}), 'acc:1'),
      'Kumbara',
    );
    expect(e(const DaySpec(), '2026-12-23'), 'Dec 23, 2026');
    expect(e(const TimeSpec(), '07:30'), '07:30');
    expect(
      e(entity, const EntityRef(kind: EntityKind.person, id: 'p1', label: 'D')),
      'D',
    );
    expect(e(const MoneySpec(), const Money(12345, 'USD')), r'$123.45');
  });
}
