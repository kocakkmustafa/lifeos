import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_varlik_b.dart';

// YENI-20: the custom-tracking feature is called "Ölçüm" / "Measurement" in
// user-visible copy. Third-party product names (e.g. Loop Habit Tracker) and
// the verb "track" are not the feature name and stay.
Map<String, dynamic> _arb(String locale) =>
    jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

// Legal copy (`legal*`) generates the published privacy site
// (tool/generate_legal_site.mjs → docs/legal) and changes only with its own
// legal review; the rename there is a separate follow-up, so it is excluded.
Iterable<MapEntry<String, String>> _values(Map<String, dynamic> arb) => arb
    .entries
    .where(
      (e) =>
          !e.key.startsWith('@') &&
          !e.key.startsWith('legal') &&
          e.value is String,
    )
    .map((e) => MapEntry(e.key, e.value as String));

void main() {
  test('en: feature is not called tracker', () {
    final tracker = RegExp(r'\btrackers?\b', caseSensitive: false);
    final offenders = [
      for (final e in _values(_arb('en')))
        if (tracker.hasMatch(e.value) && !e.value.contains('Habit Tracker'))
          e.key,
    ];
    expect(offenders, isEmpty);
  });

  test('every locale: no leftover "tracker" name for the feature', () {
    final old = RegExp(
      r'\btrackers?\b|トラッカー|트래커|追踪器|追蹤器|ट्रैकर|\brastreador(es)?\b|متتبع',
      caseSensitive: false,
    );
    final offenders = <String>[
      for (final file in Directory('lib/l10n').listSync())
        if (file.path.endsWith('.arb'))
          for (final e in _values(
            jsonDecode(File(file.path).readAsStringSync())
                as Map<String, dynamic>,
          ))
            if (old.hasMatch(e.value) && !e.value.contains('Habit Tracker'))
              '${file.uri.pathSegments.last}:${e.key}',
    ];
    expect(offenders, isEmpty);
  });

  test('tr: feature is not called izleyici or takipçi', () {
    final old = RegExp('[İi]zleyici|[Tt]akipçi|TAKİPÇİ|İZLEYİCİ');
    final offenders = [
      for (final e in _values(_arb('tr')))
        if (old.hasMatch(e.value)) e.key,
    ];
    expect(offenders, isEmpty);
  });

  test('LifeStrings varlık sabitleri de Ölçüm / measurement der', () {
    const tr = LifeStrings(true);
    const en = LifeStrings(false);
    expect(tr.trkEmptyActive, 'Henüz ölçüm yok.');
    expect(tr.trkEmptyArchived, 'Arşivde ölçüm yok.');
    expect(tr.trkNotFound, 'Ölçüm bulunamadı.');
    expect(en.trkEmptyActive, 'No measurements yet.');
    expect(en.trkEmptyArchived, 'No archived measurements.');
    expect(en.trkNotFound, 'Measurement not found.');
  });

  test('tr: feature titles use Ölçüm', () {
    final tr = _arb('tr');
    expect(
      (tr['settingsRowTrackersTitle'] as String).toLowerCase(),
      contains('ölçüm'),
    );
    expect((tr['trackersTitle'] as String).toLowerCase(), contains('ölçüm'));
  });
}
