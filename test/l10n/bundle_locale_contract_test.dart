// LIFEOS-P0-06 — one locale promise, measured at every local boundary.
//
// AppLocalizations controls the runtime picker, ARB files control generated
// translations, CFBundleLocalizations controls what the iOS binary advertises,
// and completeLocales is the reviewed product-language claim. A release is not
// locally store-truthful unless all four sets are identical.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Set<String> _runtimeLocales() => AppLocalizations.supportedLocales
    .map((locale) => locale.languageCode)
    .toSet();

Set<String> _arbLocales() => Directory('lib/l10n')
    .listSync()
    .whereType<File>()
    .map((file) => file.uri.pathSegments.last)
    .where((name) => RegExp(r'^app_[a-z]{2}\.arb$').hasMatch(name))
    .map((name) => name.substring(4, name.length - 4))
    .toSet();

Set<String> _bundleLocales() {
  final source = File('ios/Runner/Info.plist').readAsStringSync();
  final array = RegExp(
    r'<key>CFBundleLocalizations</key>\s*<array>([\s\S]*?)</array>',
  ).firstMatch(source);
  expect(
    array,
    isNotNull,
    reason: 'Info.plist must explicitly declare CFBundleLocalizations.',
  );
  return RegExp(
    r'<string>([^<]+)</string>',
  ).allMatches(array!.group(1)!).map((match) => match.group(1)!.trim()).toSet();
}

Map<String, dynamic> _storeClaims() =>
    jsonDecode(File('tool/store_claims.json').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _completeClaimLocales() =>
    (_storeClaims()['completeLocales'] as List<dynamic>).cast<String>().toSet();

Set<String> _storeLocalizations() =>
    (_storeClaims()['storeLocalizations'] as List<dynamic>)
        .cast<String>()
        .toSet();

void main() {
  const expected = {'en', 'tr'};

  test('runtime, ARB and reviewed product claim are exactly en and tr', () {
    expect(_runtimeLocales(), expected);
    expect(_arbLocales(), expected);
    expect(_completeClaimLocales(), expected);
  });

  test('iOS bundle advertises exactly the runtime locale set', () {
    expect(
      _bundleLocales(),
      _runtimeLocales(),
      reason:
          'CFBundleLocalizations is store-visible binary metadata. It must '
          'not advertise a language absent from AppLocalizations.',
    );
  });

  test('all four local locale contracts have diff zero', () {
    final contracts = <String, Set<String>>{
      'runtime': _runtimeLocales(),
      'ARB': _arbLocales(),
      'Info.plist': _bundleLocales(),
      'completeLocales': _completeClaimLocales(),
    };
    for (final entry in contracts.entries) {
      expect(entry.value, expected, reason: '${entry.key} locale drift');
    }
  });

  test(
    'checker fails closed until frozen ASC includes every complete locale',
    () async {
      final result = await Process.run('bash', [
        'tool/store_metadata_check.sh',
        '--local-files-only',
      ]);
      final output = '${result.stdout}\n${result.stderr}';

      expect(_storeLocalizations(), {'tr'});
      expect(result.exitCode, isNonZero);
      expect(
        output,
        contains("missing from frozen ASC storeLocalizations: ['en']"),
      );
    },
  );
}
