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
    expect(DataFlow.health.places, [DataPlace.thisPhone]);
    expect(DataFlow.health.consent, ConsentPurpose.health);
    expect(DataFlow.aiHealth.places, [DataPlace.approvedAiText]);
    expect(DataFlow.aiHealth.consent, ConsentPurpose.aiHealth);
    // L2-177 review 1: the phone's speech service may work online; the app
    // never forces on-device recognition, so the wider case is said.
    expect(DataFlow.voice.places, [DataPlace.speechService]);
    expect(DataFlow.voice.consent, isNull);
  });

  test('English words: voice, health through the server, consent card '
      'names no provider', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(
      dataFlowLine(l, DataFlow.voice),
      "Where it goes: the phone's speech recognition service, which may "
      'process your voice online.',
    );
    expect(dataFlowLine(l, DataFlow.health), 'Where it goes: this phone.');
    expect(
      dataFlowLine(l, DataFlow.aiHealth),
      'Where it goes: through the LifeOS server to the online '
      'AI, only in a text you approve each time.',
    );
    final card = ConsentCopy.fromL10n(l).purposes[ConsentPurpose.aiTransfer]!;
    expect(card.destination, isNot(contains('Anthropic')));
    expect(card.destination, contains('named before each sending'));
  });

  test('in every language the health line names the server, and no '
      'consent card names a provider the server did not give', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      expect(l.dataPlaceApprovedAiText, contains('LifeOS'), reason: '$locale');
      // The default speech service can be the phone maker's own: the text
      // names no company it cannot know.
      for (final brand in ['Apple', 'Google', 'Samsung']) {
        expect(
          l.dataPlaceSpeechService,
          isNot(contains(brand)),
          reason: '$locale',
        );
      }
      // Places are joined by '; ': a place of its own words never holds one,
      // or one place reads as two.
      for (final p in DataPlace.values) {
        expect(
          dataPlaceText(l, p),
          isNot(matches(RegExp('[;；]'))),
          reason: '$locale $p',
        );
      }
      final copy = ConsentCopy.fromL10n(l);
      for (final p in ConsentPurpose.values) {
        expect(
          copy.purposes[p]!.destination,
          isNot(contains(l.aiShareProviderAnthropic)),
          reason: '$locale $p',
        );
      }
    }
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
