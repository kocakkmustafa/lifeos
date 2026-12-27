// L2-058 — a day that is understood is no second number: with a clear amount
// beside it nothing is left over, so the record is ready on the day that was
// said and on the story card. With a comma and without, the day in front and
// behind, Turkish and English.
import 'package:flutter_test/flutter_test.dart';

import '../../support/amount_measurement.dart';
import '../../support/capture_base_measurement.dart';

/// Monday 2026-12-14 is today ([baseNow]).
const _days = {
  'tr': [
    ('bugün', '2026-12-14'),
    ('dün', '2026-12-13'),
    ('geçen salı', '2026-12-08'),
    ('3 gün önce', '2026-12-11'),
    ('üç gün önce', '2026-12-11'),
    ('2 hafta önce', '2026-11-30'),
    ('10 Aralık', '2026-12-10'),
  ],
  'en': [
    ('today', '2026-12-14'),
    ('yesterday', '2026-12-13'),
    ('last tuesday', '2026-12-08'),
    ('3 days ago', '2026-12-11'),
    ('three days ago', '2026-12-11'),
    ('2 weeks ago', '2026-11-30'),
    ('December 10', '2026-12-10'),
  ],
};
const _said = {
  'tr': [
    ('450 TL harcadım', 'expense 450 TRY', 'expense 450 TRY'),
    ('markete 450 lira verdim', 'expense 450 TRY', 'expense 450 TRY'),
    ('2 litre su içtim', 'water 2000', 'water 2000 ml'),
    ('45 dakika koştum', 'workout 45', 'workout 45 min'),
  ],
  'en': [
    ('I spent 45 dollars', 'expense 45 USD', 'expense 45 USD'),
    ('I drank 2 liters of water', 'water 2000', 'water 2000 ml'),
    ('I ran for 45 minutes', 'workout 45', 'workout 45 min'),
  ],
};

void main() {
  for (final MapEntry(key: lang, value: days) in _days.entries) {
    for (final (day, date) in days) {
      for (final (words, ready, shown) in _said[lang]!) {
        for (final text in [
          '$day, $words',
          '$day $words',
          if (lang == 'en') '$words $day',
        ]) {
          test('[$lang] $text', () {
            final quick = readAsApp(text, lang);
            expect(quick.asked, isEmpty);
            expect(quick.records, ['$ready $date']);
            expect(amountsOnCard(text, lang).records, [shown]);
          });
        }
      }
    }
  }
}
