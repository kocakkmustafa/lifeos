import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';

// LIFE-UI-13: Keşfet ekranının sabit metinleri tüm dillerde ARB'den gelir;
// TR/EN dışındaki dillerde İngilizce kalıntı kalmaz.
void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  for (final locale in AppLocalizations.supportedLocales) {
    if (locale.languageCode == 'en') continue;
    test('Keşfet metinleri ${locale.toLanguageTag()} diline çevrilmiş', () {
      final l = lookupAppLocalizations(locale);
      expect(l.discoverAskInChat, isNot(en.discoverAskInChat));
      expect(l.discoverNotMedical, isNot(en.discoverNotMedical));
      expect(l.discoverNotInvestment, isNot(en.discoverNotInvestment));
      expect(l.discoverAreaCount(5), contains('5'));
      expect(l.discoverAreaCount(5), isNot(en.discoverAreaCount(5)));
    });
  }

  test('Almanca Keşfet metinleri', () {
    final de = lookupAppLocalizations(const Locale('de'));
    expect(de.discoverAreaCount(5), '5 Bereiche');
    expect(de.discoverAskInChat, 'Im Chat fragen');
  });
}
