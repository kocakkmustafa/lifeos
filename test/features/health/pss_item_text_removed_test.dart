// Source guard, updated for the founder decision 2026-11-18 ("a seçelim"),
// which lifts the 2026-10-21 removal: PSS-10 item/option wording lives ONLY in
// the tr and en ARBs (and their generated getters); it must not leak into
// hand-written Dart or the other 15 ARBs, and the display key set stays
// consistent. Source/licence note: see the LIFE-UI-08d PR description.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Distinctive fragments of the instrument's English items and option scale.
const _itemFragments = [
  'upset because of something that happened unexpectedly',
  'unable to control the important things',
  'felt nervous and stressed',
  'ability to handle your personal problems',
  'things were going your way',
  'could not cope with all the things',
  'control irritations in your life',
  'on top of things',
  'outside of your control',
  'piling up so high',
];

// Still-removed questionnaire-screen keys (the questionnaire is not an on-screen
// form; it is asked in chat).
const _removedKeyPrefixes = [
  'healthPss10Instructions',
  'healthPss10Submit',
  'healthPss10AnsweredCount',
];

// Item/option keys that exist in every shipped ARB.
final _itemKeys = {
  for (var i = 1; i <= 10; i++) 'healthPss10Question$i',
  'healthPss10OptionNever',
  'healthPss10OptionAlmostNever',
  'healthPss10OptionSometimes',
  'healthPss10OptionFairlyOften',
  'healthPss10OptionVeryOften',
};

const _keptKeys = [
  'healthPss10CollectionPaused',
  'healthPss10ResultDisclaimer',
  'healthPss10ScreenTitle',
  'healthPss10Reference',
  'healthStressPss10Title',
  'healthStressPss10LatestScore',
  'healthStressPss10Completed',
  'healthStressPss10Citation',
];

bool _generated(File f) =>
    f.path.contains('/l10n/app_localizations') || f.path.endsWith('.arb');

Iterable<File> _handWrittenDart() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart') && !_generated(f));

Map<String, dynamic> _arb(String locale) =>
    jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  test('hand-written Dart carries no PSS-10 item wording or removed key', () {
    final hits = <String>[];
    for (final file in _handWrittenDart()) {
      final text = file.readAsStringSync();
      for (final fragment in [..._itemFragments, ..._removedKeyPrefixes]) {
        if (text.contains(fragment)) hits.add('${file.path}: $fragment');
      }
    }
    expect(hits, isEmpty);
  });

  test('item and option keys in every shipped ARB; removed keys nowhere', () {
    final arbs = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.arb'))
        .toList();
    expect(arbs, hasLength(17));
    for (final file in arbs) {
      final text = file.readAsStringSync();
      for (final prefix in _removedKeyPrefixes) {
        expect(text, isNot(contains(prefix)), reason: file.path);
      }
      final arb = jsonDecode(text) as Map<String, dynamic>;
      final itemKeys = arb.keys.where(_itemKeys.contains).toSet();
      // Karar 2026-11-18: madde/seçenek metni ARB'de; parite testi (shipped
      // locales) 17 dilin hepsinde anahtar ister, çeviriler 73efa628^'den.
      expect(itemKeys, _itemKeys, reason: file.path);
    }
  });

  test('tr and en items are non-empty and distinct; en matches the source', () {
    for (final locale in ['tr', 'en']) {
      final arb = _arb(locale);
      final items = [
        for (var i = 1; i <= 10; i++) (arb['healthPss10Question$i'] as String),
      ];
      expect(items.every((t) => t.trim().isNotEmpty), isTrue, reason: locale);
      expect(items.toSet(), hasLength(10), reason: locale);
    }
    final en = _arb('en');
    for (var i = 0; i < 10; i++) {
      expect(
        en['healthPss10Question${i + 1}'] as String,
        contains(_itemFragments[i]),
      );
    }
  });

  test('every ARB keeps the same PSS explanation/display key set', () {
    final arbs = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.arb'))
        .toList();
    expect(arbs, hasLength(17));
    for (final file in arbs) {
      final arb = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final pssKeys = arb.keys
          .where(
            (k) =>
                !k.startsWith('@') &&
                k.contains('Pss10') &&
                !_itemKeys.contains(k),
          )
          .toSet();
      expect(pssKeys, _keptKeys.toSet(), reason: file.path);
    }
  });

  test('health hub no longer links the removed questionnaire', () {
    final hub = File(
      'lib/features/health/health_screen.dart',
    ).readAsStringSync();
    expect(hub, isNot(contains("'/health/pss10'")));
  });
}
