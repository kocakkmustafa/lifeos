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
  test('runtime preserves exactly eight approved full locale tags', () {
    final tags = AppLocale.supported
        .map((locale) => locale.toLanguageTag())
        .toList();
    expect(tags.toSet(), _approved);
    expect(tags, hasLength(_approved.length), reason: 'No duplicate locales.');
    expect(tags, containsAll(['es-419', 'pt-BR']));
    expect(tags, isNot(contains('es')));
    expect(tags, isNot(contains('pt')));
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
    'canonical ARB files match ten generated locales, not eight product choices',
    () {
      final filenames = Directory('lib/l10n')
          .listSync()
          .whereType<File>()
          .map((file) => file.uri.pathSegments.last)
          .where((name) => name.startsWith('app_') && name.endsWith('.arb'))
          .toSet();
      final generated = {..._approved, 'es', 'pt'};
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
            'Only exact es/pt generation aliases may accompany the eight product locales.',
      );
    },
  );

  test('generation aliases exactly derive from their approved regional ARBs', () {
    for (final pair in const {'es': 'es-419', 'pt': 'pt-BR'}.entries) {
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
}
