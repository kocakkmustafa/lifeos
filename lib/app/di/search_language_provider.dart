import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/features/search/records/search_part_words.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// L2-105 — tag of the language the app speaks now (`tr`, `pt-BR`): the one
/// chosen in the settings, else the device's as the app resolves it.
final searchLanguageProvider = Provider<String>((ref) {
  final chosen = ref.watch(localePreferencesProvider).locale;
  return (chosen ??
          AppLocale.resolve(
            WidgetsBinding.instance.platformDispatcher.locales,
            AppLocale.supported,
          ))
      .toLanguageTag();
});

/// The words the screens show for the stored values of a record, in the
/// language [tag] gives at each search.
SearchLabels searchLabelsOf(String Function() tag) {
  String? loaded;
  late AppLocalizations words;
  return (
    language: tag,
    word: (field, value) {
      if (!kSearchedLabelFields.contains(field)) return null;
      final now = tag();
      if (now != loaded) {
        final parts = now.split(RegExp('[-_]'));
        final second = parts.length > 1 ? parts[1] : null;
        words = lookupAppLocalizations(
          Locale.fromSubtags(
            languageCode: parts.first,
            scriptCode: second?.length == 4 ? second : null,
            countryCode: second?.length == 4 ? null : second,
          ),
        );
        loaded = now;
      }
      final word = searchLabelWord(words, field, value);
      // "Other" is no name of anything.
      return word == words.searchWordOther ? null : word;
    },
  );
}

/// The stored values a person looks for by the app's word. The way money
/// went, a status or a period stands on too many records to be one.
const Set<String> kSearchedLabelFields = {
  'metric',
  'assetType',
  'physicalKind',
  'fuelType',
  'maintenanceType',
  'reminderKind',
  'subscriptionKind',
};
