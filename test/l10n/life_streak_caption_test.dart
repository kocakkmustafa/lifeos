// L2-087 (YENİ-71): the Life card's streak counts days with any record
// (health, education, finance, journal), not a habit. In every shipped
// language its caption names the records, so the general streak is never
// read as the streak of the habits named beside it.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// The word for "records / entries" each language uses in the caption.
const _recordWord = {
  'ar': 'تسجيل',
  'de': 'Einträgen',
  'en': 'logging',
  'es': 'registros',
  'fr': 'entrées',
  'hi': 'प्रविष्टियों',
  'id': 'catatan',
  'it': 'registrazioni',
  'ja': '記録',
  'ko': '기록',
  'pl': 'wpisami',
  'pt': 'registros',
  'tr': 'kayıt',
  'zh': '记录',
};

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    test('$locale: the Life card streak names the records', () async {
      final l10n = await AppLocalizations.delegate.load(locale);
      final word = _recordWord[locale.languageCode];
      expect(word, isNotNull, reason: 'new language $locale: add its word');
      for (final habits in [0, 1, 2, 5, 11]) {
        final caption = l10n.lifeDashboardGoalsStreak(habits, 4);
        expect(caption, contains(word), reason: '$locale, $habits habits');
        expect(caption, contains('4'), reason: '$locale, $habits habits');
      }
    });
  }
}
