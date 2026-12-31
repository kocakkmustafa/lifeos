// The age sentence of the privacy text and the first lines of the guest erase
// dialog, in every language file; the age sections of the repository's pages.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every language file, by its suffix.
final Map<String, Map<String, dynamic>> _files = {
  for (final file in Directory(
    'lib/l10n',
  ).listSync().whereType<File>().where((f) => f.path.endsWith('.arb')))
    file.uri.pathSegments.last
            .replaceFirst('app_', '')
            .replaceFirst('.arb', ''):
        jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
};

String _text(String language, String key) => _files[language]![key] as String;

/// The page escapes these signs; no other sign of the texts is changed.
String _html(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll("'", '&#39;')
    .replaceAll('"', '&quot;');

/// Sentences, also those that end with a full-width or Hindi stop. The last
/// one ends with a colon and leads into the list.
int _sentences(String text) =>
    RegExp(r'[.。।](?=\s|$|[^\s\d])|[:：]$').allMatches(text).length;

void main() {
  test('all 17 language files are read', () => expect(_files, hasLength(17)));

  test('English and Turkish say adults only', () {
    expect(
      _text('en', 'legalPrivacyS6P1'),
      'LifeOS is for adults only. You must be 18 or older to use it.',
    );
    expect(
      _text('tr', 'legalPrivacyS6P1'),
      'LifeOS yalnızca yetişkinler içindir. '
      'Kullanmak için 18 yaşında veya daha büyük olmalısın.',
    );
  });

  test('English and Turkish guest erase: an account stays', () {
    expect(
      _text('en', 'guestEraseDialogIntro'),
      'You are not signed in. If you have an account, it stays. '
      'To delete it, sign in first. Your records are only on this phone. '
      'If you erase them:',
    );
    expect(
      _text('tr', 'guestEraseDialogIntro'),
      'Giriş yapmadın. Bir hesabın varsa, o kalır. '
      'Onu silmek için önce giriş yap. Kayıtların yalnızca bu telefonda. '
      'Onları silersen:',
    );
  });

  for (final language in _files.keys) {
    test('$language: 18 is the only age in the privacy text', () {
      final text = _text(language, 'legalPrivacyS6P1');
      expect(RegExp(r'\d+').allMatches(text).map((m) => m[0]), [
        '18',
      ], reason: text);
      expect(_sentences(text), 2, reason: text);
    });

    test('$language: the guest erase dialog opens with five sentences', () {
      final text = _text(language, 'guestEraseDialogIntro');
      expect(_sentences(text), 5, reason: text);
      if (language != 'en') {
        expect(text, isNot(_text('en', 'guestEraseDialogIntro')));
      }
    });
  }

  test('derived files read as their language', () {
    for (final (derived, language) in [
      ('es_419', 'es'),
      ('pt_BR', 'pt'),
      ('zh_Hans', 'zh'),
    ]) {
      for (final key in [
        'legalPrivacyS6P1',
        'legalPrivacyUpdatedDate',
        'guestEraseDialogIntro',
      ]) {
        expect(_text(derived, key), _text(language, key), reason: derived);
      }
    }
  });

  test('the local legal page carries the sentence of every language', () {
    final page = File('docs/legal/index.html').readAsStringSync();
    for (final language in _files.keys) {
      expect(
        page,
        contains(
          '<p data-legal-id="legalPrivacyS6P1">'
          '${_html(_text(language, 'legalPrivacyS6P1'))}</p>',
        ),
        reason: language,
      );
    }
  });

  test('the repository pages state the one age rule', () {
    for (final (path, heading) in [
      ('docs/privacy_policy.md', '## 10. '),
      ('docs/terms_of_service.md', '### 3.1 '),
    ]) {
      final page = File(path).readAsStringSync();
      final from = page.indexOf('\n$heading');
      expect(from, isNonNegative, reason: path);
      final until = page.indexOf('\n##', from + 1);
      final section = page.substring(from, until < 0 ? page.length : until);
      final body = section.substring(section.indexOf('\n', 1));

      expect(body, contains(_text('tr', 'legalPrivacyS6P1')), reason: path);
      expect(RegExp(r'\d+').allMatches(body).map((m) => m[0]).toSet(), {
        '18',
      }, reason: path);
      expect(body, isNot(matches(RegExp('ebeveyn|veli|vasi|vain'))));
    }
  });
}
