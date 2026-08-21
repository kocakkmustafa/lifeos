// LIFEOS-P0-06 — the app must not advertise a language it does not speak.
//
// Flutter derives AppLocalizations.supportedLocales from whatever ARB files
// exist in lib/l10n. Adding a half-finished translation therefore ships that
// language to the OS silently: the user picks it and gets a mixture of their
// own language and English, with nothing anywhere saying so.
//
// Measured 2026-08-21: en and tr were 3579/3579 keys, and ar/de/es/fr/ja/ko/pt/
// ru were 2100/3579 — 58% — while the live App Store listing said "in other
// languages the app appears in English". It did not. Founder decision the same
// day: ship only the two complete languages, which makes that sentence true.
//
// This test is what keeps it true. tool/store_metadata_check.sh checks the same
// invariant from the store side; this one fails in the normal test run, where a
// developer adding an ARB will actually see it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  Set<String> keysOf(String locale) {
    final raw = File('lib/l10n/app_$locale.arb').readAsStringSync();
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.keys.where((k) => !k.startsWith('@')).toSet();
  }

  test('the app ships exactly the languages it has finished', () {
    final shipped =
        AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet();
    expect(shipped, {'en', 'tr'},
        reason: 'supportedLocales changed. Adding a language here is a promise '
            'to the user that the app speaks it — check the ARB is complete, '
            'update tool/store_claims.json and the store listing, or the app '
            'is advertising a language it only half speaks.');
  });

  test('every shipped language is fully translated', () {
    // Derived from the template rather than a pinned number, so a NEW key added
    // to app_en.arb without translations fails here rather than shipping a
    // silent English fallback inside a language we call complete.
    final template = keysOf('en');
    expect(template, isNotEmpty);

    for (final locale in AppLocalizations.supportedLocales) {
      final missing = template.difference(keysOf(locale.languageCode));
      expect(missing, isEmpty,
          reason: '${locale.languageCode} is shipped as a supported language '
              'but is missing ${missing.length} keys, so its users see English '
              'in those places. Translate them or stop shipping the language.');
    }
  });

  test('no half-finished ARB is sitting in lib/l10n waiting to be shipped', () {
    // The failure mode is not "a bad ARB gets loaded" — it is that MERELY
    // ADDING the file ships the language on the next l10n regeneration. So the
    // guard is on the directory, not on what the app happens to load today.
    final shipped =
        AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet();
    final onDisk = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .where((n) => n.startsWith('app_') && n.endsWith('.arb'))
        .map((n) => n.substring(4, n.length - 4))
        .toSet();
    expect(onDisk.difference(shipped), isEmpty,
        reason: 'these ARB files exist but are not in supportedLocales, which '
            'in a normal Flutter setup means they WILL ship as soon as l10n is '
            'regenerated: ${onDisk.difference(shipped)}');
  });
}
