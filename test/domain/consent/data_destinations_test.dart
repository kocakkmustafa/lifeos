// L2-177 — one table of where data really goes; every screen that asks for
// a consent says the places of its flow from it, in every language.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/consent/data_destinations.dart';
import 'package:lifeos/features/privacy/consent/consent_copy.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/data_destination_text.dart';

void main() {
  test('every consent opens exactly one flow, and each flow names places', () {
    for (final p in ConsentPurpose.values) {
      expect(DataFlow.ofConsent(p).consent, p);
    }
    for (final f in DataFlow.values) {
      expect(f.places, isNotEmpty, reason: f.name);
    }
  });

  test('the places are the real ones', () {
    expect(DataFlow.aiText.places, [
      DataPlace.lifeosServer,
      DataPlace.aiProvider,
    ]);
    expect(DataFlow.crashReport.places, [DataPlace.crashService]);
    expect(DataFlow.cloudSync.places, [DataPlace.lifeosServer]);
    expect(DataFlow.cloudSync.consent, isNull);
    expect(DataFlow.health.places.first, DataPlace.thisPhone);
  });

  test('English line of the AI text names the server and the provider', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(
      dataFlowLine(l, DataFlow.aiText, provider: 'Anthropic, PBC (USA)'),
      'Where it goes: the LifeOS server (Supabase); '
      'Anthropic, PBC (USA), the online AI provider.',
    );
  });

  test('every place and flow has its words in every language, and the '
      'consent copy carries the line of its flow', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      for (final p in DataPlace.values) {
        expect(dataPlaceText(l, p).trim(), isNotEmpty, reason: '$locale $p');
      }
      final copy = ConsentCopy.fromL10n(l);
      for (final p in ConsentPurpose.values) {
        expect(
          copy.purposes[p]!.destination,
          dataFlowLine(l, DataFlow.ofConsent(p)),
          reason: '$locale $p',
        );
      }
      expect(l.aiMadeTag.trim(), isNotEmpty);
    }
  });
}
