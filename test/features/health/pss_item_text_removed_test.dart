// Source guard for the 2026-10-21 owner decision: PSS-10 item wording is
// removed from shipped source and every ARB, while the 14-language removal
// explanation and existing-result display keys stay present and consistent.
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

const _removedKeyPrefixes = [
  'healthPss10Question',
  'healthPss10Option',
  'healthPss10Instructions',
  'healthPss10Submit',
  'healthPss10AnsweredCount',
];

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

Iterable<File> _shippedSources() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .where((f) => f.path.endsWith('.dart') || f.path.endsWith('.arb'));

void main() {
  test('no shipped Dart or ARB source carries PSS-10 item wording', () {
    final hits = <String>[];
    for (final file in _shippedSources()) {
      final text = file.readAsStringSync();
      for (final fragment in [..._itemFragments, ..._removedKeyPrefixes]) {
        if (text.contains(fragment)) hits.add('${file.path}: $fragment');
      }
    }
    expect(hits, isEmpty);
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
          .where((k) => !k.startsWith('@') && k.contains('Pss10'))
          .toSet();
      expect(pssKeys, _keptKeys.toSet(), reason: file.path);
      expect(
        (arb['healthPss10CollectionPaused'] as String).trim(),
        isNotEmpty,
        reason: file.path,
      );
    }
  });

  test('health hub no longer links the removed questionnaire', () {
    final hub = File(
      'lib/features/health/health_screen.dart',
    ).readAsStringSync();
    expect(hub, isNot(contains("'/health/pss10'")));
  });
}
