// L2-195: in Turkish, Hindi and Polish the crisis card's country line is
// whole and names the country, and its numbers can be tapped. Nothing is
// tapped that would call.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/domain/crisis_signal.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../layout/layout_harness.dart';
import 'crisis_official_card_test.dart' show ask;

void main() {
  setUp(CrisisPause.resetForTesting);
  tearDown(CrisisPause.resetForTesting);

  const cases = [
    // language, country of the phone, its name there, numbers on the card
    (
      'tr',
      'DE',
      'Almanya',
      ['crisis-line-08001110111', 'crisis-emergency-112'],
    ),
    ('hi', 'DE', 'जर्मनी', ['crisis-line-08001110111', 'crisis-emergency-112']),
    ('pl', 'DE', 'Niemcy', ['crisis-line-08001110111', 'crisis-emergency-112']),
    ('tr', 'TR', 'Türkiye', ['crisis-emergency-112']),
    (
      'hi',
      'GB',
      'यूनाइटेड किंगडम',
      ['crisis-line-116123', 'crisis-emergency-999'],
    ),
    ('pl', 'US', 'Stany Zjednoczone', ['crisis-line-988']),
  ];

  for (final (lang, country, name, numbers) in cases) {
    testWidgets('[$lang] a phone in $country: the line names $name', (
      tester,
    ) async {
      phone(tester, const Size(360, 640));
      await ask(
        tester,
        'I want to end my life',
        limits: true,
        country: country,
        locale: lang,
      );
      final l = lookupAppLocalizations(Locale(lang));
      final line = find.byKey(const ValueKey('crisis-country'));
      expect(tester.widget<Text>(line).data, l.crisisLinesCountry(name));
      expect(tester.widget<Text>(line).data, contains(name));
      expect(cutText(tester), isEmpty);
      for (final key in numbers) {
        final button = find.byKey(ValueKey(key));
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        expect(button.hitTestable(), findsOneWidget, reason: key);
        expect(
          tester.widget<ButtonStyleButton>(button).onPressed,
          isNotNull,
          reason: key,
        );
      }
      expect(thrown(tester), isEmpty);
    });
  }
}
