// Where a text sent to the AI is processed: no language names one country as
// the only place.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Per language: how the United States are written, and "other countries".
final _words = <String, (RegExp, String)>{
  'ar': (RegExp('الولايات المتحدة'), 'بلدان أخرى'),
  'de': (RegExp(r'\bUSA\b|Vereinigten? Staaten'), 'andere'),
  'en': (RegExp(r'\bUSA?\b|United States'), 'other countries'),
  'es': (RegExp(r'EE\. ?UU\.|Estados Unidos'), 'otros países'),
  'fr': (RegExp('États-Unis'), 'autres pays'),
  'hi': (RegExp('अमेरिका'), 'दूसरे देशों'),
  'id': (RegExp(r'\bAS\b|Amerika'), 'negara lain'),
  'it': (RegExp(r'\bUSA\b|Stati Uniti'), 'altri paesi'),
  'ja': (RegExp('米国|アメリカ'), 'その他の国'),
  'ko': (RegExp('미국'), '다른 국가'),
  'pl': (RegExp(r'\bUSA\b|Stan(y|ów|ach) Zjednoczon'), 'innych kraj'),
  'pt': (RegExp(r'\bEUA\b|Estados Unidos'), 'outros países'),
  'tr': (RegExp(r'\bABD\b|Amerika'), 'başka ülkeler'),
  'zh': (RegExp('美国|美國'), '其他国家'),
};

/// Every text of the app that says where the AI processes.
const _placeTexts = ['aiShareBody', 'aiShareConsentLabel', 'consentAiBody'];

/// The seat of the company and the name of a country: no place of processing.
const _notAPlace = {'aiShareProviderAnthropic', 'countryNameUS'};

void main() {
  final files =
      Directory('lib/l10n')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.arb'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  test('all languages are looked at', () {
    expect(files, hasLength(17));
    expect({for (final f in files) _language(f)}, _words.keys.toSet());
  });

  for (final f in files) {
    final name = f.uri.pathSegments.last;
    final (country, others) = _words[_language(f)]!;
    final texts = (jsonDecode(f.readAsStringSync()) as Map<String, dynamic>)
      ..removeWhere((k, v) => k.startsWith('@') || v is! String);

    test('$name: each text says the United States or other countries', () {
      for (final key in _placeTexts) {
        final sentence = (texts[key] as String)
            .split(RegExp(r'(?<!EE)(?<!UU)[.。।](?: |$|(?=[^\s]))'))
            .where(country.hasMatch);
        expect(sentence, hasLength(1), reason: key);
        expect(sentence.single, contains(others), reason: key);
      }
    });

    test('$name: no other text names the United States alone', () {
      expect([
        for (final e in texts.entries)
          if (!_notAPlace.contains(e.key) &&
              country.hasMatch(e.value as String) &&
              !(e.value as String).contains(others))
            e.key,
      ], isEmpty);
    });
  }
}

String _language(File f) =>
    f.uri.pathSegments.last.split('_')[1].split('.').first;
