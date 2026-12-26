// Local structural locale contract. Key presence is not linguistic, visual,
// device or external-store acceptance. The sealed store gate remains separate.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/core/localization/app_locale.dart';

const _approved = <String>{
  'tr',
  'en',
  'es-419',
  'pt-BR',
  'de',
  'fr',
  'ja',
  'ar',
  'it',
  'ko',
  'id',
  'pl',
  'hi',
  'zh-Hans',
};

String _arbPath(String tag) => 'lib/l10n/app_${tag.replaceAll('-', '_')}.arb';

Map<String, dynamic> _arb(String tag) =>
    jsonDecode(File(_arbPath(tag)).readAsStringSync()) as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((key) => !key.startsWith('@')).toSet();

Set<String> _arguments(String message) => RegExp(
  r'\{([A-Za-z_][A-Za-z0-9_]*)\s*(?=[,}])',
).allMatches(message).map((match) => match.group(1)!).toSet();

Map<String, dynamic> _definitions(Map<String, dynamic> arb, String key) =>
    ((arb['@$key'] as Map<String, dynamic>?)?['placeholders']
        as Map<String, dynamic>?) ??
    const {};

Map<String, Object?> _signature(
  String name,
  dynamic definition,
  String sourceMessage,
) {
  expect(definition, isA<Map<String, dynamic>>());
  final value = definition as Map<String, dynamic>;
  final numeric = RegExp(
    '\\{$name\\s*,\\s*(?:plural|selectordinal)\\s*,',
  ).hasMatch(sourceMessage);
  return {
    // Existing TR explicitly says num for three count arguments for which the
    // EN template infers num from plural. Do not mistake that for API drift.
    'type': value['type'] ?? (numeric ? 'num' : 'String'),
    'format': value['format'],
    'optionalParameters': value['optionalParameters'],
    'isCustomDateFormat': value['isCustomDateFormat'],
  };
}

