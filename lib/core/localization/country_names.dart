/// The one source of country names in the app's language (L2-103): a
/// screen that names a country by its ISO 3166 alpha-2 code shows this name,
/// never the code. The names are the plain (nominative) form, for a place in
/// parentheses or after a colon; a sentence whose grammar would change the
/// name's case needs its own text.
library;

import 'package:lifeos/l10n/app_localizations.dart';

/// Every country the app has a name for: each country of the crisis lines
/// (L2-103) and of the outside services the consents name.
const Set<String> kNamedCountries = {
  'AT', 'BE', 'BG', 'HR', 'CY', 'CZ', 'DK', 'EE', 'FI', 'FR', 'DE', 'GR', //
  'HU', 'IE', 'IT', 'LV', 'LT', 'LU', 'MT', 'NL', 'PL', 'PT', 'RO', 'SK', //
  'SI', 'ES', 'SE', 'US', 'GB', 'BR', 'JP', 'KR', 'TR',
};

/// The name of [iso] in the language of [l], or null for a code the app has
/// no name for (then a screen says nothing of the country rather than show
/// a code).
String? countryName(AppLocalizations l, String? iso) =>
    switch (iso?.trim().toUpperCase()) {
      'AT' => l.countryNameAT,
      'BE' => l.countryNameBE,
      'BG' => l.countryNameBG,
      'HR' => l.countryNameHR,
      'CY' => l.countryNameCY,
      'CZ' => l.countryNameCZ,
      'DK' => l.countryNameDK,
      'EE' => l.countryNameEE,
      'FI' => l.countryNameFI,
      'FR' => l.countryNameFR,
      'DE' => l.countryNameDE,
      'GR' => l.countryNameGR,
      'HU' => l.countryNameHU,
      'IE' => l.countryNameIE,
      'IT' => l.countryNameIT,
      'LV' => l.countryNameLV,
      'LT' => l.countryNameLT,
      'LU' => l.countryNameLU,
      'MT' => l.countryNameMT,
      'NL' => l.countryNameNL,
      'PL' => l.countryNamePL,
      'PT' => l.countryNamePT,
      'RO' => l.countryNameRO,
      'SK' => l.countryNameSK,
      'SI' => l.countryNameSI,
      'ES' => l.countryNameES,
      'SE' => l.countryNameSE,
      'US' => l.countryNameUS,
      'GB' => l.countryNameGB,
      'BR' => l.countryNameBR,
      'JP' => l.countryNameJP,
      'KR' => l.countryNameKR,
      'TR' => l.countryNameTR,
      _ => null,
    };
