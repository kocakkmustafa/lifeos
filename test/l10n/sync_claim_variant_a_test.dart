// LOS-03 variant A: no UI can enable cloud sync, so the app must not sell or
// promise it.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';

void main() {
  test('paywall sync row is gone from source and every ARB', () {
    final paywall = File(
      'lib/features/paywall/paywall_screen.dart',
    ).readAsStringSync();
    expect(paywall, isNot(contains('pw2RowSync')));
    for (final arb in Directory('lib/l10n').listSync().whereType<File>()) {
      if (!arb.path.endsWith('.arb')) continue;
      expect(
        arb.readAsStringSync(),
        isNot(contains('"pw2RowSync"')),
        reason: arb.path,
      );
    }
  });

  test('onboarding and Your Data heroes promise no cloud sync', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = await AppLocalizations.delegate.load(locale);
      expect(l10n.onb2HeroQuote, l10n.yourDataHero, reason: '$locale');
    }
    expect(AppLocalizationsEn().yourDataHero, isNot(contains('sync')));
    expect(AppLocalizationsTr().yourDataHero, isNot(contains('senkron')));
  });
}
