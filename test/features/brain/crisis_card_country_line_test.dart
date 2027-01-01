// L2-195: in Turkish, Hindi and Polish the crisis card's country line is
// whole and names the country, and its numbers can be tapped. Nothing is
// tapped that would call.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/safety/crisis_lines.dart';
import 'package:lifeos/features/brain/domain/crisis_signal.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../layout/layout_harness.dart';
import 'crisis_official_card_test.dart' show ask;

void main() {
  setUp(CrisisPause.resetForTesting);
  tearDown(CrisisPause.resetForTesting);

  const cases = [
    // language, country of the phone, its name there
    ('tr', 'DE', 'Almanya'),
    ('hi', 'DE', 'जर्मनी'),
    ('pl', 'DE', 'Niemcy'),
    ('tr', 'TR', 'Türkiye'),
    ('hi', 'GB', 'यूनाइटेड किंगडम'),
    ('pl', 'US', 'Stany Zjednoczone'),
  ];

  for (final (lang, country, name) in cases) {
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
      // Every number of the country is on the card and every one on the card
      // is tried: neither list is written here.
      final help = helpFor(country)!;
      final numbers = [
        for (final line in help.lines) 'crisis-line-${line.dial}',
        if (help.emergency case final e?) 'crisis-emergency-${e.dial}',
      ];
      expect(numbers, isNotEmpty);
      final onCard = [
        for (final widget in tester.widgetList(
          find.byWidgetPredicate((w) => w is ButtonStyleButton),
        ))
          if (widget.key case ValueKey<String>(
            :final value,
          ) when value.startsWith('crisis-'))
            value,
      ];
      expect(onCard, unorderedEquals(numbers));
      for (final key in onCard) {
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
