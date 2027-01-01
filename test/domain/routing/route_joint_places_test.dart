// The words are found in the folded text, which is longer than the typed one
// (ß, œ) or shorter (the separate circumflex mark): every place is carried
// back to the typed text.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/routing/route_language.dart';

/// Per app language: words that grow or shrink when folded, and joining words.
const _cases = <String, (List<String>, List<String>)>{
  'tr': (['kâğıt', 'ka\u0302ğıt', 'İzmir’de'], ['ve', 'ama']),
  'en': (['cafe\u0302', 'don’t'], ['and', 'but']),
  'de': (['Fußball', 'große', 'heiße'], ['und', 'aber', 'doch']),
  'fr': (['sœurs', 'bœuf', 'fe\u0302te'], ['et', 'mais']),
  'es': (['pin\u0302a', 'an\u0302o'], ['y', 'pero']),
  'it': (['perche\u0302', 'cosi\u0302'], ['e', 'ma']),
  'pt': (['voce\u0302', 'po\u0302s'], ['e', 'mas']),
  'pl': (['kupiłem', 'rze\u0302cz'], ['i', 'ale']),
  'id': (['pake\u0302t'], ['dan', 'tapi']),
  'hi': (['ka\u0302l'], ['aur', 'lekin']),
  'ar': (['خبز'], ['و', 'لكن']),
  'ja': (['パン'], ['そして']),
  'ko': (['빵'], ['그리고']),
  'zh': (['面包'], ['但是']),
};

void main() {
  test('every app language is checked', () {
    expect(_cases.keys.toSet(), kRouteLanguages.toSet());
  });

  for (final MapEntry(key: lang, value: (words, joiners)) in _cases.entries) {
    test('$lang: no throw, parts are whole words of the typed text', () {
      for (final w in words) {
        for (final j in joiners) {
          for (final text in [
            '$w $w 5 euro $j',
            '$w $w $j 5 euro',
            '5 euro $w $j $w 3 euro $j',
            '$w $j',
            '$w $w $w $w $w $w $j 5',
          ]) {
            final routed = routeMessage(text, appLanguage: lang);
            var from = 0;
            for (final p in routed.parts) {
              final at = text.indexOf(p.text, from);
              expect(at, isNonNegative, reason: '$text: "${p.text}"');
              final end = at + p.text.length;
              for (final edge in [at, end]) {
                expect(
                  edge == 0 ||
                      edge == text.length ||
                      ' ,.'.contains(text[edge]) ||
                      ' ,.'.contains(text[edge - 1]) ||
                      lang == 'ja' ||
                      lang == 'zh' ||
                      lang == 'ko',
                  isTrue,
                  reason: '$text: "${p.text}" cuts a word',
                );
              }
              from = end;
            }
          }
        }
      }
    });
  }

  test('a joining word at the end after a letter that grows', () {
    for (final (text, app) in [
      ('Wie groß ist mein Budget und ich habe 5 Euro bezahlt doch', 'de'),
      ('Ich heiße Max aber wie viel habe ich gestern ausgegeben doch', 'de'),
      ('Combien de sœurs et j ai dépensé 5 euros mais', 'fr'),
      ('Wie groß ist mein Budget und ich habe 5 Euro bezahlt doch', 'tr'),
      ('Ich habe Fußball gespielt doch', 'de'),
    ]) {
      final parts = routeMessage(text, appLanguage: app).parts;
      for (final p in parts) {
        expect(text, contains(p.text), reason: text);
      }
      expect(parts.map((p) => p.text), isNot(contains('Fußball u')));
    }
  });
}
