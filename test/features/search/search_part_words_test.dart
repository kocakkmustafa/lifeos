// L2-103: a found record is shown in the app's words in every language of
// the app, the person's own names as written, and never a stored id. The
// guard goes over every closed-set field the search document carries and
// every value the app writes there.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/search/search_document.dart';
import 'package:lifeos/features/routines/domain/routine_frequency_label.dart';
import 'package:lifeos/features/search/records/search_part_words.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Every value the app writes into each closed-set field of a record.
const Map<String, List<String>> kKnownValues = {
  'metric': [
    'water', 'water_ml', 'sleep', 'sleep_hours', 'steps', 'mood', //
    'mood_score', 'workout', 'workout_minutes', 'caffeine', //
    'caffeine_count', 'screen_time', 'meditation', 'reading', 'gratitude', //
    'energy', 'energy_score', 'cycle_phase', 'calories', 'study', //
    'study_minutes', 'expense', 'income', 'weight', 'body_fat', 'waist', //
    'hips', 'chest', 'neck', 'pulse', 'heart_rate', 'resting_pulse', //
    'resting_hr', 'pressure', 'expense_note', 'sleep_note', 'mood_note',
  ],
  'direction': ['in', 'out'],
  'txType': [
    'income', 'expense', 'saving', 'savings', 'invest', 'investment', //
    'investment_allocation', 'withdraw',
  ],
  'assetType': ['stock', 'crypto', 'gold', 'cash'],
  'physicalKind': ['vehicle', 'appliance', 'electronics'],
  'fuelType': ['gasoline', 'diesel', 'lpg', 'hybrid', 'ev'],
  'maintenanceType': [
    'service',
    'fuel',
    'charge',
    'insurance',
    'tax',
    'repair',
    'inspection',
  ],
  'reminderKind': [
    'warranty', 'insurance', 'oil_change', 'inspection', 'tire_seasonal', //
    'battery_12v', 'brake_fluid', 'service', 'custom',
  ],
  'subscriptionKind': ['subscription', 'bill', 'rent', 'salary'],
  'period': ['daily', 'weekly', 'biweekly', 'monthly', 'quarterly', 'yearly'],
  'horizon': ['1Y', '3Y', '5Y', '10Y'],
  'frequency': ['daily', 'specific_days', 'Her gün', 'every day'],
  'frequencyType': ['daily', 'weekly_specific_days', 'specific_days'],
  'streakType': ['strict', 'flexible'],
  'status': ['active', 'paused', 'abandoned', 'completed'],
  // Not shown on their own: the unit goes with its number, the currency
  // with its amount, the asset class is structure.
  'unit': ['kg', 'h', 'min', 'ml', 'count', 'score5'],
  'currency': ['TRY', 'USD'],
  'assetClass': ['financial', 'physical', 'snapshot'],
};

Future<List<AppLocalizations>> allLanguages() => Future.wait([
  for (final locale in AppLocalizations.supportedLocales)
    AppLocalizations.delegate.load(locale),
]);

