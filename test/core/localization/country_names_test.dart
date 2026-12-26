// L2-103: one source of country names in the app's language. Every country
// a screen may name (each country of the crisis lines) has a name in every
// language of the app, never its code; a code the app does not know gives
// no name.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/localization/country_names.dart';
import 'package:lifeos/core/safety/crisis_lines.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  test('every country of the crisis lines has a name', () {
    expect(kNamedCountries, containsAll(kCountryHelp.keys));
  });

  test('every named country has its own name in every language, never the '
      'code', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = await AppLocalizations.delegate.load(locale);
      final names = <String>{};
      for (final iso in kNamedCountries) {
        final name = countryName(l, iso);
        expect(name, isNotNull, reason: '$locale $iso');
        expect(name!.trim(), isNotEmpty, reason: '$locale $iso');
        expect(name, isNot(iso), reason: '$locale $iso');
        names.add(name);
      }
      // Two countries never share a name.
      expect(names, hasLength(kNamedCountries.length), reason: '$locale');
    }
  });

  test(
    'the code is read loosely; an unknown or empty one has no name',
    () async {
      final l = await AppLocalizations.delegate.load(
        AppLocalizations.supportedLocales.firstWhere(
          (x) => x.languageCode == 'en',
        ),
      );
      expect(countryName(l, ' tr '), 'Türkiye');
      expect(countryName(l, 'gb'), 'United Kingdom');
      expect(countryName(l, 'XX'), isNull);
      expect(countryName(l, ''), isNull);
      expect(countryName(l, null), isNull);
    },
  );
}
