import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guard for the unpublished subscription terms (docs/legal-drafts/README.md).
const _draftDir = 'docs/legal-drafts/subscription-terms';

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
  'json',
  'md',
  'plist',
  'strings',
  'txt',
  'xml',
  'yaml',
};

final _link = RegExp(r'legal-drafts|subscription-terms');
final _placeholder = RegExp(r'\{\{\s*(PREMIUM_MONTHLY_PRICE|PROVIDER)\s*\}\}');
final _anyPlaceholder = RegExp(r'\{\{[^}]*\}\}');
final _url = RegExp(r'https://[A-Za-z0-9./]*[A-Za-z0-9]');

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

Map<String, String> _part(String tag, String part) =>
    (_json('$_draftDir/$tag.json')[part] as Map).cast<String, String>();

/// Same text regardless of HTML entities, tags, JSON escapes and spacing.
String _plain(String source) => source
    .replaceAll(RegExp('<[^>]+>'), '')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&amp;', '&')
    .replaceAll(r'\"', '"')
    .replaceAll(r"\'", "'")
    .replaceAll(RegExp(r'\s+'), ' ');

/// Draft sentences long enough to be recognised, without store links (the
/// published terms name the same pages). Headings are left out: words such as
/// "Price" are allowed anywhere. The purchase screen wording is left out as
/// well, the app may already use it.
Set<String> _draftSentences() => {
  for (final tag in _locales.keys)
    for (final text in _part(tag, 'terms').values)
      for (final sentence in _plain(
        text.replaceAll(_url, '\u0000'),
      ).split(RegExp(r'\u0000|(?<=[.;。।])\s*')))
        if (sentence.trim().length >= (_dense.contains(tag) ? 14 : 25) &&
            !_anyPlaceholder.hasMatch(sentence))
          sentence.trim(),
};

/// Languages that say the same in far fewer characters.
const _dense = {'ja', 'ko', 'zh-Hans'};

/// Every place under [root] where a draft has reached something published.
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
      if (_placeholder.hasMatch(source)) leaks.add('$name: placeholder');
      final plain = _plain(source);
      if (sentences.any(plain.contains)) leaks.add('$name: draft text');
    }
  }
  return leaks;
}

