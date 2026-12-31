// L2-194 point 4: the English values that are LEFT in the 16 other ARB files
// are listed in tool/l10n_kept_english.json, each in a group that says why it
// stays (brand or standard name, unit, month, country, parser example,
// citation, a word the language spells like English). A value that is still
// English and is not on the list turns this red: it is translated, or it is
// added to a group with the reason. A listed pair that is no longer English
// turns it red too, so the list never goes stale.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'translated_texts_helper.dart';

Map<String, dynamic> _arb(String tag) =>
    jsonDecode(File('lib/l10n/app_$tag.arb').readAsStringSync())
        as Map<String, dynamic>;

bool _hasLetters(String v) =>
    RegExp(r'[A-Za-z]').hasMatch(v.replaceAll(RegExp(r'\{[^}]*\}'), ''));

void main() {
  final list =
      jsonDecode(File('tool/l10n_kept_english.json').readAsStringSync())
          as Map<String, dynamic>;
  final groups = list['groups'] as Map<String, dynamic>;
  final listed = <String, Set<String>>{}; // value -> languages
  for (final g in groups.values) {
    for (final e in (g['values'] as Map<String, dynamic>).entries) {
      listed
          .putIfAbsent(e.key, () => {})
          .addAll((e.value as List).cast<String>());
    }
  }
  final en = _arb('en');
  final tags = [
    for (final f in Directory('lib/l10n').listSync())
      if (f.path.endsWith('.arb'))
        f.path.split('app_').last.replaceAll('.arb', ''),
  ]..sort();

  test('every group says why', () {
    expect(groups.length, greaterThanOrEqualTo(6));
    for (final e in groups.entries) {
      expect((e.value['why'] as String).length, greaterThan(30), reason: e.key);
    }
  });

  test('every value that is still English is on the list', () {
    final missing = <String>[];
    for (final tag in tags.where((t) => t != 'en')) {
      final arb = _arb(tag);
      for (final k in en.keys) {
        final v = en[k];
        if (k.startsWith('@') || v is! String || !_hasLetters(v)) continue;
        if (arb[k] == v && !(listed[otherForm(v)]?.contains(tag) ?? false)) {
          missing.add('$tag:$k="$v"');
        }
      }
    }
    expect(missing, isEmpty, reason: 'English and not listed: $missing');
  });

  test('every listed pair is still English (the list is not stale)', () {
    final english = <String, Set<String>>{};
    for (final tag in tags.where((t) => t != 'en')) {
      final arb = _arb(tag);
      for (final k in en.keys) {
        final v = en[k];
        if (k.startsWith('@') || v is! String) continue;
        final words = otherForm(v);
        if (otherForm(arb[k] as String) == words) {
          english.putIfAbsent(words, () => {}).add(tag);
        }
      }
    }
    final stale = <String>[];
    listed.forEach((v, langs) {
      for (final l in langs) {
        if (!(english[v]?.contains(l) ?? false)) stale.add('$l:"$v"');
      }
    });
    expect(stale, isEmpty, reason: 'listed but translated now: $stale');
  });

  test('the words fixed by this row stay translated', () {
    // Turkish read as English before (meditation styles, streak, mentor).
    final tr = _arb('tr');
    for (final k in [
      'educationAnalyticsKpiStreak',
      'meditationProg1Style',
      'meditationProg6Style',
      'settingsRowMentorPersonaTitle',
      'healthSupplementStackHeader',
    ]) {
      expect(tr[k], isNot(en[k]), reason: k);
    }
    expect(
      _arb('id')['safeRecoveryResetDialogTitle'],
      isNot(en['safeRecoveryResetDialogTitle']),
    );
    expect(_arb('it')['chatPssRow'], isNot(en['chatPssRow']));
  });
}
