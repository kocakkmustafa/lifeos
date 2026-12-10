// LIFE-197 / LIFE-200: yeni 54 anahtar 14 ürün dilinde (+ es/pt/zh takma adları).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/l10n/app_localizations.dart';

const _prefixes = ['syncChoice', 'syncRecovery', 'syncRestore', 'syncPair'];

Map<String, dynamic> _arb(String name) =>
    jsonDecode(File('lib/l10n/app_$name.arb').readAsStringSync())
        as Map<String, dynamic>;

Map<String, String> _mine(Map<String, dynamic> arb) => {
  for (final e in arb.entries)
    if (_prefixes.any(e.key.startsWith) && e.value is String)
      e.key: e.value as String,
};

const _files = [
  'tr', 'en', 'es_419', 'pt_BR', 'de', 'fr', 'ja', 'ar', 'it', 'ko', 'id',
  'pl', 'hi', 'zh_Hans', // on dört ürün dili
  'es', 'pt', 'zh', // gen-l10n takma adları
];

void main() {
  final reference = _mine(_arb('en'));

  test('şablon (en) 54 anahtar taşır', () {
    expect(reference, hasLength(54));
  });

  for (final name in _files) {
    test('$name: bütün anahtarlar var, boş değil, yer tutucu doğru', () {
      final mine = _mine(_arb(name));
      expect(mine.keys.toSet(), reference.keys.toSet(), reason: name);
      for (final e in mine.entries) {
        expect(e.value.trim(), isNotEmpty, reason: '$name ${e.key}');
        final hasTime = e.value.contains('{time}');
        expect(hasTime, e.key == 'syncPairNewExpires', reason: '$name ${e.key}');
        expect(e.value.toLowerCase(), isNot(contains('gemini')));
      }
    });

    test('$name: kayıp sonucu cümleleri marka "Yula Lab"ı doğru yazar', () {
      final mine = _mine(_arb(name));
      for (final k in [
        'syncChoiceEncryptedConsequence',
        'syncRecoverySetupLossWarning',
        'syncRestoreNoCodeBody',
      ]) {
        expect(mine[k], contains('Yula Lab'), reason: '$name $k');
      }
    });
  }

  for (final (alias, parent) in [
    ('es', 'es_419'),
    ('pt', 'pt_BR'),
    ('zh', 'zh_Hans'),
  ]) {
    test('$alias birebir $parent ile aynı değerleri taşır', () {
      expect(_mine(_arb(alias)), _mine(_arb(parent)));
    });
  }

  test('ürün dilleri üretilmiş sınıflardan yüklenir ve metinler boş değil', () async {
    expect(AppLocale.supported, hasLength(14));
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = await AppLocalizations.delegate.load(locale);
      for (final text in [
        l10n.syncChoiceEncryptedTitle,
        l10n.syncChoiceLocalTitle,
        l10n.syncChoiceEncryptedConsequence,
        l10n.syncChoiceLocalConsequence,
        l10n.syncRecoverySetupLossWarning,
        l10n.syncRestoreNoCodeBody,
        l10n.syncPairNewExpires('18:30'),
      ]) {
        expect(text.trim(), isNotEmpty, reason: '$locale');
      }
      expect(l10n.syncPairNewExpires('18:30'), contains('18:30'), reason: '$locale');
    }
  });
}