void main() {
  test('the draft is not linked, bundled or published', () {
    expect(_leaks('.', _draftSentences()), isEmpty);
  });

  group('the guard finds', () {
    late Directory root;
    setUp(() => root = Directory.systemTemp.createTempSync('terms_draft_'));
    tearDown(() => root.deleteSync(recursive: true));

    List<String> leaksWith(String path, String content) {
      File('${root.path}/$path')
        ..createSync(recursive: true)
        ..writeAsStringSync(content);
      return _leaks(root.path, _draftSentences());
    }

    final english = _part('en', 'terms');

    test('a link in the app', () {
      expect(
        leaksWith('lib/a.dart', "const u = 'https://x/subscription-terms';"),
        ['lib/a.dart: link to a draft'],
      );
    });

    test('a bundled draft', () {
      expect(leaksWith('pubspec.yaml', 'assets:\n  - docs/legal-drafts/'), [
        'pubspec.yaml: link to a draft',
      ]);
    });

    test('a draft copied into the served folder', () {
      expect(leaksWith('docs/legal/subscription-terms/en.json', '{}'), [
        'docs/legal/subscription-terms/en.json: draft file',
      ]);
    });

    test('an unfilled placeholder on a page', () {
      expect(
        leaksWith('docs/legal/terms.html', '<p>{{PREMIUM_MONTHLY_PRICE}}</p>'),
        ['docs/legal/terms.html: placeholder'],
      );
    });

    test('draft text on a page, with markup and entities', () {
      final text = english['cancel-effect']!.replaceFirst(
        'Premium stays active',
        '<strong>Premium</strong> stays\n active',
      );
      expect(leaksWith('docs/legal/terms.html', '<p>$text</p>'), [
        'docs/legal/terms.html: draft text',
      ]);
    });

    test('draft text in the app texts of another language', () {
      final text = _part('ja', 'terms')['cancel-separate']!;
      expect(leaksWith('lib/l10n/app_ja.arb', jsonEncode({'x': text})), [
        'lib/l10n/app_ja.arb: draft text',
      ]);
    });

    test('nothing in unrelated text', () {
      expect(leaksWith('docs/legal/terms.html', '<h2>2. Price</h2>'), isEmpty);
    });
  });

  test('exactly the 14 languages and the values file exist', () {
    final names = Directory(
      _draftDir,
    ).listSync().map((entry) => entry.path.split('/').last).toSet();
    expect(names, {
      for (final tag in _locales.keys) '$tag.json',
      'values.json',
    });
  });

  test('the two open values have one place and are still empty', () {
    expect(_json('$_draftDir/values.json'), {
      'PREMIUM_MONTHLY_PRICE': null,
      'PROVIDER': null,
    });
  });

  final reference = _part('tr', 'terms');
  final referenceScreen = _part('tr', 'purchase_screen');

  for (final MapEntry(key: tag, value: arbSuffix) in _locales.entries) {
    group('draft $tag', () {
      final document = _json('$_draftDir/$tag.json');
      final terms = _part(tag, 'terms');
      final screen = _part(tag, 'purchase_screen');
      final arb = _json('lib/l10n/app_$arbSuffix.arb');

      test('is marked as a draft and has every part', () {
        expect(document['status'], 'draft');
        expect(document['locale'], tag);
        expect(document['direction'], tag == 'ar' ? 'rtl' : 'ltr');
        expect(terms.keys, orderedEquals(reference.keys));
        expect(terms.keys.first, 'draft-notice');
        expect(screen.keys, orderedEquals(referenceScreen.keys));
        for (final text in [...terms.values, ...screen.values]) {
          expect(text.trim(), isNotEmpty);
        }
      });

      test('has each placeholder once and only in its own line', () {
        final found = {
          for (final MapEntry(:key, :value) in terms.entries)
            for (final match in _anyPlaceholder.allMatches(value))
              '$key ${match[0]}',
        };
        expect(found, {
          'price-reference {{PREMIUM_MONTHLY_PRICE}}',
          'provider {{PROVIDER}}',
        });
        expect(_anyPlaceholder.allMatches(terms.values.join()).length, 2);
        expect('{price}'.allMatches(screen['price-period']!).length, 1);
        expect(screen.values.join().split('{').length, 2);
      });

      test('writes no amount of money', () {
        final text = [...terms.values, ...screen.values].join('\n');
        expect(
          text,
          isNot(
            matches(
              RegExp(
                r'[$€£₺¥₩₹]|\b(USD|EUR|TRY|TL)\b|\d[.,]\d\d\b',
                multiLine: true,
              ),
            ),
          ),
        );
      });

      test('names the same store pages, support address and 24 hours', () {
        for (final key in reference.keys) {
          expect(
            _url.allMatches(terms[key]!).map((m) => m[0]).toList(),
            _url.allMatches(reference[key]!).map((m) => m[0]).toList(),
            reason: key,
          );
        }
        expect(terms['support'], contains('support@yulalab.com'));
        expect(terms['trial'], contains('24'));
        expect(terms['cancel-how'], contains('24'));
        expect(screen['trial-end'], contains('24'));
      });

      test('uses the names the app uses', () {
        expect(terms['restore'], contains(arb['restorePurchases'] as String));
        // Case differs inside a sentence in some languages.
        String fold(String s) => s.toLowerCase();
        expect(
          fold(terms['plan-content']!),
          contains(
            fold(
              (arb['settingsRowDoctorReportTitle'] as String).split(
                RegExp(r'\s*[(（]'),
              )[0],
            ),
          ),
        );
      });
    });
  }

  test('no draft sends consumers to a fixed court', () {
    final city = RegExp(
      'Istanbul|İstanbul|Estambul|Istambul|Stambu|इस्तांबुल|イスタンブール|이스탄불|伊斯坦布尔|إسطنبول',
    );
    for (final tag in _locales.keys) {
      expect(_part(tag, 'terms').values.join(), isNot(contains(city)));
    }
  });
}
