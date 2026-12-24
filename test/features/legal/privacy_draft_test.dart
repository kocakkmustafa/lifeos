import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guard for the unpublished privacy policy (docs/legal-drafts/README.md).
const _draftDir = 'docs/legal-drafts/privacy';

/// Locale tag of the draft → ARB file suffix.
const _locales = {
  'tr': 'tr',
  'en': 'en',
  'es-419': 'es_419',
  'pt-BR': 'pt_BR',
  'de': 'de',
  'fr': 'fr',
  'ja': 'ja',
  'ar': 'ar',
  'it': 'it',
  'ko': 'ko',
  'id': 'id',
  'pl': 'pl',
  'hi': 'hi',
  'zh-Hans': 'zh_Hans',
};

/// Everything a user or a web server can reach: served pages, app code and
/// texts, bundled files and the platform folders.
const _publishedRoots = [
  'docs/legal',
  'docs/terms_of_service.md',
  'docs/privacy_policy.md',
  'lib',
  'assets',
  'web',
  'ios/Runner',
  'android/app/src',
  'pubspec.yaml',
];
const _textExtensions = {
  'arb',
  'dart',
  'html',
  'js',
  'json',
  'md',
  'plist',
  'strings',
  'txt',
  'xml',
  'yaml',
};

final _link = RegExp(r'legal-drafts');

/// Choices that are not decided. Their sentences start with this mark in
/// every language and must be settled or removed before publishing.
const _open = '[OPEN] ';
const _openKeys = {'health-manual', 'support-health'};

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

Map<String, String> _part(String tag) =>
    (_json('$_draftDir/$tag.json')['privacy'] as Map).cast<String, String>();

/// Same text regardless of HTML entities, tags, JSON escapes, spacing and
/// Dart strings split over several lines.
String _plain(String source) => source
    .replaceAll(RegExp(r"""(['"])\s*\n\s*\1"""), '')
    .replaceAllMapped(
      RegExp(r'\\u([0-9a-fA-F]{4})'),
      (m) => String.fromCharCode(int.parse(m[1]!, radix: 16)),
    )
    .replaceAll(RegExp('<[^>]+>'), '')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&')
    .replaceAll(r'\"', '"')
    .replaceAll(r"\'", "'")
    .replaceAll(RegExp(r'\s+'), ' ');

bool _isHeading(String key) => key == 'title' || key.endsWith('-title');

/// Languages that say the same in far fewer characters.
const _dense = {'ja', 'ko', 'zh-Hans'};

/// What the published deletion page of a language already says: the draft
/// may repeat it (it is true today), so it is not counted as a leak.
String _liveDeletion(String tag) => _plain(
  ((_json('docs/legal/copy/$tag.json')['deletion'] as Map).values).join(' '),
);

/// Draft sentences long enough to be recognised. Headings are left out.
Set<String> _draftSentences() => {
  for (final tag in _locales.keys)
    for (final MapEntry(:key, value: text) in _part(tag).entries)
      if (!_isHeading(key))
        for (final sentence in _plain(text).split(RegExp(r'(?<=[.;。।])\s*')))
          if (sentence.trim().length >= (_dense.contains(tag) ? 14 : 25) &&
              !_liveDeletion(tag).contains(sentence.trim()))
            sentence.trim(),
};

/// Every place under [root] where the draft has reached something published.
List<String> _leaks(String root, Set<String> sentences) {
  final leaks = <String>[];
  for (final published in _publishedRoots) {
    final path = '$root/$published';
    final files = switch (FileSystemEntity.typeSync(path)) {
      FileSystemEntityType.file => [File(path)],
      FileSystemEntityType.directory => Directory(
        path,
      ).listSync(recursive: true).whereType<File>(),
      _ => const <File>[],
    };
    for (final file in files) {
      final name = file.path.substring(root.length + 1);
      if (_link.hasMatch(name)) leaks.add('$name: draft file');
      if (!_textExtensions.contains(name.split('.').last)) continue;
      final source = file.readAsStringSync();
      if (_link.hasMatch(source)) leaks.add('$name: link to a draft');
      if (source.contains(_open.trim())) leaks.add('$name: open choice');
      final plain = _plain(source);
      if (sentences.any(plain.contains)) leaks.add('$name: draft text');
    }
  }
  return leaks;
}

/// Numbers in a text, in order (any script's digits are not used: the
/// drafts write Western digits).
List<String> _numbers(String text) =>
    RegExp(r'\d+').allMatches(text).map((m) => m[0]!).toList();

