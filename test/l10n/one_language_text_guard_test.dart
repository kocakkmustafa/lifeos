// L2-194 — a visible text may not exist for one or two languages only.
// Turns red when (1) a helper chooses between a Turkish and an English
// sentence in the code, (2) an ARB file misses a key of the English template
// or changes its placeholders, (3) a language stops using a plural where
// English has one, or (4) the number of values that are still English in a
// language goes up (baseline of `tool/l10n_audit.py --write-baseline`).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String tag) =>
    jsonDecode(File('lib/l10n/app_$tag.arb').readAsStringSync())
        as Map<String, dynamic>;

final _plural = RegExp(r'\{\s*\w+\s*,\s*plural\s*,');

Map<String, dynamic> _baseline() =>
    jsonDecode(File('tool/l10n_audit_baseline.json').readAsStringSync())
        as Map<String, dynamic>;

/// Proper names a language spells as English does (Malta, Portugal), one by
/// one per language: they are no missing translation.
Map<String, dynamic> _sameNames() =>
    jsonDecode(File('tool/l10n_same_names.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final tags = [
    for (final f in Directory('lib/l10n').listSync())
      if (f.path.endsWith('.arb'))
        f.path.split('app_').last.replaceAll('.arb', ''),
  ]..sort();
  final en = _arb('en');
  final keys = [
    for (final k in en.keys)
      if (!k.startsWith('@') && en[k] is String) k,
  ];

  test('no code helper picks between a Turkish and an English sentence', () {
    final helper = RegExp(
      r'String\s+_\w+\(\s*String\s+\w+\s*,\s*String\s+\w+\s*\)\s*=>\s*tr\s*\?',
    );
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.contains('/l10n/app_localizations')) continue;
      if (helper.hasMatch(f.readAsStringSync())) offenders.add(f.path);
    }
    expect(offenders, isEmpty);
  });

  test('17 ARB files: every key of the template, same placeholders', () {
    expect(tags.length, 17);
    final ph = RegExp(r'\{([A-Za-z_][A-Za-z0-9_]*)\s*(?:,|\})');
    for (final tag in tags) {
      final arb = _arb(tag);
      for (final k in keys) {
        expect(arb[k], isA<String>(), reason: '$tag misses $k');
        expect(
          ph.allMatches(arb[k] as String).map((m) => m.group(1)).toSet(),
          ph.allMatches(en[k] as String).map((m) => m.group(1)).toSet(),
          reason: '$tag/$k placeholders',
        );
      }
    }
  });

  test('a plural in English is a plural in every language', () {
    final base = _baseline()['arb'] as Map;
    for (final tag in tags) {
      if (tag == 'en') continue;
      final arb = _arb(tag);
      final gaps = [
        for (final k in keys)
          if (_plural.hasMatch(en[k] as String) &&
              !_plural.hasMatch(arb[k] as String))
            k,
      ];
      // The baseline counts the older gaps (several Turkish nouns after a
      // number stay singular); a language may not get more of them.
      final allowed = (base[tag] as Map)['arb-plural'] as int;
      expect(gaps.length <= allowed, isTrue, reason: '$tag: ${gaps.length}');
    }
  });

  test('values that are still English never go up', () {
    final base = _baseline()['arb'] as Map;
    final names = _sameNames();
    final letters = RegExp(r'[A-Za-z]');
    for (final tag in tags) {
      if (tag == 'en') continue;
      final arb = _arb(tag);
      final listed = (names[tag] as List? ?? const []).cast<String>();
      var same = 0;
      for (final k in keys) {
        if (listed.contains(k)) continue;
        final v = (en[k] as String).replaceAll(RegExp(r'\{[^{}]*\}'), '');
        if (arb[k] == en[k] && letters.hasMatch(v)) same++;
      }
      final allowed = (base[tag] as Map)['arb-same-as-en'] as int;
      expect(same <= allowed, isTrue, reason: '$tag: $same > $allowed');
    }
  });

  test('the list of same names holds only country names that are the same', () {
    _sameNames().forEach((tag, listed) {
      final arb = _arb(tag);
      for (final k in (listed as List).cast<String>()) {
        expect(k, matches(RegExp(r'^countryName[A-Z]{2}$')), reason: tag);
        expect(arb[k], isA<String>(), reason: '$tag/$k');
        expect(arb[k], en[k], reason: '$tag/$k is translated: take it out');
      }
    });
  });
}