void main() {
  test('runtime preserves exactly fourteen product full locale tags', () {
    final tags = AppLocale.supported
        .map((locale) => locale.toLanguageTag())
        .toList();
    expect(tags.toSet(), _approved);
    expect(tags, hasLength(_approved.length), reason: 'No duplicate locales.');
    expect(tags, containsAll(['es-419', 'pt-BR', 'zh-Hans']));
    expect(tags, isNot(contains('es')));
    expect(tags, isNot(contains('pt')));
    expect(tags, isNot(contains('zh')));
  });

  test('every shipped ARB has exact key parity and nonempty content', () {
    final source = _arb('en');
    final expected = _keys(source);
    expect(expected, isNotEmpty);
    for (final tag in _approved) {
      final arb = _arb(tag);
      expect(_keys(arb), expected, reason: '$tag has missing or extra keys.');
      expect((arb['@@locale'] as String).replaceAll('_', '-'), tag);
      for (final key in expected) {
        expect(arb[key], isA<String>(), reason: '$tag/$key must be text.');
        expect(
          (arb[key] as String).trim(),
          isNotEmpty,
          reason: '$tag/$key is empty. This does not assess its meaning.',
        );
      }
    }
  });

  test(
    'canonical ARB files match seventeen generated locales and fourteen product choices',
    () {
      final filenames = Directory('lib/l10n')
          .listSync()
          .whereType<File>()
          .map((file) => file.uri.pathSegments.last)
          .where((name) => name.startsWith('app_') && name.endsWith('.arb'))
          .toSet();
      final generated = {..._approved, 'es', 'pt', 'zh'};
      final expected = generated
          .map((tag) => _arbPath(tag).split('/').last)
          .toSet();
      expect(
        AppLocalizations.supportedLocales
            .map((locale) => locale.toLanguageTag())
            .toSet(),
        generated,
      );
      expect(
        filenames,
        expected,
        reason:
            'Only exact es/pt/zh generation aliases may accompany the fourteen product locales.',
      );
    },
  );

  test('generation aliases exactly derive from their approved regional ARBs', () {
    for (final pair in const {
      'es': 'es-419',
      'pt': 'pt-BR',
      'zh': 'zh-Hans',
    }.entries) {
      final alias = _arb(pair.key);
      final regional = _arb(pair.value);
      expect(alias['@@locale'], pair.key);
      expect(
        alias..remove('@@locale'),
        regional..remove('@@locale'),
        reason:
            'Alias content and metadata may not drift from its regional source.',
      );
      expect(_approved, isNot(contains(pair.key)));
    }
  });

  test('all message arguments and effective placeholder metadata match', () {
    final source = _arb('en');
    for (final tag in _approved) {
      final localized = _arb(tag);
      for (final key in _keys(source)) {
        final message = source[key] as String;
        final names = _arguments(message);
        expect(
          _arguments(localized[key] as String),
          names,
          reason: '$tag/$key placeholder names changed.',
        );
        final sourceDefinitions = _definitions(source, key);
        final metadata = localized['@$key'] as Map<String, dynamic>?;
        final definitions = metadata?['placeholders'] == null
            ? sourceDefinitions
            : _definitions(localized, key);
        expect(
          definitions.keys.toSet(),
          sourceDefinitions.keys.toSet(),
          reason: '$tag/$key placeholder metadata names changed.',
        );
        expect(
          names.containsAll(definitions.keys),
          isTrue,
          reason: '$tag/$key declares an unused placeholder.',
        );
        for (final name in sourceDefinitions.keys) {
          expect(
            _signature(name, definitions[name], message),
            _signature(name, sourceDefinitions[name], message),
            reason: '$tag/$key/$name type or formatting changed.',
          );
        }
      }
    }
    // Full ICU syntax, required other/select branches and category retention
    // are exercised by the real checker in bundle_locale_contract_test.dart.
    // gen-l10n and real locale rendering still need separate SDK acceptance.
  });

  test(
    'Hindi real generated getters preserve literal 0/1/2/5 copy without fallback',
    () async {
      final locale = AppLocale.fromStoredTag('hi');
      expect(locale, isNotNull);
      final l10n = await AppLocalizations.delegate.load(locale!);
      expect(l10n.localeName.replaceAll('_', '-'), 'hi');
      // Frozen authored HI + independently reviewed string cases are the golden
      // source. They are not substituted for these real generated getter calls.
      const samples =
          <
            ({
              int count,
              String habits,
              String hydration,
              String goals,
              String streak,
              String unsaved,
            })
          >[
            (
              count: 0,
              habits: '0 आदत',
              hydration: '0 रिकॉर्ड',
              goals: '0 लक्ष्य · औसत AVG · सप्ताह 7/12',
              streak:
                  '0 आदत सक्रिय · STREAK दिनों से लगातार प्रविष्टियों का सिलसिला',
              unsaved: '0 पूरा किया गया एकाग्रता खंड सहेजा नहीं जा सका।',
            ),
            (
              count: 1,
              habits: '1 आदत',
              hydration: '1 रिकॉर्ड',
              goals: '1 लक्ष्य · औसत AVG · सप्ताह 7/12',
              streak:
                  '1 आदत सक्रिय · STREAK दिनों से लगातार प्रविष्टियों का सिलसिला',
              unsaved: '1 पूरा किया गया एकाग्रता खंड सहेजा नहीं जा सका।',
            ),
            (
              count: 2,
              habits: '2 आदतें',
              hydration: '2 रिकॉर्ड',
              goals: '2 लक्ष्य · औसत AVG · सप्ताह 7/12',
              streak:
                  '2 आदतें सक्रिय · STREAK दिनों से लगातार प्रविष्टियों का सिलसिला',
              unsaved: '2 पूरे किए गए एकाग्रता खंड सहेजे नहीं जा सके।',
            ),
            (
              count: 5,
              habits: '5 आदतें',
              hydration: '5 रिकॉर्ड',
              goals: '5 लक्ष्य · औसत AVG · सप्ताह 7/12',
              streak:
                  '5 आदतें सक्रिय · STREAK दिनों से लगातार प्रविष्टियों का सिलसिला',
              unsaved: '5 पूरे किए गए एकाग्रता खंड सहेजे नहीं जा सके।',
            ),
          ];
      for (final sample in samples) {
        expect(
          l10n.homeMetricHabits(sample.count),
          sample.habits,
          reason: 'homeMetricHabits/${sample.count}',
        );
        expect(
          l10n.todayHydrationRecordCount(sample.count),
          sample.hydration,
          reason: 'todayHydrationRecordCount/${sample.count}',
        );
        expect(
          l10n.lifeGoalsSummary(sample.count, 'AVG', 7),
          sample.goals,
          reason: 'lifeGoalsSummary/${sample.count}',
        );
        expect(
          l10n.lifeDashboardGoalsStreak(sample.count, 'STREAK'),
          sample.streak,
          reason: 'lifeDashboardGoalsStreak/${sample.count}',
        );
        expect(
          l10n.educationPomodoroUnsavedBlocks(sample.count),
          sample.unsaved,
          reason: 'educationPomodoroUnsavedBlocks/${sample.count}',
        );
      }
    },
  );
}