void main() {
  test('the draft is not linked, bundled or published', () {
    expect(_leaks('.', _draftSentences()), isEmpty);
  });

  group('the guard finds', () {
    late Directory root;
    setUp(() => root = Directory.systemTemp.createTempSync('privacy_draft_'));
    tearDown(() => root.deleteSync(recursive: true));

    List<String> leaksWith(String path, String content) {
      File('${root.path}/$path')
        ..createSync(recursive: true)
        ..writeAsStringSync(content);
      return _leaks(root.path, _draftSentences());
    }

    final english = _part('en');

    test('a draft copied into the served folder', () {
      expect(leaksWith('docs/legal/legal-drafts/en.json', '{}'), [
        'docs/legal/legal-drafts/en.json: draft file',
      ]);
    });

    test('a bundled draft', () {
      expect(leaksWith('pubspec.yaml', 'assets:\n  - docs/legal-drafts/'), [
        'pubspec.yaml: link to a draft',
      ]);
    });

    test('draft text on a page, with markup', () {
      final text = english['sync-e2e']!.replaceFirst(
        'encrypted on your phone',
        '<strong>encrypted</strong> on\n your phone',
      );
      expect(leaksWith('docs/legal/index.html', '<p>$text</p>'), [
        'docs/legal/index.html: draft text',
      ]);
    });

    test('draft text in the app texts of another language', () {
      final text = _part('ko')['age-lock']!;
      expect(leaksWith('lib/l10n/app_ko.arb', jsonEncode({'x': text})), [
        'lib/l10n/app_ko.arb: draft text',
      ]);
    });

    test('draft text written with unicode escapes', () {
      final escaped = [
        for (final unit in _part('ar')['ai-limit']!.codeUnits)
          unit < 128
              ? String.fromCharCode(unit)
              : '\\u${unit.toRadixString(16).padLeft(4, '0')}',
      ].join();
      expect(leaksWith('docs/legal/copy/x.json', '{"x": "$escaped"}'), [
        'docs/legal/copy/x.json: draft text',
      ]);
    });

    test('an open choice published as if it were decided', () {
      final decided = english['support-health']!.substring(_open.length);
      expect(leaksWith('lib/l10n/app_en.arb', jsonEncode({'x': decided})), [
        'lib/l10n/app_en.arb: draft text',
      ]);
    });

    test('an open mark on a page', () {
      expect(leaksWith('docs/legal/index.html', '<p>[OPEN]</p>'), [
        'docs/legal/index.html: open choice',
      ]);
    });

    test('nothing in unrelated text or in a heading', () {
      expect(
        leaksWith('docs/legal/index.html', '<h2>${english['age-title']}</h2>'),
        isEmpty,
      );
    });
  });

  test('exactly the 14 languages exist', () {
    final names = Directory(
      _draftDir,
    ).listSync().map((entry) => entry.path.split('/').last).toSet();
    expect(names, {for (final tag in _locales.keys) '$tag.json'});
  });

  final reference = _part('tr');

  for (final MapEntry(key: tag, value: arbSuffix) in _locales.entries) {
    group('draft $tag', () {
      final document = _json('$_draftDir/$tag.json');
      final privacy = _part(tag);
      final arb = _json('lib/l10n/app_$arbSuffix.arb');

      test('is marked as a draft and has every part', () {
        expect(document['status'], 'draft');
        expect(document['locale'], tag);
        expect(document['direction'], tag == 'ar' ? 'rtl' : 'ltr');
        expect(privacy.keys, orderedEquals(reference.keys));
        expect(privacy.keys.first, 'draft-notice');
        for (final text in privacy.values) {
          expect(text.trim(), isNotEmpty);
        }
      });

      test('marks exactly the open choices as open', () {
        for (final MapEntry(:key, :value) in privacy.entries) {
          expect(value.startsWith(_open), _openKeys.contains(key), reason: key);
          expect(
            _open.trim().allMatches(value).length,
            _openKeys.contains(key) ? 1 : 0,
            reason: key,
          );
        }
      });

      test('names the same numbers as the reference in every line', () {
        for (final key in reference.keys) {
          expect(
            _numbers(privacy[key]!)..sort(),
            _numbers(reference[key]!)..sort(),
            reason: key,
          );
        }
      });

      test('names the support address where requests go', () {
        for (final key in ['contact', 'delete-email', 'rights-list']) {
          expect(privacy[key], contains('support@yulalab.com'), reason: key);
        }
      });

      test('uses the names the app uses', () {
        final arrow = tag == 'ar' ? ' ← ' : ' → ';
        final path = [
          'settingsTopBarTitle',
          'settingsGroupAccount',
          'settingsRowDeleteAccountTitle',
        ].map((key) => arb[key] as String).join(arrow);
        expect(privacy['delete-path'], contains(path));
        expect(privacy['consent-where'], contains(arb['privacyTitle']));
        expect(privacy['crash-optin'], contains(arb['privacyTitle']));
        expect(privacy['export-what'], contains(arb['yourDataTitle']));
      });
    });
  }
}