void main() {
  test('a frequency reads as the routines read it', () async {
    for (final l in await allLanguages()) {
      for (final v in [
        'daily', 'Her gün', 'every day', 'everyday', 'specific_days', //
        'Haftada belirli günler', 'belirli günler', 'specific days',
      ]) {
        expect(
          searchLabelWord(l, 'frequency', v),
          RoutineFrequency.label(l, v),
          reason: '${l.localeName} $v',
        );
      }
    }
  });

  test('every closed-set field of the document is in the guard', () {
    expect(kKnownValues.keys.toSet(), kSearchLabelFields.toSet());
  });

  test('every known value has its own word in every language, never the '
      'id; an unknown value is the plain word', () async {
    for (final l in await allLanguages()) {
      final other = l.searchWordOther;
      expect(other.trim(), isNotEmpty);
      for (final MapEntry(key: field, value: values) in kKnownValues.entries) {
        final hidden = kSearchHiddenLabelFields.contains(field);
        for (final value in values) {
          final word = searchLabelWord(l, field, value);
          final where = '${l.localeName} $field $value';
          if (hidden) {
            expect(word, isNull, reason: where);
            continue;
          }
          expect(word, isNotNull, reason: where);
          expect(word!.trim(), isNotEmpty, reason: where);
          expect(word, isNot(other), reason: where);
          expect(word, isNot(contains('_')), reason: where);
          if (value.toLowerCase() == value) {
            // An id is written in lower case; a word is never exactly it.
            expect(word, isNot(value), reason: where);
          }
        }
        if (!hidden) {
          for (final unknown in ['zz_unknown', 'other', 'x9']) {
            final word = searchLabelWord(l, field, unknown);
            expect(word, other, reason: '${l.localeName} $field $unknown');
          }
        }
      }
    }
  });

  test('a whole record: names and notes as written, numbers in the '
      'language, every id turned into a word', () async {
    final l = await AppLocalizations.delegate.load(const Locale('de'));
    final text = searchPartsText(l, 'de', const [
      (field: 'title', value: 'Mein_Auto'),
      (field: 'physicalKind', value: 'vehicle'),
      (field: 'fuelType', value: 'ev'),
      (field: 'maintenanceType', value: 'repair'),
      (field: 'currency', value: 'EUR'),
      (field: 'assetClass', value: 'physical'),
      (field: 'amount', value: '1234.5'),
      (field: 'odometerKm', value: '42000'),
      (field: 'note', value: 'Bremsen neu'),
    ]);
    expect(
      text,
      'Mein_Auto · ${l.assetsKindVehicle} · ${l.assetsFuelEv} · '
      '${l.assetsRecordTypeRepair} · 1.234,5 · 42.000 km · Bremsen neu',
    );
  });

  test('a category the app wrote itself is the plain word; a record with '
      'nothing to say in words says the plain word', () async {
    final l = await AppLocalizations.delegate.load(const Locale('tr'));
    for (final c in ['general', 'other', 'diğer', 'Diğer']) {
      expect(
        searchPartsText(l, 'tr', [
          (field: 'category', value: c),
          (field: 'txType', value: 'expense'),
        ]),
        '${l.searchWordOther} · ${l.captureTypeExpense}',
        reason: c,
      );
    }
    expect(
      searchPartsText(l, 'tr', const [(field: 'category', value: 'Market')]),
      'Market',
    );
    expect(
      searchPartsText(l, 'tr', const [
        (field: 'assetClass', value: 'snapshot'),
      ]),
      l.searchWordOther,
    );
  });

  test('a number carries its unit in the app\'s words or none', () async {
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    String one(String field, String value, [String? unit]) =>
        searchPartsText(l, 'en', [
          if (unit != null) (field: 'unit', value: unit),
          (field: field, value: value),
        ]);
    expect(one('value', '72.5', 'kg'), '72.5 kg');
    expect(one('value', '3', 'count'), '3');
    expect(one('value', '4', 'score5'), '4');
    expect(one('value', '7', 'h'), '7 ${l.unitHourShort}');
    expect(one('durationMinutes', '30'), l.unitMinutesShort('30'));
    expect(one('waterMl', '1500'), '1,500 ml');
    // L2-093: the progress of a long-term goal and the total of a
    // portfolio day are numbers too.
    expect(one('progressPercent', '42'), '42 %');
    expect(one('totalValue', '15250.5'), '15,250.5');
    expect(searchPartsText(l, 'en', const []), '');
    // A free-typed old frequency is the person's own text.
    expect(
      searchLabelWord(l, 'frequency', 'once a month on Saturday'),
      'once a month on Saturday',
    );
    expect(
      searchLabelWord(l, 'frequency', 'every_other_day'),
      l.searchWordOther,
    );
  });
}
